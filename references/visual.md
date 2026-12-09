# Visual

## Qual skill usar
| Tela | Skill | Por quê |
|---|---|---|
| Telas do app (login, listas, formulários, painel) | **frontend-design** (se disponível) + regras abaixo | identidade própria sem perder usabilidade |
| Página de apresentação/landing do projeto (ex.: `public/conheca/` do Proff) | **taste-skill** (se disponível) | só aqui; kit fica isolado na pasta da página e seus assets não são editados |
| Sem nenhuma das duas | só as regras abaixo | — |

Nunca usar taste-skill nas telas do app: estética de landing atrapalha tarefa repetida no celular.

## Antes do código (1 bloco, mostrado ao dono junto com a stack)
```
Assunto: <o que é e para quem, 1 linha>
Paleta (máx. 5): fundo #…, superfície #…, texto #…, primária #…, alerta #…   (+ modo escuro se houver)
Tipografia: <UMA família> — pesos 400/600/700, escala 14/16/20/28
Elemento memorável: <uma coisa só, ligada ao assunto>
```
Grava em tokens antes de qualquer componente: `css/tokens.css` (estático) ou variáveis CSS em `app/globals.css` (Next) / `src/estilo/tokens.css` (Vite). Nenhuma cor ou fonte fora dos tokens.

## Regras
- **Paleta curta**: até 5 cores com papel definido. Cores de estado (sucesso, erro) derivam da paleta. Conferir contraste do texto: ≥ 4,5:1 (meta 7:1 no texto corrido).
- **Uma família tipográfica** (onde a frontend-design admite duas, aqui vence uma). Fonte do sistema ou uma fonte local (`woff2`, `font-display: swap`); CDN de fonte é bloqueada em alguns ambientes e pesa no 4G.
- **Um elemento memorável**, ligado ao assunto, e o resto quieto. Exemplos: o gráfico de pizza da divisão no Nosso-bolso; o cronômetro grande de descanso no Treino ABC; a caneca girando no catálogo da Sua-caneca.
- Evitar a "cara de gerada": fundo creme com serifada e terracota, cartões idênticos com a mesma sombra, rótulo em CAIXA ALTA acima de todo título, gradiente decorativo.
- Celular primeiro: o elemento memorável não pode empurrar a ação principal para fora da primeira tela em 320 px.
- Modo escuro: tokens próprios (não inverter cores no automático).

## Checklist
- [ ] Bloco de visual definido e aprovado antes do código.
- [ ] Tokens criados primeiro; nenhum hex/fonte solto nos componentes (`grep -rnE '#[0-9a-fA-F]{6}' src app components` só acha tokens).
- [ ] ≤ 5 cores, 1 família, 1 elemento memorável.
- [ ] taste-skill só na página de apresentação.
