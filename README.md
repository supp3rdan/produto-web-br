# produto-web-br

Skill para o Claude Code que transforma um problema real em produto web publicado, no meu padrão: português do Brasil, celular primeiro, Supabase com RLS ou GitHub Pages, testes, CI, demo testável em 1 minuto, prints reais e licença MIT.

É o processo que uso nos meus projetos, como o [Proff](https://github.com/supp3rdan/Proff), o [Studio Manager](https://github.com/supp3rdan/studio-manager) e o [Nosso Bolso](https://github.com/supp3rdan/Nosso-bolso).

## O que a skill faz

1. **Entende antes de codar**: faz no máximo 5 perguntas, só sobre o que falta.
2. **Escolhe a stack mais simples que resolve**, com o motivo em uma frase:

   | Situação | Stack | Deploy |
   |---|---|---|
   | Site, jogo ou landing | HTML/CSS/JS estático | GitHub Pages |
   | Uso individual e offline | PWA com Vite/React e `localStorage` | GitHub Pages |
   | Consultor ou gerador com IA | Prompt em Markdown + artifact HTML | Pages ou Vercel |
   | Multiusuário, poucas rotas | JS puro + Supabase + serverless | Vercel |
   | Login + dinheiro ou dado sensível | Next.js + TypeScript + Supabase + RLS | Vercel |

3. **Define o visual antes do código**: paleta curta, uma família tipográfica e tokens.
4. **Constrói com segurança e usabilidade**, seguindo checklists próprios.
5. **Entrega com portão de qualidade**: testes, CI, prints reais no celular e README. Só publica depois da minha autorização.

Contexto brasileiro já incluído: R$, Pix, WhatsApp, BNCC, LGPD e fuso horário do usuário.

## Como instalar

Clone a pasta nas skills do Claude Code:

```bash
git clone https://github.com/supp3rdan/produto-web-br ~/.claude/skills/produto-web-br
```

Depois, é só pedir ao Claude Code para criar, melhorar ou publicar um app ou site.

## Estrutura

- `SKILL.md`: roteiro da skill (fluxo, stack, regras, o que nunca fazer).
- `references/`: detalhes por tema (stack, visual, Supabase, site estático, IA, segurança, usabilidade, modelos), carregados só quando necessários.
- `templates/`: README, CLAUDE.md, AGENTS.md, ARCHITECTURE.md, migration Supabase, CI, workflow do GitHub Pages, `prints.mjs` e outros.
- `scripts/`: `resumo-projeto.sh` (mapa do projeto) e `check-projeto.sh` (portão de entrega).
- `evals/`: pedidos para testar quando a skill deve ou não ser acionada (`gatilhos.json`).

## Licença

[MIT](LICENSE)
