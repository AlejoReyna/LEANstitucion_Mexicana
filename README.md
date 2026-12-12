<p align="center">
  <img src="assets/lean.png" width="260" alt="LEANstitución Mexicana: un vaso de unicel de la CPEUM, 1917 / 2026, decide +kernel">
</p>

<h1 align="center">LEANstitución Mexicana</h1>

<p align="center">
  La Constitución de México, de 1917 a 2026, escrita como un programa de <a href="https://lean-lang.org">Lean 4</a>.<br>
  Las citas, las fechas y cada porcentaje de abajo los verifica el kernel de Lean. Esto es lo que encontró.
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/tiles-dark.svg">
  <img src="assets/tiles-light.svg" width="100%" alt="30.8 % del texto está gastado; el art. 94 contradice al art. 97, demostrado por el kernel; 602 transitorios de reforma, 73.9 % de ellos gastados; 12 erratas marcadas (sic) en el texto oficial">
</picture>

## Qué tiene de malo

### Una tercera parte está gastada

El 30.8 % de las 130,225 palabras de la CPEUM (40,067) está gastado: regula cosas que ya pasaron.

- **Los artículos están limpios.** Solo el 2.7 % de los arts. 1 a 136 y los transitorios de 1917 está gastado: 22 lápidas "Se deroga.", los 19 transitorios de 1917 y un párrafo que una reforma posterior dejó sin efecto.
- **Los transitorios no.** Cada decreto de reforma trae sus propios artículos transitorios, y la Cámara de Diputados los imprime todos al final del texto oficial. Son **602, de 159 decretos**, y el **73.9 %** de sus palabras está gastado. Son scripts de migración que corrieron una vez y se quedaron en el repo.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/text-dark.svg">
  <img src="assets/text-light.svg" width="100%" alt="Barra apilada de las 130,225 palabras: 58.9 % artículos vigentes, 1.7 % artículos gastados, 10.3 % transitorios vigentes, 29.1 % transitorios gastados. Palabras de transitorios de reforma por sexenio: Salinas 1,041 (98.0 % gastado), Zedillo 3,946 (94.9 %), Fox 1,799 (83.0 %), Calderón 4,344 (95.0 %), Peña Nieto 23,596 (78.7 %), López Obrador 11,305 (53.6 %), Sheinbaum 5,284 (55.0 %)">
</picture>

La banda de confianza va de **29.3 % a 35.2 %**. 208 de los 602 transitorios se clasificaron leyéndolos uno por uno, y 57 de esas lecturas son dudosas. El kernel recalcula el total como si todas las lecturas dudosas estuvieran mal, primero en un sentido y luego en el otro.

<details>
<summary><b>Cómo se clasificaron los 602 transitorios</b></summary>

| Clase | Transitorios | Palabras | Ejemplo |
| - | -: | -: | - |
| Cumplido | 191 | 4,492 | "entrará en vigor al día siguiente de su publicación" |
| Vencido o superado | 308 | 33,420 | "el Congreso … en un plazo de 180 días" (de 2015) |
| Vigente | 103 | 13,403 | elecciones judiciales de 2028; créditos del Infonavit; "derechos laborales serán respetados" |

- **394 por reglas**, como "entrará en vigor al día siguiente" o "en un plazo de 180 días". El kernel audita cada fecha basada en reglas contra la fecha de corte y contra la fecha de publicación del propio decreto.
- **208 por lectura**, cada uno con su razón escrita en [`data/revision/transitorios_manual.json`](data/revision/transitorios_manual.json). 192 son los que ninguna regla pudo decidir. Los otros 16 son decisiones de regla que una auditoría previa a la publicación, sobre los 245 casos no triviales, encontró mal, todas en el mismo sentido: la regla tomaba el *primer* plazo y no veía que el mismo transitorio corre hasta 2028 o 2033. Corregirlos movió la cifra de 35.4 % a 30.8 %.
- De los plazos vencidos, **79 iban dirigidos al Congreso de la Unión**. Todavía no se revisa si el Congreso los cumplió.

