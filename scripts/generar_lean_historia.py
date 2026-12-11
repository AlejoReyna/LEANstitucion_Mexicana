#!/usr/bin/env python3
"""Convierte data/processed/historia.json en Lean: una lista de ediciones por reforma.

    python3 scripts/generar_lean_historia.py

Para cada artículo:
  * el texto original de 1917 y la última versión de la SCJN, como números en base 256;
  * por cada reforma, las ediciones (posición, bytes que borra, bytes que inserta) que
    convierten la versión anterior en la siguiente, y la longitud resultante.

Antes de escribir nada, comprueba en Python que las ediciones reproducen cada versión.
Después el kernel lo vuelve a comprobar sin confiar en este script (`Historia.ok`).

Salida: Leanstitucion/Historia/Datos/A<clave>.lean, Leanstitucion/Historia/Indice.lean,
        data/processed/ediciones.json (resumen por artículo).
"""
from __future__ import annotations

import difflib
import re
import sys

from comun import DATA_PROC, RAIZ, escribir_json, leer_json

SALIDA = RAIZ / "Leanstitucion" / "Historia" / "Datos"
PARRAFO = re.compile(r"[^\n]*\n|[^\n]+$")
PALABRA = re.compile(r"\S+|\s+")

Edicion = tuple[int, int, bytes]  # (pos, borra, inserta), en bytes
PRIMO = (1 << 127) - 1           # el mismo que Leanstitucion.Historia.primo


def _ediciones_palabras(a: str, b: str, base: int) -> list[Edicion]:
    pa, pb = PALABRA.findall(a), PALABRA.findall(b)
    out: list[Edicion] = []
    sm = difflib.SequenceMatcher(None, pa, pb, autojunk=False)
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == "equal":
            continue
        pos = base + len("".join(pb[:j1]).encode())
        out.append((pos, len("".join(pa[i1:i2]).encode()), "".join(pb[j1:j2]).encode()))
    return out


def ediciones(a: str, b: str) -> list[Edicion]:
    """Ediciones de izquierda a derecha; cada `pos` se cuenta sobre el texto ya editado."""
    pa, pb = PARRAFO.findall(a), PARRAFO.findall(b)
    out: list[Edicion] = []
    sm = difflib.SequenceMatcher(None, pa, pb, autojunk=False)
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == "equal":
            continue
        base = len("".join(pb[:j1]).encode())
        out += _ediciones_palabras("".join(pa[i1:i2]), "".join(pb[j1:j2]), base)
    return out


def aplicar(t: bytes, eds: list[Edicion]) -> bytes:
    for pos, borra, ins in eds:
        t = t[:pos] + ins + t[pos + borra:]
    return t


# --- Simulación en Python de `Historia.Bytes.empalmar` y de la clasificación de mutantes.
# Un texto es (raw, len): raw son los bytes de n en little-endian sin ceros finales
# (la forma canónica de n) y len es el campo de longitud de Lean, que puede diferir
# de len(raw) tras un empalme que rebasa el texto. La resta de longitudes satura en
# 0, como en Nat. Esto permite fijar en cada archivo generado el teorema
# `<art>_clasificacion`, cuyos cinco números el kernel vuelve a comprobar.

BytesPy = tuple[bytes, int]        # (raw canónico de n, len)
EdicionPy = tuple[int, int, bytes]  # (pos, borra, inserta) — inserta con su longitud plena
ReformaPy = tuple[int, list[EdicionPy], int, int]  # fecha, ediciones, longitud, huella
MUTACIONES = ("desplazar", "omitir", "alterar", "borrarDeMas", "duplicar")


def bytes_py(b: bytes) -> BytesPy:
    return (b.rstrip(b"\x00"), len(b))


def empalmar_py(t: BytesPy, pos: int, borra: int, ins: bytes) -> BytesPy:
    raw, lon = t
    prefijo = raw[:pos] if pos <= len(raw) else raw + b"\x00" * (pos - len(raw))
    cola = raw[pos + borra:] if pos + borra < len(raw) else b""
    nuevo = (prefijo + ins + cola).rstrip(b"\x00")
    return (nuevo, max(lon - borra, 0) + len(ins))


