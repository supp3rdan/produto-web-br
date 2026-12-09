# Testes de gatilho

`gatilhos.json`: 10 pedidos que devem disparar a skill e 10 parecidos que não devem.

Rodar (skill-creator, de uma pasta vazia com `.claude/`, fora de repositórios):
```bash
mkdir -p /tmp/gatilho/.claude && cd /tmp/gatilho
PYTHONPATH=<skill-creator> python3 -m scripts.run_eval --eval-set <skill>/evals/gatilhos.json \
  --skill-path <skill> --runs-per-query 2 --num-workers 5 --timeout 180
```

## Resultado em 09/12/2026 (Claude Code na nuvem)
| Rodada | Negativos certos | Positivos disparados |
|---|---|---|
| timeout 60 s | 10/10 | 2/10 (timeouts contados como "não disparou") |
| timeout 180 s, descrição atual | 10/10 | 4/10 (taxa 0,5) |
| timeout 180 s, descrição mais insistente | 10/10 | 4/10, outros pedidos (ruído) |
| manual, 1 sessão por vez (3 pedidos que falharam acima) | — | 3/3 dispararam na 1ª ação |

Conclusão: a descrição não dispara em pedidos avulsos. Os positivos que falharam no `run_eval` dispararam quando rodados um por vez: o teste automático com sessões em paralelo neste ambiente subestima o disparo. Rodar de novo numa máquina local antes de mexer na descrição.
