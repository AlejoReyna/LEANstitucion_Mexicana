#!/usr/bin/env python3
"""Clasifica los transitorios de los decretos de reforma → data/processed/transitorios.json

Cada transitorio queda en una de cuatro clases:

  AGOTADO        Efecto instantáneo ya consumado: "entrará en vigor al día siguiente…",
                 "se derogan todas las disposiciones que se opongan…". Corrió una vez y ya.
  VENCIDO        Tiene un plazo o un evento con fecha y esa fecha ya pasó: "en un plazo de 180
                 días…", "por única ocasión, en el proceso electoral 2017-2018…". Si se cumplió o
                 no es otra pregunta; como instrucción, ya no tiene nada que ejecutar.
  VIGENTE        El plazo o la fecha de entrada en vigor todavía no llega a la fecha de corte.
  INDETERMINADO  Ninguna regla aplica. Puede ser un régimen permanente escondido en un
                 transitorio ("los derechos adquiridos se respetarán…"). Necesita revisión humana.

Código muerto = AGOTADO + VENCIDO (cota inferior). Si además todo lo INDETERMINADO estuviera
muerto, se obtiene la cota superior.

Uso:
    python3 scripts/transitorios.py [--muestra N]
"""
from __future__ import annotations

import argparse
import calendar
import collections
import random
import re

from comun import DATA_PROC, escribir_json, leer_json, palabras

CORTE = 20261007
MESES = {m: i for i, m in enumerate(
    "enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre".split(), 1)}
NUM = {"un": 1, "uno": 1, "una": 1, "dos": 2, "tres": 3, "cuatro": 4, "cinco": 5, "seis": 6, "siete": 7,
       "ocho": 8, "nueve": 9, "diez": 10, "once": 11, "doce": 12, "quince": 15, "dieciocho": 18,
       "veinte": 20, "treinta": 30, "cuarenta y cinco": 45, "sesenta": 60, "noventa": 90,
       "ciento veinte": 120, "ciento ochenta": 180, "trescientos sesenta y cinco": 365}

DECRETO = re.compile(r"^\s*DECRETO\b", re.M)
PUBLICADO = re.compile(r"Publicado en el Diario Oficial de la Federación el (\d{1,2}) de (\w+) de (\d{4})")
ENCABEZADO = re.compile(r"^\s*(?:art[íi]culos?\s+)?transitorios?\.?\s*$", re.M | re.I)
FIRMA = re.compile(
    r"^\s*(?:México,\s*D\.\s*F\.|Ciudad de México,\s*a|Sal[óo]n de Sesiones|SAL[ÓO]N DE SESIONES|Dado en"
    r"|En cumplimiento de lo dispuesto|Dip\.|Sen\.)"
    # pypdf a veces parte palabras ("Ciudad d e México", "Méxi co") y la firma queda a media línea
    r"|C\s*i\s*u\s*d\s*a\s*d\s+d\s*e\s+M\s*[ée]\s*x\s*i\s*c\s*o\s*,\s*a\s+\d{1,2}\s+de\s+\w+\s+de\s+\d{4}\.\s*-", re.M)
ORDINAL = (r"(?:[ÚU]NICO|PRIMERO|SEGUNDO|TERCERO|CUARTO|QUINTO|SEXTO|S[ÉE]PTIMO|OCTAVO|NOVENO|D[ÉE]CIMO"
           r"(?:\s*(?:PRIMERO|SEGUNDO|TERCERO|CUARTO|QUINTO|SEXTO|S[ÉE]PTIMO|OCTAVO|NOVENO))?"
           r"|VIG[ÉE]SIMO(?:\s*(?:PRIMERO|SEGUNDO|TERCERO|CUARTO|QUINTO|SEXTO|S[ÉE]PTIMO|OCTAVO|NOVENO))?"
           r"|UND[ÉE]CIMO|DUOD[ÉE]CIMO)")
