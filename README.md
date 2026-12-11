<div align="center">

<img src="assets/lean.png" alt="LEANstitución Mexicana" width="260">

# LEANstitución Mexicana

### La Constitución Política de los Estados Unidos Mexicanos, compilada.
### Con warnings.

[![Lean 4](https://img.shields.io/badge/Lean-4-blue?logo=lean)](https://lean-lang.org)
[![Mathlib](https://img.shields.io/badge/Mathlib-no-lightgrey)](#cómo-funciona)
[![sorry](https://img.shields.io/badge/sorry-0-brightgreen)](#cómo-funciona)
[![código muerto](https://img.shields.io/badge/texto%20gastado-30.8%25-orange)](#el-número-código-muerto)
[![contradicciones](https://img.shields.io/badge/contradicciones%20demostradas-1-red)](#hallazgos)
[![texto](https://img.shields.io/badge/texto-DOF%2007--10--2026-green)](https://www.diputados.gob.mx/LeyesBiblio/pdf/CPEUM.pdf)
[![CI](https://github.com/AlejoReyna/LEANstitucion_Mexicana/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)

*416 páginas · 136 artículos · 1,661 unidades · 602 transitorios de reforma · 220 fechas de reforma · 1 kernel que no negocia*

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
- **50.2 %** de las palabras del PDF oficial son *transitorios de decretos de reforma*: la
  mitad del documento es el changelog. Y de esos transitorios, el **73.9 %** ya está gastado
  (ver abajo).

> Lista completa, incluidos los hallazgos pendientes de demostrar: [`docs/HALLAZGOS.md`](docs/HALLAZGOS.md).

---

## El número: código muerto

### TL;DR: el **30.8 %** del texto de la CPEUM está gastado (banda de confianza: 29.3 %–35.2 %).

**Definición** (la misma de [chiLEAN](https://github.com/maria-rcks/chiLEAN)): una palabra está
*gastada* si regula algo que ya ocurrió. Eso incluye transitorios con el plazo vencido o el efecto
consumado, normas superadas por otra posterior y fracciones derogadas. No es un juicio de valor: un
transitorio que dice "entrará en vigor al día siguiente" hizo su trabajo y está gastado igual. Las
menciones a instituciones extintas (DF, ALDF) son **referencias rotas**, otra categoría, y no
entran en el porcentaje.

Medido en palabras sobre todo el texto normativo: arts. 1–136, los 19 transitorios de 1917 y los
**602 transitorios de los 159 decretos de reforma** que trae el PDF (DOF 1993→). Las anotaciones
"Párrafo reformado DOF…" quedan fuera, porque son changelog y no código.

| Capa | Palabras | Gastado | Banda |
|---|---:|---:|---|
| Articulado + transitorios 1917 | 78,910 | **2.73 %** | — |
| Transitorios de reforma | 51,315 | **73.88 %** | 70.17 %–85.12 % |
| **CPEUM completa** | **130,225** | **30.76 %** | **29.30 %–35.19 %** |

El articulado está bastante limpio. La mugre se acumula en los transitorios, que son scripts de
migración: corren una vez y luego se quedan impresos para siempre.

#### Articulado

| Categoría | Unidades | Palabras | |
|---|---:|---:|---|
| Derogadas ("Se deroga.") | 22 | 67 | lápidas |
| Vencidas (transitorios 1917) | 19 | 2,056 | `setup.sh` de hace un siglo |
| Sombreadas (art. 97 presidencia) | 1 | 32 | `if (false)` |
| *Referencias rotas* (citan DF/ALDF) | 6 | 731 | vivas, con un puntero roto dentro (no cuentan como gastadas) |

#### Transitorios de reforma

Los 602 se clasificaron en dos pasadas. **394 por reglas** ("entrará en vigor al día siguiente",
"en un plazo de 180 días"…). **208 por lectura, uno por uno**, cada uno con su razón en
[`data/revision/transitorios_manual.json`](data/revision/transitorios_manual.json): los 192 que
ninguna regla resolvía y 16 donde la regla se equivocaba.

**Auditoría antes de publicar el número (11-12-2026).** Se releyeron a mano los 245 transitorios no
triviales que había clasificado una regla. 16 estaban mal, todos en la misma dirección: la regla
tomaba el *primer* plazo ("dentro de los 180 días…") e ignoraba que el mismo transitorio fija
periodos hasta 2028 o 2033 (reforma judicial de 2024), la Fuerza Armada en seguridad pública hasta
2028, o reglas permanentes (Fondo Mexicano del Petróleo, *must-carry*, concesiones ferroviarias). El
número bajó de 35.4 % a 30.8 %. También se cortaron dos firmas ("Sen. …, Rúbricas") que se habían
colado como texto de transitorio.

| Clase | Transitorios | Palabras | Ejemplo |
|---|---:|---:|---|
| Agotado | 191 | 4,492 | "entrará en vigor al día siguiente de su publicación" |
| Vencido o superado | 308 | 33,420 | "el Congreso … en un plazo de 180 días" (de 2015) |
| Vigente | 103 | 13,403 | elección judicial de 2028; créditos Infonavit; "derechos laborales serán respetados" |

De los vencidos por regla, **133 tenían un plazo** y **79 de esos plazos se los ponían al Congreso
de la Unión**.

**La banda.** De las 208 lecturas, 57 tienen confianza media: por ejemplo, "¿siguen en trámite
amparos de antes de 2011?". El kernel recalcula el total suponiendo que *todas* las dudosas están
mal en una dirección y luego en la otra. Así sale el 29.3 %–35.2 %. Ninguna lectura la revisó un
abogado; está escrito en el JSON y aquí.

**Lo que encontró la lectura:**
- **Las leyes del DF siguen vivas.** El transitorio de 2016 que dice "las normas … aplicables al
  Distrito Federal continuarán aplicándose hasta que inicie la vigencia de aquellos que lo
  sustituyan" está vigente: el *Código Civil para el Distrito Federal* sigue rigiendo en la CDMX.
- **Otro `#define`.** El transitorio de la UMA (2016) dice que todas las menciones al salario
  mínimo como unidad de cuenta "se entenderán referidas a la UMA". Es el mismo patrón de alias que
  el del DF.
- **Plazos esperando leyes que no llegaron.** Las leyes generales de registros civiles (2017) y de
  justicia cívica (2017) tenían plazo, y el plazo venció. Es el equivalente mexicano del transitorio
  chileno que sigue esperando el Código de Minería de 1983.
- **Otra referencia rota.** Un transitorio de 2015 ordena a "la Asamblea Legislativa del Distrito
  Federal" prever recursos para la justicia de adolescentes, cada año.

chiLEAN reporta 48.0 % para Chile. México sale más limpio en el articulado, pero arrastra 602
transitorios.

> **Dos diferencias con chiLEAN que conviene tener presentes**
> - En Chile las disposiciones transitorias son parte del texto constitucional. En México, los
>   transitorios de los decretos de reforma acompañan al decreto y la Cámara los compila al final.
>   Si se excluyen del universo, lo gastado baja a **2.7 %** del articulado.
> - "Gastado" mide el *texto*, no todos sus *efectos*. Un transitorio como "los juicios iniciados
>   antes continuarán conforme a la ley anterior" puede seguir rigiendo casos pendientes
>   (ultraactividad). La lectura los dejó como vigentes cuando el proceso podía seguir abierto;
>   el clasificador por reglas no hace esa distinción.

#### Qué hace el kernel aquí

La clasificación es humana o heurística (Python y lectura). El kernel hace dos cosas:

1. **La aritmética.** Las sumas, los porcentajes y la banda de confianza sobre las 2,263 entradas.
2. **La auditoría de fechas.** Comprueba que cada transitorio "vencido" tenga su límite antes del
   corte, que cada "vigente" lo tenga después y que ningún límite sea anterior a su propio decreto.

```lean
theorem fechas_coherentes : transitorios.all Transitorio.coherente = true := by decide +kernel

theorem pct_documento :
    puntosBasicos gastadoDocumento palabrasDocumento = 3076 ∧
    puntosBasicos gastadoDocumentoMin palabrasDocumento = 3396 ∧
    puntosBasicos gastadoDocumentoMax palabrasDocumento = 3734 := by decide +kernel
```

> 🐛 **La auditoría ya se pagó sola.** En la primera corrida, `fechas_coherentes` **falló**. El
> clasificador tomaba fechas como "según Decreto publicado el 3 de octubre de 1990" como si fueran
> plazos y declaraba vencidos transitorios por fechas anteriores a su propia publicación. El kernel
> no compiló hasta que se corrigió el bug. Esa es toda la tesis del proyecto en un commit.

Si la próxima reforma mueve cualquier número, `lake build` falla y alguien tiene que actualizar el
teorema. **El diff de la Constitución se vuelve un diff de teoremas.**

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

Sólo el núcleo de Lean 4: `decide`, `omega`, `simp`, `rfl`. Probado con **Lean 4.36.0**. No depende de una biblioteca de 2 GB para probar que `2 ≠ 4`.
Los teoremas principales no usan ningún axioma, o sólo `propext` (`#print axioms`) .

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
│   │   ├── Transitorio.lean           # clases de transitorio + auditoría de fechas
│   │   └── Reforma.lean               # decretos como parches sobre versiones
│   ├── Datos/
│   │   ├── Fragmentos.lean            # citas verbatim curadas
│   │   ├── Unidades.lean              # GENERADO: 1,661 unidades (palabras, estado)
│   │   └── Transitorios.lean          # GENERADO: 602 transitorios (fecha, clase, límite)
│   ├── Hallazgos/
│   │   ├── PresidenciaSCJN.lean       # 94 ⟂ 97
│   │   ├── DistritoFederal.lean       # alias, puntero colgante, carrera de 2016
│   │   ├── Sic.lean                   # las 12 erratas
│   │   └── Derogados.lean             # el cementerio
│   └── Metricas/
│       ├── CodigoMuerto.lean          # % del articulado, calculado por el kernel
│       └── Transitorios.lean          # 602 transitorios auditados + % total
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
python3 scripts/transitorios.py --muestra 10     # clasifica y muestra ejemplos por clase
python3 scripts/generar_lean.py
python3 scripts/generar_lean_transitorios.py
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
