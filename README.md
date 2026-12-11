<p align="center">
  <img src="assets/lean.png" width="260" alt="LEANstitución Mexicana: a styrofoam cup of the CPEUM, 1917 / 2026, decide +kernel">
</p>

<h1 align="center">LEANstitución Mexicana</h1>

<p align="center">
  The Constitution of Mexico, 1917 to 2026, written as a <a href="https://lean-lang.org">Lean 4</a> program.<br>
  Quotes, dates and every percentage below are checked by Lean's kernel. This is what it found.
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/tiles-dark.svg">
  <img src="assets/tiles-light.svg" width="100%" alt="30.8% of the text is spent; Art. 94 contradicts Art. 97, proved by the kernel; 602 reform transitories, 73.9% of them spent; 12 typos marked (sic) in the official text">
</picture>

## What is wrong with it

### A third of it is spent

30.8% of the CPEUM's 130,225 words (40,067) are spent: they regulate things that already happened.

- **The articles are clean.** Only 2.7% of arts. 1 to 136 and the 1917 transitories is spent: 22 "Se deroga." stubs, the 19 transitories of 1917, and one paragraph overridden by a later reform.
- **The transitories are not.** Every reform decree ships with its own transitory articles, and the Cámara de Diputados prints all of them at the end of the official text. There are **602 of them from 159 decrees**, and **73.9%** of their words are spent. They are migration scripts that ran once and stayed in the repo.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/text-dark.svg">
  <img src="assets/text-light.svg" width="100%" alt="Stacked bar of the 130,225 words: 58.9% articles in force, 1.7% articles spent, 10.3% transitories in force, 29.1% transitories spent. Reform transitory words by presidential term: Salinas 1,041 (98.0% spent), Zedillo 3,946 (94.9%), Fox 1,799 (83.0%), Calderón 4,344 (95.0%), Peña Nieto 23,596 (78.7%), López Obrador 11,305 (53.6%), Sheinbaum 5,284 (55.0%)">
</picture>

The confidence band is **29.3% to 35.2%**. 208 of the 602 transitories were classified by reading them one by one, and 57 of those readings are uncertain. The kernel recomputes the total as if every uncertain reading were wrong, first in one direction and then in the other.

<details>
<summary><b>How the 602 transitories were classified</b></summary>

| Class | Transitories | Words | Example |
| - | -: | -: | - |
| Done | 191 | 4,492 | "entrará en vigor al día siguiente de su publicación" |
| Expired or overridden | 308 | 33,420 | "el Congreso … en un plazo de 180 días" (from 2015) |
| In force | 103 | 13,403 | judicial elections of 2028; Infonavit loans; "derechos laborales serán respetados" |

- **394 by rules**, such as "enters into force the next day" or "within 180 days". The kernel audits every rule-based date against the cut-off and against the decree's own publication date.
- **208 by reading**, each with a written reason in [`data/revision/transitorios_manual.json`](data/revision/transitorios_manual.json). 192 are the ones no rule could decide. The other 16 are rule decisions that a pre-publication audit of all 245 non-trivial rule cases found wrong, all in the same direction: the rule took the *first* deadline and missed that the same transitory runs to 2028 or 2033. Fixing them moved the figure from 35.4% to 30.8%.
- Of the deadlines that expired, **79 were addressed to the Congreso de la Unión**. Whether Congress met them is not checked yet.

What the reading found:

- **The Federal District's laws are still alive.** A 2016 transitory keeps "the norms applicable to the Distrito Federal" in force until they are replaced. The *Código Civil para el Distrito Federal* still governs Mexico City.
- **Deadlines waiting for laws that never came.** The general laws on civil registries and on civic justice (both 2017) had deadlines, and the deadlines passed. Chile's version is the transitory still waiting for the Mining Code of 1983.

</details>

### It contradicts itself

**Art. 94 vs Art. 97. The Supreme Court presidency lasts two years. It also lasts four.**

