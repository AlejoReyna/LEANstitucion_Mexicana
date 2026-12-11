#!/usr/bin/env python3
"""Separa la compilación cronológica de la SCJN en versiones fechadas de cada artículo.

Entrada:  data/raw/scjn/<fecha>/CPEUM-*.pdf  (scripts/descargar_scjn.py)
Salida:   data/processed/historia.json

Cada PDF trae, una tras otra, todas las versiones de un artículo. La etiqueta de
cada versión ("Texto derivado de la reforma publicada en el D.O.F. 20 de agosto
de 1928") va en el margen izquierdo y el texto en la columna principal. Aquí se
separan por posición (x < 130 pt es margen; el encabezado y el pie de página
están en alturas fijas), no por expresiones regulares sobre texto ya mezclado.

De cada versión se guarda el texto normativo. Las notas editoriales de la SCJN
("(REFORMADO, D.O.F. …)", "N. DE E. …") se apartan en `notas`: no son texto de la
Constitución.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

from comun import DATA_PROC, DATA_RAW, escribir_json, sha256

MESES = {m: i + 1 for i, m in enumerate(
    "enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre".split())}

NOTA = re.compile(
    r"^\((?:REFORMAD|ADICIONAD|DEROGAD|RECORRID|F\.\s*DE\s*E|FE DE ERRATAS|ACLARACI|DEROGA|REUBICAD|N\. DE E)"
    r"[^)]*\)\s*$")
# Las mismas notas, pero a media línea (cuando el PDF las pegó al texto), y las del editor entre corchetes.
NOTA_EN_LINEA = re.compile(
    r"\[N\.\s*DE\s*E\.[^\]]*\]"
    r"|\((?:REFORMAD|ADICIONAD|DEROGAD|RECORRID|REPUBLICAD|ACLARAD|REUBICAD|F\.\s*DE\s*E\.|FE DE ERRATAS)"
    r"(?:[^()\[\]]|\[[^\]]*\])*\)")
FECHA = re.compile(r"(\d{1,2})\s*de\s*(" + "|".join(MESES) + r")\s*(?:de\s*)?(\d{4})", re.I)


def renglones(pdf: Path) -> list[tuple[str, float, str]]:
    """(tipo, y, texto) por renglón visual: 'M' margen (etiqueta) o 'C' cuerpo."""
    from pypdf import PdfReader

    out: list[tuple[str, float, str]] = []
    for page in PdfReader(pdf).pages:
        trozos: list[tuple[float, float, str]] = []

        def visitar(texto, cm, tm, _fd, _fs):  # noqa: ANN001
            if texto:
                trozos.append((tm[4] * cm[0] + cm[4], tm[5] * cm[3] + cm[5], texto))

        page.extract_text(visitor_text=visitar)
        filas: dict[tuple[str, int], list[tuple[float, str]]] = {}
        for x, y, t in trozos:
            if y > 680 or y < 60:  # encabezado corrido, número de página, pie con el correo del CDAACL
                # El cuerpo llega a y≈671 en todo el corpus. El pie de CPEUM-100 trae una frase
                # repetida en y≈688 y y≈700 que, con el umbral anterior en 700, se colaba en el
                # texto de cada versión y lo rompía a media frase.
                continue
            filas.setdefault(("M" if x < 130 else "C", round(y)), []).append((x, t))
        for (tipo, y), partes in sorted(filas.items(), key=lambda kv: (-kv[0][1], kv[0][0] != "M")):
            s = re.sub(r"\s+", " ", "".join(t for _, t in sorted(partes))).strip()
            if s:
                out.append((tipo, y, s))
    return out


def versiones(pdf: Path) -> list[dict]:
    vers: list[dict] = []
    actual: dict | None = None
    ultimo_y = None
    for tipo, y, s in renglones(pdf):
        if tipo == "M":
            if s.startswith("Texto"):
                actual = {"etiqueta": s, "renglones": [], "notas": []}
                vers.append(actual)
                ultimo_y = None
            elif actual is not None:
                actual["etiqueta"] += " " + s
            continue
        if actual is None:  # títulos y capítulos antes de la primera versión
            continue
        nuevo_parrafo = ultimo_y is not None and (ultimo_y - y) > 18
        actual["renglones"].append((nuevo_parrafo or ultimo_y is None, s))
        ultimo_y = y
    salida = []
    for v in vers:
        parrafos: list[str] = []
        en_nota = False
        for nuevo, s in v["renglones"]:
            if NOTA.match(s):
                v["notas"].append(s)
                en_nota = False
                continue
            if s.startswith("N. DE E.") or (en_nota and s.isupper()):
                v["notas"].append(s)
                en_nota = True
                continue
            en_nota = False
            for m in NOTA_EN_LINEA.finditer(s):
                v["notas"].append(m.group(0))
            s = re.sub(r"\s+", " ", NOTA_EN_LINEA.sub(" ", s)).strip()
            if not s:
                continue
            if nuevo or not parrafos:
                parrafos.append(s)
            else:
                parrafos[-1] += " " + s
        etiqueta = re.sub(r"\s+", " ", v["etiqueta"])
        f = FECHA.search(etiqueta)
        fecha = int(f.group(3)) * 10000 + MESES[f.group(2).lower()] * 100 + int(f.group(1)) if f else None
        tipo = ("original" if "original" in etiqueta else
                "fe de erratas" if "erratas" in etiqueta else
                "aclaración" if "aclaraci" in etiqueta else "reforma")
        # Segunda pasada sobre párrafos ya unidos: notas que el PDF partió en varios renglones.
        limpios = []
        for p in parrafos:
            for m in NOTA_EN_LINEA.finditer(p):
                v["notas"].append(m.group(0))
            p = re.sub(r"\s+", " ", NOTA_EN_LINEA.sub(" ", p)).strip()
            if p:
                limpios.append(p)
        salida.append({"tipo": tipo, "fecha": fecha, "etiqueta": etiqueta,
                       "texto": "\n".join(limpios), "notas": v["notas"]})
    return salida


def clave_articulo(nombre: str) -> str | None:
    m = re.fullmatch(r"CPEUM-(\d{3})(?:_\d+)?", nombre)
    if m:
        return str(int(m.group(1)))
    m = re.fullmatch(r"CPEUM-T(\d+)", nombre)
    return f"T{int(m.group(1))}" if m else None


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("carpeta", nargs="?", help="data/raw/scjn/<fecha> (por omisión, la más reciente)")
    args = ap.parse_args()
    carpeta = Path(args.carpeta) if args.carpeta else sorted((DATA_RAW / "scjn").iterdir())[-1]

    historia: dict[str, dict] = {}
    for pdf in sorted(carpeta.glob("CPEUM-*.pdf")):
        clave = clave_articulo(pdf.stem)
        if clave is None:
            continue  # transitorios sueltos de decretos (CPEUM-T-D …): no son artículos
        vs = versiones(pdf)
        historia[clave] = {"pdf": pdf.name, "sha256": sha256(pdf), "versiones": vs}
        sin_fecha = sum(v["fecha"] is None for v in vs)
        print(f"{clave:>4}  {len(vs):>3} versiones" + (f"  ({sin_fecha} sin fecha)" if sin_fecha else ""),
              file=sys.stderr)
    escribir_json(DATA_PROC / "historia.json", {"fuente": str(carpeta.relative_to(DATA_RAW.parent.parent)),
                                                "articulos": historia})
    n = sum(len(h["versiones"]) for h in historia.values())
    print(f"{len(historia)} artículos, {n} versiones → data/processed/historia.json")


if __name__ == "__main__":
    main()
