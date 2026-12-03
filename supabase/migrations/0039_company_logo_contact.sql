-- SaldoCerto — migration 0039
-- Company identity: logo (uploaded photo OR preset icon) and contact info.
-- Run it in the Supabase SQL Editor after 0038. Idempotent.
--
-- The Company mode drawer now shows the COMPANY (logo + name + CNPJ) instead of
-- the user (photo + name + e-mail). That needs two things:
--   1) identity/contact columns on `companies`;
--   2) a Storage bucket for the photo uploaded by the user.
--
-- The preset icon is NOT a file: `logo_icon` stores a stable KEY
-- (e.g. 'store', 'agro') resolved in Dart by `CompanyLogos.resolve`, following the
-- same pattern as `company_categories.icon` / `CategoryIcons`. `logo_color` is ARGB
-- (bigint), like `company_categories.color`. That way the icon works offline
-- and follows the theme, with no binary asset.

-- ---------------------------------------------------------------------------
-- 1) Columns
-- ---------------------------------------------------------------------------
alter table public.companies
  add column if not exists logo_url text,
  add column if not exists logo_icon text,
  add column if not exists logo_color bigint,
  add column if not exists email text,
  add column if not exists phone text;

comment on column public.companies.logo_url is
  'Public URL of the photo in the company-logos bucket. When set, it takes precedence over logo_icon.';
comment on column public.companies.logo_icon is
  'Stable key of the preset icon (CompanyLogos.all), not a codepoint.';
comment on column public.companies.logo_color is
  'ARGB color of the preset icon, like company_categories.color.';

-- ---------------------------------------------------------------------------
-- 2) Photo bucket
-- ---------------------------------------------------------------------------
-- Public for READS (the app renders the URL directly with Image.network, the same
-- model as the Google avatar already used in the personal drawer). The path is
-- `{company_id}/{uuid}.jpg`: the uuid prevents enumerating other companies' logos and
-- gives a new URL on every change (no stale image cache).
--
-- 5 MB limit on the server: the app already shrinks to 512 px before uploading, but
-- the cap holds even if the client is tampered with.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'company-logos',
  'company-logos',
  true,
  5242880, -- 5 MB
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- ---------------------------------------------------------------------------
-- 3) Write policies (storage.objects)
-- ---------------------------------------------------------------------------
-- Only owner/admin of the company that owns the folder can write. Reuses
-- `public.has_company_role` from 0030 (SECURITY DEFINER, pinned search_path).
--
-- The `case` is required: `split_part(...)::uuid` on a path outside the expected
-- format would raise a cast error and abort the whole query instead of just
-- denying. By checking the format first, an invalid path simply does not pass.
create or replace function public.storage_company_id (object_name text)
  returns uuid
  language sql
  immutable
  set search_path = public
as $$
  select case
    when split_part(object_name, '/', 1)
         ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    then split_part(object_name, '/', 1)::uuid
    else null
  end;
$$;

drop policy if exists "company logos readable" on storage.objects;
create policy "company logos readable" on storage.objects for select
  using (bucket_id = 'company-logos');

drop policy if exists "company logos insert by admins" on storage.objects;
create policy "company logos insert by admins" on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'company-logos'
    and public.storage_company_id (name) is not null
    and public.has_company_role (
      public.storage_company_id (name), array['owner', 'admin']
    )
  );

drop policy if exists "company logos update by admins" on storage.objects;
create policy "company logos update by admins" on storage.objects for update
  to authenticated
  using (
    bucket_id = 'company-logos'
    and public.storage_company_id (name) is not null
    and public.has_company_role (
      public.storage_company_id (name), array['owner', 'admin']
    )
  );

drop policy if exists "company logos delete by admins" on storage.objects;
create policy "company logos delete by admins" on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'company-logos'
    and public.storage_company_id (name) is not null
    and public.has_company_role (
      public.storage_company_id (name), array['owner', 'admin']
    )
  );
