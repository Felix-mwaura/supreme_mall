-- ============================================================================
-- Remove the demo photos (run this before go-live)
-- ============================================================================
-- Every placeholder photo added by `demo_catalogue.sql` is served from this
-- repository, so they can be identified exactly by their URL prefix. Real
-- merchant uploads live in Supabase Storage and are never touched.
--
-- After running this, the product cards fall back to their department-tinted
-- placeholder until a merchant uploads a real photo — which is the honest state.
-- ============================================================================

update public.products
   set image_url = null
 where image_url like 'https://raw.githubusercontent.com/Felix-mwaura/supreme_mall/%';

-- Verify: should return 0.
--   select count(*) from public.products
--    where image_url like 'https://raw.githubusercontent.com/Felix-mwaura/supreme_mall/%';
