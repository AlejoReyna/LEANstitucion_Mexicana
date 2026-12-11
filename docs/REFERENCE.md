# LEANstitución Mexicana reference

The technical reference for the Lean package in [LEANstitución Mexicana](../README.md). It covers the numbers, the layout, the data and the limits.

## Verification summary

| Metric | Value | Source |
| - | - | - |
| Lean toolchain | `leanprover/lean4:v4.36.0`, no Mathlib | [`lean-toolchain`](../lean-toolchain) |
| Lean code | 24,781 lines in 186 `.lean` files under `Leanstitucion/`: 1,997 written by hand, 22,784 generated (3.4 MB) | `Leanstitucion/` |
| Theorems | **377**: 208 use no axioms, 169 use only `propext` | [`Audit.lean`](../Audit.lean) |
| Trust boundary | `0` `sorry`, `0` `native_decide`, `0` custom axioms, `0` `@[extern]` | [`scripts/audit.sh`](../scripts/audit.sh) |
| Source (snapshot) | Official compiled CPEUM, Cámara de Diputados, last reform DOF 07-10-2026, 416 pages, SHA-256 `cefb525a…` | [`data/MANIFEST.json`](../data/MANIFEST.json) |
| Source (history) | SCJN chronological compilation by article: 161 PDFs (aggregate SHA-256 `0e0a189b…`), 155 histories, 1,036 dated versions | [`data/MANIFEST.json`](../data/MANIFEST.json) (`scjn`), [`scripts/descargar_scjn.py`](../scripts/descargar_scjn.py) |
| Replay | **881 reforms / 16,383 edits** replayed from 1917 to the SCJN latest text, byte for byte | `Historia/Datos/*_ok`, [`data/processed/ediciones.json`](../data/processed/ediciones.json) |
| Mutation | **4,405 mutants**: 4,038 rejected, 367 equivalent survivors, **0 non-equivalent survivors** | `Historia/*_clasificacion`, `Historia.suma_clasificaciones_todas` |
| Source cross-check | SCJN latest text vs Cámara text: **84/136 articles identical** modulo typography | [`data/processed/cotejo.json`](../data/processed/cotejo.json) |
| Articles | 136 articles, **1,661 provisions** (paragraphs, fractions, clauses) with their DOF reform dates | [`Datos/Unidades.lean`](../Leanstitucion/Datos/Unidades.lean) |
| Reform transitories | **602** from **159** decrees (DOF 1993→), 394 classified by rule and 208 by reading | [`Datos/Transitorios.lean`](../Leanstitucion/Datos/Transitorios.lean), [`data/revision/`](../data/revision/transitorios_manual.json) |
| Spent text | **30.76%** of 130,225 words (band 29.30%–35.19%) | `Metricas.pct_documento` |
| Date audit | Every rule-based classification is checked against the cut-off and against the decree's own date | `Metricas.fechas_coherentes` |

## Layout

```
Audit.lean                     #print axioms for every theorem
Main.lean                      `lake exe reporte`
Leanstitucion/
  Core/                        the model
    Texto.lean                 txt!"…": text as List Nat; contiene, ocurrencias
    Fecha.lean                 DOF dates as Nat YYYYMMDD
    Estructura.lean            Unidad and its status: in force, repealed, expired, overridden, broken reference
    Instituciones.lean         institutions with birth and death dates; the DF→CDMX alias
    Transitorio.lean           transitory classes and the date-coherence check
    Reforma.lean               decrees as patches; repealing does not delete
  Datos/                       the text
    Fragmentos.lean            verbatim quotes behind each finding (checked against the PDF)
    Unidades.lean              GENERATED: 1,661 provisions
    Transitorios.lean          GENERATED: 602 transitories
  Hallazgos/                   one file per finding
    PresidenciaSCJN.lean       Art. 94 ⟂ Art. 97
    DistritoFederal.lean       alias, dangling pointer, the January 2016 race
    Sic.lean                   the 12 (sic) errata
    Derogados.lean             the 22 "Se deroga." stubs
  Metricas/                    the numbers
    CodigoMuerto.lean          spent share of the articles
    Transitorios.lean          spent share of the transitories and of the whole text
  Historia/                    the replayed history (from the SCJN compilation)
    Bytes.lean                 text as one Nat in base 256: empalmar, enPos, contiene
    Modelo.lean                Edicion/Reforma/Historia, repetir, textoAl, reformada
    Mutacion.lean              5 ways to break an edit; equivalent vs surviving mutants
    Datos/                     GENERATED: 155 histories (A001–A136, T01–T19), each with
                               `<art>_ok` (replay) and `<art>_clasificacion` (mutants)
    Indice.lean                GENERATED: `todas`, the 155 histories
    TotalesMutacion.lean       the summed mutant classification over all histories
  Lenguaje/                    the reform language (elaborators)
    Metanivel.lean             string↔Bytes, compiled textoAl eval, byte search
    Bytes.lean                 bytes!"…"
    Cita.lean                  cita … : art N [al fecha] dice "…"
    Iniciativa.lean            iniciativa … where en art N reemplaza "…" por "…"
    Revisa.lean                #revisa: meta-level warnings on an initiative
    Prueba.lean                prueba/#prueba: invariants rechecked in the kernel
  Iniciativas/                 examples
    Pruebas.lean               registered invariants of the current text
    Citas.lean                 example `cita`s
    Presidencia.lean           align art. 97 with art. 94
    DistritoFederal.lean       remove the ALDF from art. 73-VIII
    Dosicentos.lean            fix "dosicentos" in art. 123
scripts/                       Python pipeline (stdlib + pypdf + cryptography)
data/
  MANIFEST.json                Cámara PDF (URL, size, pages, SHA-256) + `scjn` section (161 PDFs, hashes, aggregate)
  processed/                   JSON and text derived from the PDFs (historia.json not committed: 7 MB, regenerable)
  revision/                    hand readings, one reason per transitory
assets/                        README images, generated by scripts/readme_assets.py
docs/HALLAZGOS.md              every finding, proved or pending (in Spanish)
```

