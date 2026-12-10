-- ============================================================================
-- Supreme Mall — migration 0004_cart
-- ============================================================================
-- Deployed on `supreme_mall` (ref gfqpjdtbhsipquvdfkfn) through the Supabase
-- connector as migration `cart_items`. This file mirrors what is live; it is the
-- reviewable reference, not the artefact that ran.
--
-- Milestone 5: the cart. One row per (customer, product). The catalogue stays
-- the source of truth for price and stock — this table stores intent only.
--
-- Deliberately absent: orders, payments, delivery fees. Those are their own
-- milestone; a cart row is not an order and grants nobody a claim on a price.
-- ============================================================================

create table if not exists public.cart_items (
  id          uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles (id) on delete cascade,
  product_id  uuid not null references public.products (id) on delete cascade,
  quantity    integer not null default 1,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint cart_items_quantity_check check (quantity between 1 and 99),
  -- One line per product: adding the same item twice increments the quantity.
  constraint cart_items_unique_product unique (customer_id, product_id)
);

create index if not exists cart_items_customer_idx
  on public.cart_items (customer_id, created_at);

drop trigger if exists cart_items_touch on public.cart_items;
create trigger cart_items_touch
  before update on public.cart_items
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------------ RLS -----
alter table public.cart_items enable row level security;

-- A customer only ever sees and edits their own cart. No admin back door:
-- staff have no business reading what someone is about to buy.
drop policy if exists cart_items_select_own on public.cart_items;
create policy cart_items_select_own on public.cart_items
  for select to authenticated
  using (customer_id = auth.uid());

-- Something can only be added if it is genuinely buyable right now: active,
-- in stock, and sold by an approved merchant. The database decides, not the UI.
drop policy if exists cart_items_insert_own on public.cart_items;
create policy cart_items_insert_own on public.cart_items
  for insert to authenticated
  with check (
    customer_id = auth.uid()
    and exists (
      select 1
      from public.products p
      join public.businesses b on b.id = p.business_id
      where p.id = cart_items.product_id
        and p.is_active
        and p.stock_quantity > 0
        and b.status = 'approved'
    )
  );

drop policy if exists cart_items_update_own on public.cart_items;
create policy cart_items_update_own on public.cart_items
  for update to authenticated
  using (customer_id = auth.uid())
  with check (customer_id = auth.uid());

drop policy if exists cart_items_delete_own on public.cart_items;
create policy cart_items_delete_own on public.cart_items
  for delete to authenticated
  using (customer_id = auth.uid());
