-- ============================================================================
-- NSE Ikeja RPJD — ERP job posting, part 2: images, closed status
-- Run this once in Supabase → SQL Editor. Safe to run twice.
--
-- 1. A posting may be "closed" alongside draft, published and archived.
-- 2. A posting may carry one picture (image_url).
-- 3. A public storage bucket "erp-images" holds the posting pictures:
--    anyone may view them, only signed-in (authenticated) users may upload.
-- ============================================================================

alter table public.erp_opportunities
 add column if not exists image_url text;

alter table public.erp_opportunities
 drop constraint if exists erp_opportunities_status_check;
alter table public.erp_opportunities
 add constraint erp_opportunities_status_check
 check (status in ('draft','published','closed','archived'));

-- ---- storage bucket for posting pictures ----
insert into storage.buckets (id, name, public)
values ('erp-images', 'erp-images', true)
on conflict (id) do nothing;

drop policy if exists "erp images public read" on storage.objects;
create policy "erp images public read"
 on storage.objects for select
 using (bucket_id = 'erp-images');

drop policy if exists "erp images authenticated upload" on storage.objects;
create policy "erp images authenticated upload"
 on storage.objects for insert to authenticated
 with check (bucket_id = 'erp-images');

drop policy if exists "erp images authenticated update" on storage.objects;
create policy "erp images authenticated update"
 on storage.objects for update to authenticated
 using (bucket_id = 'erp-images')
 with check (bucket_id = 'erp-images');

drop policy if exists "erp images authenticated delete" on storage.objects;
create policy "erp images authenticated delete"
 on storage.objects for delete to authenticated
 using (bucket_id = 'erp-images');

-- ============================================================================
-- AFTER RUNNING THIS: upload pictures and format postings at admin.html →
-- "Post an opportunity". "Mark closed" hides the Apply button; postings past
-- their closing date show as Closed automatically on both ERP pages.
-- ============================================================================