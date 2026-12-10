-- ============================================================================
-- Supreme Mall — migration 0005_orders
-- ============================================================================
-- Checkout. Turns a cart into one order per merchant, with prices and stock
-- settled inside a single transaction so the phone can never dictate what it
-- pays and two customers cannot both buy the last item.
--
-- Adds: order_status, platform_settings, orders, order_items, and the
-- place_order() function the app calls. No payment integration: an order here
-- is a commitment to deliver, not a settled payment.
-- ============================================================================

-- ---------------------------------------------------------------- enums -----
do $$
begin
  if not exists (select 1 from pg_type where typname = 'order_status') then
    create type public.order_status as enum
      ('received', 'preparing', 'on_the_way', 'delivered', 'cancelled');
  end if;
end
$$;

-- ------------------------------------------------------------- settings -----
-- One row. The delivery fee is a platform decision, not a client constant: the
-- app reads it, the server applies it, and an administrator can change it
-- without shipping a new build.
create table if not exists public.platform_settings (
  id               text primary key default 'default',
  delivery_fee_kes numeric(12, 2) not null default 100,
  updated_at       timestamptz not null default now(),
  constraint platform_settings_single_row check (id = 'default'),
  constraint platform_settings_fee_check check (delivery_fee_kes >= 0)
);

insert into public.platform_settings (id) values ('default')
on conflict (id) do nothing;

-- --------------------------------------------------------------- tables -----
create table if not exists public.orders (
  id               uuid primary key default gen_random_uuid(),
  customer_id      uuid not null references public.profiles (id) on delete restrict,
  business_id      uuid not null references public.businesses (id) on delete restrict,
  status           public.order_status not null default 'received',
  delivery_area    text not null,
  note             text,
  subtotal_kes     numeric(12, 2) not null,
  delivery_fee_kes numeric(12, 2) not null default 0,
  total_kes        numeric(12, 2) not null,
  placed_at        timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint orders_area_check check (length(btrim(delivery_area)) between 2 and 80),
  constraint orders_money_check check (
    subtotal_kes >= 0 and delivery_fee_kes >= 0 and total_kes = subtotal_kes + delivery_fee_kes
  )
);

create index if not exists orders_customer_idx on public.orders (customer_id, placed_at desc);
create index if not exists orders_business_idx on public.orders (business_id, placed_at desc);

-- Line items keep a snapshot of name and price: a later price change must not
-- rewrite what someone already paid for.
create table if not exists public.order_items (
  id             uuid primary key default gen_random_uuid(),
  order_id       uuid not null references public.orders (id) on delete cascade,
  product_id     uuid references public.products (id) on delete set null,
  name           text not null,
  unit_price_kes numeric(12, 2) not null,
  quantity       integer not null,
  line_total_kes numeric(12, 2) not null,
  constraint order_items_quantity_check check (quantity between 1 and 99),
  constraint order_items_money_check check (
    unit_price_kes > 0 and line_total_kes = unit_price_kes * quantity
  )
);

create index if not exists order_items_order_idx on public.order_items (order_id);

drop trigger if exists orders_touch on public.orders;
create trigger orders_touch
  before update on public.orders
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------- guard --------
-- Nobody edits an order's money or ownership after it exists, and a status can
-- only move forwards along the delivery ladder.
create or replace function public.guard_order_update()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $$
declare
  ladder text[] := array['received', 'preparing', 'on_the_way', 'delivered'];
  old_pos integer;
  new_pos integer;
begin
  if public.is_admin(auth.uid()) then
    return new;
  end if;

  if new.customer_id <> old.customer_id
     or new.business_id <> old.business_id
     or new.subtotal_kes <> old.subtotal_kes
     or new.delivery_fee_kes <> old.delivery_fee_kes
     or new.total_kes <> old.total_kes
     or new.placed_at <> old.placed_at
     or new.delivery_area <> old.delivery_area then
    raise exception 'Only the status of an order can be changed' using errcode = '42501';
  end if;

  if new.status is distinct from old.status
     and old.status <> 'cancelled'
     and new.status <> 'cancelled' then
    old_pos := array_position(ladder, old.status::text);
    new_pos := array_position(ladder, new.status::text);
    if old_pos is null or new_pos is null or new_pos < old_pos then
      raise exception 'An order cannot move backwards' using errcode = '42501';
    end if;
  end if;

  return new;
end
$$;

drop trigger if exists orders_guard on public.orders;
create trigger orders_guard
  before update on public.orders
  for each row execute function public.guard_order_update();

-- --------------------------------------------------------------- RLS --------
alter table public.platform_settings enable row level security;
alter table public.orders            enable row level security;
alter table public.order_items       enable row level security;

drop policy if exists platform_settings_read on public.platform_settings;
create policy platform_settings_read on public.platform_settings
  for select to anon, authenticated using (true);

drop policy if exists platform_settings_admin_write on public.platform_settings;
create policy platform_settings_admin_write on public.platform_settings
  for update to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- Customers see their own orders; merchants see the orders placed with them.