ITEM = re.compile(r"^\s*(?:ART[ÍI]CULO\s+)?(" + ORDINAL + r")\s*(?:\.\s*-|\.-|\.|-|–)\s*", re.M | re.I)

# Todas las reglas operan sobre el texto en minúsculas y SIN espacios: el PDF parte
# palabras ("v igor", "dispondrá n", "ar monizar") y así no importa dónde las partió.
NUMS = sorted({re.sub(r"\s+", "", k): v for k, v in NUM.items()}.items(), key=lambda kv: -len(kv[0]))
N = r"(\d+|" + "|".join(k for k, _ in NUMS) + r")"
U = r"(d[íi]as(?:naturales|hábiles|h[áa]biles)?|mes(?:es)?|a[ñn]os?)"
VIGOR = re.compile(r"entrar[áa]n?envigor")
VIGOR_INMEDIATO = re.compile(r"envigor(?:al|el|a partirdel)?d[íi]asiguiente|envigorelmismod[íi]a"
                             r"|envigor(?:apartirde|aldíade|eldíade|con)su(?:publicaci[óo]n|aprobaci[óo]n)")
DEROGATORIA = re.compile(r"sederogan?(?:todas)?(?:aquellas)?lasdisposiciones|quedanderogadas(?:todas)?lasdisposiciones"
                         r"|sederogantodas")
PLAZOS = [
    re.compile(r"(?:plazo|t[ée]rmino)(?:m[áa]ximo|nomayor(?:a|de)|improrrogable|perentorio)?(?:de|no(?:mayor|superior)(?:a|de))" + N + U),
    re.compile(r"dentrode(?:los)?" + N + U),
    re.compile(r"plazoque(?:no)?(?:exceder[áa]|ser[áa]mayor|podr[áa]exceder)(?:de|a)?" + N + U),
    re.compile(r"(?:amástardar|amas tardar)(?:dentrode|en)?(?:los)?" + N + U),
    re.compile(r"dispondr[áa]n?de" + N + U),
    re.compile(r"(?:alos|en)" + N + U + r"(?:siguientes|posteriores|contad)"),
]
AL_ANIO = re.compile(r"alaño(?:contado|siguiente|deentrada|desu)")
FECHA_TEXTO = re.compile(r"(\d{1,2})(?:o|º)?\.?de(" + "|".join(MESES) + r")(?:del?(?:año)?)?(\d{4})")
UNICA = re.compile(r"por[úu]nica(?:vez|ocasi[óo]n)|poresta(?:[úu]nica)?ocasi[óo]n")
TRANSICION = re.compile(r"continuar[áa]n?|concluir[áa]n?|entanto|hastaque|hastaen|seguir[áa]n?|permanecer[áa]n?")
EXTINTAS = re.compile(r"consejodelajudicatura|institutofederalelectoral|procuradur[íi]ageneraldelarep[úu]blica"
                      r"|asamblealegislativadeldistritofederal|departamentodeldistritofederal|institutofederaldeacceso"
                      r"|institutonacionaldetransparencia|institutofederaldetelecomunicaciones"
                      r"|comisi[óo]nfederaldecompetencia|institutonacionalparalaevaluaci[óo]n")
EVENTO_VIGOR = re.compile(r"alaentradaenvigordel(?:presente)?decreto|alaentradaenvigordeestedecreto")
CONDICION = re.compile(r"entanto|apartirde|hastaque|seguir[áa]|continuar[áa]|mientras|cuando")
PERMANENTE = re.compile(r"nosemodificar[áa]n|serespetar[áa]n|conservar[áa]n(?:sus)?derechos|deber[áa]ncontarcon"
                        r"|seentender[áa]nhechas")
ANIO = re.compile(r"(?<!\d)(19[2-9]\d|20[0-4]\d)(?!\d)")


def a_numero(s: str) -> int | None:
    return int(s) if s.isdigit() else dict(NUMS).get(s)