| | Art. 94, para. 3 | Art. 97 |
| - | - | - |
| **Text** | "La presidencia de la Corte se renovará **cada dos años** de manera rotatoria en función del número de votos que obtenga cada candidatura" | "**Cada cuatro años**, el **Pleno elegirá** de entre sus miembros al Presidente … el cual no podrá ser reelecto para el período inmediato posterior." |
| **Says** | every two years, rotating by popular vote count | every four years, elected by the full court |
| **Last touched** | DOF 02-06-2026 | DOF 31-12-1994 (the 2024 reform edited Art. 97 and left this paragraph alone) |

Two judicial reforms (2024 and 2026) patched Art. 94. Neither ran `grep "Presidente de la Suprema Corte"`.

```lean
theorem art94_art97_inconsistentes :
    ¬ ∃ p : Presidencia, Cumple art94 p ∧ Cumple art97 p := by
  intro ⟨p, ⟨hp94, _⟩, ⟨hp97, _⟩⟩
  have h : (2 : Nat) = 4 := hp94.symm.trans hp97
  exact absurd h (by decide)
```

It reduces to `2 = 4`. A second theorem shows the mechanisms clash too (popular vote vs election by the full court), for anyone who wants to defend a flexible term. In practice the later rule wins (*lex posterior*). The text still says both. [`PresidenciaSCJN.lean`](Leanstitucion/Hallazgos/PresidenciaSCJN.lean)

### It points at things that no longer exist

**The Distrito Federal did not die. It was aliased.** The 2016 Mexico City reform did not rewrite the mentions of the DF. It added a transitory saying every reference to the Distrito Federal "shall be understood as made to the Ciudad de México":

```c
#define DISTRITO_FEDERAL CIUDAD_DE_MEXICO  /* TODO(2016): refactor */
```

Ten years later, 6 provisions in force still say "Distrito Federal". The alias saves all but one. **Art. 73, fr. VIII, 2o.** still has the head of government report to the "Asamblea Legislativa del Distrito Federal". Through the alias that reads "Asamblea Legislativa de la Ciudad de México", a body that **never existed**: since 2018 it is the *Congreso de la Ciudad de México*. A dangling pointer, produced by the preprocessor. [`DistritoFederal.lean`](Leanstitucion/Hallazgos/DistritoFederal.lean)

```lean
theorem ALDF_puntero_colgante :
    existe .asambleaLegislativaDF corte = false ∧
    existe (aliasCDMX .asambleaLegislativaDF) corte = false := by decide
```

**A race condition in January 2016.** The UMA paragraph (Art. 26-B) was published on 27-01-2016 and says "Distrito Federal". The Mexico City reform came out on 29-01-2016. Two PRs merged 48 hours apart: the first was born naming an entity with two days to live.

<details>
<summary><b>12 typos kept on purpose, 22 tombstones, and the 1917 setup script</b></summary>

The Cámara de Diputados keeps **12 errata** marked `(sic DOF …)`, with the date each one was born. Three shipped in 1917. [`Sic.lean`](Leanstitucion/Hallazgos/Sic.lean)

| Art. | Typo | Open since |
| - | - | - |
| 47 | "El Estado **del** (sic) Nayarit" | 1917 (109 years) |
| 72 | "discutido de nuevo por ésta**,,**" | 1917 |
| 123 | "**dosicentos** habitantes" | 1978 |
| 28 | "asociaciones … de **beneficiencia**" | 1993 |
| 90 | "**La** (sic) **leyes** determinarán" | 2007 |

**22 "Se deroga." stubs.** Repealing does not delete: the stub stays so nothing gets renumbered, because secondary laws cite fractions by number. A kernel does not reuse syscall numbers for the same reason. Art. 27 holds six of them, from the 1992 land reform. [`Derogados.lean`](Leanstitucion/Hallazgos/Derogados.lean)

**The 19 transitories of 1917 are still printed.** "Congress shall elect the Justices of the Supreme Court … in the month of May" (of 1917). "The Ministry of Justice is abolished." 2,056 words of `setup.sh`, still in the repo a century later. The fourteenth was *amended* in 1921: a hotfix to a migration script that had already run.

**`git log` trivia.** Art. 73 (powers of Congress) has 74 distinct reform dates and 103 provisions, and never repeals anything: it appends `XXIX-A`, `XXIX-B` … `XXIX-Z`. 18 articles are untouched since 1917, including Art. 136: "This Constitution shall not lose its force and vigor…". The only test that never failed.

