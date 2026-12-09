# Sites estáticos e PWA no GitHub Pages

Para os arquétipos B (Vite/React PWA) e C (HTML/CSS/JS puro). Referências: Personal (Treino ABC), Sua-caneca, Testeble.

## Estrutura
HTML puro:
```
index.html  404.html (opcional)
.nojekyll
css/estilo.css  css/tokens.css      (paleta e tipografia: ver visual.md)
js/app.js       js/regras.js         (regras puras, testáveis sem DOM)
dados/*.json                         (catálogo, preços em centavos, textos editáveis)
assets/                              (webp, fontes locais)
manifest.webmanifest  sw.js          (só se for PWA)
.github/workflows/pages.yml
```
Vite/React:
```
src/domain/  src/storage/  src/components/  src/pages/
public/.nojekyll  public/icones/
vite.config.ts   (base: '/<repo>/', vite-plugin-pwa)
.github/workflows/pages.yml
```

## Publicação
- **`.nojekyll`** sempre (copiar `templates/nojekyll`): sem ele o Pages roda o Jekyll e ignora pastas/arquivos com `_` (ex.: `_app/`, `_next/`, `_redirects`). No Vite, fica em `public/.nojekyll` para ir ao `dist/`.
- **Workflow de deploy** `templates/pages.yml` → `.github/workflows/pages.yml`: publica pela Actions só a partir da `main`, depois que a CI passa.
  - Ativar *Settings → Pages → Source: GitHub Actions* e o primeiro push na `main` só com autorização do dono.
  - Plano B (só se o dono pedir): *Deploy from a branch* (`main` / raiz). Funciona para HTML puro sem build, mas não roda verificação antes de publicar.
- Caminhos **relativos** (`./css/estilo.css`), porque o site fica em `/<repo>/`. Vite: `base: '/<repo>/'`. Domínio próprio: arquivo `CNAME` e `base: '/'`.
- SPA com rotas: rotas por hash (`#/treino`) ou `404.html` que redireciona para `index.html`.
- URL final (`https://<usuario>.github.io/<repo>/`) no README e no campo homepage do GitHub.

## PWA offline (quando fizer sentido)
Faz sentido: uso individual e repetido (treino, lista, controle pessoal), lugar com internet ruim.
Não faz sentido: landing, catálogo que muda sempre, jogo de uma vez só.
- `manifest.webmanifest`: `name`, `short_name`, `lang: "pt-BR"`, `start_url: "./"`, `display: "standalone"`, `theme_color`, ícones 192 e 512 (e `maskable`).
- Service worker: cache do shell (HTML, CSS, JS, ícones) com versão no nome do cache; apagar caches antigos no `activate`. Vite: `vite-plugin-pwa` com `registerType: 'autoUpdate'`.
- Avisar quando há versão nova ("Nova versão disponível — toque para atualizar").
- Dados no `localStorage` com versão (`app:v1`) e função de migração; IndexedDB se passar de ~2 MB.
- Botão de backup: exportar e importar JSON (os dados só existem naquele aparelho).
- Testar em modo avião antes de entregar.

## Loja / catálogo (WhatsApp)
- Preços em `dados/produtos.json` em centavos; exibir com `Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' })`.
- Pedido: `https://wa.me/55<DDD><número>?text=` + `encodeURIComponent(mensagem com itens e total)`. Número real = `[ADICIONAR WHATSAPP AQUI]` até o dono informar.

## Jogo
- Controles de toque visíveis no celular (botões ≥ 44 px), teclado no computador.
- `requestAnimationFrame`, pausa em `visibilitychange`, reiniciar sem recarregar a página.

## Testes
- Regras puras (`js/regras.js` / `src/domain/`) com `node --test` ou Vitest.
- `templates/prints.mjs` (320 e 390 px, prints) + `check-projeto.sh` + checklist manual de `usabilidade.md`.

## Checklist
- [ ] `.nojekyll` no que é publicado; `pages.yml` só da `main`.
- [ ] Caminhos relativos / `base` correto; abre em `https://<usuario>.github.io/<repo>/`.
- [ ] PWA só se fizer sentido; testado em modo avião; backup JSON.
- [ ] Placeholders para contato real (`[ADICIONAR …]`).
