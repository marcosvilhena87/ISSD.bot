"""Calibra probabilidades com lances revisados, sem dependencias externas."""
import csv
import math
import sys
from pathlib import Path

LABELS = ("gol", "escanteio", "defesa_sem_rebote", "outro")


def features(r):
    # Mesma escala de src/xg.lua. Nenhum indicador posterior ao chute.
    d, a, g, m = [int(r[k]) for k in ("distancia", "angulo", "cobertura", "marcador")]
    if min(d, a, g, m) < 0 or a > 180 or g > 100:
        raise ValueError("Geometria inválida")
    # A origem ja e conhecida ao decidir o chute. Nao usar seu resultado.
    second = r.get("segunda_bola", "")
    if second not in ("", "0", "1"):
        raise ValueError("segunda_bola deve ser 0 ou 1")
    flag = int(second) if second else int(bool(r.get("segunda_bola_de")))
    return [1, min(d, 500)/250-1, min(a, 90)/45-1, g/50-1, min(m, 80)/40-1, flag]


def dados(paths):
    rows, seen = [], set()
    for path in paths:
        with path.open(encoding="utf-8-sig", newline="") as f:
            for r in csv.DictReader(f, delimiter=";"):
                key = path.name, int(r["quadro"])
                if key in seen:
                    raise ValueError(f"Tentativa duplicada {key}")
                seen.add(key)
                label = r["confirmado"].strip().lower()
                if label == "ignorar":
                    continue
                if label not in LABELS:
                    raise ValueError(f"Revise a coluna confirmado em {key}")
                rows.append((features(r), LABELS.index(label), path.name))
    return rows


def prever(w, x):
    scores = [sum(a*b for a,b in zip(v,x)) for v in w]
    top = max(scores)
    weights = [math.exp(z-top) for z in scores]
    total = sum(weights)
    return [z/total for z in weights]


def ajustar(rows):
    # Regressao logistica multinomial com regularizacao L2.
    w = [[0.0]*6 for _ in LABELS]
    for _ in range(300):
        grad = [[a*(0.5 if j==0 else 3.0) for j,a in enumerate(v)] for v in w]
        for x,y,_ in rows:
            for k,p in enumerate(prever(w,x)):
                for j,a in enumerate(x):
                    grad[k][j] += (p-(k==y))*a
        for k in range(4):
            for j in range(len(w[k])):
                w[k][j] -= 0.35*grad[k][j]/len(rows)
    return w


def calibrar(paths, validacao=()):
    rows = dados(paths)
    goals = sum(y==0 for _,y,_ in rows)
    if len(rows)<50 or min(goals,len(rows)-goals)<5 or len({s for _,_,s in rows})<3:
        raise ValueError("Exigidos 50 chutes revisados, 5 gols, 5 não gols e 3 sessões")
    w = ajustar(rows)
    if validacao:
        test = dados(validacao)
        if not test or {s for _,_,s in rows} & {s for _,_,s in test}:
            raise ValueError("Reserve outras sessões com chutes confirmados para validação")
        base = goals/len(rows)
        brier = sum((prever(w,x)[0]-(y==0))**2 for x,y,_ in test)/len(test)
        ref = sum((base-(y==0))**2 for _,y,_ in test)/len(test)
        print(f"Validação em {len(test)} chutes. Brier modelo {brier:.4f}, referência {ref:.4f}")
    lines = ["return {n=%d, pesos={" % len(rows)]
    for v in w:
        lines.append("  {"+",".join("%.12g" % a for a in v)+"},")
    return "\n".join(lines+["}}", ""])


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("treino", nargs="*", type=Path)
    parser.add_argument("--validar", nargs="+", type=Path, default=[])
    args = parser.parse_args()
    paths = args.treino or sorted(p for p in Path("relatorios").glob("*_chutes.csv")
                                  if p.name not in {v.name for v in args.validar})
    result = calibrar(paths, args.validar)
    Path("src/modelo.lua").write_text(result, encoding="utf-8")
    print(result)
