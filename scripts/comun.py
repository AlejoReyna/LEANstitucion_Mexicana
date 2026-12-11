"""Utilidades compartidas por los scripts de LEANstitución Mexicana.

Sólo biblioteca estándar. El texto de la CPEUM es de dominio público; aun así,
cada artefacto que producimos lleva el SHA-256 de su fuente para que cualquiera
pueda reproducir exactamente la misma corrida.
"""
from __future__ import annotations

import hashlib
import json
import re
import unicodedata
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DATA_RAW = RAIZ / "data" / "raw"
DATA_PROC = RAIZ / "data" / "processed"

# --- ruido de página que la Cámara de Diputados repite en cada hoja del PDF ---
RUIDO_PAGINA = re.compile(
    r"^\s*(?:"
    r"CONSTITUCIÓN POLÍTICA DE LOS ESTADOS UNIDOS MEXICANOS"
    r"|CÁMARA DE DIPUTADOS DEL H\. CONGRESO DE LA UNIÓN"
    r"|Secretaría General"
    r"|Secretaría de Servicios Parlamentarios"
    r"|Última Reforma DOF \d\d-\d\d-\d{4}"
    r"|\d+ de \d+"
    r")\s*$",
    re.M,
)

# "Párrafo reformado DOF 31-12-1994, 15-09-2024" y similares.
ANOTACION = re.compile(
    r"^\s*Reforma DOF \d\d-\d\d-\d{4}:[^\n]*$"  # "Reforma DOF 13-11-2007: Derogó del artículo..."
    r"|^\s*(?:Párrafo|Fracción|Inciso|Apartado|Artículo|Base|Numeral|Denominación|Fe de erratas|Último párrafo|Párrafos?)"
    r"[^\n]*?(?:reformad|adicionad|derogad|recorrid|original)[^\n]*?DOF[^\n]*$",
    re.M | re.I,
)

FECHA_DOF = re.compile(r"DOF\s+(\d\d)\s?-(\d\d)-(\d{4})")
# En "Párrafo reformado DOF 31-12-1994, 06-06-2019" sólo la primera fecha lleva "DOF".
FECHA = re.compile(r"\b(\d\d)\s?-(\d\d)-(\d{4})\b")
SIC = re.compile(r"\(sic(?:\s+DOF)?\s+(\d\d)\s?-(\d\d)-(\d{4})\)")
ENCABEZADO_ARTICULO = re.compile(r"^\s*Artículo\s+(\d+)\s*(?:o\.|º\.?|\.)-?\s", re.M)
INICIO_DECRETOS = "ARTÍCULOS TRANSITORIOS DE DECRETOS DE REFORMA"


def sha256(ruta: Path) -> str:
    h = hashlib.sha256()
    with ruta.open("rb") as f:
        for bloque in iter(lambda: f.read(1 << 16), b""):
            h.update(bloque)
    return h.hexdigest()


def normalizar(texto: str) -> str:
    """NFC + espacios colapsados. pypdf a veces parte palabras ('Federaci ón');
    eso NO se corrige aquí a ciegas: se registra en el reporte de ruido."""
    texto = unicodedata.normalize("NFC", texto)
    texto = texto.replace(" ", " ")
    return re.sub(r"[ \t]+", " ", texto)


def quitar_ruido(texto: str) -> str:
    return re.sub(r"\n{3,}", "\n\n", RUIDO_PAGINA.sub("", texto))


def fecha_nat(d: str, m: str, a: str) -> int:
    """Fecha codificada como AAAAMMDD: así la compara el kernel de Lean con aritmética de Nat."""
    return int(a) * 10000 + int(m) * 100 + int(d)


def palabras(texto: str) -> int:
    return len(re.findall(r"\w+", texto))


def escribir_json(ruta: Path, obj) -> None:
    ruta.parent.mkdir(parents=True, exist_ok=True)
    ruta.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def leer_json(ruta: Path):
    return json.loads(ruta.read_text(encoding="utf-8"))
