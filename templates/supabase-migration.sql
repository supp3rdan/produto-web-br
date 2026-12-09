-- supabase/migrations/{{AAAAMMDDHHMMSS}}_inicial.sql — {{NOME_PROJETO}}
-- Idempotente: pode rodar mais de uma vez.
-- Dinheiro em centavos (bigint). Datas em timestamptz (UTC); exibir no fuso do usuário (padrão America/Manaus).
-- "grupo" = família / equipe / estúdio. Renomeie conforme o domínio.
-- "lancamentos" = exemplo de dado financeiro: escrita SÓ por RPC, imutável, auditado. Adapte ou remova.
-- Toda tabela: RLS ligada + grant explícito (nada depende de privilégio padrão).

-- ---------------------------------------------------------------- tabelas
create table if not exists public.perfis (
  id uuid primary key references auth.users(id) on delete cascade,
  nome text not null check (char_length(nome) between 1 and 80),
  fuso text not null default 'America/Manaus' check (char_length(fuso) between 3 and 64),
  criado_em timestamptz not null default now()
);

create table if not exists public.grupos (
  id uuid primary key default gen_random_uuid(),
  nome text not null check (char_length(nome) between 1 and 80),
  criado_por uuid not null default auth.uid() references auth.users(id),
  criado_em timestamptz not null default now()
);

create table if not exists public.membros (
  grupo_id uuid not null references public.grupos(id) on delete cascade,
  usuario_id uuid not null references auth.users(id) on delete cascade,
  papel text not null default 'membro' check (papel in ('dono', 'membro')),
  criado_em timestamptz not null default now(),
  primary key (grupo_id, usuario_id)
);

create table if not exists public.lancamentos (
  id uuid primary key default gen_random_uuid(),
  grupo_id uuid not null references public.grupos(id) on delete cascade,
  criado_por uuid not null references auth.users(id),
  descricao text not null check (char_length(descricao) between 1 and 140),
  valor_centavos bigint not null check (valor_centavos <> 0 and abs(valor_centavos) <= 100000000000),
  data date not null,
  estorno_de uuid references public.lancamentos(id),
  criado_em timestamptz not null default now()
);
create index if not exists lancamentos_grupo_data on public.lancamentos (grupo_id, data desc);
create unique index if not exists lancamentos_um_estorno on public.lancamentos (estorno_de) where estorno_de is not null;

create table if not exists public.auditoria (
  id bigint generated always as identity primary key,
  tabela text not null,
  operacao text not null,
  registro_id uuid,
  grupo_id uuid,
  usuario_id uuid,
  antes jsonb,
  depois jsonb,
  em timestamptz not null default now()
);
create index if not exists auditoria_grupo on public.auditoria (grupo_id, em desc);

-- ---------------------------------------------------------------- funções auxiliares
create or replace function public.eh_membro(g uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.membros m
                 where m.grupo_id = g and m.usuario_id = (select auth.uid()));
$$;

create or replace function public.eh_dono(g uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.membros m
                 where m.grupo_id = g and m.usuario_id = (select auth.uid()) and m.papel = 'dono');
$$;

-- "Hoje" no fuso do usuário logado (padrão America/Manaus).
create or replace function public.hoje_do_usuario() returns date
language sql stable security definer set search_path = '' as $$
  select (now() at time zone coalesce(
    (select p.fuso from public.perfis p where p.id = (select auth.uid())), 'America/Manaus'))::date;
$$;

-- ---------------------------------------------------------------- RPCs financeiras (única porta de escrita)
create or replace function public.registrar_lancamento(
  p_grupo uuid, p_descricao text, p_valor_centavos bigint, p_data date default null
) returns public.lancamentos
language plpgsql security definer set search_path = '' as $$
declare v public.lancamentos;
begin
  if auth.uid() is null then
    raise exception 'Entre na sua conta para continuar.' using errcode = '28000';
  end if;
  if not public.eh_membro(p_grupo) then
    raise exception 'Você não participa deste grupo.' using errcode = '42501';
  end if;
  if p_valor_centavos is null or p_valor_centavos = 0 then
    raise exception 'Informe um valor diferente de zero.' using errcode = '22023';
  end if;
  insert into public.lancamentos (grupo_id, criado_por, descricao, valor_centavos, data)
  values (p_grupo, auth.uid(), btrim(p_descricao), p_valor_centavos,
          coalesce(p_data, public.hoje_do_usuario()))
  returning * into v;
  return v;
end $$;

create or replace function public.estornar_lancamento(p_id uuid, p_motivo text default 'Estorno')
returns public.lancamentos
language plpgsql security definer set search_path = '' as $$
declare o public.lancamentos; v public.lancamentos;
begin
  select * into o from public.lancamentos where id = p_id;
  if not found or not public.eh_membro(o.grupo_id) then
    raise exception 'Lançamento não encontrado.' using errcode = 'P0002';
  end if;
  if o.estorno_de is not null then
    raise exception 'Não é possível estornar um estorno.' using errcode = '22023';
  end if;
  if exists (select 1 from public.lancamentos e where e.estorno_de = p_id) then
    raise exception 'Este lançamento já foi estornado.' using errcode = '23505';
  end if;
  insert into public.lancamentos (grupo_id, criado_por, descricao, valor_centavos, data, estorno_de)
  values (o.grupo_id, auth.uid(), left(btrim(p_motivo) || ': ' || o.descricao, 140),
          -o.valor_centavos, public.hoje_do_usuario(), o.id)
  returning * into v;
  return v;
