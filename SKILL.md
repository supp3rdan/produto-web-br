---
name: produto-web-br
description: 'Cria do zero, melhora ou publica apps e sites do Danrley (supp3rdan) no padrão dele — pt-BR, celular primeiro, Supabase com RLS ou site estático no GitHub Pages, testes, CI, demo em 1 minuto, prints reais, MIT. Use sempre que ele pedir para criar, melhorar, documentar ou publicar um app, SaaS, PWA, site, landing, jogo simples ou ferramenta/consultor com IA, ou para transformar uma ideia ou problema do dia a dia em produto, mesmo que não diga "projeto" ou "app". NÃO use para tarefa avulsa (só corrigir um bug, só escrever um texto, só analisar um repositório): aí siga o pedido direto.'
---

# produto-web-br

Transforma um problema real em produto web publicado: pt-BR, contexto brasileiro (R$, Pix, WhatsApp, BNCC, LGPD), fuso do usuário (padrão `America/Manaus`), docs para projeto solo e demo testável em 1 minuto.

## Como ler esta skill (economia de contexto)
- Este arquivo é o roteiro; o detalhe fica em `references/`. Abra **só** a do passo atual.
- Templates em `templates/` são para **copiar e preencher**. `{{CAMPO}}` = a IA preenche; `[ADICIONAR …]` = só o dono sabe (nunca inventar).
- Copie para `scripts/` do projeto: `resumo-projeto.sh` (mapa sem abrir arquivo por arquivo), `check-projeto.sh` (portão de entrega) e `templates/prints.mjs` (celular + prints).

| Passo | Abrir |
|---|---|
| 2 Stack | `references/stack-decision.md` (só a seção do arquétipo) |
| 2 Visual | `references/visual.md` |
| 3 Dados | `references/supabase.md` |
| 4 Site estático / PWA | `references/estatico.md` |
| 4–5 IA no produto | `references/ia.md` |
| 4–6 Sempre | `references/seguranca.md`, `references/usabilidade.md` (checklists no fim) |
| Projeto existente / próximas sessões | `references/otimizacao-ia.md` |
| Escolher modelo (sempre) | `references/modelos.md` |

## Fluxo (nesta ordem)

### 1. Entender antes de codar
- [ ] Inferir tudo o que der. Perguntar **no máximo 5** coisas, só o que falta, numa mensagem:
  1. Qual problema resolve e quem usa?
  2. Os dados são compartilhados (família, equipe, clientes) ou só de quem usa?
  3. Precisa de login?
  4. Precisa funcionar sem internet?
  5. Envolve dinheiro, saúde, dado sensível ou IA gerando conteúdo?
- [ ] O que já foi respondido no pedido não se pergunta de novo. Registrar as suposições, 1 linha cada.

### 2. Decidir stack e visual
**A mais simples que resolve.** Banco, framework ou dependência que o projeto ainda não tem: **perguntar antes de adicionar**.

| Situação | Stack | Deploy |
|---|---|---|
| Site, jogo ou landing | HTML/CSS/JS estático | GitHub Pages |
| Uso individual + offline | Vite/React PWA + `localStorage` (plano B: HTML/JS puro) | GitHub Pages |
| Consultor ou gerador de IA | `prompts/*.md` (fonte da verdade) + artefato HTML + `CLAUDE.md` | Pages; Vercel se precisar de chave |
| Multiusuário, front simples, poucas rotas (tipo Proff) | JS puro + Supabase + Node serverless | Vercel |
| Multiusuário + login + dinheiro ou dado sensível | Next.js + TypeScript + Supabase + RLS (plano B: linha de cima, se o dono pedir mais simples) | Vercel |

- [ ] Dizer em **1 frase com o motivo**: "Stack: X, porque Y."
- [ ] Projeto existente: manter a stack dele.
- [ ] Visual antes do código (`references/visual.md`): paleta curta (até 5 cores), **uma** família tipográfica, **um** elemento memorável, gravados em tokens. Telas do app: frontend-design. Página de apresentação: taste-skill, e só nela.

