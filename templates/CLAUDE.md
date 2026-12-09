# CLAUDE.md — {{NOME_PROJETO}}

**Leia este arquivo antes de qualquer código.** Depois, se precisar: `bash scripts/resumo-projeto.sh` e `docs/INDICE.md`. Leia só os arquivos afetados (mapa abaixo + `grep`).

## O que é (5 linhas)
{{1. Problema que resolve e para quem.}}
{{2. Principal fluxo do usuário.}}
{{3. Onde roda: URL de produção / demo.}}
{{4. Stack em 1 linha.}}
{{5. Idioma: pt-BR em código, UI, commits; R$; fuso do usuário (padrão America/Manaus).}}

## Comandos
```bash
{{npm ci}}                 # instalar
{{npm run demo}}           # local sem contas nem chaves (dados fictícios, LLM_MOCK=1)
{{npm run dev}}            # local com .env real
{{npm run typecheck}}      # tsc --noEmit
{{npm test}}               # mesmo comando da CI
{{npm run build}}          # build de produção
bash scripts/check-projeto.sh   # portão antes de entregar/publicar
```

## Mapa
| Responsabilidade | Caminho |
|---|---|
| Regras de negócio puras (dinheiro, datas, divisão) | `{{lib/domain/}}` |
| Acesso a dados (único lugar que fala com o banco) | `{{lib/data/}}` |
| Validação de entrada (servidor) | `{{lib/validacao/}}` |
| Telas / rotas | `{{app/}}` |
| Schema, RLS, triggers | `supabase/migrations/` |
| Dados da demo | `{{supabase/seed.sql}}` |
| Prompts de IA (fonte da verdade) | `prompts/` |
| Testes | `{{tests/domain/, tests/rls/}}` |
| Variáveis de ambiente (modelo) | `.env.example` |

## Convenções
- Dinheiro em centavos (inteiro); formatar com `Intl` pt-BR/BRL. Escrita de dinheiro só por RPC.
- Datas `timestamptz`; "hoje" no fuso do usuário (`perfis.fuso`, padrão America/Manaus).
- Toda tabela nova: RLS + grants explícitos + teste de quem NÃO vê.
- Cada regra nova vem com teste visto falhando antes da implementação.
- Visual: paleta {{5 cores}}, fonte {{família}}, elemento memorável {{qual}} — tokens em `{{arquivo de tokens}}`.
- Domínio não importa banco, React nem DOM.
- Erros ao usuário em pt-BR, curtos, dizendo como resolver.
- Servidor também filtra por usuário/grupo (RLS é a 2ª barreira).

## Modelo por tarefa
- Dados, RLS, dinheiro, segurança, arquitetura, bug difícil → modelo mais capaz (`opus`).
- Templates, checks, testes, prints, grep, formatação → subagente `haiku` em lote.
- Mudança de fase longa → sugerir `/model` ao dono em 1 linha.

## Git
- Commits e PRs em pt-BR, **só no nome do dono** ({{supp3rdan}}): sem Claude como autor/coautor, sem `Co-Authored-By` de IA, sem rodapé "Generated with Claude Code".
- Trabalhar em branch; push direto na `main` (= deploy) só com autorização. PR só quando pedido.
- Nunca force-push, apagar branch ou reescrever histórico sem pedido.

## Proibido
- Chave de IA ou `SUPABASE_SERVICE_ROLE_KEY` no front, em `NEXT_PUBLIC_*`/`VITE_*` ou em commit.
- Commitar `.env`.
- Editar migration já aplicada (criar nova).
- Apagar/alterar dado financeiro (usar estorno).
- Trocar stack ou adicionar dependência sem pedido.
- Inventar contato, usuários ou números: usar `[ADICIONAR …]`.

## Não ler
`node_modules/ .next/ dist/ build/ coverage/ .vercel/`, lockfiles, imagens, `docs/screenshots/`, arquivos gerados.

## Bugs já corrigidos (não reintroduzir)
| Sintoma | Causa | Regra |
|---|---|---|
| {{—}} | {{—}} | {{—}} |

## Manutenção
Mudou arquitetura, comando, rota, env, schema ou corrigiu bug não trivial → atualizar a linha correspondente aqui, no mesmo commit, removendo o obsoleto. Manter < 150 linhas.
