#!/usr/bin/env python3
"""Descarga el texto vigente de la CPEUM y los índices de reformas.

Fuentes oficiales (dominio público):
  * Cámara de Diputados, LeyesBiblio: PDF vigente y versión DOC.
  * Índice cronológico de reformas y reformas por artículo (HTML).

Uso:
    python3 scripts/descargar_cpeum.py            # descarga a data/raw/AAAA-MM-DD/
    python3 scripts/descargar_cpeum.py --solo-pdf

Cada corrida deja un manifest.json con URL, fecha, tamaño y SHA-256. Si el
SHA-256 del PDF no cambió respecto a la corrida anterior, no hay reforma nueva.
"""
from __future__ import annotations

import argparse
import datetime as dt
import sys
import time
import urllib.request

from comun import DATA_RAW, escribir_json, sha256

FUENTES = {
    "CPEUM.pdf": "https://www.diputados.gob.mx/LeyesBiblio/pdf/CPEUM.pdf",
    "CPEUM.doc": "https://www.diputados.gob.mx/LeyesBiblio/doc/CPEUM.doc",
    "reformas_cronologico.htm": "https://www.diputados.gob.mx/LeyesBiblio/ref/cpeum_crono.htm",
    "reformas_por_articulo.htm": "https://www.diputados.gob.mx/LeyesBiblio/ref/cpeum_art.htm",
}

AGENTE = "LEANstitucion-Mexicana/0.1 (+investigacion academica; texto de dominio publico)"


# Código de salida cuando el servidor no responde (EX_TEMPFAIL de sysexits.h):
# el CI lo distingue de un fallo real y sólo emite una advertencia.
SIN_RED = 75


def bajar(url: str, destino, intentos: int = 4) -> None:
    for i in range(intentos):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": AGENTE})
            with urllib.request.urlopen(req, timeout=60) as r, destino.open("wb") as f:
                f.write(r.read())
            return
        except Exception as e:  # noqa: BLE001 — reintentamos cualquier fallo de red
            print(f"  intento {i + 1} falló: {e}", file=sys.stderr)
            time.sleep(10 * (i + 1))
    print(f"No se pudo descargar {url}", file=sys.stderr)
    sys.exit(SIN_RED)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--solo-pdf", action="store_true")
    args = ap.parse_args()

    hoy = dt.date.today().isoformat()
    carpeta = DATA_RAW / hoy
    carpeta.mkdir(parents=True, exist_ok=True)

    manifest = {"fecha_descarga": hoy, "archivos": []}
    for nombre, url in FUENTES.items():
        if args.solo_pdf and nombre != "CPEUM.pdf":
            continue
        destino = carpeta / nombre
        print(f"→ {url}")
        bajar(url, destino)
        manifest["archivos"].append(
            {"nombre": nombre, "url": url, "bytes": destino.stat().st_size, "sha256": sha256(destino)}
        )
    escribir_json(carpeta / "manifest.json", manifest)
    print(f"Listo: {carpeta}")


if __name__ == "__main__":
    main()
