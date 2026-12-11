<div align="center">

# 🇲🇽 LEANstitución Mexicana

### La Constitución Política de los Estados Unidos Mexicanos, compilada.
### Con warnings.

[![Lean 4](https://img.shields.io/badge/Lean-4-blue?logo=lean)](https://lean-lang.org)
[![Mathlib](https://img.shields.io/badge/Mathlib-no-lightgrey)](#cómo-funciona)
[![sorry](https://img.shields.io/badge/sorry-0-brightgreen)](#cómo-funciona)
[![código muerto](https://img.shields.io/badge/código%20muerto-2.73%25-orange)](#el-número-código-muerto)
[![contradicciones](https://img.shields.io/badge/contradicciones%20demostradas-1-red)](#hallazgos)
[![texto](https://img.shields.io/badge/texto-DOF%2007--10--2026-green)](https://www.diputados.gob.mx/LeyesBiblio/pdf/CPEUM.pdf)
[![CI](https://github.com/AlejoReyna/LEANstitucion_Mexicana/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)

*416 páginas · 136 artículos · 1,661 unidades normativas · 220 fechas de reforma · 1 kernel que no negocia*

</div>

---

## ¿Qué es esto?

**LEANstitución Mexicana** es una formalización en [Lean 4](https://lean-lang.org) de la
CPEUM (texto vigente al **DOF 07-10-2026**), inspirada en
[chiLEAN](https://github.com/maria-rcks/chiLEAN) y *leanvidhan*.

La idea es tratar la Constitución como lo que, en la práctica, es: **un código fuente de
1917 con más de cien años de parches encima**, mantenido por cientos de contribuidores que
nunca corrieron los tests. Aquí nos encargamos de correrlos:

- 🪦 **Código muerto**: transitorios vencidos, fracciones "Se deroga." que siguen ocupando
  su lugar, párrafos que otra reforma ya dejó sin efecto.
- 💥 **Contradicciones**: textuales *y* lógicas, demostradas por el kernel de Lean, no por
  un ensayo de opinión.
- 🧟 **Punteros colgantes**: referencias a instituciones que ya no existen.
- 📜 **Historia**: cada unidad lleva sus fechas de reforma; la Constitución como `git log`.

El alcance es **sólo la Constitución**. No hay leyes secundarias, jurisprudencia ni
tratados. Un solo archivo fuente, lo más limpio posible.

> **Qué *no* es esto.** No es asesoría jurídica ni una tesis sobre cómo deben resolverse estas
> tensiones. Un teorema que dice "ninguna presidencia satisface el art. 94 y el art. 97 a la
> vez" es un hecho sobre el **texto**. Cómo lo aplica la Corte es otra historia (spoiler:
> *lex posterior*).

---

## Hallazgos

Cada hallazgo tiene su archivo en `Leanstitucion/Hallazgos/`. Están citados *verbatim*, y el
kernel comprueba la cita: lee la Constitución carácter por carácter.

### 💥 1. Art. 94 ⟂ Art. 97: la presidencia de la Corte dura 2 años. También 4.

| | Art. 94, párr. 3 | Art. 97 |
|---|---|---|
| **Texto** | "La presidencia de la Corte se renovará **cada dos años** de manera rotatoria en función del número de votos que obtenga cada candidatura en la elección respectiva" | "**Cada cuatro años**, el **Pleno elegirá** de entre sus miembros al Presidente … el cual no podrá ser reelecto para el período inmediato posterior." |
| **Última reforma** | DOF **02-06-2026** | ~1994. Nadie lo ha tocado desde entonces. |

Dos reformas judiciales (2024 y 2026) parcharon el 94. Ninguna hizo `grep "Presidente de la Suprema Corte"`.

```lean
theorem art94_art97_inconsistentes :
    ¬ ∃ p : Presidencia, Cumple art94 p ∧ Cumple art97 p := by
  intro ⟨p, ⟨hp94, _⟩, ⟨hp97, _⟩⟩
  have h : (2 : Nat) = 4 := hp94.symm.trans hp97
  exact absurd h (by decide)
```

Se reduce a `2 = 4`. El mecanismo también choca por separado (votación popular contra
elección interna del Pleno): hay un segundo teorema para quien quiera defender
"presidencias de duración flexible".

### 🧟 2. El Distrito Federal no murió: lo aliasaron

La reforma CDMX (DOF 29-01-2016) no reescribió las menciones al DF. Añadió el **Transitorio
Décimo Cuarto**: *"todas las referencias … al Distrito Federal, deberán entenderse hechas a la
Ciudad de México"*. En otras palabras:

```c
#define DISTRITO_FEDERAL CIUDAD_DE_MEXICO  /* TODO(2016): refactor */
```

Diez años después quedan **6 unidades vivas** que dicen "Distrito Federal" (arts. 26, 73 ×3,
79, 109). El alias las salva casi a todas. A una no:

> **Art. 73, fr. VIII, 2o.**: "El Jefe de Gobierno informará igualmente a la **Asamblea
> Legislativa del Distrito Federal**, al rendir la cuenta pública."

Con el alias se lee "Asamblea Legislativa de la Ciudad de México", y ese órgano **nunca
existió**: desde el 17-09-2018 se llama *Congreso de la Ciudad de México*. Es un puntero
colgante producido por el preprocesador.

```lean
theorem ALDF_puntero_colgante :
    existe .asambleaLegislativaDF corte = false ∧
    existe (aliasCDMX .asambleaLegislativaDF) corte = false := by decide
```

### 🏁 3. La condición de carrera de enero de 2016

El párrafo de la UMA (art. 26-B) se publicó el **27-01-2016** y escribe "Distrito Federal".
La reforma CDMX salió el **29-01-2016**. Fueron dos PRs mergeados con 48 horas de diferencia:
el primero nació hablando de una entidad a la que le quedaban dos días de vida.

### 🐛 4. Doce `(sic)`: WONTFIX oficial

La Cámara de Diputados conserva **12 erratas** marcadas con `(sic DOF …)`, la fecha en que
nacieron incluida. Tres vienen de fábrica (1917). Lo mejor de la colección:

| Art. | Errata | Abierta desde |
|---|---|---|
| 47 | "El Estado **del** (sic) Nayarit" | 1917 (109 años) |
| 72 | "discutido de nuevo por ésta**,,**" | 1917 |
| 123 | "**dosicentos** habitantes" | 1978 |
| 28 | "asociaciones … de **beneficiencia**" | 1993 |
| 90 | "**La** (sic) **leyes** determinarán" | 2007 |

### 🪦 5. El cementerio: 22 lápidas "Se deroga."

Derogar no borra: queda la lápida para no renumerar, porque las leyes secundarias citan
fracciones por número. Es la misma razón por la que un kernel no reutiliza números de syscall.
El **art. 27** es el panteón principal: X, XI, XII, XIII, XIV y XVI (≈10 % de sus unidades),
cortesía de la reforma agraria de 1992.

### ⚰️ 6. Los 19 transitorios de 1917 siguen impresos

"El Congreso de la Unión elegirá a los Magistrados de la Suprema Corte … en el mes de mayo"
(de 1917). "Queda suprimida la Secretaría de Justicia." Son **2,056 palabras** de
`setup.sh` que siguen en el repo un siglo después. Dato curioso: al Decimocuarto lo
*reformaron* en 1921. Hubo un hotfix a un script de migración que ya había corrido.

### 📈 7. Los datos de `git log`

- **Art. 73** (facultades del Congreso): **74 fechas de reforma distintas** y 103 unidades.
  Nunca deroga nada: agrega `XXIX-A`, `XXIX-B` … `XXIX-Z`. Es el *god object* de la CPEUM.
- **18 artículos intactos desde 1917**, entre ellos el **136**: "Esta Constitución no perderá
  su fuerza y vigor…". El único test que nunca ha fallado.
- **50.2 %** de las palabras del PDF oficial son *transitorios de decretos de reforma*. La
  mitad del documento es el changelog.

> Lista completa, incluidos los hallazgos pendientes de demostrar: [`docs/HALLAZGOS.md`](docs/HALLAZGOS.md).

---

## El número: código muerto

Medido en **palabras** sobre arts. 1–136 más los transitorios de 1917 (78,910 palabras). Las
anotaciones de reforma y los transitorios de decretos quedan fuera: son changelog, no código.

| Categoría | Unidades | Palabras | |
|---|---:|---:|---|
| Derogadas ("Se deroga.") | 22 | 67 | lápidas |
| Vencidas (transitorios 1917) | 19 | 2,056 | `setup.sh` de hace un siglo |
| Sombreadas (art. 97 presidencia) | 1 | 32 | `if (false)` |
| **Muerto estricto** | **42** | **2,155** | **2.73 %** |
| Zombis (citan DF/ALDF) | 6 | 731 | vivas, con un puntero roto dentro |
| **Muerto + zombis** | **48** | **2,886** | **3.65 %** |

El porcentaje no viene de un script de Python en el que haya que confiar: **lo calcula el kernel**
a partir de los metadatos de las 1,661 unidades.

```lean
theorem pct_muerto_estricto : puntosBasicos palabrasMuertas palabrasTotales = 273 := by
  decide +kernel
```

Si la próxima reforma mueve el número, `lake build` falla y alguien tiene que actualizar el
teorema. **El diff de la Constitución se vuelve un diff de teoremas.**

> ¿Por qué tan bajo? Porque la CPEUM sí se limpia: las reformas de 2024–2025 borraron de verdad
> las menciones a IFE, PGR, CJF, IFT, COFECE e INEE (el escáner encuentra 0). El código muerto mexicano no
> está en el texto vigente: está en el **50 % del PDF que son transitorios**. Esa es la v0.2.

---

## Cómo funciona

```
 Cámara de Diputados (PDF, dominio público)
        │  scripts/descargar_cpeum.py      → data/raw/AAAA-MM-DD/ + manifest con SHA-256
        ▼
 texto plano                              scripts/extraer_texto.py
        │  cuerpo.txt  |  decretos.txt
        ▼
 artículos → unidades + anotaciones DOF   scripts/segmentar.py      → constitucion.json
        │
        ├─ escáner de código muerto        scripts/escanear_codigo_muerto.py
        ├─ historial de reformas           scripts/historial_reformas.py
        ▼
 Leanstitucion/Datos/Unidades.lean        scripts/generar_lean.py   (generado)
 Leanstitucion/Datos/Fragmentos.lean      (curado, verificado por scripts/verificar_fragmentos.py)
        │
        ▼
 kernel de Lean 4 ── Hallazgos/*.lean, Metricas/*.lean ── ✓ / ✗
```

### Tres decisiones de diseño

**1. El texto entra al kernel como `List Nat`.** Los `String` de Lean están pensados para el
compilador, y pedirle al kernel que razone sobre `"…".toList` equivale a pedirle que
decodifique UTF-8 a mano. El elaborador `txt!"…"` convierte cada cita a puntos de código **en
tiempo de elaboración**, así que el kernel recibe una lista literal de números. A partir de
ahí, "el art. 97 dice *Cada cuatro años*" es una búsqueda de subsecuencia por recursión
estructural, que se resuelve con `decide`.

```lean
theorem art97_dice_cuatro_anios :
    art97_presidencia.dice (txt!"Cada cuatro años, el Pleno elegirá de entre sus miembros") = true := by
  decide
```

**2. Las fechas son `Nat` con forma `AAAAMMDD`.** Es feo, pero el kernel compara `Nat` con GMP,
así que *lex posterior* se demuestra en microsegundos.

**3. Hay dos capas: anclaje textual y modelo lógico.** Primero se demuestra que el texto
*dice* algo (búsqueda en `List Nat`). Después, sobre un modelo tipado de lo que dice
(`Regla := ⟨2, .rotacionPorVotacionPopular⟩`), se demuestra la inconsistencia. El paso
entre las dos capas, de "dice esto" a "significa esto", es la parte que hace un humano, y
queda escrito en el docstring para que se pueda discutir en un PR.

### Sin Mathlib

Sólo el núcleo de Lean 4: `decide`, `omega`, `simp`, `rfl`. Compila en segundos y no depende
de una biblioteca de 2 GB para probar que `2 ≠ 4`.

---

## Estructura

```
leanstitucion-mexicana/
├── README.md
├── lakefile.toml · lean-toolchain
├── Leanstitucion.lean                 # importa todo
├── Main.lean                          # `lake exe reporte`
├── Leanstitucion/
│   ├── Core/
│   │   ├── Fecha.lean                 # fechas DOF como Nat AAAAMMDD
│   │   ├── Texto.lean                 # txt!"…", contiene, ocurrencias
│   │   ├── Estructura.lean            # Unidad, Estado (vigente/derogada/vencida/sombreada/zombi)
│   │   ├── Instituciones.lean         # registro con nacimiento/defunción, alias DF→CDMX
│   │   └── Reforma.lean               # decretos como parches sobre versiones
│   ├── Datos/
│   │   ├── Fragmentos.lean            # citas verbatim curadas
│   │   └── Unidades.lean              # GENERADO: 1,661 unidades (palabras, estado)
│   ├── Hallazgos/
│   │   ├── PresidenciaSCJN.lean       # 94 ⟂ 97
│   │   ├── DistritoFederal.lean       # alias, puntero colgante, carrera de 2016
│   │   ├── Sic.lean                   # las 12 erratas
│   │   └── Derogados.lean             # el cementerio
│   └── Metricas/
│       └── CodigoMuerto.lean          # el porcentaje, calculado por el kernel
├── scripts/                           # pipeline en Python (sólo stdlib + pypdf)
├── data/
│   ├── raw/                           # (ignorado por git) PDFs descargados + manifest
│   └── processed/                     # JSON y TXT derivados, versionados
├── docs/HALLAZGOS.md                  # lista completa: demostrados y por investigar
└── .github/workflows/ci.yml
```

---

## Uso

```bash
# Lean (vía elan)
lake build                 # compila y verifica TODO; si un teorema falla, falla el build
lake exe reporte           # imprime el resumen

# Pipeline de datos (Python ≥ 3.10)
python3 -m pip install -r requirements.txt
python3 scripts/descargar_cpeum.py
python3 scripts/extraer_texto.py data/raw/<fecha>/CPEUM.pdf
python3 scripts/segmentar.py
python3 scripts/escanear_codigo_muerto.py
python3 scripts/historial_reformas.py
python3 scripts/generar_lean.py
python3 scripts/verificar_fragmentos.py
# o simplemente:
make datos && lake build
```

---

## Contribuir

Ver [`CONTRIBUTING.md`](CONTRIBUTING.md). En corto:

1. **Un hallazgo = un archivo** en `Hallazgos/`, con la cita verbatim en `Fragmentos.lean`, un teorema de
   anclaje textual y, si aplica, un teorema lógico.
2. **Cero `sorry`, cero `native_decide`, cero `axiom`.** Si el kernel no lo puede revisar, no es un
   hallazgo; es una opinión, y va a `docs/HALLAZGOS.md` en la sección *Por investigar*.
3. **Distingue "el texto dice" de "el texto significa".** El paso de uno a otro va en el docstring
   y se discute en el PR.
4. Humor sí, sarcasmo contra personas no. Nos reímos del texto, no de quien lo redactó.

---

## Licencia

Código: MIT. El texto de la Constitución es de dominio público (art. 14, fr. VII, Ley Federal
del Derecho de Autor). Las fuentes son la Cámara de Diputados, el DOF y la SCJN.

<div align="center">
<sub>"Esta Constitución no perderá su fuerza y vigor, aun cuando por alguna rebelión se interrumpa su observancia." (Art. 136)<br>
Tampoco la pierde por un <code>lake build</code> en rojo. Pero ayuda saberlo.</sub>
</div>
