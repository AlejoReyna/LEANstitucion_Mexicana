"""Genera las imágenes del README (assets/*.svg) a partir de data/processed/.

    python3 scripts/readme_assets.py

Cada imagen sale en dos versiones, clara y oscura, para el <picture> del README.
Los números salen de los mismos JSON que alimentan a Lean; los teoremas de
Metricas/*.lean fallan si alguno de estos números deja de cuadrar.
"""
from __future__ import annotations

import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PROC = RAIZ / "data" / "processed"
ASSETS = RAIZ / "assets"

FUENTE = "ui-sans-serif, system-ui, -apple-system, 'Segoe UI', Helvetica, Arial, sans-serif"

TEMAS = {
    "light": {"texto": "#1f2328", "tenue": "#59636e", "borde": "#d1d9e0",
              "vigente": "#8c959f", "art": "#cf222e", "trans": "#e16f24", "acento": "#1a7f37"},
    "dark": {"texto": "#f0f6fc", "tenue": "#9198a1", "borde": "#3d444d",
             "vigente": "#656c76", "art": "#ff6a69", "trans": "#f0883e", "acento": "#3fb950"},
}

# Sexenios, por fecha de toma de posesión. Sólo agrupan decretos por fecha de publicación.
SEXENIOS = [
    (19881201, "Salinas", "1988–94"),
    (19941201, "Zedillo", "1994–2000"),
    (20001201, "Fox", "2000–06"),
    (20061201, "Calderón", "2006–12"),
    (20121201, "Peña Nieto", "2012–18"),
    (20181201, "López Obrador", "2018–24"),
    (20241001, "Sheinbaum", "2024–"),
]


def n(x: int) -> str:
    return f"{x:,}"


def pct(a: int, b: int) -> str:
    return f"{100 * a / b:.1f}%"


def datos() -> dict:
    cm = json.loads((PROC / "codigo_muerto.json").read_text(encoding="utf-8"))["resumen"]
    tr = json.loads((PROC / "transitorios.json").read_text(encoding="utf-8"))
    ts = [(d["publicacion"], t) for d in tr["decretos"] for t in d["transitorios"]]
    pubs = [d["publicacion"] for d in tr["decretos"]]
    muertas = sum(v for k, v in cm["palabras_muertas"].items() if k != "ZOMBI")
    gastado = lambda t: t["clase"] in ("AGOTADO", "VENCIDO")
    sex = []
    for k, (ini, nombre, anios) in enumerate(SEXENIOS):
        fin = SEXENIOS[k + 1][0] if k + 1 < len(SEXENIOS) else 99999999
        dentro = [t for p, t in ts if ini <= p < fin]
        sex.append({
            "nombre": nombre, "anios": anios,
            "gastado": sum(t["palabras"] for t in dentro if gastado(t)),
            "vigente": sum(t["palabras"] for t in dentro if not gastado(t)),
            "decretos": sum(ini <= p < fin for p in pubs),
        })
    plazos = [t for _, t in ts if t["clase"] == "VENCIDO" and t["regla"] == "plazo"]
    congreso = [t for t in plazos if "Congreso de la Unión" in " ".join(t["texto"].split())]
    return {
        "art_total": cm["palabras_total"],
        "art_muertas": muertas,
        "tr_total": sum(t["palabras"] for _, t in ts),
        "tr_gastado": sum(t["palabras"] for _, t in ts if gastado(t)),
        "tr_n": len(ts),
        "sic": cm["conteos"]["SIC"],
        "plazos_congreso": len(congreso),
        "sexenios": sex,
    }


def svg(ancho: int, alto: int, etiqueta: str, cuerpo: list[str]) -> str:
    return "\n".join([
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {ancho} {alto}" width="{ancho}" '
        f'height="{alto}" role="img" aria-label="{etiqueta}" font-family="{FUENTE}">',
        *cuerpo, "</svg>\n"])


def tiles(d: dict, c: dict) -> str:
    total = d["art_total"] + d["tr_total"]
    spent = d["art_muertas"] + d["tr_gastado"]
    fichas = [
        (pct(spent, total), "del texto está gastado:", "regula el pasado"),
        ("94 ⟂ 97", "una contradicción", "demostrada por el kernel"),
        (n(d["tr_n"]), "transitorios de reforma,", f"{pct(d['tr_gastado'], d['tr_total'])} gastados"),
        (str(d["sic"]), "erratas marcadas (sic)", "en el texto oficial"),
    ]
    out, w, gap = [], 200, 13
    for i, (num, l1, l2) in enumerate(fichas):
        x = i * (w + gap)
        out += [
            f'  <rect x="{x + .5}" y=".5" width="{w}" height="109" rx="10" fill="none" stroke="{c["borde"]}"/>',
            f'  <rect x="{x + 18}" y="16" width="22" height="3" rx="1.5" fill="{c["acento"]}"/>',
            f'  <text x="{x + 18}" y="54" font-size="32" font-weight="700" letter-spacing="-.6" fill="{c["texto"]}">{num}</text>',
            f'  <text x="{x + 18}" y="76" font-size="13" fill="{c["tenue"]}">{l1}</text>',
            f'  <text x="{x + 18}" y="93" font-size="13" fill="{c["tenue"]}">{l2}</text>',
        ]
    etiqueta = "; ".join(f"{a} {b} {c_}" for a, b, c_ in fichas)
    return svg(840, 110, etiqueta, out)