-- There is no insert policy: orders are only created by place_order(), which
-- runs as its owner so it can touch stock and the cart in one transaction.
drop policy if exists orders_select_own on public.orders;
create policy orders_select_own on public.orders
  for select to authenticated
  using (
    customer_id = auth.uid()
    or exists (
      select 1 from public.businesses b
      where b.id = orders.business_id and b.owner_id = auth.uid()
    )
  );

-- A merchant may move their own order along; the guard trigger stops anything
-- other than a forward status change.
drop policy if exists orders_update_merchant on public.orders;
create policy orders_update_merchant on public.orders
  for update to authenticated
  using (exists (
    select 1 from public.businesses b
    where b.id = orders.business_id and b.owner_id = auth.uid()
  ))
  with check (exists (
    select 1 from public.businesses b
    where b.id = orders.business_id and b.owner_id = auth.uid()
  ));

drop policy if exists order_items_select_own on public.order_items;
create policy order_items_select_own on public.order_items
  for select to authenticated
  using (exists (
    select 1 from public.orders o
    where o.id = order_items.order_id
      and (
        o.customer_id = auth.uid()
        or exists (
          select 1 from public.businesses b
          where b.id = o.business_id and b.owner_id = auth.uid()
        )
      )
  ));

-- ----------------------------------------------------------- place_order ----
-- The only way an order is created. Everything that matters happens here, in
-- one transaction: validation, one order per merchant, price snapshots, stock
-- decrement, and emptying the cart.
create or replace function public.place_order(p_area text, p_note text default null)
returns setof uuid
language plpgsql
security definer
set search_path to 'public'
as $$
declare
  v_uid      uuid := auth.uid();
  v_fee      numeric(12, 2);
  v_subtotal numeric(12, 2);
  v_order    uuid;
  v_area     text := btrim(coalesce(p_area, ''));
  line       record;
begin
  if v_uid is null then
    raise exception 'Sign in to place an order' using errcode = '42501';
  end if;

  if length(v_area) < 2 then
    raise exception 'Choose a delivery area first' using errcode = 'P0001';
  end if;

  if not exists (select 1 from public.cart_items where customer_id = v_uid) then
    raise exception 'Your cart is empty' using errcode = 'P0001';
  end if;

  select delivery_fee_kes into v_fee
    from public.platform_settings where id = 'default';
  v_fee := coalesce(v_fee, 0);

  -- Lock every product in the cart and validate it before creating anything.
  -- `for update of p` serialises two customers racing for the last item.
  for line in
    select ci.product_id, ci.quantity, p.name, p.price_kes, p.stock_quantity,
           p.is_active, p.business_id, b.status
      from public.cart_items ci
      join public.products p on p.id = ci.product_id
      join public.businesses b on b.id = p.business_id
     where ci.customer_id = v_uid
       for update of p
  loop
    if not line.is_active or line.status <> 'approved' then
      raise exception '% is no longer available', line.name using errcode = 'P0001';
    end if;
    if line.stock_quantity < line.quantity then
      raise exception 'Only % left of %', line.stock_quantity, line.name using errcode = 'P0001';
    end if;
  end loop;

  -- One order per merchant: that is the unit a merchant prepares and delivers.
  for line in
    select distinct p.business_id
      from public.cart_items ci
      join public.products p on p.id = ci.product_id
     where ci.customer_id = v_uid
  loop
    select coalesce(sum(p.price_kes * ci.quantity), 0)
      into v_subtotal
      from public.cart_items ci
      join public.products p on p.id = ci.product_id
     where ci.customer_id = v_uid
       and p.business_id = line.business_id;

    insert into public.orders (
      customer_id, business_id, delivery_area, note,
      subtotal_kes, delivery_fee_kes, total_kes
    ) values (
      v_uid, line.business_id, v_area, nullif(btrim(coalesce(p_note, '')), ''),
      v_subtotal, v_fee, v_subtotal + v_fee
    )
    returning id into v_order;

    insert into public.order_items (
      order_id, product_id, name, unit_price_kes, quantity, line_total_kes
    )
    select v_order, p.id, p.name, p.price_kes, ci.quantity, p.price_kes * ci.quantity
      from public.cart_items ci
      join public.products p on p.id = ci.product_id
     where ci.customer_id = v_uid
       and p.business_id = line.business_id;

    update public.products p
       set stock_quantity = p.stock_quantity - ci.quantity
      from public.cart_items ci
     where ci.customer_id = v_uid
       and ci.product_id = p.id
       and p.business_id = line.business_id;

    delete from public.cart_items ci
     using public.products p
     where ci.product_id = p.id
       and ci.customer_id = v_uid
       and p.business_id = line.business_id;

    return next v_order;
  end loop;
end
$$;

revoke all on function public.place_order(text, text) from public;
grant execute on function public.place_order(text, text) to authenticated;
