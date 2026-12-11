#!/usr/bin/env python3
"""PDF de la CPEUM → texto plano limpio, separado en dos capas.

  data/processed/cuerpo.txt     Preámbulo + arts. 1–136 + transitorios de 1917
  data/processed/decretos.txt   "Artículos transitorios de decretos de reforma"

Requiere: pip install pypdf

Uso:
    python3 scripts/extraer_texto.py data/raw/2026-12-11/CPEUM.pdf
"""
from __future__ import annotations

import argparse
import re
from pathlib import Path

from comun import DATA_PROC, INICIO_DECRETOS, escribir_json, normalizar, quitar_ruido, sha256

try:
    from pypdf import PdfReader
except ImportError:  # pragma: no cover
    raise SystemExit("Falta pypdf:  python3 -m pip install pypdf")

# pypdf rompe palabras con espacios espurios ("Federaci ón", "Ministr os").
# Sólo reparamos sufijos que no pueden ser palabra suelta en español
# ("ón", "ía", "ías"...); "él" queda fuera a propósito.
PARTIDA = re.compile(r"(\w) (ón|ones|ía|ías|ún|ás|és|ís|án|én|ín)\b")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("pdf")
    args = ap.parse_args()

    lector = PdfReader(args.pdf)
    crudo = "\n".join((p.extract_text() or "") for p in lector.pages)
    texto = quitar_ruido(normalizar(crudo))
    reparaciones = len(PARTIDA.findall(texto))
    texto = PARTIDA.sub(r"\1\2", texto)

    corte = texto.find(INICIO_DECRETOS)
    if corte < 0:
        raise SystemExit("No encontré la sección de transitorios de decretos de reforma.")
    cuerpo, decretos = texto[:corte], texto[corte:]

    m = re.search(r"Última reforma publicada DOF (\d\d-\d\d-\d{4})", crudo)
    DATA_PROC.mkdir(parents=True, exist_ok=True)
    (DATA_PROC / "cuerpo.txt").write_text(cuerpo, encoding="utf-8")
    (DATA_PROC / "decretos.txt").write_text(decretos, encoding="utf-8")
    escribir_json(
        DATA_PROC / "extraccion.json",
        {
            "fuente_sha256": sha256(Path(args.pdf)),
            "paginas": len(lector.pages),
            "ultima_reforma": m.group(1) if m else None,
            "caracteres_cuerpo": len(cuerpo),
            "caracteres_decretos": len(decretos),
            "palabras_partidas_reparadas": reparaciones,
        },
    )
    print(f"{len(lector.pages)} páginas · cuerpo {len(cuerpo):,} car. · decretos {len(decretos):,} car.")


if __name__ == "__main__":
    main()