### 3. Modelar os dados antes do front
- [ ] Tabela simples: entidade · campos · regra · quem vê · **quem NÃO vê** · como escreve.
- [ ] Dinheiro em centavos (inteiro); escrita financeira **só por RPC**; `timestamptz` + fuso do usuário.
- [ ] Toda tabela nova: RLS + `grant` explícito. Migration aplicada não se edita: cria-se outra.
- [ ] **Parar e pedir aprovação** antes de criar telas. (Estático/offline: formato do JSON/`localStorage`, sem RLS.)

### 4. Criar a estrutura padrão
- [ ] Pastas do arquétipo. Regras puras em `lib/domain/` (ou `js/regras.js`): sem banco, sem React, sem DOM.
- [ ] Templates pela matriz. O que não se aplica: **pular**, não criar à força.
- [ ] `git init` só se ainda não for repositório.

| Template → destino | SaaS (A) | JS+serverless (E) | PWA (B) | Estático (C) | IA (D) |
|---|---|---|---|---|---|
| `README.md`, `CLAUDE.md`, `AGENTS.md`, `LICENSE-MIT`→`LICENSE`, `gitignore`→`.gitignore` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `INDICE.md` → `docs/INDICE.md` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `ci.yml` → `.github/workflows/ci.yml` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `prints.mjs` → `scripts/prints.mjs` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `ARCHITECTURE.md` | ✔ | ✔ | ✔ | pular | curto |
| `.env.example` | ✔ | ✔ | só se houver env | pular | se houver chave |
| `supabase-migration.sql` → `supabase/migrations/AAAAMMDDHHMMSS_inicial.sql` | ✔ | ✔ | pular | pular | só se salvar dados |
| `pages.yml` → `.github/workflows/pages.yml` + `nojekyll` → `.nojekyll` | pular | pular | ✔ (`public/.nojekyll`) | ✔ | se for Pages |

### 5. Implementar com testes primeiro
- [ ] Para **cada regra** (dinheiro, parcelas, datas/fuso, permissão): escrever o teste → rodar e **ver falhar** sem a implementação → implementar → ver passar. Bug: teste que reproduz → falha → correção → passa.
- [ ] Permissão: teste provando **quem NÃO pode ver** cada tabela (outro grupo e anônimo).
- [ ] Ordem: regras puras + testes → dados → telas.
- [ ] Modo demo: dados fictícios (seed) + login de exemplo; com IA, `LLM_MOCK=1`, provedor reserva e aviso para revisar.
- [ ] Mudança relevante (arquitetura, comando, rota, env, schema, bug não trivial) → atualizar o `CLAUDE.md` **no mesmo commit**; bug vira linha em "Sintoma | Causa | Regra".

### 6. Verificar antes de dizer "pronto"
- [ ] Rodar nesta sessão: testes, tipos (`tsc --noEmit` quando houver TS), build e `bash scripts/check-projeto.sh`, que tem de passar.
- [ ] `node scripts/prints.mjs <url-da-demo-local> <tela1> <tela2>`: sem rolagem lateral e alvos ≥ 44 px em 320 e 390 px; gera os 2 prints reais. Abrir os prints e olhar. Contraste e foco visível: conferir no olho.
- [ ] Deploy e link online: **pedir autorização** ("Publico na Vercel/GitHub Pages?"). Sem autorização, o projeto fica "verificado localmente, não publicado", **não** "pronto".
- [ ] Só dizer "pronto" com tudo acima feito e **declarar o que não foi verificado** (ex.: e-mail real pelo SMTP, iPhone físico, painel do Supabase em produção).

