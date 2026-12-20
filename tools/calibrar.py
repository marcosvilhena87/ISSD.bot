"""Gera uma tabela Lua de frequências por faixa de nota, sem dependências."""
import csv
from collections import Counter, defaultdict
from pathlib import Path
import sys

def calibrar(paths):
    bins = defaultdict(Counter)
    seen = set()
    for path in paths:
        with path.open(encoding="utf-8-sig", newline="") as f:
            for r in csv.DictReader(f, delimiter=";"):
                key = (path.name, int(r["quadro"]))
                if key in seen:
                    raise ValueError(f"Tentativa duplicada {key}")
                seen.add(key)
                label = r["confirmado"].strip().lower()
                if label == "ignorar":
                    continue
                if label not in ("gol", "escanteio", "defesa_sem_rebote", "outro"):
                    raise ValueError(f"Revise a coluna confirmado em {key}")
                grade = int(r["nota"])
                if not 0 <= grade <= 100:
                    raise ValueError(f"Nota inválida em {key}")
                bins[min(9, grade // 10)][label] += 1
    if not bins:
        raise ValueError("Nenhum chute confirmado")
    lines = ["return {"]
    for i, counts in sorted(bins.items()):
        lines.append("  [%d]={n=%d,gols=%d,cantos=%d,defesas=%d}," %
                     (i, sum(counts.values()), counts["gol"], counts["escanteio"], counts["defesa_sem_rebote"]))
    return "\n".join(lines + ["}", ""])

if __name__ == "__main__":
    paths = [Path(x) for x in sys.argv[1:]]
    if not paths:
        paths = sorted(Path("relatorios").glob("*_chutes.csv"))
    result = calibrar(paths)
    Path("src/modelo.lua").write_text(result, encoding="utf-8")
    print(result)