def barras(d: dict, c: dict) -> str:
    total = d["art_total"] + d["tr_total"]
    capas = [
        ("Artículos vigentes", d["art_total"] - d["art_muertas"], c["vigente"]),
        ("Artículos gastados", d["art_muertas"], c["art"]),
        ("Transitorios vigentes", d["tr_total"] - d["tr_gastado"], "url(#rayas)"),
        ("Transitorios gastados", d["tr_gastado"], c["trans"]),
    ]
    out = [
        f'  <defs><pattern id="rayas" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">'
        f'<rect width="6" height="6" fill="{c["vigente"]}"/><rect width="2.5" height="6" fill="{c["borde"]}"/></pattern>'
        f'<clipPath id="barra"><rect x="0" y="30" width="840" height="28" rx="5"/></clipPath></defs>',
        f'  <text x="0" y="16" font-size="15" font-weight="600" fill="{c["texto"]}">Las {n(total)} palabras de la CPEUM, por estado</text>',
        '  <g clip-path="url(#barra)">',
    ]
    x = 0.0
    for nombre, v, color in capas:
        w = 840 * v / total
        out.append(f'    <rect x="{x:.1f}" y="30" width="{max(w - 1.5, 0):.1f}" height="28" fill="{color}">'
                   f'<title>{nombre}: {n(v)} palabras ({pct(v, total)})</title></rect>')
        x += w
    out.append("  </g>")
    for i, (nombre, v, color) in enumerate(capas):
        lx = i * 210
        out += [
            f'  <rect x="{lx}" y="70" width="10" height="10" rx="2" fill="{color}"/>',
            f'  <text x="{lx + 16}" y="79" font-size="13" fill="{c["texto"]}">{nombre}</text>',
            f'  <text x="{lx + 16}" y="97" font-size="13" fill="{c["tenue"]}">{pct(v, total)} · {n(v)} palabras</text>',
        ]
    # Segunda gráfica: palabras de transitorios por sexenio en que se publicó el decreto.
    y0, alto_fila = 150, 28
    maximo = max(s["gastado"] + s["vigente"] for s in d["sexenios"])
    escala = 404 / maximo
    out.append(f'  <text x="0" y="{y0 - 12}" font-size="15" font-weight="600" fill="{c["texto"]}">'
               f'Transitorios de reforma, por el sexenio que los publicó</text>')
    for k, s in enumerate(d["sexenios"]):
        y = y0 + k * alto_fila
        wg, wv = s["gastado"] * escala, s["vigente"] * escala
        tot = s["gastado"] + s["vigente"]
        out += [
            f'  <text x="0" y="{y + 13}" font-size="13" fill="{c["texto"]}">{s["nombre"]}</text>',
            f'  <text x="96" y="{y + 13}" font-size="12" fill="{c["tenue"]}">{s["anios"]}</text>',
            f'  <rect x="176" y="{y + 1}" width="{max(wg, 1):.1f}" height="16" rx="3" fill="{c["trans"]}">'
            f'<title>{s["nombre"]}: {n(s["gastado"])} palabras gastadas</title></rect>',
            f'  <rect x="{176 + wg + 1.5:.1f}" y="{y + 1}" width="{max(wv, 1):.1f}" height="16" rx="3" fill="url(#rayas)">'
            f'<title>{s["nombre"]}: {n(s["vigente"])} palabras vigentes</title></rect>',
            f'  <text x="{176 + wg + wv + 10:.1f}" y="{y + 13}" font-size="12" fill="{c["tenue"]}">'
            f'{n(tot)} · {pct(s["gastado"], tot) if tot else "—"} gastado · {s["decretos"]} decretos</text>',
        ]
    ultimo = y0 + len(d["sexenios"]) * alto_fila
    out += [
        f'  <line x1="175.5" y1="{y0 - 4}" x2="175.5" y2="{ultimo - 6}" stroke="{c["borde"]}"/>',
        f'  <text x="0" y="{ultimo + 16}" font-size="12" fill="{c["tenue"]}">Fuente: CPEUM, Cámara de Diputados, '
        f'DOF 07-10-2026. El PDF trae los transitorios de reforma de 1993 en adelante.</text>',
    ]
    return svg(840, ultimo + 24, "Proporción de palabras gastadas de la CPEUM y palabras de transitorios de reforma por sexenio", out)


def main() -> None:
    d = datos()
    ASSETS.mkdir(exist_ok=True)
    for tema, c in TEMAS.items():
        (ASSETS / f"tiles-{tema}.svg").write_text(tiles(d, c), encoding="utf-8")
        (ASSETS / f"text-{tema}.svg").write_text(barras(d, c), encoding="utf-8")
    print(json.dumps({k: v for k, v in d.items() if k != "sexenios"}, ensure_ascii=False))
    for s in d["sexenios"]:
        print(s)


if __name__ == "__main__":
    main()
