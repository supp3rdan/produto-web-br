# Segurança — obrigatório em todo projeto

Aplique a seção que couber ao arquétipo (site estático sem dados pessoais usa só Segredos, Dependências e Deploy). Checklist no fim.

## 1. Autenticação e autorização
- Dado pessoal → login obrigatório (Supabase Auth). Sem login: dado fica só no aparelho (PWA) ou é público por natureza (catálogo).
- RLS + grants explícitos no Supabase isolam cada usuário / família / profissional; teste prova quem NÃO vê cada tabela (`references/supabase.md`).
- Nunca confiar no front para esconder dado: esconder botão não é permissão. Toda checagem se repete no servidor e na RLS.
- `SUPABASE_SERVICE_ROLE_KEY` (`sb_secret_…`) só em código de servidor; nunca em variável `NEXT_PUBLIC_*`, `VITE_*`, `public/` ou bundle.
- Rotas internas (worker, cron) exigem segredo próprio (`WORKER_SECRET`) comparado em tempo constante.
- Sessão: cookies `httpOnly` via `@supabase/ssr`; sair limpa estado e rota.

## 2. Segredos
- Chaves de IA, `SUPABASE_SERVICE_ROLE_KEY`, `WORKER_SECRET` e afins: só em variável de ambiente (Vercel → Settings → Environment Variables). Alterar variáveis só com pedido do dono.
- `.env.example`: só nomes e valores falsos óbvios (`gsk_EXEMPLO`, `sua-chave-aqui`).
- `.gitignore` com `.env*` e `!.env.example`.
- Antes de cada commit: `check-projeto.sh` falha se `.env` estiver versionado ou se houver padrão de chave (`gsk_`, `sk-or-v1-`, `AIza`, `sb_secret_`, `sk-`, JWT `service_role`) em arquivo versionado.
- Chave vazou: avisar o dono para **revogar** no provedor; apagar do histórico não basta.

## 3. Validação
- Validar tudo no servidor com Zod (TS) ou validador equivalente (JS puro: função `validarEntrada` com mensagens em pt-BR), mesmo que o front valide.
- Limites: corpo da requisição (ex.: ≤ 800 KB), tamanho e tipo de upload (checar MIME **e** extensão; imagens ≤ 5 MB), tamanho de texto livre.
- Limite de uso por usuário/dia (ex.: `LIMITE_DIARIO=400`) em rotas caras (IA, e-mail, upload) → 429 com mensagem humana.
- Dinheiro: inteiro em centavos, validar faixa; nunca aceitar total calculado pelo cliente — recalcular no servidor.
- Erros: classes próprias (`ErroEntrada` 400, `ErroLimite` 429, `ErroLLM` 503); qualquer outra coisa vira 500 genérico sem detalhe interno.
- Nunca montar HTML com `innerHTML`/`dangerouslySetInnerHTML` com dado do usuário ou da IA; JSON embutido em HTML com escape.

## 4. Dados e LGPD
- Exportar meus dados: botão que baixa JSON/CSV com tudo do usuário.
- Excluir conta: fluxo com confirmação; apaga dados pessoais pelo servidor (`service_role`), mantendo o que a lei/auditoria exigir de forma anonimizada.
- Financeiro: escrita só por RPC; nada apagado ou alterado sem auditoria; histórico imutável (correção por estorno). Ver template de migration.
- Conteúdo gerado por IA: aviso claro de revisão (`references/ia.md`).
- Página/seção "Privacidade" curta: quais dados, para quê, quais serviços externos (Supabase, provedores de IA), como excluir. Contato do controlador: `[ADICIONAR E-MAIL AQUI]`.
- Coletar o mínimo: sem CPF se não for indispensável.

## 5. Logs e privacidade
- Nunca logar senha, token, chave, CPF, e-mail, telefone, conteúdo de mensagem ou de saúde/finanças.
- Mascarar: `d***@g***.com`, `***.***.***-12`. Logar `usuario_id` (uuid), não o e-mail.
- Erro enviado ao front: mensagem humana + código curto; detalhe só no log do servidor.

## 6. Dependências e deploy
- Poucas dependências; justificar cada nova. `npm audit --omit=dev` antes de publicar; Dependabot ligado (sugerir ao dono).
- CI a cada push/PR: tipos (`tsc --noEmit`), testes, build (`templates/ci.yml`).
- Deploy automático **só da `main`** (Vercel produção / Pages). Branches → preview.
- Headers (Vercel/Next): `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `X-Frame-Options: DENY` (exceto páginas feitas para embutir), CSP quando viável.
- Versionar assets contra cache (`?v=<versao>` ou hash do bundler).

## Checklist
- [ ] Login para dado pessoal; RLS + grants em toda tabela; escrita financeira só por RPC; checagem repetida no servidor.
- [ ] `service_role` e chaves de IA ausentes do bundle (`grep` no build: `dist/`, `.next/static`).
- [ ] `.env` fora do git; `.env.example` só com valores falsos; `check-projeto.sh` sem alerta de segredo.
- [ ] Validação no servidor; limites de corpo, upload e uso diário.
- [ ] Exportar dados, excluir conta, auditoria financeira, aviso de IA.
- [ ] Logs sem dado pessoal.
- [ ] CI verde com tipos + testes + build; deploy só da `main`.