end $$;

-- ---------------------------------------------------------------- triggers
create or replace function public.grupo_criador_vira_dono() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.membros (grupo_id, usuario_id, papel)
  values (new.id, new.criado_por, 'dono')
  on conflict do nothing;
  return new;
end $$;

create or replace function public.bloquear_alteracao() returns trigger
language plpgsql set search_path = '' as $$
begin
  raise exception 'Este registro não pode ser alterado. Registre um estorno.';
end $$;

create or replace function public.registrar_auditoria() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'DELETE' then
    insert into public.auditoria (tabela, operacao, registro_id, grupo_id, usuario_id, antes)
    values (tg_table_name, tg_op, old.id, old.grupo_id, auth.uid(), to_jsonb(old));
    return old;
  end if;
  insert into public.auditoria (tabela, operacao, registro_id, grupo_id, usuario_id, antes, depois)
  values (tg_table_name, tg_op, new.id, new.grupo_id, auth.uid(),
          case when tg_op = 'UPDATE' then to_jsonb(old) end, to_jsonb(new));
  return new;
end $$;

drop trigger if exists grupo_criador_vira_dono on public.grupos;
create trigger grupo_criador_vira_dono after insert on public.grupos
  for each row execute function public.grupo_criador_vira_dono();

drop trigger if exists lancamentos_imutaveis on public.lancamentos;
create trigger lancamentos_imutaveis before update on public.lancamentos
  for each row execute function public.bloquear_alteracao();

drop trigger if exists lancamentos_auditoria on public.lancamentos;
create trigger lancamentos_auditoria after insert or delete on public.lancamentos
  for each row execute function public.registrar_auditoria();

-- ---------------------------------------------------------------- grants explícitos
-- Começa do zero e libera só o necessário. anon não acessa nada.
revoke all on public.perfis, public.grupos, public.membros, public.lancamentos, public.auditoria
  from anon, authenticated;
grant select, insert, update on public.perfis      to authenticated;
grant select, insert, update on public.grupos      to authenticated;
grant select, insert, delete on public.membros     to authenticated;
grant select                 on public.lancamentos to authenticated;  -- escrita só pelas RPCs
grant select                 on public.auditoria   to authenticated;  -- escrita só pelo trigger

revoke execute on function public.eh_membro(uuid), public.eh_dono(uuid), public.hoje_do_usuario(),
  public.registrar_lancamento(uuid, text, bigint, date), public.estornar_lancamento(uuid, text),
  public.grupo_criador_vira_dono(), public.bloquear_alteracao(), public.registrar_auditoria()
  from public, anon;
grant execute on function public.eh_membro(uuid), public.eh_dono(uuid), public.hoje_do_usuario(),
  public.registrar_lancamento(uuid, text, bigint, date), public.estornar_lancamento(uuid, text)
  to authenticated;

-- ---------------------------------------------------------------- RLS
alter table public.perfis      enable row level security;
alter table public.grupos      enable row level security;
alter table public.membros     enable row level security;
alter table public.lancamentos enable row level security;
alter table public.auditoria   enable row level security;

drop policy if exists perfis_ver on public.perfis;
create policy perfis_ver on public.perfis for select to authenticated
  using (id = (select auth.uid()));
drop policy if exists perfis_criar on public.perfis;
create policy perfis_criar on public.perfis for insert to authenticated
  with check (id = (select auth.uid()));
drop policy if exists perfis_editar on public.perfis;
create policy perfis_editar on public.perfis for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists grupos_ver on public.grupos;
create policy grupos_ver on public.grupos for select to authenticated
  using (public.eh_membro(id) or criado_por = (select auth.uid()));
drop policy if exists grupos_criar on public.grupos;
create policy grupos_criar on public.grupos for insert to authenticated
  with check (criado_por = (select auth.uid()));
drop policy if exists grupos_editar on public.grupos;
create policy grupos_editar on public.grupos for update to authenticated
  using (public.eh_dono(id)) with check (public.eh_dono(id));

drop policy if exists membros_ver on public.membros;
create policy membros_ver on public.membros for select to authenticated
  using (public.eh_membro(grupo_id));
drop policy if exists membros_convidar on public.membros;
create policy membros_convidar on public.membros for insert to authenticated
  with check (public.eh_dono(grupo_id) and papel = 'membro');
drop policy if exists membros_remover on public.membros;
create policy membros_remover on public.membros for delete to authenticated
  using (public.eh_dono(grupo_id) and usuario_id <> (select auth.uid()));

drop policy if exists lancamentos_ver on public.lancamentos;
create policy lancamentos_ver on public.lancamentos for select to authenticated
  using (public.eh_membro(grupo_id));
drop policy if exists lancamentos_criar on public.lancamentos;  -- removida: escrita só por RPC

drop policy if exists auditoria_ver on public.auditoria;
create policy auditoria_ver on public.auditoria for select to authenticated
  using (public.eh_membro(grupo_id));
