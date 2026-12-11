#!/usr/bin/env python3
"""Verifica que cada txt!"…" de Leanstitucion/Datos/Fragmentos.lean aparezca en el texto vigente.

La comparación ignora todo el espacio en blanco (el PDF parte palabras: "públi co").
Sale con código 1 si algún fragmento ya no está: señal de que una reforma lo cambió.

Uso:
    python3 scripts/verificar_fragmentos.py
"""
from __future__ import annotations

import re
import sys

from comun import DATA_PROC, RAIZ

LITERAL = re.compile(r'txt!"((?:[^"\\]|\\.)*)"')


def compacto(s: str) -> str:
    return re.sub(r"\s+", "", s)


def main() -> None:
    fuente = compacto((DATA_PROC / "cuerpo.txt").read_text(encoding="utf-8")
                      + (DATA_PROC / "decretos.txt").read_text(encoding="utf-8"))
    lean = (RAIZ / "Leanstitucion" / "Datos" / "Fragmentos.lean").read_text(encoding="utf-8")
    fallos = 0
    for m in LITERAL.finditer(lean):
        frag = m.group(1)
        ok = compacto(frag) in fuente
        fallos += not ok
        print(("✓" if ok else "✗"), frag[:70] + ("…" if len(frag) > 70 else ""))
    sys.exit(1 if fallos else 0)


if __name__ == "__main__":
    main()
