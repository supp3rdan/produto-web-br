# Supabase: migrations, RLS, grants, RPC, Auth

Ponto de partida: `templates/supabase-migration.sql` (perfis com fuso, grupos/membros, lançamento financeiro escrito só por RPC, imutável e auditado, grants explícitos, RLS). Copie e adapte; não escreva do zero. Testado com PGlite: roda 2× sem erro.

**Antes de adicionar Supabase a um projeto que não tem banco: perguntar ao dono** (ver `stack-decision.md`).

## Modelagem (passo 3, para o dono aprovar)
Apresente sem SQL:

| Entidade | Campos principais | Regra de negócio | Quem vê / quem NÃO vê | Como escreve |
|---|---|---|---|---|
| grupo (família/estúdio) | nome | criador vira dono | membros veem; outros não | insert direto |
| lançamento | descrição, valor, data | não se edita; corrige com estorno | membros veem; outros e anônimo não | **só RPC** |

Tipos:
- Dinheiro: `bigint` em **centavos**, com faixa no `check`. Nunca `float`/`numeric` para valor de usuário.
- Data/hora: `timestamptz` (UTC no banco). "Hoje" = no **fuso do usuário**: coluna `perfis.fuso` (padrão `America/Manaus`) + função `hoje_do_usuario()`. Validar o fuso no servidor contra `Intl.supportedValuesOf('timeZone')`.
- Texto livre com `check (char_length(x) <= N)`; enum simples com `check (x in (...))`.

## Migrations
- `supabase/migrations/AAAAMMDDHHMMSS_descricao.sql` (numerada, aceita pela Supabase CLI).
- **Idempotente**: `if not exists`, `create or replace`, `drop policy/trigger if exists` + `create`.
- **Nunca editar migration já aplicada**: criar uma nova (até para corrigir erro de digitação).
- Coluna nova em banco antigo: o código dá erro claro ("rode a migration X"), não 500 genérico.

## Grants explícitos (toda tabela nova)
Não depender de privilégio padrão do Supabase (o padrão muda entre projetos e versões):
```sql
revoke all on public.t from anon, authenticated;
grant select, insert on public.t to authenticated;      -- só o que a tela precisa
revoke execute on function public.f(...) from public, anon;
grant execute on function public.f(...) to authenticated;
```
- `anon` só recebe grant em tabela realmente pública (ex.: catálogo), e mesmo assim com RLS.
- Funções usadas em policy (`eh_membro`) precisam de `execute` para `authenticated`.

## RLS
1. `enable row level security` em **toda** tabela de `public`.
2. Isolamento por grupo com função `security definer` + `set search_path = ''` (evita recursão de policy).
3. Uma policy por operação; `insert`/`update` sempre com `with check`.
4. `(select auth.uid())` em vez de `auth.uid()` direto (avaliado 1 vez por consulta).
5. Auditoria por trigger `security definer`; usuário só lê a do próprio grupo.
6. Storage: bucket privado, caminho `grupo_id/arquivo`, policy com `eh_membro((storage.foldername(name))[1]::uuid)`.
7. `service_role` ignora RLS: só em servidor (cron, exclusão de conta, worker), e ainda filtrando pelo dono.
8. O servidor também filtra por usuário/grupo: RLS é a 2ª barreira.

## Escrita financeira só por RPC
Dinheiro (lançamento, pagamento, parcela, estorno, saldo) **não** tem grant de `insert/update/delete` para `authenticated`. Escreve-se só por função `security definer`:
- confere login (`auth.uid()`), participação no grupo e valor;
- calcula no banco o que não pode vir do cliente (data no fuso, sinal do estorno, total);
- é atômica (várias linhas na mesma transação, ex.: parcelas);
- erros com mensagem em pt-BR e `errcode` (o front traduz por código).

Chamada: `supabase.rpc('registrar_lancamento', { p_grupo, p_descricao, p_valor_centavos })`. Correção = `estornar_lancamento` (um estorno por lançamento; trigger bloqueia `update` até para `service_role`).

