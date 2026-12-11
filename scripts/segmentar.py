#!/usr/bin/env python3
"""cuerpo.txt → constitucion.json: artículos, unidades (párrafos/fracciones) y metadatos.

Cada unidad conserva:
  * texto verbatim (lo que la Cámara publica, con sus "sic"),
  * anotaciones de reforma ("Párrafo reformado DOF ...") como fechas AAAAMMDD,
  * banderas: derogada, sic.

Uso:
    python3 scripts/segmentar.py
"""
from __future__ import annotations

import re

from comun import (
    ANOTACION, DATA_PROC, ENCABEZADO_ARTICULO, FECHA, SIC, escribir_json, fecha_nat, palabras,
)

DEROGADA = re.compile(r"^\s*(?:[IVXLC]+(?:-[A-Z])?\.|[a-z]\)|[A-Z]\.|Párrafo \w+\.|\d+[oa]?\.)?\s*\(?Se deroga", re.I)
TRANSITORIO_1917 = re.compile(r"^\s*Artículo\s+(Primero|Segundo|Tercero|Cuarto|Quinto|Sexto|Séptimo|Octavo|Noveno|"
                              r"Décimo|Decimo\w*(?: \w+)?)\.", re.M)  # el PDF trae "Decimos exto"
CIERRE = re.compile(r"[.;:]\s*$")


def unidades(texto: str) -> list[dict]:
    """Parte un bloque en unidades. Una anotación de reforma cierra la unidad que la precede;
    una línea en blanco también, salvo que la unidad no termine en puntuación (salto de página)."""
    res: list[dict] = []
    actual: list[str] = []
    anot: list[str] = []

    def cerrar(forzar: bool) -> None:
        nonlocal actual, anot
        t = " ".join(l.strip() for l in actual).strip()
        if not t:
            actual, anot = [], []
            return
        if not forzar and not anot and not CIERRE.search(t):
            return  # probablemente un corte de página: seguimos acumulando
        fechas = sorted({fecha_nat(*m) for a in anot for m in FECHA.findall(a)})
        res.append({
            "texto": t,
            "anotaciones": anot,
            "fechas_reforma": fechas,
            "derogada": bool(DEROGADA.match(t)),
            "sic": [fecha_nat(*m) for m in SIC.findall(t)],
            "palabras": palabras(SIC.sub("", t)),
        })
        actual, anot = [], []

    for linea in texto.split("\n"):
        if ANOTACION.match(linea):
            anot.append(linea.strip())
            cerrar(True)
        elif not linea.strip():
            cerrar(False)
        else:
            actual.append(linea)
    cerrar(True)
    return res


def main() -> None:
    cuerpo = (DATA_PROC / "cuerpo.txt").read_text(encoding="utf-8")

    # Encabezados en orden estrictamente creciente 1..136: descarta falsos positivos
    # como "Artículo 27 de esta Constitución" al inicio de línea.
    encabezados, esperado = [], 1
    for m in ENCABEZADO_ARTICULO.finditer(cuerpo):
        if int(m.group(1)) == esperado:
            encabezados.append(m)
            esperado += 1
    if esperado != 137:
        raise SystemExit(f"Segmentación incompleta: llegué hasta el artículo {esperado - 1}")

    preambulo = cuerpo[: encabezados[0].start()]
    m_trans = re.compile(r"^\s*Artículos Transitorios\s*$", re.M | re.I).search(cuerpo, encabezados[-1].start())
    if not m_trans:
        raise SystemExit("No encontré el encabezado de los transitorios de 1917")
    fin_136 = m_trans.start()
    articulos = []
    for i, m in enumerate(encabezados):
        fin = encabezados[i + 1].start() if i + 1 < len(encabezados) else fin_136
        articulos.append({"numero": int(m.group(1)), "unidades": unidades(cuerpo[m.start():fin])})

    trans = cuerpo[fin_136:]
    marcas = list(TRANSITORIO_1917.finditer(trans))
    transitorios = []
    for i, m in enumerate(marcas):
        fin = marcas[i + 1].start() if i + 1 < len(marcas) else len(trans)
        bloque = trans[m.start():fin]
        # el último transitorio arrastra la lista de firmantes del Constituyente: la separamos
        firmas = bloque.find("Dada en el salón de sesiones")
        transitorios.append({
            "ordinal": m.group(1),
            "unidades": unidades(bloque if firmas < 0 else bloque[:firmas]),
        })

    escribir_json(DATA_PROC / "constitucion.json", {
        "preambulo_palabras": palabras(preambulo),
        "articulos": articulos,
        "transitorios_1917": transitorios,
    })
    n_u = sum(len(a["unidades"]) for a in articulos)
    print(f"{len(articulos)} artículos · {n_u} unidades · {len(transitorios)} transitorios de 1917")


if __name__ == "__main__":
    main()
