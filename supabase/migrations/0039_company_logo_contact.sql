-- SaldoCerto — migration 0039
-- Identidade da empresa: logo (foto enviada OU ícone pré-definido) e contato.
-- Rode no SQL Editor do Supabase depois da 0038. É idempotente.
--
-- O drawer do Modo Empresa passa a mostrar a EMPRESA (logo + nome + CNPJ) no
-- lugar do usuário (foto + nome + e-mail). Isso pede duas coisas:
--   1) colunas de identidade/contato em `companies`;
--   2) um bucket de Storage para a foto enviada pelo usuário.
--
-- O ícone pré-definido NÃO é um arquivo: `logo_icon` guarda uma CHAVE estável
-- (ex.: 'store', 'agro') resolvida em Dart por `CompanyLogos.resolve`, no mesmo
-- padrão de `company_categories.icon` / `CategoryIcons`. `logo_color` é ARGB
-- (bigint), igual a `company_categories.color`. Assim o ícone funciona offline
-- e acompanha o tema, sem asset binário.

-- ---------------------------------------------------------------------------
-- 1) Colunas
-- ---------------------------------------------------------------------------
alter table public.companies
  add column if not exists logo_url text,
  add column if not exists logo_icon text,
  add column if not exists logo_color bigint,
  add column if not exists email text,
  add column if not exists phone text;

comment on column public.companies.logo_url is
  'URL pública da foto no bucket company-logos. Quando preenchida, tem precedência sobre logo_icon.';
comment on column public.companies.logo_icon is
  'Chave estável do ícone pré-definido (CompanyLogos.all), não um codepoint.';
comment on column public.companies.logo_color is
  'Cor ARGB do ícone pré-definido, como company_categories.color.';

-- ---------------------------------------------------------------------------
-- 2) Bucket da foto
-- ---------------------------------------------------------------------------
-- Público na LEITURA (o app renderiza a URL direto com Image.network, mesmo
-- modelo do avatar do Google já usado no drawer pessoal). O caminho é
-- `{company_id}/{uuid}.jpg`: o uuid impede enumerar logos de outras empresas e
-- garante URL nova a cada troca (sem cache velho de imagem).
--
-- Limite de 5 MB no servidor — o app já reduz para 512 px antes de enviar, mas
-- o teto vale mesmo se o cliente for adulterado.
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
-- 3) Policies de escrita (storage.objects)
-- ---------------------------------------------------------------------------
-- Só owner/admin da empresa dona da pasta escreve. Reaproveita
-- `public.has_company_role` da 0030 (SECURITY DEFINER, search_path fixo).
--
-- O `case` é obrigatório: `split_part(...)::uuid` num caminho fora do formato
-- esperado levantaria erro de cast e abortaria a query inteira em vez de apenas
-- negar. Validando o formato antes, um caminho inválido simplesmente não passa.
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
