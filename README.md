# Réveillon Maluzers · painel

Painel da viagem de Réveillon em Torres/RS (30/12/2026 a 03/01/2027): casa, parcelas, quem leva o quê, cardápio, mercado, contas e trilha.

É uma página estática (`index.html`) publicada pelo GitHub Pages. Os dados do grupo ficam no Supabase e cada pessoa entra só com um PIN de 4 números, sem conta nem login.

## Como colocar no ar

1. **Supabase**
   - Crie um projeto em https://supabase.com/dashboard.
   - Em **SQL Editor → New query**, cole o conteúdo de [`supabase/setup.sql`](supabase/setup.sql) e clique em **Run**.
   - No botão **Connect** (ou em **Project Settings → API Keys**), copie:
     - a **Project URL**;
     - a chave **publishable** (ou **anon**).
2. **`config.js`**: preencha `url` e `key` com esses dois valores.
3. **GitHub Pages**: em **Settings → Pages**, escolha **Deploy from a branch**, branch `main`, pasta `/ (root)`.

Com `config.js` vazio, o painel abre em "Modo local" e o que se marca fica salvo só naquele aparelho.

## Segurança, sem rodeios

- O PIN é uma trava do painel, não do banco. Quem tiver o link e souber mexer consegue ler e alterar os dados direto pela API.
- Por isso o painel não guarda nada sensível.
- O banco aceita só o formato do painel.
- A tabela `docs_log` guarda o histórico de toda mudança. Visitantes não leem nem gravam nela; só o dono, pelo painel do Supabase. Use esse histórico pra desfazer estragos.
- Nunca coloque a chave **secret** / **service_role** no `config.js`.

## Estrutura

- `index.html`: o painel inteiro (HTML, CSS e JS).
- `config.js`: endereço e chave pública do Supabase.
- `vendor/supabase.js`: cliente oficial `@supabase/supabase-js` 2.120.0 (licença MIT em `vendor/supabase-LICENSE`).
- `supabase/setup.sql`: tabela, regras de acesso, histórico e tempo real.
- `*.jpg`: fotos da casa.
