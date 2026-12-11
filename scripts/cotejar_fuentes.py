#!/usr/bin/env python3
"""Coteja la última versión de cada artículo en la SCJN con el texto vigente de la Cámara.

Son dos fuentes oficiales independientes. Se comparan sin espacios y sin la
tipografía que cada una usa distinto ("Art. 1o.-" / "Artículo 1o.", "I.-" / "I.",
encabezados de Título y Capítulo). Lo que sobra después es una diferencia real
entre las fuentes, o un error de extracción nuestro.

Salida: data/processed/cotejo.json
"""
from __future__ import annotations

import difflib
import re

from comun import DATA_PROC, escribir_json, leer_json

ENCABEZADO = re.compile(r"^(?:T[íi]tulo|Cap[íi]tulo|Secci[óo]n)\s+\S+.*$", re.M | re.I)


def tipografia(s: str) -> str:
    s = ENCABEZADO.sub("", s)
    s = re.sub(r"^Art(?:ículo|\.)\s*(\S+?)\.?-?\s", r"Artículo \1. ", s.strip())
    s = re.sub(r"\.-", ".", s)                 # "I.-" → "I."
    s = s.replace("–", "-")
    return re.sub(r"\s+", "", s)


def main() -> None:
    historia = leer_json(DATA_PROC / "historia.json")["articulos"]
    camara = {str(a["numero"]): a for a in leer_json(DATA_PROC / "constitucion.json")["articulos"]}
    filas = []
    for k, a in camara.items():
        A = tipografia("\n".join(u["texto"] for u in a["unidades"]))
        B = tipografia(historia[k]["versiones"][-1]["texto"])
        sm = difflib.SequenceMatcher(None, A, B, autojunk=False)
        dif = [{"op": t, "camara": A[i1:i2], "scjn": B[j1:j2]}
               for t, i1, i2, j1, j2 in sm.get_opcodes() if t != "equal"]
        filas.append({"articulo": int(k), "identico": not dif, "similitud": round(sm.ratio(), 5),
                      "diferencias": dif[:20]})
    n = sum(f["identico"] for f in filas)
    escribir_json(DATA_PROC / "cotejo.json", {"identicos": n, "total": len(filas), "articulos": filas})
    print(f"{n}/{len(filas)} artículos idénticos entre SCJN y Cámara (sin tipografía)")
    for f in sorted(filas, key=lambda f: f["similitud"])[:15]:
        if not f["identico"]:
            d = f["diferencias"][0]
            print(f"  art. {f['articulo']:>3}  {f['similitud']:.4f}  {d['op']}: cámara={d['camara'][:50]!r} scjn={d['scjn'][:50]!r}")


if __name__ == "__main__":
    main()
