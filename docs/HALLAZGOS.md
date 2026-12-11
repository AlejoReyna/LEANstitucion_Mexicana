# Hallazgos

Texto base: CPEUM vigente, **última reforma DOF 07-10-2026**, PDF de la Cámara de Diputados
(SHA-256 `cefb525a…6e65`, 416 págs.). Historia: compilación cronológica de la SCJN
(161 PDFs por artículo, hashes en `data/MANIFEST.json` → `scjn`).

Estados:
- ✅ **demostrado**: hay teorema en Lean, sin `sorry`, y la cita está verificada contra el PDF.
- 🔬 **medido**: lo detecta el pipeline de Python; falta llevarlo al kernel.
- 🧭 **por investigar**: hipótesis plausible que todavía no se ha formalizado ni verificado.

---

## ✅ Demostrados

| # | Hallazgo | Dónde | Archivo |
|---|---|---|---|
| D1 | **Presidencia SCJN: 2 años (art. 94) vs 4 años (art. 97).** No existe presidencia que cumpla ambos. El mecanismo también choca (votación popular vs elección del Pleno). Por *lex posterior* gana el 94: su última reforma es de DOF 02-06-2026. | 94 ¶3, 97 | `Hallazgos/PresidenciaSCJN.lean` |
| D2 | **Puntero colgante ALDF.** El art. 73-VIII-2o. ordena informar a la "Asamblea Legislativa del Distrito Federal". El alias del Transitorio 14º (DOF 29-01-2016) la manda a un órgano que nunca existió. | 73-VIII | `Hallazgos/DistritoFederal.lean` |
| D3 | **Alias DF → CDMX.** El "Distrito Federal" no se reescribió: se redefinió por transitorio. Para "Distrito Federal" y "Gobierno del DF" el alias resuelve. | Trans. 14º 2016 | `Hallazgos/DistritoFederal.lean` |
| D4 | **Carrera de enero de 2016.** El párrafo de la UMA (DOF 27-01-2016) se escribió con "Distrito Federal" dos días antes de la reforma CDMX. | 26-B | `Hallazgos/DistritoFederal.lean` |
| D5 | **12 erratas `(sic)`**, 3 de ellas de 1917. La más vieja ("El Estado del Nayarit") lleva 109 años. | 27, 28, 47, 72×2, 90, 111, 115, 117, 123×3 | `Hallazgos/Sic.lean` |
| D6 | **22 lápidas "Se deroga."**: 6 en el art. 27, 4 en el 3º, 4 en el 105. El art. 73 tiene 0 aunque es el más reformado. | varios | `Hallazgos/Derogados.lean` |
| D7 | **Código muerto: 2.73 % estricto, 3.65 % con zombis.** Calculado por el kernel a partir de 1,661 unidades. | todo | `Metricas/CodigoMuerto.lean` |
| D9 | **Transitorios de reforma: 73.88 % gastados** (banda 70.17 %–85.12 %). 602 transitorios de 159 decretos: 394 clasificados por reglas, con fechas auditadas por el kernel, y 208 por lectura con razón escrita (57 de confianza media; 16 corrigen a la regla tras auditar los 245 no triviales). | DOF 1993→ | `Metricas/Transitorios.lean`, `data/revision/` |
| D10 | **CPEUM completa: 30.76 % del texto gastado** (banda 29.30 %–35.19 %; definición chiLEAN; 130,225 palabras). | todo | `Metricas/Transitorios.lean` |
| D8 | **Derogar no borra** (teorema general sobre el modelo de reformas): una unidad derogada sigue existiendo con texto "Se deroga.". | — | `Core/Reforma.lean` |
| D11 | **Historia completa desde 1917.** Las 155 historias de la SCJN (136 artículos + 19 transitorios de 1917) se repiten en el kernel: 881 reformas y 16,383 ediciones, con longitud y huella correctas tras *cada* reforma y llegada byte por byte al texto vigente de la SCJN. | todos | `Historia/Datos/` (`<art>_ok`) |
| D12 | **Mutación: ningún sobreviviente falso.** Romper la primera edición de cada reforma de 5 maneras da 4,405 mutantes; el kernel rechaza 4,038 y los 367 que sobreviven son equivalentes (producen los mismos bytes). Sobrevivientes no equivalentes: **0**. | todos | `Historia/Mutacion.lean`, `Historia/TotalesMutacion.lean` |

## 🔬 Medidos (pipeline y lectura), pendientes de llevar al kernel

| # | Hallazgo | Fuente |
|---|---|---|
| L1 | **Leyes del DF vivas.** El transitorio de DOF 29-01-2016 mantiene vigentes las normas del DF hasta que se sustituyan, y el Código Civil para el DF sigue rigiendo en la CDMX. | lectura #112 |
| L2 | **Alias salario mínimo → UMA** (DOF 27-01-2016), con el mismo patrón que DF → CDMX. | lectura #108 |
| L3 | **Referencia rota en un transitorio**: DOF 02-07-2015 ordena a la ALDF prever recursos cada año. | lectura #105 |
| L4 | **Leyes ordenadas que no llegaron**: registros civiles y justicia cívica (DOF 05-02-2017). | lecturas #113, #117 |

**Del pipeline:**

