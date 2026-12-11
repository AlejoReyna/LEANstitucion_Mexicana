#!/usr/bin/env python3
"""constitucion.json + codigo_muerto.json → Leanstitucion/Datos/Unidades.lean

Emite, por artículo, la lista de metadatos de sus unidades (palabras, estado). El kernel de
Lean recalcula a partir de ellos los totales y porcentajes de Metricas/CodigoMuerto.lean.
Si una reforma nueva cambia las cifras, `lake build` falla en los teoremas de métricas:
la actualización de la Constitución se vuelve un diff de teoremas. Eso es intencional.

Uso:
    python3 scripts/generar_lean.py
"""
from __future__ import annotations

from comun import DATA_PROC, RAIZ, leer_json

DESTINO = RAIZ / "Leanstitucion" / "Datos" / "Unidades.lean"


def main() -> None:
    c = leer_json(DATA_PROC / "constitucion.json")
    cm = leer_json(DATA_PROC / "codigo_muerto.json")
    marca = {}
    for h in cm["hallazgos"]:
        if h["tipo"] in ("SOMBREADA", "ZOMBI"):
            marca[(h["articulo"], h["unidad"])] = ".sombreada" if h["tipo"] == "SOMBREADA" else ".zombi"

    out = [
        "-- ARCHIVO GENERADO por scripts/generar_lean.py — no editar a mano.",
        f"-- Fuente: CPEUM, texto vigente, sha256 {leer_json(DATA_PROC / 'extraccion.json')['fuente_sha256']}",
        "import Leanstitucion.Core.Estructura",
        "",
        "namespace Leanstitucion.Datos",
        "",
    ]
    nombres = []
    for art in c["articulos"]:
        n = art["numero"]
        celdas = []
        for i, u in enumerate(art["unidades"]):
            est = ".derogada" if u["derogada"] else marca.get((n, i), ".vigente")
            celdas.append(f"⟨{u['palabras']}, {est}⟩")
        nombre = f"art{n}"
        nombres.append(nombre)
        out.append(f"def {nombre} : List MetaUnidad := [{', '.join(celdas)}]")
    out.append("")
    trans = [f"⟨{sum(u['palabras'] for u in t['unidades'])}, .vencida⟩" for t in c["transitorios_1917"]]
    out.append(f"def transitorios1917 : List MetaUnidad := [{', '.join(trans)}]")
    out.append("")
    out.append("/-- Los 136 artículos, en orden. -/")
    # en bloques de 17 para no forzar la profundidad del elaborador con una lista gigante
    bloques = [nombres[i:i + 17] for i in range(0, len(nombres), 17)]
    out.append("def articulos : List (List MetaUnidad) :=")
    out.append("  " + " ++\n  ".join("[" + ", ".join(b) + "]" for b in bloques))
    out.append("")
    out.append("end Leanstitucion.Datos")
    DESTINO.parent.mkdir(parents=True, exist_ok=True)
    DESTINO.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"Escrito {DESTINO.relative_to(RAIZ)} ({len(nombres)} artículos)")


if __name__ == "__main__":
    main()
