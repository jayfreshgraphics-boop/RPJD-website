-- ============================================================================
-- NSE Ikeja RPJD — ERP job posting support
-- Run this once in Supabase → SQL Editor. Safe to run twice.
--
-- The starter schema already covers everything else: the read policy shows
-- published rows to visitors and all rows to administrators, the admin policy
-- allows insert, update and delete for administrators, and the grants let an
-- authenticated user write to the table. Only the value checks and two extra
-- fields are missing, so this file adds just those.
--
--   1. A posting may be a "partnership" as well as a job, internship or
--      contract.
--   2. An entry may be "archived" alongside draft and published.
--   3. Two extra fields for the posting form: employment type, contact email.
-- ============================================================================

alter table public.erp_opportunities
  add column if not exists employment_type text not null default '',
  add column if not exists contact_email  text not null default '';

alter table public.erp_opportunities
  drop constraint if exists erp_opportunities_kind_check;
alter table public.erp_opportunities
  add constraint erp_opportunities_kind_check
  check (kind in ('job','internship','contract','partnership'));

alter table public.erp_opportunities
  drop constraint if exists erp_opportunities_status_check;
alter table public.erp_opportunities
  add constraint erp_opportunities_status_check
  check (status in ('draft','published','archived'));

grant select, insert, update, delete on public.erp_opportunities to authenticated;

-- ============================================================================
-- AFTER RUNNING THIS: sign in at admin.html and open the "Post an opportunity"
-- panel. Save as draft while you write; press Publish when it is ready — the
-- career board picks published rows up automatically.
-- ============================================================================