| # | Hallazgo | Fuente |
|---|---|---|
| M1 | 6 unidades vivas mencionan "Distrito Federal": arts. 26-B (UMA), 73-VIII-2o., 73-VIII-3o., 73-XXIX-W, 79-IV, 109. | `codigo_muerto.json` |
| M2 | **19 transitorios de 1917**, 2,056 palabras, todos con plazo cumplido. El Decimocuarto ("Queda suprimida la Secretaría de Justicia") fue *reformado* en DOF 08-07-1921. | `constitucion.json` |
| M3 | **Art. 73: 74 fechas de reforma distintas**, 103 unidades. Le siguen 123 (28), 27 (23), 107 (23), 89 (21). | `reformas.json` |
| M4 | **18 artículos sin anotación de reforma** desde 1917: 8, 9, 12, 23, 39, 47, 50, 57, 61, 64, 68, 80, 86, 118, 126, 128, 132, **136**. (Basado en anotaciones; confirmar con el sumario por artículo.) | `reformas.json` |
| M5 | **50.2 %** de las palabras del PDF son transitorios de decretos de reforma (88,486 frente a 87,723 del cuerpo). Las anotaciones "Párrafo reformado DOF…" suman otras 8,574. | `extraccion.json` |
| M6 | 2 párrafos con la anotación "**Publicado sin cambios**": un commit vacío en el DOF. | `cuerpo.txt` |
| M7 | 0 menciones en el articulado a IFE, PGR, CJF, IFT, COFECE o INEE. Las reformas de 2014–2025 sí limpiaron. | `codigo_muerto.json` |

## 🧭 Por investigar

Hipótesis concretas. Cada una debería volverse un archivo en `Hallazgos/` o descartarse con
una nota.

1. **Salario mínimo como unidad de medida (art. 123).** El párrafo adicionado en DOF 01-04-2025
   fija un apoyo "equivalente al menos a un salario mínimo general vigente". El apartado A-VI
   (DOF 27-01-2016) prohíbe usar el salario mínimo como "índice, unidad, base, medida o
   referencia para fines ajenos a su naturaleza". ¿Una beca de capacitación es un fin "ajeno"?
   Esto es tensión, no contradicción: el teorema tendría que hacer explícito el supuesto
   interpretativo.
2. **Lenguaje no homologado en el Poder Judicial.** El art. 94 habla de "Ministras y Ministros" y
   de "la presidencia"; la protesta del art. 97 dice "cargo de Ministro" y el párrafo sombreado
   "al Presidente". Esto es un *lint*, no un error lógico: medir cuántas unidades del Título
   Tercero conservan sólo la forma masculina después de las reformas de paridad (DOF 06-06-2019).
3. **Referencias cruzadas a fracciones derogadas.** La heurística v0 encuentra 0. Hace falta un
   parser real de referencias ("la fracción X del artículo 27", "el inciso e) de la fracción I
   del 105") para confirmarlo en todo el texto, incluidos los transitorios.
4. **¿Cumplió el Congreso?** De los **79 plazos vencidos dirigidos al Congreso de la Unión**,
   ¿cuántos se cumplieron a tiempo? Hay que cruzarlos con la fecha de publicación de la ley
   respectiva en el DOF. Casos ya identificados por la lectura: la ley general de registros
   civiles y la de justicia cívica (ambas de 2017) siguen sin expedirse.
4a. **Revisión jurídica de las 57 lecturas dudosas** (`dudoso: true`) para cerrar la banda.
4b. **Transitorios anteriores a 1993.** El PDF sólo trae los transitorios de decretos desde
   el 03-09-1993. Los de 1921–1993 hay que sacarlos de los decretos originales del DOF.
5. **Consejo de la Judicatura Federal en transitorios.** Los transitorios de DOF 15-09-2024 siguen
   asignándole funciones durante la transición. Hay que verificar si alguno lo hace después de su
   extinción (01-09-2025, fecha a confirmar).
6. **Art. 73-XXIX-H (TFJA).** La Sala Superior tiene "dieciséis Magistrados" designados por el
   Ejecutivo. No contradice la elección judicial, porque el TFJA no pertenece al PJF, pero conviene
   documentar la asimetría con un teorema de *no*-contradicción.
7. **Art. 122 vs art. 73-VIII-2o.** Si la CDMX es una "entidad federativa que goza de autonomía",
   ¿por qué el Congreso de la Unión aprueba sus montos de endeudamiento? Puede ser una excepción
   deliberada y no una contradicción. Formalizarlo como regla especial que prevalece sobre la
   general.
8. **Plazos imposibles.** Buscar transitorios con plazos anteriores a su propia publicación o
   cadenas de "a más tardar" que no se pueden cumplir juntas. Es aritmética de fechas, así que el
   kernel lo decide trivialmente.
9. **Evolución del art. 94.** Reconstruir texto a texto la integración de la SCJN (11 → 9
   integrantes; Salas → Pleno → secciones) y demostrar que la versión vigente es la única de la
   historia sin Salas.
10. **Cotejo SCJN–Cámara, art. 99.** Sin tipografía, 84 de 136 artículos cotejan idénticos entre
    las dos fuentes oficiales (`data/processed/cotejo.json`); el resto difiere en tipografía,
    salvo el art. 99: en la versión SCJN de 2024 la frase «El personal del Tribunal regirá sus
    relaciones de trabajo…» aparece dos veces seguidas y en la Cámara una. En los objetos de
    texto del PDF de la SCJN son dos apariciones en el cuerpo (con la nota «REFORMADO 2021»
    entre ambas), pero falta la inspección visual del PDF y contra el decreto del DOF antes de
    afirmar un error de alguna fuente. (El art. 100 parecía el caso grave —la frase insertada
    cinco veces rompiendo oraciones— pero era un error nuestro de extracción: un pie repetido
    en `CPEUM-100.pdf` a y≈688–700 se colaba en el texto; corregido el umbral del parser a
    y>680, el art. 100 coteja idéntico.)
