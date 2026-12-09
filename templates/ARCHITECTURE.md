# Arquitetura — {{NOME_PROJETO}}

> O porquê das decisões. Mapa de arquivos e comandos ficam no `CLAUDE.md`; aqui não repetir.

## Visão em 1 parágrafo
{{O que o sistema faz e como as partes conversam, em até 5 linhas.}}

## Camadas
```
{{Tela (app/ ou public/)}}  →  {{servidor (Server Actions / api/)}}  →  {{lib/data}}  →  {{Supabase Postgres + RLS}}
                 ↘  lib/domain (regras puras, sem banco e sem UI)  ↙
```

| Camada | Pasta | Pode importar | Não pode importar |
|---|---|---|---|
| Domínio | `{{lib/domain}}` | nada externo | banco, React, DOM, fetch |
| Dados | `{{lib/data}}` | domínio, cliente Supabase | React |
| Servidor | `{{app/**/actions.ts, api/}}` | domínio, dados, validação | componentes |
| Tela | `{{app/, components/}}` | domínio, actions | `service_role`, chaves |

## Fluxo principal
1. {{Usuário faz X na tela.}}
2. {{Servidor valida (Zod) e confere permissão.}}
3. {{Domínio calcula; dados gravam; RLS confere de novo.}}
4. {{Tela mostra confirmação / erro humano.}}

## Modelo de dados
| Tabela | Para quê | Quem vê/edita (RLS) |
|---|---|---|
| {{tabela}} | {{finalidade}} | {{regra}} |

Migrations: `supabase/migrations/` (idempotentes). Dinheiro em centavos; datas `timestamptz`, exibição em America/Manaus.

## IA (se houver)
{{Tarefas com IA, provedores e ordem de fallback, modelo padrão × conferência, cache, limite diário, segunda fonte de validação. Detalhe dos prompts em prompts/.}}

## Decisões
| Data | Decisão | Motivo | Alternativa descartada |
|---|---|---|---|
| {{AAAA-MM-DD}} | {{ex.: Supabase com RLS}} | {{dados de família compartilhados com isolamento no banco}} | {{Firebase}} |

## Segurança
- Segredos só no servidor; `service_role` só em {{arquivo}}.
- Validação no servidor; limites de corpo/upload/uso diário.
- Auditoria e imutabilidade de dado financeiro: {{como}}.