## Pipeline

| Step | Script | Output |
| - | - | - |
| Download | `descargar_cpeum.py` | `data/raw/<date>/` + manifest with SHA-256 |
| Extract | `extraer_texto.py` | `cuerpo.txt`, `decretos.txt`, `extraccion.json` (records the PDF hash) |
| Segment | `segmentar.py` | `constitucion.json`: articles, provisions, DOF annotations |
| Classify | `escanear_codigo_muerto.py`, `transitorios.py` | `codigo_muerto.json`, `transitorios.json` (applies `data/revision/`) |
| History (snapshot) | `historial_reformas.py` | `reformas.json` |
| Download SCJN | `descargar_scjn.py` | `data/raw/scjn/<date>/` (161 PDFs + manifest; hashes pinned in `data/MANIFEST.json` → `scjn`) |
| Parse SCJN | `historia_scjn.py` | `historia.json` (not committed, 7 MB): margin label vs body by position, editorial notes set aside |
| Cross-check | `cotejar_fuentes.py` | `cotejo.json`: SCJN latest text vs Cámara text per article |
| Generate history | `generar_lean_historia.py` | `Historia/Datos/*.lean`, `Historia/Indice.lean`, `ediciones.json` (also computes each article's mutant classification in Python first) |
| Generate | `generar_lean.py`, `generar_lean_transitorios.py` | `Datos/Unidades.lean`, `Datos/Transitorios.lean` |
| Check quotes | `verificar_fragmentos.py` | every quote in `Fragmentos.lean` is in the PDF text |
| Images | `readme_assets.py` | `assets/*.svg` |

`make datos` runs all of them. `make todo` adds `lake build`, the report and the audit.

## What the kernel checks, and what it does not

- **Checked:** every quote is in the text (subsequence search on `List Nat`); every date in a rule-based classification is consistent; the contradiction in Arts. 94 and 97 under the typed model; every count, sum and percentage, including the confidence band.
- **Checked (history):** for each of the 155 SCJN histories, replaying its reforms from the 1917/1921 original matches length and fingerprint (text mod 2¹²⁷−1) after every reform and ends byte-for-byte at the SCJN's latest text (`<art>_ok`); the mutant classification per article and in total (`<art>_clasificacion`, `suma_clasificaciones_todas` — 0 non-equivalent survivors); every `cita`, every `iniciativa` target text, and every `prueba` (`decide +kernel`).
- **Not checked:** whether the PDFs match the DOF (hashes only pin which PDFs were used); whether extraction from the PDFs matches the printed page (the trust boundary — see Limits); the step from "the text says" to "the text means", which is written in each docstring; whether a transitory is spent. That last one is a rule or a reading, and the 208 readings are AI-assisted with no lawyer review.

## The reform language

- `cita nombre : art N [al AAAAMMDD] dice "…"` — without a date it cites the current text (`textoAl … 99991231`); the elaborator finds the byte offset and emits `(textoAl …).enPos <offset> (bytes!"…") = true` by `decide +kernel`.
- `iniciativa Nombre "título" al AAAAMMDD where en art N reemplaza "…" por "…"` (several clauses allowed) — applies to `textoAl` at that date, in order, first occurrence per clause; fails to elaborate if the old text is absent. It generates, inside `Nombre`, the reformed histories, `<art>_existe_k` and `<art>_ok` theorems, and registers the initiative for `#revisa`/`#prueba`.
- `#revisa Nombre` — meta-level warnings only (never fails the build): extinct institutions still named in the inserted or resulting text (DF, ALDF, IFE, PGR, Consejo de la Judicatura Federal…), "salario mínimo" used in inserted text, and ambiguous target texts (more than one occurrence; the first is replaced).
- `prueba nombre : <Bool term>` registers an invariant proved by `decide +kernel` over the current text; `#prueba Nombre` re-evaluates every registered invariant inside the initiative's namespace through the kernel (`Kernel.whnf`) and reports which would stop holding. Intended fixes report their target invariant as broken — that is the point of the report.

## Limits

- Only the federal constitution. No secondary laws, case law, treaties, or state constitutions.
- Byte-exact replay covers the 136 articles and the 19 transitories of 1917, from the SCJN's per-article compilation. The 602 reform-decree transitories come from the Cámara snapshot and are classified, not replayed; before adding history for them, note the next bullet.
- Reform transitories exist in the Cámara PDF only from 1993. Earlier decrees are not compiled there.
- Extraction is the trust boundary for both sources. The cross-check (`cotejo.json`, 84/136 identical modulo typography) caught one extraction bug of ours — a repeated footer line in `CPEUM-100.pdf` at y≈688–700 that the parser had folded into the text (fixed by raising the body cutoff to y>680; it had also inflated Art. 100's edit count) — and leaves one diff unresolved: the SCJN's 2024 Art. 99 version repeats the staff-relations sentence twice in a row where the Cámara text has it once. Whether that is in the printed SCJN PDF or in our extraction has not been settled by visual inspection, so the history in `Datos/A099.lean` encodes the extracted text as-is and no claim about either source is made. See `docs/HALLAZGOS.md` (Spanish), item P10.
