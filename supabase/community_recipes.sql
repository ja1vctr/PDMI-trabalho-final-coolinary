-- Receitas compartilhadas por todos os usuarios autenticados.
-- Execute este arquivo no SQL Editor do Supabase.

create table if not exists public.community_recipes (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(btrim(name)) > 0),
  category text not null check (char_length(btrim(category)) > 0),
  ingredients text not null check (char_length(btrim(ingredients)) > 0),
  instructions text not null check (char_length(btrim(instructions)) > 0),
  created_at timestamptz not null default now()
);

comment on table public.community_recipes is
  'Receitas compartilhadas: todo usuario autenticado pode ler e editar.';

-- O aplicativo usa somente a role authenticated. Nenhum acesso anonimo.
revoke all on table public.community_recipes from public, anon;
grant select, insert, update, delete
  on table public.community_recipes to authenticated;

alter table public.community_recipes enable row level security;

-- Permite executar novamente sem duplicar as politicas.
drop policy if exists community_recipes_select_authenticated
  on public.community_recipes;
drop policy if exists community_recipes_insert_authenticated
  on public.community_recipes;
drop policy if exists community_recipes_update_authenticated
  on public.community_recipes;
drop policy if exists community_recipes_delete_authenticated
  on public.community_recipes;

create policy community_recipes_select_authenticated
  on public.community_recipes
  for select
  to authenticated
  using (true);

create policy community_recipes_insert_authenticated
  on public.community_recipes
  for insert
  to authenticated
  with check (true);

create policy community_recipes_update_authenticated
  on public.community_recipes
  for update
  to authenticated
  using (true)
  with check (true);

create policy community_recipes_delete_authenticated
  on public.community_recipes
  for delete
  to authenticated
  using (true);

-- Garante que o PostgREST reconheca a tabela imediatamente.
notify pgrst, 'reload schema';
