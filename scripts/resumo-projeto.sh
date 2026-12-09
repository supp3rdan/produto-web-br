#!/usr/bin/env bash
# resumo-projeto.sh — mapa do projeto em markdown, sem a IA abrir arquivo por arquivo.
# Uso: bash scripts/resumo-projeto.sh [pasta]   (padrão: pasta atual)
# Só lê; não altera nada. Ignora node_modules, builds, imagens e arquivos gerados.
set -uo pipefail

RAIZ="${1:-.}"
cd "$RAIZ" || { echo "Pasta não encontrada: $RAIZ" >&2; exit 1; }

IGNORAR='node_modules|\.git|\.next|dist|build|out|coverage|\.vercel|\.turbo|\.cache|__pycache__|\.venv|screenshots'
EXCL=(--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=.next --exclude-dir=dist
      --exclude-dir=build --exclude-dir=out --exclude-dir=coverage --exclude-dir=.vercel
      --exclude-dir=.turbo --exclude-dir=.cache --exclude-dir=__pycache__ --exclude-dir=.venv)
TEM_NODE=0; command -v node >/dev/null 2>&1 && TEM_NODE=1

listar_arquivos() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git ls-files --cached --others --exclude-standard
  else
    find . -type f | sed 's|^\./||'
  fi | grep -Ev "(^|/)($IGNORAR)(/|$)" \
     | grep -Ev '\.(png|jpe?g|gif|webp|avif|ico|svg|woff2?|ttf|otf|mp[34]|webm|pdf|zip|map)$|\.min\.js$|(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|bun\.lockb?)$'
}

secao() { printf '\n## %s\n' "$1"; }

ARQS="$(listar_arquivos | sort)"
NOME="$(basename "$(pwd)")"
echo "# Resumo do projeto: $NOME"
echo "_Gerado por scripts/resumo-projeto.sh em $(TZ=America/Manaus date '+%d/%m/%Y %H:%M') (America/Manaus)._"

# ---------------------------------------------------------------- identificação
if [ -f package.json ] && [ $TEM_NODE = 1 ]; then
  node -e '
    const p = require("./package.json");
    console.log(`\n**package.json:** ${p.name ?? "-"} ${p.version ?? ""} — ${p.description ?? "(sem descrição)"}`);
    if (p.type) console.log(`**Módulos:** ${p.type}`);
    if (p.engines) console.log(`**Engines:** ${JSON.stringify(p.engines)}`);
  '
fi
for f in CLAUDE.md AGENTS.md .claude/CLAUDE.md README.md ARCHITECTURE.md docs/INDICE.md; do
  [ -f "$f" ] && printf -- '- tem `%s` (%s linhas)\n' "$f" "$(wc -l < "$f" | tr -d ' ')"
done

# ---------------------------------------------------------------- estrutura
secao "Estrutura (até 2 níveis, nº de arquivos)"
echo '```'
printf '%s\n' "$ARQS" | awk -F/ 'NF==1{print "./"; next} NF==2{print $1"/"; next} {print $1"/"$2"/"}' \
  | sort | uniq -c | awk '{printf "%5d  %s\n", $1, $2}'
echo '```'
echo "Total de arquivos relevantes: $(printf '%s\n' "$ARQS" | grep -c .)"

secao "Linhas por tipo"
printf '%s\n' "$ARQS" | grep -E '(^|/)[^./][^/]*\.[a-zA-Z0-9]+$' | while read -r f; do
  [ -f "$f" ] && printf '%s %s\n' "${f##*.}" "$(wc -l < "$f" | tr -d ' ')"
done | awk '{n[$1]+=$2; c[$1]++} END{for(k in n) printf "%s %d %d\n", k, c[k], n[k]}' | sort -k3 -nr | head -12 \
  | awk 'BEGIN{print "| ext | arquivos | linhas |\n|---|---|---|"} {printf "| %s | %s | %s |\n",$1,$2,$3}'

