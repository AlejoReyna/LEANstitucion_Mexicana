#!/usr/bin/env python3
"""transitorios.json → Leanstitucion/Datos/Transitorios.lean (generado)."""
from __future__ import annotations

from comun import DATA_PROC, RAIZ, leer_json

DESTINO = RAIZ / "Leanstitucion" / "Datos" / "Transitorios.lean"
CLASE = {"AGOTADO": ".agotado", "VENCIDO": ".vencido", "VIGENTE": ".vigente", "INDETERMINADO": ".indeterminado"}


def f(n: int) -> str:
    return f"⟨{n}⟩"


def main() -> None:
    data = leer_json(DATA_PROC / "transitorios.json")
    celdas = []
    for d in data["decretos"]:
        for t in d["transitorios"]:
            lim = f"some {f(t['limite'])}" if t["limite"] else "none"
            dudoso = "true" if t.get("dudoso") else "false"
            celdas.append(f"⟨{f(d['publicacion'])}, {t['palabras']}, {CLASE[t['clase']]}, {lim}, {dudoso}⟩")
    out = ["-- ARCHIVO GENERADO por scripts/generar_lean_transitorios.py — no editar a mano.",
           "import Leanstitucion.Core.Transitorio", "", "namespace Leanstitucion.Datos", ""]
    nombres = []
    for i in range(0, len(celdas), 40):
        n = f"lote{i // 40}"
        nombres.append(n)
        out.append(f"def {n} : List Transitorio := [{', '.join(celdas[i:i + 40])}]")
    out += ["", f"/-- Los {len(celdas)} transitorios de decretos de reforma (DOF 1993→). -/",
            "def transitorios : List Transitorio :=", "  " + " ++ ".join(nombres), "",
            "end Leanstitucion.Datos"]
    DESTINO.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"Escrito {DESTINO.relative_to(RAIZ)} ({len(celdas)} transitorios)")


if __name__ == "__main__":
    main()
