# produto-web-br

Skill para o Claude Code que cria, melhora ou publica apps e sites no meu padrão: pt-BR, celular primeiro, Supabase com RLS ou GitHub Pages, testes, CI, demo, prints reais e MIT.

## Como instalar

Copie a pasta para a skills do Claude Code:

```bash
git clone https://github.com/supp3rdan/produto-web-br ~/.claude/skills/produto-web-br
```

## Estrutura

- `SKILL.md`: roteiro da skill (fluxo, stack, regras, o que nunca fazer).
- `references/`: detalhes por tema, carregados só quando necessários.
- `templates/`: README, CLAUDE.md, migration Supabase, CI, workflow do GitHub Pages, `prints.mjs` e outros.
- `scripts/`: `resumo-projeto.sh` (mapa do projeto) e `check-projeto.sh` (portão de entrega).
- `evals/`: pedidos para testar o gatilho da skill (`gatilhos.json`).

## Licença

[MIT](LICENSE)
