// scripts/prints.mjs — confere o celular (320 e 390 px) e tira os 2 prints reais do produto.
// Uso: node scripts/prints.mjs <url-base> [caminho-tela-1] [caminho-tela-2]
//   ex.: node scripts/prints.mjs http://localhost:3000 / /#/lancamentos
// Antes: produto rodando em modo demo (ex.: npm run demo). Sai com código 1 se achar problema.
// Opcional: PRINT_ACAO="Entrar com conta de demonstração" clica nesse botão antes da 2ª tela.
import { mkdirSync } from 'node:fs';
import { createRequire } from 'node:module';

// Playwright do projeto (devDependency) ou o global da máquina (NODE_PATH).
let chromium;
try { ({ chromium } = await import('playwright')); }
catch { ({ chromium } = createRequire(import.meta.url)('playwright')); }

const [base = 'http://localhost:3000', tela1 = '/', tela2 = tela1] = process.argv.slice(2);
const LARGURAS = [320, 390];
const ALVO_MIN = 44;
const problemas = [];

const navegador = await chromium.launch();
async function abrir(largura, caminho) {
  const pagina = await navegador.newPage({ viewport: { width: largura, height: 844 }, deviceScaleFactor: 2 });
  const erros = [];
  pagina.on('pageerror', (e) => erros.push(e.message));
  await pagina.goto(new URL(caminho, base).href, { waitUntil: 'networkidle' });
  if (process.env.PRINT_ACAO && caminho === tela2) {
    const botao = pagina.getByRole('button', { name: process.env.PRINT_ACAO });
    if (await botao.count()) { await botao.first().click(); await pagina.waitForLoadState('networkidle'); }
  }
  return { pagina, erros };
}

async function conferir(pagina, largura, caminho, erros) {
  const r = await pagina.evaluate((min) => {
    const larguraDoc = document.documentElement.scrollWidth;
    const pequenos = [...document.querySelectorAll('a[href], button, input:not([type=hidden]), select, textarea, [role=button], [tabindex]:not([tabindex="-1"])')]
      .filter((e) => { const b = e.getBoundingClientRect(); return b.width > 0 && b.height > 0 && getComputedStyle(e).visibility !== 'hidden'; })
      .filter((e) => { const b = e.getBoundingClientRect(); return b.width < min || b.height < min; })
      .filter((e) => !(e.tagName === 'A' && getComputedStyle(e).display === 'inline' && e.closest('p, li')))  // link dentro de texto corrido
      .slice(0, 8)
      .map((e) => { const b = e.getBoundingClientRect(); return `${e.tagName.toLowerCase()} "${(e.textContent || e.getAttribute('aria-label') || '').trim().slice(0, 30)}" ${Math.round(b.width)}×${Math.round(b.height)}`; });
    const semRotulo = [...document.querySelectorAll('input:not([type=hidden]):not([type=submit]), select, textarea')]
      .filter((e) => !(e.labels && e.labels.length) && !e.getAttribute('aria-label')).length;
    return { larguraDoc, janela: innerWidth, pequenos, semRotulo, lang: document.documentElement.lang };
  }, ALVO_MIN);
  const onde = `${largura}px ${caminho}`;
  if (r.larguraDoc > r.janela) problemas.push(`${onde}: rolagem lateral (${r.larguraDoc}px > ${r.janela}px)`);
  for (const p of r.pequenos) problemas.push(`${onde}: alvo menor que ${ALVO_MIN}px → ${p}`);
  if (r.semRotulo) problemas.push(`${onde}: ${r.semRotulo} campo(s) sem <label>`);
  if (!/^pt/i.test(r.lang)) problemas.push(`${onde}: <html lang> não é pt-BR ("${r.lang}")`);
  for (const e of erros) problemas.push(`${onde}: erro de JavaScript → ${e}`);
}

mkdirSync('docs/screenshots', { recursive: true });
for (const [i, caminho] of [tela1, tela2].entries()) {
  for (const largura of LARGURAS) {
    const { pagina, erros } = await abrir(largura, caminho);
    await conferir(pagina, largura, caminho, erros);
    if (largura === 390) {
      const arquivo = `docs/screenshots/0${i + 1}-${i === 0 ? 'inicio' : 'principal'}.png`;
      await pagina.screenshot({ path: arquivo });
      console.log(`print: ${arquivo}`);
    }
    await pagina.close();
  }
}
await navegador.close();

const unicos = [...new Set(problemas)];
if (unicos.length) {
  console.log(`\n${unicos.length} problema(s) no celular:`);
  for (const p of unicos) console.log(`  ✘ ${p}`);
  process.exit(1);
}
console.log('\nCelular OK em 320 e 390 px. Olhe os prints antes de entregar (texto cortado, tela de erro).');
