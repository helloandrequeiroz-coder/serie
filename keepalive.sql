-- Rode uma vez no Supabase: SQL Editor → New query → colar → Run.
-- Cria um "batimento" diário que conta como atividade real no banco.
create table if not exists public.heartbeat (id int primary key, at timestamptz not null default now());
alter table public.heartbeat enable row level security;  -- ninguém lê/escreve direto
create or replace function public.keepalive() returns timestamptz
language sql security definer set search_path = public as $$
  insert into heartbeat (id, at) values (1, now())
  on conflict (id) do update set at = excluded.at
  returning at;
$$;
grant execute on function public.keepalive() to anon, authenticated;
