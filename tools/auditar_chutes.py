"""Compara indicios dos contadores por direcional e duracao, sem treinar."""
import csv
from collections import Counter, defaultdict
from pathlib import Path
import sys


def auditar(paths):
    groups = defaultdict(Counter)
    for path in paths:
        with path.open(encoding="utf-8-sig", newline="") as source:
            for r in csv.DictReader(source, delimiter=";"):
                direction = r.get("direcional_X") or "ND"
                duration = r.get("duracao_real_X") or "ND"
                group = groups[direction, duration]
                group["comandos"] += 1
                diff = int(r["alvo_fim"]) - int(r["alvo_inicio"])
                if diff not in (0,1) or r["indicio"]=="inconsistente":
                    group["revisar"] += 1
                    continue
                group["incrementos"] += diff
                group["gols"] += r["indicio"]=="possivel_gol"
                group["cantos"] += r["indicio"]=="possivel_escanteio"
                if r["indicio"]=="possivel_defesa_sem_rebote" and not diff:
                    group["defesa_sem_incremento"] += 1
    return groups


if __name__=="__main__":
    paths = [Path(x) for x in sys.argv[1:]] or sorted(Path("relatorios").glob("*_chutes.csv"))
    keys = ["comandos","incrementos","gols","cantos","defesa_sem_incremento","revisar"]
    writer = csv.writer(sys.stdout, delimiter=";")
    writer.writerow(["direcional","quadros_X"]+keys)
    for pair,group in sorted(auditar(paths).items()):
        writer.writerow([*pair, *(group[k] for k in keys)])
