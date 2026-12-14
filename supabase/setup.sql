-- Réveillon Maluzers: banco do painel.
-- Cole tudo no Supabase em SQL Editor > New query e clique em Run.
-- Pode rodar de novo sem problema.

-- Uma tabela só: cada linha é um "documento" de uma coleção do painel
-- (pagamentos, itens, mercado, cardápio, contas, trilha, PINs...).
create table if not exists public.docs (
  col        text        not null,
  id         text        not null,
  data       jsonb       not null,
  updated_at timestamptz not null default now(),
  primary key (col, id),
  constraint docs_col check (col in ('pay','bring','cook','groc','exp','music','song','vote','pin','info','menu')),
  constraint docs_id check (char_length(id) between 1 and 120),
  constraint docs_obj check (jsonb_typeof(data) = 'object'),
  constraint docs_size check (pg_column_size(data) < 16000)
);

-- Sem login: qualquer pessoa com o link lê e grava. O PIN é uma trava do painel,
-- não do banco. As regras abaixo só aceitam o formato do painel.
alter table public.docs enable row level security;

drop policy if exists "docs ler" on public.docs;
drop policy if exists "docs criar" on public.docs;
drop policy if exists "docs editar" on public.docs;
drop policy if exists "docs apagar" on public.docs;
create policy "docs ler"    on public.docs for select to anon, authenticated using (true);
create policy "docs criar"  on public.docs for insert to anon, authenticated with check (true);
create policy "docs editar" on public.docs for update to anon, authenticated using (true) with check (true);
create policy "docs apagar" on public.docs for delete to anon, authenticated using (true);

grant select, insert, update, delete on public.docs to anon, authenticated;

-- Histórico de tudo que muda, pra desfazer estrago se precisar.
-- Ninguém de fora lê nem grava aqui: só você, no painel do Supabase.
create table if not exists public.docs_log (
  n    bigserial   primary key,
  at   timestamptz not null default now(),
  op   text        not null,
  col  text        not null,
  id   text        not null,
  old  jsonb,
  new  jsonb
);
alter table public.docs_log enable row level security;
revoke all on public.docs_log from anon, authenticated;

create or replace function public.docs_log_fn() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'DELETE' then
    insert into public.docs_log(op, col, id, old, new) values ('DELETE', old.col, old.id, old.data, null);
  elsif tg_op = 'UPDATE' then
    if old.data is distinct from new.data then
      insert into public.docs_log(op, col, id, old, new) values ('UPDATE', new.col, new.id, old.data, new.data);
    end if;
  else
    insert into public.docs_log(op, col, id, old, new) values ('INSERT', new.col, new.id, null, new.data);
  end if;
  return null;
end $$;
revoke execute on function public.docs_log_fn() from public, anon, authenticated;

drop trigger if exists docs_log_tg on public.docs;
create trigger docs_log_tg after insert or update or delete on public.docs
  for each row execute function public.docs_log_fn();

-- Tempo real: avisa todo mundo quando algo muda.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'docs'
  ) then
    alter publication supabase_realtime add table public.docs;
  end if;
end $$;
