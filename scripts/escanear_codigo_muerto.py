#!/usr/bin/env python3
"""Escáner de "código muerto" de la CPEUM → data/processed/codigo_muerto.json

Categorías (de más a menos muerta):

  DEROGADA      "XIV. Se deroga." — el equivalente a `// TODO: remove` que nadie borra.
  VENCIDA       Transitorios de 1917: normas con fecha de caducidad ya cumplida.
  SOMBREADA     Unidad vigente en el texto pero desplazada por otra posterior que regula
                lo mismo de forma incompatible (ver docs/HALLAZGOS.md). Lista curada a mano.
  ZOMBI         Unidad viva que cita una institución extinta. Si un transitorio la
                "aliasa" (DF → CDMX), es ALIAS; si el alias apunta a algo que nunca
                existió, es puntero colgante.

Uso:
    python3 scripts/escanear_codigo_muerto.py
"""
from __future__ import annotations

import re

from comun import DATA_PROC, escribir_json, leer_json, palabras

# (patrón, institución, extinta desde AAAAMMDD, alias declarado por transitorio o None, ¿el alias existe?)
REGISTRO = [
    (r"Asamblea Legislativa del Distrito Federal", "Asamblea Legislativa del DF", 20180917,
     "Asamblea Legislativa de la Ciudad de México", False),
    (r"Gobierno del Distrito Federal", "Gobierno del DF", 20160130, "Gobierno de la Ciudad de México", True),
    (r"Distrito Federal", "Distrito Federal", 20160130, "Ciudad de México", True),
    (r"Instituto Federal Electoral", "IFE", 20140411, "Instituto Nacional Electoral", True),
    (r"Procuraduría General de la República", "PGR", 20181220, "Fiscalía General de la República", True),
    (r"Consejo de la Judicatura Federal", "CJF", 20250901, None, False),
    (r"Instituto Federal de Telecomunicaciones", "IFT", 20250101, None, False),
    (r"Comisión Federal de Competencia Económica", "COFECE", 20250101, None, False),
    (r"Instituto Nacional para la Evaluación de la Educación", "INEE", 20190516, None, False),
    (r"Secretaría de Justicia", "Secretaría de Justicia", 19170501, None, False),
]

# Unidades sombreadas: (artículo, prefijo del texto, artículo que la sombrea, razón).
SOMBREADAS = [
    (97, "Cada cuatro años, el Pleno elegirá", 94,
     "Art. 94 (ref. DOF 15-09-2024 y 02-06-2026): presidencia rotatoria cada dos años por votación popular"),
]


def main() -> None:
    c = leer_json(DATA_PROC / "constitucion.json")
    hallazgos = []
    tot = {"palabras_articulado": 0, "palabras_transitorios_1917": 0}
    muertas = {"DEROGADA": 0, "VENCIDA": 0, "SOMBREADA": 0, "ZOMBI": 0}

    for art in c["articulos"]:
        for i, u in enumerate(art["unidades"]):
            tot["palabras_articulado"] += u["palabras"]
            t = re.sub(r"\s+", " ", u["texto"])
            if u["derogada"]:
                muertas["DEROGADA"] += u["palabras"]
                hallazgos.append({"tipo": "DEROGADA", "articulo": art["numero"], "unidad": i, "texto": t[:80]})
                continue
            sombra = next((s for s in SOMBREADAS if s[0] == art["numero"] and t.startswith(s[1])), None)
            if sombra:
                muertas["SOMBREADA"] += u["palabras"]
                hallazgos.append({"tipo": "SOMBREADA", "articulo": art["numero"], "unidad": i,
                                  "sombreada_por": sombra[2], "razon": sombra[3], "texto": t[:160]})
                continue
            vistos, resto = [], t
            for pat, nombre, desde, alias, alias_existe in REGISTRO:
                if re.search(pat, resto):
                    vistos.append({"institucion": nombre, "extinta_desde": desde, "alias": alias,
                                   "puntero_colgante": alias is None or not alias_existe})
                    resto = re.sub(pat, "∅", resto)  # evita contar "DF" dentro de "Gobierno del DF"
            if vistos:
                muertas["ZOMBI"] += u["palabras"]
                hallazgos.append({"tipo": "ZOMBI", "articulo": art["numero"], "unidad": i,
                                  "referencias": vistos, "texto": t[:160]})
            for s in u["sic"]:
                hallazgos.append({"tipo": "SIC", "articulo": art["numero"], "unidad": i, "desde": s})

    for tr in c["transitorios_1917"]:
        p = sum(u["palabras"] for u in tr["unidades"])
        tot["palabras_transitorios_1917"] += p
        muertas["VENCIDA"] += p
        hallazgos.append({"tipo": "VENCIDA", "transitorio": tr["ordinal"], "palabras": p})

    total = tot["palabras_articulado"] + tot["palabras_transitorios_1917"]
    estricto = muertas["DEROGADA"] + muertas["VENCIDA"] + muertas["SOMBREADA"]
    resumen = {
        **tot,
        "palabras_total": total,
        "palabras_muertas": muertas,
        "pct_muerto_estricto": round(100 * estricto / total, 2),
        "pct_muerto_con_zombis": round(100 * (estricto + muertas["ZOMBI"]) / total, 2),
        "conteos": {k: sum(1 for h in hallazgos if h["tipo"] == k)
                    for k in ("DEROGADA", "VENCIDA", "SOMBREADA", "ZOMBI", "SIC")},
        "punteros_colgantes": sum(1 for h in hallazgos if h["tipo"] == "ZOMBI"
                                  for r in h["referencias"] if r["puntero_colgante"]),
    }
    escribir_json(DATA_PROC / "codigo_muerto.json", {"resumen": resumen, "hallazgos": hallazgos})
    for k, v in resumen.items():
        print(f"{k:28} {v}")


if __name__ == "__main__":
    main()
