# Usabilidade — obrigatório em todo projeto

## 1. Mobile-first e uma mão
- Desenhar primeiro para celular e testar de **320 a 390 px** de largura (320 = celular pequeno; 390 = comum); depois expandir.
- Alvos de toque ≥ 48 px (mínimo 44); espaço de 8 px entre alvos.
- Navegação por abas na parte de baixo (até 5); ação principal na zona do polegar (botão fixo embaixo ou FAB).
- Nada só no hover: toda ação visível ou num menu tocável.
- Fonte ≥ 16 px em campos (evita zoom no iPhone); `inputmode="decimal"` para valores, `inputmode="numeric"` para códigos, `type="tel"` para telefone.
- Sem rolagem horizontal: tabelas largas com `overflow-x:auto` ou viram cartões no celular.

## 2. Clareza
- 1 ação principal por tela (um botão primário).
- Linguagem simples em pt-BR, sem jargão ("Salvar gasto", não "Persistir registro").
- Mostrar o resultado **antes** de salvar: prévia da divisão e das parcelas, com a conta explicada até o centavo.
  - Ex.: R$ 100,00 ÷ 3 → R$ 33,34 + R$ 33,33 + R$ 33,33 ("o centavo que sobrou foi para a 1ª parcela").
- Estado vazio útil: explica o que fazer e tem o botão para isso.

## 3. Contexto brasileiro
- Dinheiro: `new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' })` → `R$ 1.234,56`. Entrada aceita `1234,56` e `1.234,56`.
- Datas no **fuso de cada usuário**, padrão `America/Manaus` (UTC−4, sem horário de verão): `Intl.DateTimeFormat('pt-BR', { timeZone: fusoDoUsuario })`.
  - Com login: `perfis.fuso`, escolhido em Configurações (sugestão inicial = fuso do aparelho, `Intl.DateTimeFormat().resolvedOptions().timeZone`).
  - Sem login (PWA/estático): fuso do aparelho, com `America/Manaus` como reserva.
  - "Hoje", vencimentos e relatórios por mês calculados nesse fuso (no banco: `hoje_do_usuario()`). Teste com um fuso diferente (ex.: `America/Sao_Paulo`) perto da meia-noite.
- Telefone `(92) 9XXXX-XXXX`; CEP `00000-000`; CPF só se indispensável, mascarado.
- WhatsApp: `https://wa.me/55<DDD><número>?text=<encodeURIComponent>`.
- Pix: mostrar chave/copia-e-cola com botão "Copiar"; gateway só se pedido.
- Educação: códigos BNCC oficiais (lista guardada no projeto).

## 4. Offline e velocidade
- Uso individual → PWA: manifest, ícones, service worker com cache do essencial (shell + dados locais).
- Sem internet: avisar com faixa ("Você está sem internet. O que fizer agora fica salvo neste aparelho.") e nunca travar sem explicação.
- Dados só no aparelho → botão de backup (exportar/importar JSON).
- Leve: imagens `webp` com `width/height`, `loading="lazy"`, fontes locais com `font-display: swap`, JS mínimo.

## 5. Acessibilidade
- Contraste: mínimo 4,5:1 (AA); meta 7:1 para texto corrido. Cinza de texto escuro o suficiente (ex.: `#465260` em fundo branco).
- `:focus-visible` com contorno visível; ordem de tab lógica.
- Todo campo com `<label>` visível; erro ligado ao campo (`aria-describedby`).
- `alt` em imagens com conteúdo; `alt=""` nas decorativas.
- Gráfico sempre com tabela equivalente (ou "ver como tabela").
- Modo escuro via `prefers-color-scheme` quando o app é de uso frequente.
- Animação só com `prefers-reduced-motion: no-preference`.

## 6. Feedback imediato
- Botão mostra carregando e fica desabilitado durante a ação.
- Confirmação curta após salvar ("Gasto salvo").
- Erro humano + como resolver: "Não consegui salvar. Confira a internet e toque em Tentar de novo." Nunca `Error 500` cru.
- Ação destrutiva: confirmar **ou** oferecer "Desfazer" por alguns segundos; financeiro → estorno, não exclusão.

## 7. Demo em 1 minuto
- Link público da demo no topo do README.
- Login de exemplo visível na tela de login ("Entrar com conta de demonstração") e no README.
- Dados fictícios realistas (nomes genéricos, valores plausíveis), marcados como exemplo.

## 8. Celular e prints reais
`templates/prints.mjs` → `scripts/prints.mjs`. Com o produto rodando em modo demo:
```bash
node scripts/prints.mjs http://localhost:3000 / /#/principal
# PRINT_ACAO="Entrar com conta de demonstração" node scripts/prints.mjs ...   (clica antes da 2ª tela)
```
Confere em 320 e 390 px: rolagem lateral, alvos < 44 px, campo sem `<label>`, `lang` pt-BR, erro de JavaScript. Salva `docs/screenshots/01-inicio.png` e `02-principal.png` (390 px, 2×). Sai com erro se achar problema.
- Prints sempre do produto rodando: nunca mockup, imagem gerada ou texto "PRINT PENDENTE". Print local não depende de deploy, então nunca há motivo para faltar.
- Depois de gerar: abrir os 2 prints e olhar (texto cortado, tela de erro, dados reais de alguém).
- Contraste e foco visível: conferir no olho/DevTools (o script não mede).

## Checklist de entrega (inclui teste manual de site/jogo)
- [ ] `prints.mjs` passou em 320 e 390 px (sem rolagem lateral, alvos ≥ 44 px, labels).
- [ ] Uma ação principal por tela; textos em pt-BR simples.
- [ ] Valores em R$ (centavos por baixo), datas pt-BR no fuso do usuário (padrão America/Manaus).
- [ ] Prévia antes de salvar quando há conta/dinheiro.
- [ ] Loading, confirmação, erro humano, desfazer/estorno.
- [ ] Foco visível, labels, contraste, alt, tabela para gráfico.
- [ ] Offline avisado (PWA funciona em modo avião).
- [ ] Jogo: controles de toque funcionam, pausa ao trocar de aba, reinicia sem recarregar.
- [ ] Site: todos os links e o botão de WhatsApp abrem certo.
- [ ] Demo com login de exemplo e dados fictícios; 2 prints reais em `docs/screenshots/`.
