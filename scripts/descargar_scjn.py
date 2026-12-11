#!/usr/bin/env python3
"""Descarga la compilación cronológica de la CPEUM que publica la SCJN.

La SCJN (Centro de Documentación y Análisis, Archivos y Compilación de Leyes)
publica un PDF por artículo con el texto completo de cada versión: el "Texto
original" de 1917 y cada "Texto derivado de la reforma publicada en el D.O.F.".
Es lo más parecido a LeyChile que hay en México: no hay versiones fechadas del
documento completo, pero sí de cada artículo.

Uso:
    python3 scripts/descargar_scjn.py          # a data/raw/scjn/AAAA-MM-DD/

Deja un manifest.json con URL, tamaño y SHA-256 de cada PDF.
"""
from __future__ import annotations

import datetime as dt
import re
import sys
import time
import urllib.request

from comun import DATA_RAW, escribir_json, sha256

BASE = "https://www.scjn.gob.mx"
INDICE = BASE + "/constitucion-politica-de-los-estados-unidos-mexicanos"
AGENTE = "LEANstitucion-Mexicana/0.1 (+investigacion academica; texto de dominio publico)"


def leer(url: str, intentos: int = 3) -> bytes:
    for i in range(intentos):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": AGENTE})
            with urllib.request.urlopen(req, timeout=90) as r:
                return r.read()
        except Exception as e:  # noqa: BLE001 — reintentamos cualquier fallo de red
            print(f"  intento {i + 1} falló: {e}", file=sys.stderr)
            time.sleep(2 * (i + 1))
    raise SystemExit(f"No se pudo descargar {url}")


def main() -> None:
    carpeta = DATA_RAW / "scjn" / dt.date.today().isoformat()
    carpeta.mkdir(parents=True, exist_ok=True)

    indice = leer(INDICE).decode("utf-8", "replace")
    paginas = sorted(set(re.findall(r'href="(/constitucion-politica-de-los-estados-unidos-mexicanos/articulos/\d+)"', indice)))
    print(f"{len(paginas)} páginas de grupos de artículos")

    pdfs: dict[str, str] = {}
    for p in paginas:
        html = leer(BASE + p).decode("utf-8", "replace")
        for ruta in re.findall(r'href="(/sites/default/files/cpeum/documento/[^"]+\.pdf)"', html):
            nombre = ruta.rsplit("/", 1)[1]
            # CPEUM-094_2.pdf → clave CPEUM-094; si aparece dos veces, gana la última versión publicada.
            clave = re.sub(r"_\d+(?=\.pdf$)", "", nombre)[:-4]
            pdfs[clave] = ruta
        time.sleep(0.5)
    print(f"{len(pdfs)} PDFs de artículos")

    manifest = {"fecha_descarga": carpeta.name, "fuente": INDICE, "archivos": []}
    for clave in sorted(pdfs):
        url = BASE + pdfs[clave]
        destino = carpeta / f"{clave}.pdf"
        if not destino.exists():
            destino.write_bytes(leer(url))
            time.sleep(0.3)
        manifest["archivos"].append({"clave": clave, "url": url, "bytes": destino.stat().st_size, "sha256": sha256(destino)})
        print(f"  {clave}  {destino.stat().st_size:>8} B")
    escribir_json(carpeta / "manifest.json", manifest)
    print(f"Listo: {carpeta}")


if __name__ == "__main__":
    main()
