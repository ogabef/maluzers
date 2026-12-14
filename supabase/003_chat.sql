-- Réveillon Maluzers: chat do grupo.
-- Cole no Supabase em SQL Editor > New query e clique em Run. Pode rodar de novo sem problema.
-- Não apaga nada: só passa a aceitar a coleção "chat" e mostra o chat no histórico.

alter table public.docs drop constraint if exists docs_col;
alter table public.docs add constraint docs_col
  check (col in ('pay','bring','cook','groc','exp','music','song','vote','pin','info','menu','chat'));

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
    when 'info' then case when l.id like 'av-%' then 'Foto' else 'Casa' end when 'menu' then 'Cardápio' when 'chat' then 'Chat' else l.col
  end as secao,
  l.id as item,
  l.old as antes,
  l.new as depois
from public.docs_log l
order by l.n desc;

revoke all on privado.historico from public, anon, authenticated;