</details>

The full list, including findings not yet proved, is in [`docs/HALLAZGOS.md`](docs/HALLAZGOS.md) (in Spanish).

### Every reform, replayed byte by byte — and mutation-tested

The Supreme Court (SCJN) publishes a chronological compilation: one PDF per article containing every dated version since 1917. Parsed by position (the version label sits in the left margin, outside the body column), it yields **155 histories** — the 136 articles plus the 19 transitories of 1917 — and **1,036 dated versions**.

Each version is stored as a list of edits over the previous one: **881 reforms, 16,383 edits** in total. The kernel replays every history from its 1917 original, checking length and fingerprint after **each** reform, and proves the final text equals the SCJN's latest version byte for byte (`aXXX_ok`, one per article).

Then the histories are sabotaged. Breaking the first edit of every reform five ways — shift it, drop it, flip a bit, delete one byte too many, apply it twice — produces **4,405 mutants**. The kernel rejects **4,038**. The other **367 survive, and every one of them is equivalent**: applied to the same text it produces exactly the same bytes as the original edit, so it is a second spelling of the same change, not a false history that slipped through. **Zero non-equivalent mutants survive** (`suma_clasificaciones_todas`, with the exact count per article in each generated file).

Cross-checking the two official sources against each other: **84 of the 136 articles are identical** between the SCJN compilation and the Cámara edition once typography is normalised ([`data/processed/cotejo.json`](data/processed/cotejo.json)); most of the rest differ only in typography. One open case is documented in [`docs/HALLAZGOS.md`](docs/HALLAZGOS.md): in the SCJN's 2024 version of Art. 99 a sentence about the Tribunal's staff relations appears twice in a row; the Cámara text has it once. Which printing is faithful to the DOF decree has not been settled here, so no claim is made about it.

On top of the replayed text sits a small language for writing reforms against it:

```lean
cita presidencia_cuatro_1994 : art 97 al 19941231 dice "Cada cuatro años, el Pleno elegirá"

iniciativa Dosicentos "Reforma que corrige la errata «dosicentos» del art. 123" al 20270101 where
  en art 123 reemplaza "dosicentos (sic)" por "doscientos"

#revisa Dosicentos   -- meta-level warnings (extinct institutions, UMA, ambiguous targets)
#prueba Dosicentos   -- re-checks every registered invariant in the kernel, post-reform
```

`cita` generates a kernel theorem that the quoted bytes stood in that article on that date. `iniciativa` refuses to elaborate unless the replaced text exists in the article at that date, and generates the reformed history plus kernel proofs that it replays correctly. Three examples live in [`Leanstitucion/Iniciativas/`](Leanstitucion/Iniciativas/): aligning Art. 97 with Art. 94, removing the ALDF from Art. 73-VIII, and fixing "dosicentos".

## How it works

1. `scripts/descargar_cpeum.py` downloads the official PDF from the Cámara de Diputados and records its SHA-256.
2. `scripts/extraer_texto.py` and `scripts/segmentar.py` split it into 136 articles, 1,661 provisions with their DOF reform dates, and 159 reform decrees with 602 transitories.
3. `scripts/escanear_codigo_muerto.py` and `scripts/transitorios.py` classify every provision, then apply the hand readings from `data/revision/`.
4. `scripts/descargar_scjn.py` downloads the SCJN's 161 per-article PDFs (hashes in [`data/MANIFEST.json`](data/MANIFEST.json)); `scripts/historia_scjn.py` separates the margin label of each version from the body text and dates it; `scripts/cotejar_fuentes.py` diffs the SCJN's latest text against the Cámara's.
5. `scripts/generar_lean.py`, `scripts/generar_lean_transitorios.py` and `scripts/generar_lean_historia.py` write it all as Lean. Snapshot text enters the kernel as a `List Nat` of code points (`txt!"…"`), and history text as a single Nat in base 256 (`bytes!"…"`), so splicing a reform or checking a quote is arithmetic the kernel decides.
6. `lake build` checks every quote against the text, audits every date, replays all 155 histories from 1917, classifies all 4,405 mutants, and proves every count and percentage in this README.