## Auth em produção
- **SMTP próprio** (Auth → Emails → SMTP Settings) antes de abrir para usuários reais: o e-mail embutido do Supabase tem limite baixo por hora e serve só para teste. Sem SMTP, "Confirm email" trava o cadastro. Configurar só com autorização do dono; documentar em `docs/CONFIGURACAO.md`.
- **URL pública correta** nos links enviados (confirmação, recuperação de senha, convite, link compartilhado no WhatsApp, QR code):
  - Auth → URL Configuration: *Site URL* = URL de produção; *Redirect URLs* = produção, `http://localhost:3000/**` e o padrão dos previews da Vercel.
  - No código, uma função só (`urlPublica()`) lê `APP_URL` → senão `https://${VERCEL_URL}` → senão `http://localhost:PORT`; tira barra final; testada. Todo `emailRedirectTo` e link gerado usa ela, nunca URL fixa.
  - `SUPABASE_URL` normalizada (sem `/rest/v1/`, sem barra final).
- Cadastro com e-mail já existente: Supabase não acusa (`identities.length === 0`) → avisar o usuário.
- Registrar `onAuthStateChange` antes de `getSession` (senão perde o evento de recuperação de senha).

## Teste: quem NÃO pode ver cada dado (obrigatório)
Para **cada tabela**: um teste com outro usuário (outra família) vendo 0 linhas e um com `anon` sendo negado. Mais: escrita direta em tabela financeira negada; RPC negada para quem não é do grupo. `check-projeto.sh` falha se uma tabela da migration não aparecer em nenhum teste.

PGlite (Postgres em memória, sem Docker) com Vitest:
```ts
// tests/rls/banco.ts
import { PGlite } from '@electric-sql/pglite';
import { readFileSync, readdirSync } from 'node:fs';

export async function criarBanco() {
  const db = new PGlite();
  await db.exec(`
    create schema if not exists auth;
    create table auth.users (id uuid primary key);
    create or replace function auth.uid() returns uuid language sql stable as
      $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
    create role anon; create role authenticated; create role service_role bypassrls;
    grant usage on schema public, auth to anon, authenticated, service_role;
    grant execute on function auth.uid() to anon, authenticated, service_role;
  `);
  // Sem "grant all" aqui: os grants testados são os da migration.
  for (const f of readdirSync('supabase/migrations').sort())
    await db.exec(readFileSync(`supabase/migrations/${f}`, 'utf8'));
  return db;
}
export const comoUsuario = (db: PGlite, id: string) =>
  db.exec(`reset role; select set_config('request.jwt.claim.sub', '${id}', false); set role authenticated;`);
export const comoAnonimo = (db: PGlite) =>
  db.exec(`reset role; select set_config('request.jwt.claim.sub', '', false); set role anon;`);
```
```ts
// tests/rls/isolamento.test.ts (trecho)
const TABELAS = ['perfis', 'grupos', 'membros', 'lancamentos', 'auditoria'];
for (const t of TABELAS) {
  it(`outra família não vê ${t}`, async () => {
    await comoUsuario(db, B);
    const { rows } = await db.query(`select count(*)::int n from ${t}`);
    expect(rows[0].n).toBe(0);
  });
  it(`anônimo não lê ${t}`, async () => {
    await comoAnonimo(db);
    await expect(db.query(`select * from ${t}`)).rejects.toThrow();
  });
}
it('insert direto em lancamentos é negado', async () => { /* comoUsuario(A); expect(insert).rejects */ });
it('B não registra no grupo de A pela RPC', async () => { /* expect(rpc).rejects */ });
```
Confirmar o vermelho: rodar o teste novo **antes** da policy/grant/RPC e ver falhar.

## Checklist
- [ ] Toda tabela: RLS + grants explícitos + policies por operação.
- [ ] Escrita financeira só por RPC; sem grant de escrita direta; estorno em vez de edição.
- [ ] Centavos; `timestamptz`; fuso por usuário com padrão `America/Manaus`.
- [ ] Migrations idempotentes e numeradas; nenhuma migration aplicada foi editada.
- [ ] Teste "quem NÃO vê" para cada tabela + anônimo; visto falhando antes; verde na CI.
- [ ] `service_role` só em servidor (`grep -rn service_role`).
- [ ] Produção: SMTP próprio, Site URL e Redirect URLs, `urlPublica()` testada (pedir autorização para mudar o painel).
- [ ] Seed de demo só com dados fictícios.
