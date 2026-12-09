# {{NOME_PROJETO}}

> {{DESCRICAO_1_LINHA}}

[![CI](https://github.com/{{USUARIO_GITHUB}}/{{REPO}}/actions/workflows/ci.yml/badge.svg)](https://github.com/{{USUARIO_GITHUB}}/{{REPO}}/actions/workflows/ci.yml)
![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue)

## O problema

{{PROBLEMA: 2–4 linhas. Quem sofre, em que situação, o que faz hoje e por que não funciona.}}

**Para quem:** {{PUBLICO}}
**O que resolve:** {{SOLUCAO_EM_1_FRASE}}

## Demonstração

**Acesse:** {{URL_DEMO}}
**Login de exemplo:** {{LOGIN_DEMO ou "não precisa de login"}} — dados fictícios.

| Tela inicial | {{NOME_TELA_2}} |
|---|---|
| ![Tela inicial](docs/screenshots/01-inicio.png) | ![{{NOME_TELA_2}}](docs/screenshots/02-principal.png) |

## Stack

| Camada | Tecnologia | Por quê |
|---|---|---|
| {{CAMADA}} | {{TECNOLOGIA}} | {{MOTIVO_CURTO}} |
| Deploy | {{Vercel / GitHub Pages}} | {{MOTIVO_CURTO}} |

## Como rodar (instalação)

**Demo local (1 minuto, sem contas nem chaves):**
```bash
{{COMANDOS_DEMO, ex.: npm ci && npm run demo}}
```
Abra {{URL_LOCAL}}.

**Completo:**
```bash
cp .env.example .env   # preencha as variáveis (ver docs/CONFIGURACAO.md)
{{COMANDOS_DEV}}
```

| Comando | O que faz |
|---|---|
| `{{npm run dev}}` | servidor local |
| `{{npm test}}` | testes |
| `{{npm run build}}` | build de produção |
| `bash scripts/check-projeto.sh` | verificação completa antes de publicar |

## Regras de negócio

- {{REGRA_1: ex. Valores em centavos; divisão distribui o centavo que sobra na 1ª parcela.}}
- {{REGRA_2: ex. Lançamento não se apaga: corrige-se com estorno, registrado na auditoria.}}
- {{REGRA_3}}

Detalhes: [docs/regras-de-negocio.md](docs/regras-de-negocio.md) (se houver).

## Testes

{{O que é testado: regras puras (dinheiro, datas, fuso), permissões/RLS, API. Quantidade e ferramenta.}}
```bash
{{npm test}}
```
A CI (GitHub Actions) roda tipos, testes e build a cada push e pull request.

## Limitações

- {{LIMITACAO_1: o que ainda não faz.}}
- {{LIMITACAO_2: dependência de serviço grátis, limites diários etc.}}
- {{Se houver IA: conteúdo gerado por IA deve ser revisado antes de usar.}}

## Privacidade

{{Quais dados guarda, onde (Supabase/aparelho), quais serviços externos recebem dados, como exportar e excluir. Remover a seção se não houver dado pessoal.}}

## Documentação

Índice de toda a documentação: [docs/INDICE.md](docs/INDICE.md).

## Autor

**Danrley Carvalho dos Santos** — licenciado em Computação, Itacoatiara-AM.
GitHub: [@supp3rdan](https://github.com/supp3rdan) · Contato: [ADICIONAR E-MAIL AQUI]

## Licença

[MIT](LICENSE)
