# IA generativa no produto

IA é recurso, não enfeite: entra quando economiza trabalho real do usuário (gerar plano de aula, sugerir cardápio, classificar gasto). Se uma regra fixa resolve, use a regra.

## Arquitetura padrão
```
prompts/<tarefa>.md        prompt versionado (fonte da verdade)
lib/ia/provedores.(ts|js)  lista de provedores e modelos, ordem de fallback
lib/ia/cliente.(ts|js)     chamada única: cache → limite → provedores → validação
lib/ia/mock.(ts|js)        respostas fixas para LLM_MOCK=1
```
- Chaves **só no servidor** (Route Handler / função serverless). O navegador chama a sua API, nunca o provedor.
- Uma única função `gerar({ tarefa, entrada })` usada por todo o app.

## Provedores e modelos
- Lista de provedores (ex.: Groq → Gemini → OpenRouter) e, em cada um, **lista** de modelos. Nunca fixar um único modelo: modelos são desativados sem aviso.
- Trocar automaticamente de provedor em: timeout, 429, 5xx, 404 de modelo, resposta inválida. Se o erro sugerir outro modelo, tentar o sugerido.
- Reconhecer chave colada na variável errada pelo prefixo (`gsk_` Groq, `AIza`/`AQ.` Gemini, `sk-or-v1-` OpenRouter).
- Registrar saúde do provedor (falhas recentes) e pular o que está caindo.
- `LLM_TIMEOUT_MS` (ex.: 90000); modelos de raciocínio com esforço `low` (`medium` só onde precisa de cálculo).

## Economia (obrigatório)
| Regra | Como |
|---|---|
| Modelo pequeno por padrão | modelo barato/rápido gera; modelo maior só **confere** |
| Cache | chave `sha256(tarefa + versão do prompt + modelo + entrada normalizada)`; tabela `cache_ia` ou KV; TTL por tarefa |
| Limitar saída | `max_tokens` por tarefa definido no frontmatter do prompt |
| Limitar entrada | enviar só os campos necessários; resumir histórico; cortar texto longo com aviso |
| Limite por usuário | `LIMITE_DIARIO` por usuário/dia → erro 429 em pt-BR ("Você chegou ao limite de hoje. Volta amanhã.") |
| Saída estruturada | pedir JSON; validar com Zod; 1 nova tentativa mandando o erro de validação; depois falhar claro |
| Demo sem custo | `LLM_MOCK=1` devolve respostas fixas e realistas de `mock` (testes e demo usam isso) |

## Validação por segunda fonte (quando existe resposta certa)
- Matemática: conferir com SymPy/cálculo determinístico (como no Proff).
- Números do próprio app (somas, parcelas): recalcular com `lib/domain`, nunca confiar no número da IA.
- Códigos oficiais (BNCC, CID, NCM): aceitar só os que existem na lista oficial guardada no projeto.
- Sem fonte determinística: 2º modelo diferente confere; divergência → marcar "revisar".

## Aviso ao usuário
Todo conteúdo gerado leva aviso visível, perto do conteúdo e no arquivo exportado:
> "Gerado com IA. Revise antes de usar."
Em saúde, nutrição ou finanças, acrescentar sempre (na tela e no arquivo exportado):
> "Não substitui orientação de profissional (médico, nutricionista, contador ou consultor financeiro)."

## Privacidade (LGPD) no envio à IA
- Nunca enviar o banco inteiro, nem dados de outros usuários.
- Remover/mascarar nome, CPF, e-mail, telefone e endereço antes de enviar quando não forem necessários.
- Logar **o que** foi enviado sem o conteúdo: tarefa, provedor, modelo, campos enviados, tamanho, hash, tempo, tokens. Nunca o texto do usuário.
- README e tela de privacidade dizem quais dados vão para quais provedores.

## Prompts versionados (`prompts/*.md`)
```markdown
---
tarefa: plano-de-aula
versao: 3
max_tokens: 1800
saida: json
---
# Papel
Você é ... (2–4 linhas)
# Regras
- Responda só JSON no formato abaixo.
- LaTeX entre $...$ com barra invertida dobrada no JSON.
# Formato
{ "titulo": "...", "etapas": [ ... ] }
# Exemplo
Entrada: ...
Saída: { ... }
```
- Curto, com 1–2 exemplos. Subir `versao` invalida o cache.
- Casos de teste em `prompts/exemplos/` (entrada + critérios da saída); teste com `LLM_MOCK=1` valida o parser e, opcionalmente, um teste manual com IA real.

## Checklist
- [ ] Chaves só no servidor; `.env.example` com nomes das chaves de todos os provedores.
- [ ] Fallback entre provedores e lista de modelos por provedor.
- [ ] Modelo pequeno gera; maior só confere.
- [ ] Cache, `max_tokens`, contexto mínimo, limite diário por usuário.
- [ ] Saída JSON validada; números recalculados no domínio.
- [ ] Segunda fonte quando existe resposta certa.
- [ ] Aviso "Gerado com IA. Revise antes de usar." + "Não substitui profissional" em saúde/finanças.
- [ ] `LLM_MOCK=1` funciona; testes e demo não gastam token.
- [ ] Log sem conteúdo pessoal; dados mínimos enviados.
