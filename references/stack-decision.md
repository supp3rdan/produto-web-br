# Decisão de stack — detalhe por arquétipo

A árvore está no `SKILL.md`. Aqui fica só o detalhe do arquétipo escolhido: leia apenas a seção dele.

## Regras de escolha
1. **A mais simples que resolve.** Ordem de preferência: HTML/JS puro → Vite/React → JS puro + serverless (E) → Next.js (A). Subir um degrau só com motivo dito em 1 frase.
2. **Perguntar antes de adicionar** banco, framework ou dependência que o projeto ainda não tem ("Vou precisar de Supabase para os dados da família ficarem compartilhados. Posso adicionar?"). Libs pequenas que já fazem parte do arquétipo escolhido e aprovado (Zod, Vitest) entram com a stack, sem pergunta extra.
3. A stack existente do projeto vence. Trocar só com motivo concreto (limite técnico, custo, segurança), dito antes.

**Conflito resolvido: multiusuário com dinheiro.** Padrão = A (Next.js + TypeScript), porque tipos e Server Actions reduzem erro em valor e permissão, e o Nosso-bolso já provou o caminho. Plano B = E (JS puro + Supabase + serverless, como o Proff), quando o dono pedir algo mais simples ou o app tiver poucas telas. A segurança é a mesma nos dois: RLS, grants e escrita financeira por RPC ficam no banco.

---

## A. SaaS multiusuário (dinheiro ou dado sensível)
Referências: Studio Manager, Nosso-bolso.

| Item | Escolha |
|---|---|
| Front + servidor | Next.js (App Router, versão estável atual) + React + TypeScript `strict` |
| Banco/Auth | Supabase: Postgres, Auth, RLS, Storage; `@supabase/ssr` |
| Validação | Zod no servidor (Server Actions / Route Handlers) |
| Testes | Vitest (regras puras) + PGlite (RLS) |
| Deploy | Vercel (preview por branch, produção só da `main`) |

```
app/                    rotas, layouts, server actions (finas: validam e chamam lib/)
components/             UI (sem regra de negócio)
lib/domain/             regras puras: dinheiro, divisão, parcelas, datas — sem banco, sem React
lib/data/               único lugar que conversa com o Supabase
lib/supabase/           clientes server/browser (service_role só em server)
lib/validacao/          esquemas Zod
supabase/migrations/    AAAAMMDDHHMMSS_nome.sql (idempotentes)
supabase/seed.sql       dados fictícios da demo
tests/domain/  tests/rls/
prompts/                se houver IA
docs/INDICE.md  docs/regras-de-negocio.md  docs/screenshots/
scripts/resumo-projeto.sh  scripts/check-projeto.sh  scripts/prints.mjs
```
- Scripts `package.json`: `dev`, `build`, `start`, `typecheck` (`tsc --noEmit`), `test`, `demo` (quando houver modo sem Supabase).
- Demo: botão "Entrar com conta de demonstração" + seed. Criar a conta demo no Supabase real **só com autorização**.
- Escrita de dinheiro: `lib/data` chama `supabase.rpc(...)`; nunca `insert` direto (`supabase.md`).
- Fuso: `perfis.fuso` (padrão `America/Manaus`); formatação de data recebe o fuso do usuário.
- Pagamento: registrar forma (Pix, dinheiro, cartão, misto) como dado; integrar gateway só se pedido.

## B. Individual + offline (PWA)
Referência: Personal.

| Item | Escolha |
|---|---|
| Front | Vite + React (+ TypeScript) |
| Offline | `vite-plugin-pwa` (service worker + manifest) |
| Dados | `localStorage` versionado (`app:v1`); IndexedDB só se passar de ~2 MB |
| Testes | Vitest para regras puras |
| Deploy | GitHub Pages (`base: '/<repo>/'` no `vite.config`) |

- Estrutura, `.nojekyll`, workflow do Pages e PWA: **`estatico.md`**.
- Obrigatório: **exportar/importar backup JSON** (dados só existem no aparelho).
- Sem login, sem `.env` (pular `.env.example` se não houver variável), sem migration.
- Demo: dados fictícios carregáveis por botão "Ver exemplo".
- Plano B (pedido do dono ou app muito pequeno): HTML/JS puro + `localStorage`, mesma estrutura de C.

## C. Site, jogo ou landing (estático)
Referências: Sua-caneca, Testeble. HTML/CSS/JS puro, sem build quando possível.
- Tudo em **`estatico.md`** (estrutura, `.nojekyll`, `pages.yml`, PWA, WhatsApp, jogo).
- Pular: migration, `.env.example`, `ARCHITECTURE.md` (a seção "Como funciona" do README basta).

## D. Consultor ou gerador de IA
Referência: Nutricionista.

```
prompts/sistema.md        fonte da verdade (versionado, com exemplos)
prompts/exemplos/*.md     casos de teste: entrada → saída esperada (critérios)
artefato/index.html       interface (1 arquivo, sem build)
CLAUDE.md                 como editar o prompt e testar
docs/
```
- O código **lê** o prompt; nunca duplica o texto do prompt no código.
- Se a interface chamar API com chave: função serverless na Vercel (chave só no servidor) — ver `ia.md`.
- Migration só se salvar histórico de usuários.

## E. Front sem framework + Node serverless
Referência: Proff. Usar só quando o front é simples e o deploy é estático + poucas rotas.

```
public/          HTML/CSS/JS puro (imports com ?v=__VERSAO__ contra cache)
public/core/     lógica compartilhada navegador ↔ Node (sem DOM, sem node:*)
api/r.js         uma função com roteador interno (plano grátis da Vercel)
lib/             servidor: db, ia, http
supabase/migrations/
test/            node:test (+ unittest se houver Python)
server.js        servidor local que imita a Vercel
```
- Modo demo: `DB_MEMORIA=1 LLM_MOCK=1 npm run demo`.
- Build que reescreve arquivos no lugar: rodar só na Vercel; localmente `PULAR_BUILD=1 bash scripts/check-projeto.sh`.

---

## Metadados do GitHub (todos os arquétipos)
Preparar o texto; aplicar no GitHub **só com autorização**:
- Descrição: 1 linha, o que faz + para quem ("Finanças da família com divisão de contas e Pix").
- Homepage: URL da demo.
- Tópicos: `pt-br`, `brasil` + stack (`nextjs`, `supabase`, `pwa`, `github-pages`…) + domínio (`financas`, `educacao`, `bncc`…).
- Licença MIT (`templates/LICENSE-MIT`).
- Comando (após autorização): `gh api -X PATCH repos/OWNER/REPO -f description='…' -f homepage='…'` e `gh api -X PUT repos/OWNER/REPO/topics -f 'names[]=pt-br' …`.