No Mathlib, no `sorry`, no `native_decide`, no custom axioms. [`Audit.lean`](Audit.lean) prints the axioms of all 377 theorems: 208 use none, 169 use only `propext`. [`scripts/audit.sh`](scripts/audit.sh) fails the build otherwise. Technical details are in [`docs/REFERENCE.md`](docs/REFERENCE.md).

The kernel audit has already paid for itself. On its first run `fechas_coherentes` **failed**: the classifier was reading "según Decreto publicado el 3 de octubre de 1990" as a deadline, and marking transitories expired by dates older than their own decree. The build stayed red until the bug was fixed.

```lean
theorem fechas_coherentes : transitorios.all Transitorio.coherente = true := by decide +kernel

theorem pct_documento :
    puntosBasicos gastadoDocumento palabrasDocumento = 3076 ∧
    puntosBasicos gastadoDocumentoMin palabrasDocumento = 2930 ∧
    puntosBasicos gastadoDocumentoMax palabrasDocumento = 3519 := by decide +kernel
```

If the next reform moves any number, `lake build` fails and someone has to update the theorem. The diff of the Constitution becomes a diff of theorems.

## Run it

Needs [elan](https://github.com/leanprover/elan) (Lean 4.36.0) and Python with `pypdf` and `cryptography` ([`requirements.txt`](requirements.txt); some SCJN PDFs are AES-encrypted without a user password).

```bash
lake build                         # check every quote, date, replay and number
lake exe reporte                   # print the summary
bash scripts/audit.sh              # no sorry, no native_decide, standard axioms only, source hashes
make descargar-scjn                # download the SCJN's 161 per-article PDFs
make datos                         # rebuild data/ and the generated Lean from both PDFs' sets
python3 scripts/readme_assets.py   # redraw the images in this README from data/
```

## How it was made

- Follows [chiLEAN](https://github.com/maria-rcks/chiLEAN), which did this for the Constitution of Chile, and [leanvidhan](https://github.com/Kuberwastaken/leanvidhan), for India. "Spent" uses chiLEAN's definition. One difference matters when comparing: in Chile the transitory provisions are part of the constitution itself. In Mexico they travel with each reform decree and the Cámara compiles them. Leave them out and the figure is 2.7%.
- The snapshot text is the Cámara's official compiled edition, last reform DOF 07-10-2026. The histories come from the SCJN's chronological compilation, cross-checked against the Cámara text (84 of 136 articles identical modulo typography; see the open Art. 99 case above).
- Quotes, dates, replays and arithmetic are checked by the kernel. Whether a transitory is spent is a judgment: by rule for 394, by an AI-assisted reading for 208. No lawyer has reviewed the readings.
- "Spent" measures the *text*, not all its *effects*. A transitory saying "cases already filed continue under the old law" can still govern pending cases. The reading kept those as in force when a case could still be open.
- The images above are generated from `data/` by `scripts/readme_assets.py`.

## Limits

This is a model of the wording. It knows nothing about case law, the Supreme Court, or how practice resolves a clash. It is not an official edition and not legal advice. The kernel verifies the histories against the *extracted* SCJN version texts; whether extraction matches the printed PDF is the trust boundary (one case, Art. 99, is documented as open). The 602 reform-decree transitories are classified from the Cámara snapshot, not replayed.

## Sources and license

Code and proofs: [Apache 2.0](LICENSE). Constitutional text: not subject to copyright (Ley Federal del Derecho de Autor, art. 14, fr. VIII), from the [Cámara de Diputados](https://www.diputados.gob.mx/LeyesBiblio/pdf/CPEUM.pdf) and the [SCJN's chronological compilation](https://www.scjn.gob.mx/constitucion-politica-de-los-estados-unidos-mexicanos). See [NOTICE](NOTICE).

<p align="center"><sub>"Esta Constitución no perderá su fuerza y vigor, aun cuando por alguna rebelión se interrumpa su observancia." (Art. 136)<br>
Nor does it lose it over a red <code>lake build</code>. But it helps to know.</sub></p>
