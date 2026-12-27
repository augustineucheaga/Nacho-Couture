-- Run once in Supabase: SQL Editor > New query > Run.
create table public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  price numeric,
  sizes text,
  description text,
  image_url text,
  image_path text,
  created_at timestamptz not null default now()
);

create table public.admins (user_id uuid primary key references auth.users on delete cascade);
alter table public.admins enable row level security;
create policy "see own admin row" on public.admins for select using (user_id = auth.uid());

alter table public.products enable row level security;
create policy "public read" on public.products for select using (true);
create policy "admin write" on public.products for all
  using (exists (select 1 from public.admins where user_id = auth.uid()))
  with check (exists (select 1 from public.admins where user_id = auth.uid()));

insert into storage.buckets (id, name, public) values ('product-images','product-images',true);
create policy "admin upload" on storage.objects for insert with check
  (bucket_id = 'product-images' and exists (select 1 from public.admins where user_id = auth.uid()));
create policy "admin read files" on storage.objects for select using
  (bucket_id = 'product-images' and exists (select 1 from public.admins where user_id = auth.uid()));
create policy "admin remove" on storage.objects for delete using
  (bucket_id = 'product-images' and exists (select 1 from public.admins where user_id = auth.uid()));

-- AFTER creating her user (Authentication > Users > Add user), run this line:
-- insert into public.admins select id from auth.users where lower(email) = lower('Nachocouture2026@gmail.com');
