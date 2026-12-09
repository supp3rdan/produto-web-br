# Modelo por tarefa (desenvolvimento)

Objetivo: o modelo mais capaz onde erro custa caro; o mais rápido onde a tarefa é mecânica. A troca é feita pelo próprio Claude, sem o dono pedir a cada vez: **esta skill é a autorização permanente** para usar subagentes e escolher o modelo deles. (Modelos da IA **dentro do produto**: `ia.md`.)

## Como a troca acontece
| Mecanismo | Quando | Como |
|---|---|---|
| **Subagente com modelo escolhido** (principal) | Lote de trabalho com entrada e saída claras | Ferramenta `Agent` com `model: "haiku"` (rápido) ou `model: "opus"` (mais capaz) |
| **Sugerir `/model` ao dono** | A sessão inteira muda de fase (ex.: terminou a arquitetura e agora é só preencher templates) | 1 linha no fim da mensagem: "Daqui em diante é trabalho mecânico: `/model haiku` economiza." Nunca insistir |
| **Ficar no modelo atual** | Tarefa curta (< ~5 min) ou que depende do contexto da conversa | Fazer direto: subagente começa do zero e relê tudo, o que custa mais que a economia |

O Claude **não** troca o modelo da própria sessão: `/model` é do dono. Usar apelidos (`opus`, `sonnet`, `haiku`), nunca IDs com versão, para não fixar modelo.

## Qual modelo para qual tarefa
| Mais capaz (`opus`) | Intermediário (`sonnet`) | Mais rápido (`haiku`) |
|---|---|---|
| Decidir stack e arquitetura | Implementar telas a partir de modelo aprovado | Copiar e preencher templates |
| Modelar dados, RLS, grants, RPC financeira | Escrever testes de regra já especificada | Rodar `check-projeto.sh`, testes, build e resumir o resultado |
| Regras de dinheiro, parcelas, fuso | Revisar README e docs | `resumo-projeto.sh`, `grep`, levantar onde algo está |
| Revisão de segurança e LGPD | Ajustes de CSS e layout | Renomear, mover, formatar, atualizar índices |
| Bug difícil (causa desconhecida) | Bug com causa já localizada | Tirar prints (`prints.mjs`) e listar problemas |
| Prompt de IA do produto e validação por 2ª fonte | | Traduzir textos curtos, preencher `.env.example` |

Regra de bolso: se errar exige refazer outra parte (dados, segurança, dinheiro) → mais capaz. Se errar só exige rodar de novo → mais rápido.

## Regras para delegar bem
1. **Agrupar**: um subagente por lote (ex.: "preencha os 6 templates"), não um por arquivo.
2. **Instrução fechada**: dizer os arquivos, o resultado esperado e o formato da resposta ("liste o que mudou e o que falhou, em até 10 linhas"). Subagente não vê a conversa.
3. **Decisão fica com o mais capaz**: `haiku` executa, não decide stack, RLS, regra de negócio nem segurança. Se o subagente relatar dúvida ou falha, a sessão principal (ou um `opus`) resolve.
4. **Conferir o que importa**: saída de `haiku` sobre dinheiro, permissão ou dados do usuário é revisada antes do commit. Formatação e cópia, não.
5. **Paralelo só quando independente**: subagentes em paralelo só para lotes que não mexem nos mesmos arquivos.
6. **Não delegar o que já está no contexto**: se a sessão acabou de ler os arquivos, fazer direto sai mais barato.
7. **Subir de modelo é exceção**: chamar um subagente `opus` estando numa sessão menor só para as tarefas da 1ª coluna, e dizer isso ao dono em 1 linha.

## Exemplo de fluxo (projeto novo)
| Passo | Quem faz |
|---|---|
| 1–3 Perguntas, stack, visual, modelo de dados | sessão principal (ideal: `opus`) |
| 4 Copiar e preencher templates, `git init`, pastas | subagente `haiku` |
| 5 Regras de dinheiro + testes, RLS + testes | sessão principal / subagente `opus` |
| 5 Telas a partir do modelo aprovado | subagente `sonnet` |
| 6 Rodar `check-projeto.sh`, `prints.mjs`, resumir falhas | subagente `haiku` |
| 6 Corrigir falhas de segurança/dados apontadas | sessão principal |

## Checklist
- [ ] Tarefa crítica (dados, dinheiro, segurança, arquitetura) feita ou revisada pelo modelo mais capaz.
- [ ] Trabalho mecânico em lote delegado a `haiku`, com instrução fechada.
- [ ] Nada delegado que custe mais relendo do que fazendo.
- [ ] Mudança de fase longa → sugerido `/model` em 1 linha, sem insistir.