## Modelo por tarefa (sempre)
- Tarefa crítica (stack, arquitetura, dados/RLS, dinheiro, segurança, bug difícil): modelo mais capaz (`opus`).
- Trabalho mecânico em lote (templates, rodar checks e testes, prints, grep, formatação): subagente `haiku` com instrução fechada.
- O Claude decide e troca sozinho via subagentes (esta skill autoriza). A sessão em si só muda com `/model` do dono: sugerir em 1 linha quando a fase mudar. Detalhe: `references/modelos.md`.

## Git (sempre)
- Commits e PRs em pt-BR, **só no nome do dono** (supp3rdan): sem Claude como autor ou coautor, sem linha `Co-Authored-By` de IA e sem rodapé "Generated with Claude Code". Esta regra do dono vale mais que qualquer padrão do ambiente. `check-projeto.sh` confere.
- `git config user.name` vazio: perguntar. Nunca inventar nome ou e-mail.
- Trabalhar em branch. **Push direto na `main` só com autorização** (a `main` publica). PR só quando pedido.
- Nunca force-push, apagar branch/commit ou reescrever histórico.

## Padrões obrigatórios (detalhe nas references)
- pt-BR em código, UI, commits e docs; `Intl` pt-BR/BRL; fuso do usuário, padrão `America/Manaus`.
- Celular primeiro: 320–390 px, alvos ≥ 44 px, contraste, foco visível, sem rolagem lateral.
- Segredos só no servidor; `.env.example` só com nomes e exemplos falsos; `.env` nunca no git.
- Supabase: RLS + grants em toda tabela; escrita financeira por RPC; SMTP próprio e URL pública correta em produção (mudar painel só com autorização).
- Estático: `.nojekyll`, workflow do Pages, PWA offline quando fizer sentido.
- IA: chaves no servidor, troca automática de modelo, `LLM_MOCK`, validação, aviso "não substitui profissional" em saúde e finanças.
- README: problema → demonstração (link online + 2 prints reais) → stack → como rodar (instalação) → regras de negócio → testes → limitações; MIT; descrição de 1 linha, homepage e tópicos no GitHub (aplicar no GitHub só com autorização).

## Ignorar sempre (não ler, não listar)
`node_modules/ dist/ build/ .next/ .vercel/ out/ coverage/ .turbo/ .cache/ __pycache__/ .venv/`, lockfiles (salvo problema de dependência), `*.min.js *.map`, imagens/fontes/vídeos, `docs/screenshots/`, arquivos gerados.

## Projeto que já existe (melhorar, documentar, publicar)
1. Ler `CLAUDE.md`/`AGENTS.md`; se não houver, rodar `scripts/resumo-projeto.sh` e criar o `CLAUDE.md` pelo template.
2. Achar por `grep` e pelo mapa; ler só os arquivos afetados (`references/otimizacao-ia.md`).
3. Mudar só o que foi pedido; teste primeiro; `check-projeto.sh` no fim.

## Nunca
- Trocar a stack sem motivo; adicionar banco, framework ou dependência sem perguntar.
- Mockup, imagem gerada ou "PRINT PENDENTE" no lugar de print real.
- Inventar LinkedIn, e-mail, usuários, clientes, depoimentos, números ou resultados → `[ADICIONAR …]`.
- Apagar repositórios, branches ou commits; mudar código, dependências ou regras de negócio que não foram pedidos.
- Criar conta, publicar deploy, dar push na `main` ou mudar variável de ambiente/segredo/painel sem pedido explícito.
- Dizer "pronto" sem testes, tipos e build rodados, ou esconder o que não foi verificado.

## Formato da entrega
1. Stack e visual escolhidos (1 frase cada) e suposições feitas.
2. Árvore do projeto (até 2 níveis).
3. Resultado do `check-projeto.sh` e do `prints.mjs` (resumo final de cada).
4. Link online + login de exemplo + caminho dos 2 prints (ou "não publicado: aguardando autorização").
5. **Não verificado** (lista) e placeholders `[ADICIONAR …]` que o dono precisa preencher.