# ---------------------------------------------------------------- comandos e deps
if [ -f package.json ] && [ $TEM_NODE = 1 ]; then
  secao "Scripts (package.json)"
  node -e 'const s=require("./package.json").scripts||{}; for (const [k,v] of Object.entries(s)) console.log(`- \`${k}\`: ${v}`)'
  secao "Dependências"
  node -e '
    const p=require("./package.json");
    const f=o=>Object.entries(o||{}).map(([k,v])=>`${k}@${v}`).join(", ")||"-";
    console.log(`- prod: ${f(p.dependencies)}`); console.log(`- dev: ${f(p.devDependencies)}`);'
fi
[ -f requirements.txt ] && { secao "Python (requirements.txt)"; grep -Ev '^\s*(#|$)' requirements.txt | sed 's/^/- /'; }
CDN="$(grep -rhoE "https://(cdn\.jsdelivr\.net|unpkg\.com|esm\.sh|cdnjs\.cloudflare\.com)/[^\"' )]+" "${EXCL[@]}" --include='*.html' --include='*.js' --include='*.mjs' . 2>/dev/null | sed -E 's|\?.*||' | sort -u | head -15)"
[ -n "$CDN" ] && { secao "Bibliotecas via CDN"; printf '%s\n' "$CDN" | sed 's/^/- /'; }

# ---------------------------------------------------------------- rotas
secao "Rotas e páginas"
ROTAS="$(printf '%s\n' "$ARQS" | grep -E '(^|/)app/.*(page|route|layout)\.(t|j)sx?$|(^|/)pages/.*\.(t|j)sx?$|^api/|(^|/)src/routes/|\.html$' | head -40)"
[ -n "$ROTAS" ] && printf '%s\n' "$ROTAS" | sed 's/^/- /' || echo "- (nenhuma encontrada)"
ROT_INTERNAS="$(grep -rhoE "rota\(\s*['\"][A-Z]+['\"]\s*,\s*['\"][^'\"]+['\"]" "${EXCL[@]}" --include='*.js' --include='*.ts' . 2>/dev/null | sed -E "s/rota\(\s*['\"]([A-Z]+)['\"]\s*,\s*['\"]([^'\"]+)['\"]/\1 \2/" | sort -u | head -40)"
[ -n "$ROT_INTERNAS" ] && { echo; echo "Rotas internas (\`rota(MÉTODO, caminho)\`):"; printf '%s\n' "$ROT_INTERNAS" | sed 's/^/- /'; }
HASH="$(grep -rhoE "['\"]#/[a-z0-9/_:-]+['\"]" "${EXCL[@]}" --include='*.js' --include='*.ts' --include='*.tsx' . 2>/dev/null | tr -d "'\"" | sort -u | head -20 | tr '\n' ' ')"
[ -n "$HASH" ] && echo "- Rotas de hash no front: $HASH"
[ -f vercel.json ] && [ $TEM_NODE = 1 ] && node -e '
  const v=require("./vercel.json");
  for (const k of ["rewrites","redirects"]) for (const r of v[k]||[]) console.log(`- vercel ${k.slice(0,-1)}: ${r.source} → ${r.destination}`);
  for (const [f,c] of Object.entries(v.functions||{})) console.log(`- vercel function: ${f} ${JSON.stringify(c)}`);'

# ---------------------------------------------------------------- banco
MIGS="$(printf '%s\n' "$ARQS" | grep -E '(^|/)(supabase/)?migrations/.*\.sql$|\.sql$' | sort)"
if [ -n "$MIGS" ]; then
  secao "Banco (SQL)"
  printf '%s\n' "$MIGS" | sed 's/^/- arquivo: /'
  echo
  echo "| tabela | RLS ligada | policies |"
  echo "|---|---|---|"
  # shellcheck disable=SC2086
  TABS="$(cat $MIGS 2>/dev/null | grep -ioE 'create table( if not exists)? +[a-z_."]+' | awk '{print $NF}' | tr -d '"' | sed 's/^public\.//' | sort -u)"
  for t in $TABS; do
    # shellcheck disable=SC2086
    rls=$(cat $MIGS | grep -ciE "alter table( if exists)? +(public\.)?\"?$t\"? +enable row level security")
    # shellcheck disable=SC2086
    pol=$(cat $MIGS | grep -ciE "create policy .* on +(public\.)?\"?$t\"?( |$)")
    printf '| %s | %s | %s |\n' "$t" "$([ "$rls" -gt 0 ] && echo sim || echo '**NÃO**')" "$pol"
  done
  # shellcheck disable=SC2086
  FUN="$(cat $MIGS | grep -ioE 'create( or replace)? function +[a-z_.]+' | awk '{print $NF}' | sort -u | tr '\n' ' ')"
  [ -n "$FUN" ] && echo && echo "Funções: $FUN"
