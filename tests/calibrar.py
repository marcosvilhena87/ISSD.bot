"""Teste com dados sintéticos e arquivos separados por sessão."""
from pathlib import Path
import runpy
import tempfile

api = runpy.run_path("tools/calibrar.py")
with tempfile.TemporaryDirectory() as root:
    files = [Path(root)/f"{i}.csv" for i in range(4)]
    for path in files:
        with path.open("w") as f:
            print("quadro;distancia;angulo;cobertura;marcador;confirmado", file=f)
            for i in range(20):
                row = ("80;40;10;45;gol" if i%4==0 else "240;15;70;20;outro")
                print(f"{i};{row}", file=f)
    result = api["calibrar"](files[:3],files[3:])
    assert "n=60" in result
    try:
        api["calibrar"](files[:3],files[:1])
    except ValueError:
        pass
    else:
        raise AssertionError("Vazamento entre treino e validação")