Lo que encontró la lectura:

- **Las leyes del Distrito Federal siguen vivas.** Un transitorio de 2016 dice: "En tanto se expidan las nuevas normas aplicables al Distrito Federal continuarán rigiendo las disposiciones" anteriores. El *Código Civil para el Distrito Federal* sigue rigiendo en la Ciudad de México.
- **Plazos esperando leyes que nunca llegaron.** Las leyes generales de registros civiles y de justicia cívica (ambas de 2017) tenían plazo, y el plazo pasó. La versión chilena es el transitorio que sigue esperando el Código de Minería de 1983.

</details>

### Se contradice

**Art. 94 vs. art. 97. La presidencia de la Suprema Corte dura dos años. También dura cuatro.**

| | Art. 94, párr. 3 | Art. 97 |
| - | - | - |
| **Texto** | "La presidencia de la Corte se renovará **cada dos años** de manera rotatoria en función del número de votos que obtenga cada candidatura" | "**Cada cuatro años**, el **Pleno elegirá** de entre sus miembros al Presidente … el cual no podrá ser reelecto para el período inmediato posterior." |
| **Dice** | cada dos años, rotando según la votación popular | cada cuatro años, elegido por el Pleno |
| **Última reforma** | DOF 02-06-2026 | DOF 31-12-1994 (la reforma de 2024 tocó el art. 97 y dejó este párrafo igual) |

Dos reformas judiciales (2024 y 2026) parcharon el art. 94. Ninguna corrió `grep "Presidente de la Suprema Corte"`.

```lean
theorem art94_art97_inconsistentes :
    ¬ ∃ p : Presidencia, Cumple art94 p ∧ Cumple art97 p := by
  intro ⟨p, ⟨hp94, _⟩, ⟨hp97, _⟩⟩
  have h : (2 : Nat) = 4 := hp94.symm.trans hp97
  exact absurd h (by decide)
```

Se reduce a `2 = 4`. Un segundo teorema demuestra que los mecanismos también chocan (votación popular vs. elección del Pleno), por si alguien quiere defender un periodo flexible. En la práctica gana la regla posterior (*lex posterior*). El texto sigue diciendo las dos cosas. [`PresidenciaSCJN.lean`](Leanstitucion/Hallazgos/PresidenciaSCJN.lean)

### Apunta a cosas que ya no existen

**El Distrito Federal no murió. Le pusieron un alias.** La reforma de la Ciudad de México de 2016 no reescribió las menciones al DF. Agregó un transitorio que dice que todas las referencias al "Distrito Federal" "deberán entenderse hechas a la Ciudad de México":

```c
#define DISTRITO_FEDERAL CIUDAD_DE_MEXICO  /* TODO(2016): refactor */
```

Diez años después, 6 disposiciones vigentes todavía dicen "Distrito Federal". El alias salva a todas menos una. **El art. 73, fr. VIII, 2o.** sigue ordenando que el jefe de gobierno informe a la "Asamblea Legislativa del Distrito Federal". Con el alias eso se lee "Asamblea Legislativa de la Ciudad de México", un órgano que **nunca existió**: desde 2018 es el *Congreso de la Ciudad de México*. Un puntero colgante, producido por el preprocesador. [`DistritoFederal.lean`](Leanstitucion/Hallazgos/DistritoFederal.lean)

```lean
theorem ALDF_puntero_colgante :
    existe .asambleaLegislativaDF corte = false ∧
    existe (aliasCDMX .asambleaLegislativaDF) corte = false := by decide
```

**Una condición de carrera en enero de 2016.** El párrafo de la UMA (art. 26-B) se publicó el 27-01-2016 y dice "Distrito Federal". La reforma de la Ciudad de México salió el 29-01-2016. Dos PRs mergeados con 48 horas de diferencia: el primero nació nombrando a una entidad a la que le quedaban dos días de vida.

