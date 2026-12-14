-- Réveillon Maluzers: histórico com "quem fez".
-- Cole no Supabase em SQL Editor > New query e clique em Run. Pode rodar de novo.
--
-- Depois disso, o histórico fica em: SQL Editor >
--   select * from privado.historico;
-- (ou Table Editor > schema "privado" > historico)

-- 1. Cada gravação passa a dizer quem foi (o nome escolhido no painel).
alter table public.docs add column if not exists by_pid text;
alter table public.docs drop constraint if exists docs_by_pid;
alter table public.docs add constraint docs_by_pid check (by_pid is null or char_length(by_pid) <= 20);
alter table public.docs_log add column if not exists by_pid text;

-- 2. O registro de mudanças guarda também o "quem".
create or replace function public.docs_log_fn() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'DELETE' then
    insert into public.docs_log(op, col, id, old, new, by_pid) values ('DELETE', old.col, old.id, old.data, null, old.by_pid);
  elsif tg_op = 'UPDATE' then
    if old.data is distinct from new.data then
      insert into public.docs_log(op, col, id, old, new, by_pid) values ('UPDATE', new.col, new.id, old.data, new.data, new.by_pid);
    end if;
  else
    insert into public.docs_log(op, col, id, old, new, by_pid) values ('INSERT', new.col, new.id, null, new.data, new.by_pid);
  end if;
  return null;
end $$;
revoke execute on function public.docs_log_fn() from public, anon, authenticated;

-- 3. Visão legível, num schema que o site não enxerga: só você, pelo painel do Supabase.
create schema if not exists privado;
revoke all on schema privado from public, anon, authenticated;

create or replace view privado.historico as
select
  l.n,
  to_char(l.at at time zone 'America/Sao_Paulo', 'DD/MM HH24:MI:SS') as quando,
  case l.by_pid
    when 'raffa' then 'Raffa' when 'gabe' then 'Gabe' when 'fenix' then 'Fenix'
    when 'arthur' then 'Arthur' when 'tamires' then 'Tamires' when 'willian' then 'Willian'
    when 'malu' then 'Malu' when 'carlos' then 'Carlos'
    else coalesce(l.by_pid, '(antes do registro de autor)')
  end as quem,
  case l.op when 'INSERT' then 'adicionou' when 'UPDATE' then 'editou' else 'apagou' end as acao,
  case l.col
    when 'pay' then 'Pagamentos' when 'bring' then 'Quem leva' when 'cook' then 'Cozinha'
    when 'groc' then 'Mercado' when 'exp' then 'Contas' when 'music' then 'Trilha (links)'
    when 'song' then 'Trilha (músicas)' when 'vote' then 'Trilha (votos)' when 'pin' then 'PIN'
    when 'info' then 'Casa' when 'menu' then 'Cardápio' else l.col
  end as secao,
  l.id as item,
  l.old as antes,
  l.new as depois
from public.docs_log l
order by l.n desc;

revoke all on privado.historico from public, anon, authenticated;