fi

# ---------------------------------------------------------------- env
secao "Variáveis de ambiente"
if [ -f .env.example ]; then
  echo "Declaradas em \`.env.example\`:"
  grep -oE '^\s*#?\s*[A-Z][A-Z0-9_]+=' .env.example | tr -d ' #=' | sort -u | tr '\n' ' '; echo
else
  echo "- sem \`.env.example\`"
fi
USADAS="$( { grep -rhoE 'process\.env\.[A-Z][A-Z0-9_]+|import\.meta\.env\.[A-Z][A-Z0-9_]+' "${EXCL[@]}" --include='*.js' --include='*.mjs' --include='*.ts' --include='*.tsx' --include='*.jsx' . 2>/dev/null | sed -E 's/.*\.//';
             grep -rhoE "os\.environ(\.get)?[\[\(]['\"][A-Z0-9_]+" "${EXCL[@]}" --include='*.py' . 2>/dev/null | grep -oE '[A-Z0-9_]+$'; } | sort -u | tr '\n' ' ')"
echo "Usadas no código: ${USADAS:-(nenhuma)}"

# ---------------------------------------------------------------- IA, testes, docs
P="$(printf '%s\n' "$ARQS" | grep -E '(^|/)prompts/' | head -20)"
[ -n "$P" ] && { secao "Prompts"; printf '%s\n' "$P" | sed 's/^/- /'; }

secao "Testes e CI"
T="$(printf '%s\n' "$ARQS" | grep -E '(^|/)(test|tests|__tests__)/|\.(test|spec)\.[jt]sx?$|(^|/)test_.*\.py$')"
if [ -n "$T" ]; then
  printf '%s\n' "$T" | head -20 | sed 's/^/- /'
  N=$(printf '%s\n' "$T" | while read -r f; do [ -f "$f" ] && grep -cE "^\s*(it|test)\(|^\s*def test_" "$f"; done | awk '{s+=$1} END{print s+0}')
  echo "Casos de teste (aprox.): $N"
else
  echo "- nenhum teste encontrado"
fi
W="$(printf '%s\n' "$ARQS" | grep -E '^\.github/workflows/' )"
[ -n "$W" ] && printf '%s\n' "$W" | sed 's/^/- CI: /' || echo "- sem workflow de CI"

D="$(printf '%s\n' "$ARQS" | grep -E '^docs/.*\.md$|^[A-Z_]+\.md$')"
[ -n "$D" ] && { secao "Documentação"; printf '%s\n' "$D" | sed 's/^/- /'; }

SHOTS=$(find docs/screenshots -maxdepth 1 -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.webp' \) 2>/dev/null | wc -l | tr -d ' ')
echo "- prints em docs/screenshots: $SHOTS"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  secao "Git"
  echo "- branch: $(git branch --show-current 2>/dev/null)"
  git log --oneline -5 2>/dev/null | sed 's/^/- /'
fi