<details>
<summary><b>12 erratas conservadas a propósito, 22 lápidas y el script de instalación de 1917</b></summary>

La Cámara de Diputados conserva **12 erratas** marcadas `(sic DOF …)`, con la fecha en que nació cada una. Tres vienen de 1917. [`Sic.lean`](Leanstitucion/Hallazgos/Sic.lean)

| Art. | Errata | Abierta desde |
| - | - | - |
| 47 | "El Estado **del** (sic) Nayarit" | 1917 (109 años) |
| 72 | "discutido de nuevo por ésta**,,**" | 1917 |
| 123 | "**dosicentos** habitantes" | 1978 |
| 28 | "asociaciones … de **beneficiencia**" | 1993 |
| 90 | "**La** (sic) **leyes** determinarán" | 2007 |

**22 lápidas "Se deroga."** Derogar no borra: la lápida se queda para que nada se renumere, porque las leyes secundarias citan fracciones por número. Un kernel no reutiliza números de syscall por la misma razón. El art. 27 tiene seis, de la reforma agraria de 1992. [`Derogados.lean`](Leanstitucion/Hallazgos/Derogados.lean)

**Los 19 transitorios de 1917 se siguen imprimiendo.** El Congreso debe elegir a los Magistrados de la Suprema Corte "en el mes de mayo próximo" (de 1917). "Queda suprimida la Secretaría de Justicia." 2,056 palabras de `setup.sh`, todavía en el repo un siglo después. El decimocuarto se *reformó* en 1921: un hotfix a un script de migración que ya había corrido.

**Curiosidades del `git log`.** El art. 73 (facultades del Congreso) tiene 74 fechas de reforma distintas y 103 disposiciones, y nunca deroga nada: agrega `XXIX-A`, `XXIX-B` … `XXIX-Z`. 18 artículos no se han tocado desde 1917, incluido el 136: "Esta Constitución no perderá su fuerza y vigor…". El único test que nunca ha fallado.

</details>

La lista completa, incluidos los hallazgos todavía sin demostrar, está en [`docs/HALLAZGOS.md`](docs/HALLAZGOS.md).

### Cada reforma, repetida byte por byte, y con pruebas de mutación

La Suprema Corte (SCJN) publica una compilación cronológica: un PDF por artículo con cada versión fechada desde 1917. Leída por posición (la etiqueta de cada versión está en el margen izquierdo, fuera de la columna del cuerpo), da **155 historias** (los 136 artículos más los 19 transitorios de 1917) y **1,036 versiones fechadas**.

Cada versión se guarda como una lista de ediciones sobre la anterior: **881 reformas y 16,383 ediciones** en total. El kernel repite cada historia desde su original de 1917, verificando longitud y huella después de **cada** reforma, y demuestra que el texto final es igual byte por byte a la última versión de la SCJN (`aXXX_ok`, uno por artículo).

Luego se sabotean las historias. Romper la primera edición de cada reforma de cinco maneras (desplazarla, quitarla, voltear un bit, borrar un byte de más, aplicarla dos veces) produce **4,405 mutantes**. El kernel rechaza **4,038**. Los otros **367 sobreviven, y todos son equivalentes**: aplicados al mismo texto producen exactamente los mismos bytes que la edición original, así que son otra forma de escribir el mismo cambio, no una historia falsa que se coló. **Sobreviven cero mutantes no equivalentes** (`suma_clasificaciones_todas`, con el conteo exacto por artículo en cada archivo generado).

