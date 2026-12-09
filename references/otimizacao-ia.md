# Otimização da IA de desenvolvimento (economia de tokens)

Objetivo: a IA conhece qualquer projeto em poucos arquivos e muda só o necessário. (A economia da IA **dentro do produto** está em `ia.md`.)

## 1. Ordem de leitura num projeto
1. `CLAUDE.md` (ou `AGENTS.md`) — sempre primeiro, antes de qualquer código.
2. `bash scripts/resumo-projeto.sh` — se o `CLAUDE.md` não responder (estrutura, deps, rotas, tabelas, env).
3. `docs/INDICE.md` — para achar o documento certo; abrir só ele.
4. Código: só os arquivos que o mapa ou o `grep` apontarem.

## 2. Arquivos que todo projeto tem para isso
| Arquivo | Conteúdo | Tamanho |
|---|---|---|
| `CLAUDE.md` | o que faz (5 linhas), comandos, mapa, onde ficam regras e dados, convenções, proibido, bugs corrigidos | < 150 linhas |
| `AGENTS.md` | aponta para o `CLAUDE.md` (fonte única) | < 15 linhas |
| `docs/INDICE.md` | 1 linha por documento: arquivo → quando abrir | < 40 linhas |
| `scripts/resumo-projeto.sh` | gera o mapa do projeto em markdown | — |

## 3. Separação que deixa barato entender
- `lib/domain/` (ou `js/regras.js`, `public/core/`): regras puras — dinheiro, divisão, parcelas, datas, validação. Não importa banco, React nem DOM. Testa e entende sozinha.
- `lib/data/`: único lugar que conhece o banco.
- `app/` / `components/`: só telas; chamam domain e data.
- `prompts/*.md`: texto dos prompts fora do código.
- Um arquivo por responsabilidade; nome em pt-BR que diz o que é (`divisao.ts`, `parcelas.ts`).

## 4. O que nunca ler
`node_modules/ dist/ build/ .next/ .vercel/ out/ coverage/ .turbo/ .cache/ __pycache__/ .venv/`, lockfiles (salvo problema de dependência), `*.min.js`, `*.map`, imagens, fontes, vídeos, `docs/screenshots/`, arquivos gerados.
`grep`/`find` sempre com exclusão: `grep -rn --exclude-dir={node_modules,.next,dist,build,coverage,.git} 'termo' .`

## 5. Protocolo de mudança pequena
1. Ler o `CLAUDE.md` (seção mapa e bugs corrigidos).
2. `grep` pelo termo da tela/rota/função → lista de arquivos afetados.
3. Ler só esses arquivos (com faixa de linhas quando forem grandes).
4. Mudar; rodar só o teste da parte (`npx vitest run tests/domain/parcelas.test.ts`, `node --test test/x.test.js`), depois a suíte.
5. Se a mudança alterou arquitetura, comando, rota, env, schema ou corrigiu bug não trivial → atualizar o `CLAUDE.md` (linha curta) e, se for bug, a tabela "Bugs corrigidos".

## 6. Manter a documentação barata
- Formato telegráfico: tabelas e itens curtos, sem parágrafo.
- Um fato, um lugar: README é para humanos (problema, demo, como rodar); `CLAUDE.md` é para a IA (mapa, regras, armadilhas); `ARCHITECTURE.md` é o porquê das decisões. Os outros apontam, não copiam.
- Apagar do `CLAUDE.md` o que ficou obsoleto no mesmo commit.

## 7. Manutenção desta skill
- `SKILL.md` < 200 linhas; detalhe só em `references/`.
- Um padrão, um arquivo. Ao mudar um padrão, mudar só onde ele mora.
- Template em vez de explicação; checklist em vez de parágrafo.