def aplicar_reforma_py(t: BytesPy, eds: list[EdicionPy]) -> BytesPy:
    for pos, borra, ins in eds:
        t = empalmar_py(t, pos, borra, ins)
    return t


def huella_py(t: BytesPy) -> int:
    return int.from_bytes(t[0], "little") % PRIMO


def repetir_py(t: BytesPy, reformas: list[ReformaPy]) -> BytesPy | None:
    for _fecha, eds, lon, huella in reformas:
        t = aplicar_reforma_py(t, eds)
        if t[1] != lon or huella_py(t) != huella:
            return None
    return t


def mutar_py(eds: list[EdicionPy], mut: str) -> list[EdicionPy] | None:
    """La primera edición rota, igual que `Reforma.mutar` en Lean."""
    if not eds:
        return None
    (pos, borra, ins), resto = eds[0], eds[1:]
    if mut == "desplazar":
        primera = (pos + 1, borra, ins)
    elif mut == "omitir":
        return list(resto)
    elif mut == "alterar":
        ins2 = b" " if len(ins) == 0 else bytes([ins[0] ^ 1]) + ins[1:]
        primera = (pos, borra, ins2)
    elif mut == "borrarDeMas":
        primera = (pos, borra + 1, ins)
    else:  # duplicar
        return [eds[0], eds[0], *resto]
    return [primera, *resto]


def clasificacion_py(textos: list[bytes], reformas: list[tuple[int, list[Edicion], int, int]]) -> dict:
    """(total, rechazados, supervivientesEquivalentes, supervivientesNoEquivalentes, equivalentes)."""
    vigente = bytes_py(textos[-1])
    reformas_py: list[ReformaPy] = [
        (fecha, list(eds), lon, huella) for fecha, eds, lon, huella in reformas]
    conteo = {"total": 0, "rechazados": 0, "supervivientesEquivalentes": 0,
              "supervivientesNoEquivalentes": 0, "equivalentes": 0}
    t = bytes_py(textos[0])
    for k, reforma in enumerate(reformas_py):
        _fecha, eds, lon, huella = reforma
        aplicada = aplicar_reforma_py(t, eds)
        for mut in MUTACIONES:
            eds2 = mutar_py(eds, mut)
            if eds2 is None:
                continue
            eq = aplicar_reforma_py(t, eds2) == aplicada
            res = repetir_py(t, [(reforma[0], eds2, lon, huella), *reformas_py[k + 1:]])
            sup = res is not None and res == vigente
            conteo["total"] += 1
            conteo["rechazados"] += 0 if sup else 1
            conteo["supervivientesEquivalentes"] += 1 if sup and eq else 0
            conteo["supervivientesNoEquivalentes"] += 1 if sup and not eq else 0
            conteo["equivalentes"] += 1 if eq else 0
        t = aplicada
    return conteo


def lit(b: bytes) -> str:
    """Bytes → `⟨0x…, len⟩` (little-endian: el byte 0 es el dígito menos significativo)."""
    return f"⟨0x{int.from_bytes(b, 'little'):x}, {len(b)}⟩"


def nombre(clave: str) -> str:
    return f"a{int(clave):03d}" if clave.isdigit() else f"t{int(clave[1:]):02d}"