Comparando las dos fuentes oficiales entre sí: **84 de los 136 artículos son idénticos** entre la compilación de la SCJN y la edición de la Cámara una vez normalizada la tipografía ([`data/processed/cotejo.json`](data/processed/cotejo.json)); casi todos los demás solo difieren en tipografía. Hay un caso abierto documentado en [`docs/HALLAZGOS.md`](docs/HALLAZGOS.md): en la versión de 2024 del art. 99 de la SCJN, una oración sobre las relaciones laborales del personal del Tribunal aparece dos veces seguidas; el texto de la Cámara la trae una vez. Aquí no se ha resuelto cuál impresión es fiel al decreto del DOF, así que no se afirma nada al respecto.

Encima del texto repetido hay un pequeño lenguaje para escribir reformas:

```lean
cita presidencia_cuatro_1994 : art 97 al 19941231 dice "Cada cuatro años, el Pleno elegirá"

iniciativa Dosicentos "Reforma que corrige la errata «dosicentos» del art. 123" al 20270101 where
  en art 123 reemplaza "dosicentos (sic)" por "doscientos"

#revisa Dosicentos   -- advertencias en metanivel (instituciones extintas, UMA, objetivos ambiguos)
#prueba Dosicentos   -- vuelve a verificar en el kernel cada invariante registrado, después de la reforma
```

`cita` genera un teorema del kernel de que los bytes citados estaban en ese artículo en esa fecha. `iniciativa` se niega a elaborar si el texto que se reemplaza no existe en el artículo en esa fecha, y genera la historia reformada más pruebas del kernel de que se repite correctamente. Hay tres ejemplos en [`Leanstitucion/Iniciativas/`](Leanstitucion/Iniciativas/): alinear el art. 97 con el 94, quitar la ALDF del art. 73-VIII y corregir "dosicentos".

## Cómo funciona

1. `scripts/descargar_cpeum.py` descarga el PDF oficial de la Cámara de Diputados y registra su SHA-256.
2. `scripts/extraer_texto.py` y `scripts/segmentar.py` lo dividen en 136 artículos, 1,661 disposiciones con sus fechas de reforma en el DOF y 159 decretos de reforma con 602 transitorios.
3. `scripts/escanear_codigo_muerto.py` y `scripts/transitorios.py` clasifican cada disposición y luego aplican las lecturas manuales de `data/revision/`.
4. `scripts/descargar_scjn.py` descarga los 161 PDFs por artículo de la SCJN (hashes en [`data/MANIFEST.json`](data/MANIFEST.json)); `scripts/historia_scjn.py` separa la etiqueta del margen de cada versión del texto del cuerpo y la fecha; `scripts/cotejar_fuentes.py` compara el último texto de la SCJN con el de la Cámara.
5. `scripts/generar_lean.py`, `scripts/generar_lean_transitorios.py` y `scripts/generar_lean_historia.py` lo escriben todo como Lean. El texto del corte entra al kernel como una `List Nat` de puntos de código (`txt!"…"`), y el texto de las historias como un solo Nat en base 256 (`bytes!"…"`), así que aplicar una reforma o verificar una cita es aritmética que el kernel decide.
6. `lake build` verifica cada cita contra el texto, audita cada fecha, repite las 155 historias desde 1917, clasifica los 4,405 mutantes y demuestra cada conteo y porcentaje de este README.

Sin Mathlib, sin `sorry`, sin `native_decide`, sin axiomas propios. [`Audit.lean`](Audit.lean) imprime los axiomas de los 377 teoremas: 208 no usan ninguno y 169 solo usan `propext`. [`scripts/audit.sh`](scripts/audit.sh) hace fallar el build si no es así. Los detalles técnicos están en [`docs/REFERENCE.md`](docs/REFERENCE.md).

La auditoría del kernel ya se pagó sola. En su primera corrida `fechas_coherentes` **falló**: el clasificador leía "según Decreto publicado el 3 de octubre de 1990" como un plazo, y marcaba transitorios como vencidos por fechas anteriores a su propio decreto. El build se quedó en rojo hasta que se corrigió el bug.