def sumar(fecha: int, n: int, unidad: str) -> int:
    a, m, d = fecha // 10000, (fecha // 100) % 100, fecha % 100
    if unidad.startswith("d"):
        import datetime as dt
        x = dt.date(a, m, d) + dt.timedelta(days=n)
        return x.year * 10000 + x.month * 100 + x.day
    meses = n if unidad.startswith("m") else 12 * n
    m0 = m - 1 + meses
    a, m = a + m0 // 12, m0 % 12 + 1
    d = min(d, calendar.monthrange(a, m)[1])
    return a * 10000 + m * 100 + d


def clasificar(t: str, pub: int) -> tuple[str, str, int | None]:
    """→ (clase, regla, fecha_límite AAAAMMDD o None)."""
    c = re.sub(r"\s+", "", t.lower())
    fechas = [int(a) * 10000 + MESES[m] * 100 + int(d) for d, m, a in FECHA_TEXTO.findall(c)
              if 1 <= int(d) <= 31]
    # Una fecha anterior a la publicación es una referencia ("según Decreto publicado el…"),
    # no un plazo. El kernel atrapó este bug: ver Transitorio.coherente.
    fechas = [x for x in fechas if x >= pub]
    plazos = []
    for rx in PLAZOS:
        for m in rx.finditer(c):
            n = a_numero(m.group(1))
            if n:
                plazos.append(sumar(pub, n, m.group(2)))
    if AL_ANIO.search(c):
        plazos.append(sumar(pub, 1, "años"))

    anios = [int(a) for a in ANIO.findall(c) if int(a) >= pub // 10000]  # mismo criterio: años previos = referencias
    if VIGOR.search(c) and len(c) < 500:
        if VIGOR_INMEDIATO.search(c) and not fechas and not plazos:
            return "AGOTADO", "vigor-inmediato", pub
        if fechas or plazos:
            lim = max(fechas + plazos)
            return ("AGOTADO" if lim <= CORTE else "VIGENTE"), "vigor-diferido", lim
        if not re.search(r"salvo|excepto|conexcepci[óo]n|enlost[ée]rminos|cuando", c):
            return "AGOTADO", "vigor-sin-fecha", pub
    if DEROGATORIA.search(c) and len(c) < 350:
        return "AGOTADO", "derogatoria", pub
    if plazos or fechas:
        lim = max(plazos + fechas)
        return ("VENCIDO" if lim <= CORTE else "VIGENTE"), ("plazo" if plazos else "fecha"), lim
    if UNICA.search(c) and anios and max(anios) < CORTE // 10000:
        return "VENCIDO", "unica-ocasion", max(anios) * 10000 + 1231
    if re.search(r"procesos?electoral", c) and anios and max(anios) < CORTE // 10000:
        return "VENCIDO", "proceso-electoral", max(anios) * 10000 + 1231
    if EXTINTAS.search(c) and TRANSICION.search(c):
        return "VENCIDO", "institucion-extinta", None
    if EVENTO_VIGOR.search(c) and not CONDICION.search(c) and pub < CORTE:
        return "VENCIDO", "evento-al-entrar-en-vigor", pub
    if anios and max(anios) < CORTE // 10000 - 1 and not CONDICION.search(c):
        return "VENCIDO", "anio-pasado", max(anios) * 10000 + 1231
    if PERMANENTE.search(c):
        return "VIGENTE", "regimen-permanente", None
    return "INDETERMINADO", "sin-regla", None


def separar(texto: str) -> list[dict]:
    marcas = list(DECRETO.finditer(texto))
    res = []
    for i, m in enumerate(marcas):
        bloque = texto[m.start(): marcas[i + 1].start() if i + 1 < len(marcas) else len(texto)]
        p = PUBLICADO.search(bloque)
        if not p or p.group(2).lower() not in MESES:
            continue
        pub = int(p.group(3)) * 10000 + MESES[p.group(2).lower()] * 100 + int(p.group(1))
        titulo = re.sub(r"\s+", " ", bloque[: p.start()]).strip()
        h = ENCABEZADO.search(bloque, p.end())
        if not h:
            res.append({"publicacion": pub, "titulo": titulo, "transitorios": []})
            continue
        cuerpo = bloque[h.end():]
        f = FIRMA.search(cuerpo)
        if f:
            cuerpo = cuerpo[: f.start()]
        items = list(ITEM.finditer(cuerpo))
        trans = []
        if not items:
            trans.append(("Único", cuerpo))
        for j, it in enumerate(items):
            fin = items[j + 1].start() if j + 1 < len(items) else len(cuerpo)
            trans.append((it.group(1).title(), cuerpo[it.end(): fin]))
        out = []
        for ordinal, t in trans:
            t = t.strip()
            if not t:
                continue
            clase, regla, lim = clasificar(t, pub)
            out.append({"ordinal": ordinal, "palabras": palabras(t), "clase": clase, "regla": regla,
                        "limite": lim, "texto": re.sub(r"\s+", " ", t)})
        res.append({"publicacion": pub, "titulo": titulo[:250], "transitorios": out})
    return res


def aplicar_revision(decretos: list[dict]) -> int:
    """Sobrescribe la clasificación automática con data/revision/transitorios_manual.json.
    La llave es "publicación/índice de decreto/índice de transitorio"."""
    ruta = DATA_PROC.parent / "revision" / "transitorios_manual.json"
    if not ruta.exists():
        return 0
    etiquetas = {e["id"]: e for e in leer_json(ruta)["etiquetas"]}
    n = 0
    for di, d in enumerate(decretos):
        for i, t in enumerate(d["transitorios"]):
            e = etiquetas.get(f"{d['publicacion']}/{di}/{i}")
            if not e:
                continue
            if not t["texto"].startswith(e["texto_inicio"][:40]):
                raise SystemExit(f"La etiqueta {e['id']} ya no coincide con el texto: ¿cambió el PDF?")
            t["clase"] = "VENCIDO" if e["clase"] == "GASTADO" else "VIGENTE"
            t["regla"] = "lectura-manual"
            t["limite"] = None
            t["dudoso"] = e["confianza"] != "alta"
            t["razon"] = e["razon"]
            n += 1
    return n


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--muestra", type=int, default=0, help="imprime N transitorios al azar por clase")
    args = ap.parse_args()

    decretos = separar((DATA_PROC / "decretos.txt").read_text(encoding="utf-8"))
    revisados = aplicar_revision(decretos)
    todos = [t for d in decretos for t in d["transitorios"]]
    por_clase = collections.Counter(t["clase"] for t in todos)
    pal = collections.Counter()
    for t in todos:
        pal[t["clase"]] += t["palabras"]
    total = sum(pal.values())
    resumen = {
        "decretos": len(decretos),
        "transitorios": len(todos),
        "por_clase": dict(por_clase),
        "palabras_por_clase": dict(pal),
        "palabras_total": total,
        "pct_gastado": round(100 * (pal["AGOTADO"] + pal["VENCIDO"]) / total, 2),
        "pct_muerto_min": round(100 * (pal["AGOTADO"] + pal["VENCIDO"]) / total, 2),
        "pct_muerto_max": round(100 * (total - pal["VIGENTE"]) / total, 2),
        "por_regla": dict(collections.Counter(t["regla"] for t in todos)),
        "revisados_a_mano": revisados,
    }
    escribir_json(DATA_PROC / "transitorios.json", {"resumen": resumen, "decretos": decretos})
    for k, v in resumen.items():
        print(f"{k:22} {v}")
    if args.muestra:
        random.seed(1917)
        for clase in ("AGOTADO", "VENCIDO", "VIGENTE", "INDETERMINADO"):
            print(f"\n===== {clase} =====")
            xs = [(d["publicacion"], t) for d in decretos for t in d["transitorios"] if t["clase"] == clase]
            for pub, t in random.sample(xs, min(args.muestra, len(xs))):
                print(f"[{pub} {t['ordinal']} · {t['regla']} · lim={t['limite']}] {t['texto'][:220]}")


if __name__ == "__main__":
    main()