def main() -> None:
    historia = leer_json(DATA_PROC / "historia.json")["articulos"]
    SALIDA.mkdir(parents=True, exist_ok=True)
    resumen = {}
    for clave, art in sorted(historia.items(), key=lambda kv: (not kv[0].isdigit(), int(kv[0].lstrip("T")))):
        vs = art["versiones"]
        n = nombre(clave)
        textos = [v["texto"].encode() for v in vs]
        reformas = []
        for k in range(1, len(vs)):
            eds = ediciones(vs[k - 1]["texto"], vs[k]["texto"])
            if aplicar(textos[k - 1], eds) != textos[k]:
                raise SystemExit(f"art. {clave}: las ediciones no reproducen la versión {vs[k]['fecha']}")
            reformas.append((vs[k]["fecha"], eds, len(textos[k]), int.from_bytes(textos[k], "little") % PRIMO))
        conteo = clasificacion_py(textos, reformas)
        lineas = [
            "-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.",
            "import Leanstitucion.Historia.Mutacion",
            "",
            "set_option maxRecDepth 100000",
            "",
            "namespace Leanstitucion.Historia.Datos",
            "open Leanstitucion.Historia",
            "",
        ]
        for i, (fecha, eds, lon, huella) in enumerate(reformas, 1):
            cuerpo = ",\n    ".join(f"⟨{p}, {d}, {lit(ins)}⟩" for p, d, ins in eds)
            lineas.append(f"/-- DOF {fecha % 100:02d}-{fecha // 100 % 100:02d}-{fecha // 10000}: {len(eds)} ediciones. -/")
            lineas.append(f"def {n}_r{i:02d} : Reforma := ⟨{fecha}, [\n    {cuerpo}], {lon}, 0x{huella:x}⟩\n")
        lista = ", ".join(f"{n}_r{i:02d}" for i in range(1, len(reformas) + 1))
        etiqueta = f"art. {clave}" if clave.isdigit() else f"transitorio {clave[1:]} de 1917"
        lineas += [
            f"/-- Historia del {etiqueta}: {len(reformas)} reformas, {sum(len(r[1]) for r in reformas)} ediciones. -/",
            f"def {n} : Historia := ⟨\"{clave}\",\n  {lit(textos[0])},\n  [{lista}],\n  {lit(textos[-1])}⟩",
            "",
            f"/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/",
            f"theorem {n}_ok : {n}.ok = true := by decide +kernel",
            "",
            f"/-- Clasificación de mutantes de este artículo: {conteo['total']} mutantes, {conteo['rechazados']} rechazados,",
            f"{conteo['supervivientesEquivalentes']} sobrevivientes equivalentes y {conteo['supervivientesNoEquivalentes']} no equivalentes. -/",
            f"theorem {n}_clasificacion : {n}.clasificacion = "
            f"⟨{conteo['total']}, {conteo['rechazados']}, {conteo['supervivientesEquivalentes']}, "
            f"{conteo['supervivientesNoEquivalentes']}, {conteo['equivalentes']}⟩ := by decide +kernel",
            "",
            "end Leanstitucion.Historia.Datos",
            "",
        ]
        (SALIDA / f"{n.upper()}.lean").write_text("\n".join(lineas), encoding="utf-8")
        resumen[clave] = {"reformas": len(reformas), "ediciones": sum(len(r[1]) for r in reformas),
                          "bytes_original": len(textos[0]), "bytes_vigente": len(textos[-1]),
                          "mutantes": conteo}
        print(f"{clave:>4}: {len(reformas):>3} reformas, {resumen[clave]['ediciones']:>5} ediciones", file=sys.stderr)

    claves = sorted(resumen, key=lambda c: (not c.isdigit(), int(c.lstrip("T"))))
    indice = [
        "-- GENERADO por scripts/generar_lean_historia.py. No editar.",
        *[f"import Leanstitucion.Historia.Datos.{nombre(c).upper()}" for c in claves],
        "",
        "namespace Leanstitucion.Historia.Datos",
        "open Leanstitucion.Historia",
        "",
        "/-- Los 136 artículos y los 19 transitorios de 1917, con toda su historia. -/",
        "def todas : List Historia := [" + ", ".join(nombre(c) for c in claves) + "]",
        "",
        "end Leanstitucion.Historia.Datos",
        "",
    ]
    (RAIZ / "Leanstitucion" / "Historia" / "Indice.lean").write_text("\n".join(indice), encoding="utf-8")
    tot_r = sum(r["reformas"] for r in resumen.values())
    tot_e = sum(r["ediciones"] for r in resumen.values())
    tot_m = {k: sum(r["mutantes"][k] for r in resumen.values())
             for k in ("total", "rechazados", "supervivientesEquivalentes",
                       "supervivientesNoEquivalentes", "equivalentes")}
    escribir_json(DATA_PROC / "ediciones.json", {"articulos": len(resumen), "reformas": tot_r,
                                                 "ediciones": tot_e, "mutantes": tot_m, "por_articulo": resumen})
    print(f"{len(resumen)} historias, {tot_r} reformas, {tot_e} ediciones → {SALIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