```lean
theorem fechas_coherentes : transitorios.all Transitorio.coherente = true := by decide +kernel

theorem pct_documento :
    puntosBasicos gastadoDocumento palabrasDocumento = 3076 ∧
    puntosBasicos gastadoDocumentoMin palabrasDocumento = 2930 ∧
    puntosBasicos gastadoDocumentoMax palabrasDocumento = 3519 := by decide +kernel
```

Si la próxima reforma mueve cualquier número, `lake build` falla y alguien tiene que actualizar el teorema. El diff de la Constitución se vuelve un diff de teoremas.

## Cómo correrlo

Necesita [elan](https://github.com/leanprover/elan) (Lean 4.36.0) y Python con `pypdf` y `cryptography` ([`requirements.txt`](requirements.txt); algunos PDFs de la SCJN están cifrados con AES sin contraseña de usuario).

```bash
lake build                         # verifica cada cita, fecha, repetición y número
lake exe reporte                   # imprime el resumen
bash scripts/audit.sh              # sin sorry, sin native_decide, solo axiomas estándar, hashes de fuentes
make descargar-scjn                # descarga los 161 PDFs por artículo de la SCJN
make datos                         # regenera data/ y el Lean generado a partir de ambos conjuntos de PDFs
python3 scripts/readme_assets.py   # vuelve a dibujar las imágenes de este README a partir de data/
```

## Cómo se hizo

- Sigue a [chiLEAN](https://github.com/maria-rcks/chiLEAN), que hizo esto con la Constitución de Chile, y a [leanvidhan](https://github.com/Kuberwastaken/leanvidhan), con la de India. "Gastado" usa la definición de chiLEAN. Hay una diferencia que importa al comparar: en Chile las disposiciones transitorias son parte de la constitución misma. En México viajan con cada decreto de reforma y la Cámara las compila. Sin ellas la cifra es 2.7 %.
- El texto del corte es la edición oficial compilada de la Cámara, última reforma DOF 07-10-2026. Las historias vienen de la compilación cronológica de la SCJN, cotejada contra el texto de la Cámara (84 de 136 artículos idénticos salvo tipografía; ver el caso abierto del art. 99 arriba).
- Las citas, fechas, repeticiones y aritmética las verifica el kernel. Si un transitorio está gastado es un juicio: por regla para 394, por una lectura asistida por IA para 208. Ningún abogado ha revisado las lecturas.
- "Gastado" mide el *texto*, no todos sus *efectos*. Un transitorio que dice que los asuntos ya iniciados siguen con la ley anterior todavía puede regir casos pendientes. La lectura los dejó como vigentes cuando un caso todavía podía estar abierto.
- Las imágenes de arriba se generan a partir de `data/` con `scripts/readme_assets.py`.

## Límites

Esto es un modelo de la redacción. No sabe nada de jurisprudencia, de la Suprema Corte ni de cómo la práctica resuelve un choque. No es una edición oficial ni asesoría legal. El kernel verifica las historias contra los textos *extraídos* de las versiones de la SCJN; si la extracción coincide con el PDF impreso es la frontera de confianza (un caso, el art. 99, está documentado como abierto). Los 602 transitorios de decretos de reforma se clasifican a partir del corte de la Cámara, no se repiten.

## Fuentes y licencia

Código y demostraciones: [Apache 2.0](LICENSE). Texto constitucional: no es objeto de derechos de autor (Ley Federal del Derecho de Autor, art. 14, fr. VIII), tomado de la [Cámara de Diputados](https://www.diputados.gob.mx/LeyesBiblio/pdf/CPEUM.pdf) y de la [compilación cronológica de la SCJN](https://www.scjn.gob.mx/constitucion-politica-de-los-estados-unidos-mexicanos). Ver [NOTICE](NOTICE).

<p align="center"><sub>"Esta Constitución no perderá su fuerza y vigor, aun cuando por alguna rebelión se interrumpa su observancia." (Art. 136)<br>
Tampoco la pierde por un <code>lake build</code> en rojo. Pero ayuda saberlo.</sub></p>
