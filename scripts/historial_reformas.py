#!/usr/bin/env python3
"""Historial de reformas → data/processed/reformas.json

Dos fuentes complementarias:

  1. Las anotaciones al pie de cada párrafo del texto vigente ("Párrafo reformado DOF ...").
     Cubren 1917→hoy pero sólo dicen *cuándo* cambió cada unidad, no *qué decía antes*.
  2. La sección "Artículos transitorios de decretos de reforma" del mismo PDF
     (sólo desde el 3-sep-1993): título del decreto, fecha y transitorios.

Para reconstruir el texto *anterior* de cada versión (el verdadero `git log -p`) hace
falta una tercera fuente: los decretos originales del DOF o el "Sumario de reformas"
de la Cámara (data/raw/*/reformas_cronologico.htm) y el Semanario Judicial de la SCJN.
Este script deja preparada la estructura `versiones` para ese paso.

Uso:
    python3 scripts/historial_reformas.py
"""
from __future__ import annotations

import collections
import re

from comun import DATA_PROC, escribir_json, fecha_nat, leer_json

MESES = {m: i for i, m in enumerate(
    "enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre".split(), 1)}
PUBLICADO = re.compile(r"Publicado en el Diario Oficial de la Federación el (\d{1,2}) de (\w+) de (\d{4})")
DECRETO = re.compile(r"^\s*DECRETO\s+(?:por el que|mediante el cual)\s+(.+?)(?=\n\s*\n)", re.M | re.S)
ARTS = re.compile(r"\b(\d{1,3})(?:o|º)?\b")


def decretos(texto: str) -> list[dict]:
    res = []
    for m in DECRETO.finditer(texto):
        titulo = re.sub(r"\s+", " ", m.group(1)).strip()
        p = PUBLICADO.search(texto, m.end(), m.end() + 600)
        if not p:
            continue
        d, mes, a = p.groups()
        mes_n = MESES.get(mes.lower())
        if not mes_n:
            continue
        cuerpo_titulo = titulo.split("Constitución Política")[0]
        arts = sorted({int(x) for x in ARTS.findall(cuerpo_titulo) if 1 <= int(x) <= 136})
        res.append({"fecha": int(a) * 10000 + mes_n * 100 + int(d), "titulo": titulo[:300], "articulos": arts})
    return res


def main() -> None:
    c = leer_json(DATA_PROC / "constitucion.json")
    decs = decretos((DATA_PROC / "decretos.txt").read_text(encoding="utf-8"))

    por_articulo = {}
    fechas_globales = set()
    for art in c["articulos"]:
        fs = sorted({f for u in art["unidades"] for f in u["fechas_reforma"]})
        fechas_globales.update(fs)
        por_articulo[art["numero"]] = fs
    por_anio = collections.Counter(f // 10000 for f in fechas_globales)

    # "Condiciones de carrera": unidades que mencionan al Distrito Federal y cuya última
    # modificación es cercana a la reforma CDMX (DOF 29-01-2016).
    cdmx = fecha_nat("29", "01", "2016")
    carreras = []
    for art in c["articulos"]:
        for u in art["unidades"]:
            if "Distrito Federal" in u["texto"] and u["fechas_reforma"]:
                ultima = max(u["fechas_reforma"])
                carreras.append({"articulo": art["numero"], "ultima_reforma": ultima,
                                 "antes_de_cdmx": ultima < cdmx, "texto": u["texto"][:100]})

    nunca = [n for n, fs in por_articulo.items() if not fs or fs == [19170205]]
    top = sorted(por_articulo.items(), key=lambda kv: -len(kv[1]))[:15]
    escribir_json(DATA_PROC / "reformas.json", {
        "decretos_desde_1993": decs,
        "fechas_de_reforma_distintas": len(fechas_globales),
        "por_anio": dict(sorted(por_anio.items())),
        "por_articulo": {str(k): v for k, v in por_articulo.items()},
        "mas_reformados": [{"articulo": n, "reformas": len(fs)} for n, fs in top],
        "nunca_reformados": nunca,
        "carreras_distrito_federal": carreras,
        "versiones": [],  # TODO: reconstrucción texto-a-texto con decretos del DOF
    })
    print(f"{len(decs)} decretos (1993→) · {len(fechas_globales)} fechas DOF distintas en anotaciones")
    print("más reformados:", ", ".join(f"{n}({len(fs)})" for n, fs in top[:8]))
    print("intactos desde 1917:", nunca)
    for r in carreras:
        print("DF:", r["articulo"], r["ultima_reforma"], "antes de CDMX" if r["antes_de_cdmx"] else "¡DESPUÉS de CDMX!")


if __name__ == "__main__":
    main()
