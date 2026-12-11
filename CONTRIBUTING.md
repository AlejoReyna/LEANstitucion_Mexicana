# Contribuir a LEANstitución Mexicana

## Antes de abrir un PR

```bash
make datos      # regenera data/processed y Datos/Unidades.lean desde el PDF
lake build      # verifica todo; un teorema roto = build roto
```

## Cómo agregar un hallazgo

1. **Cita verbatim.** Agrega la unidad a `Leanstitucion/Datos/Fragmentos.lean` con `txt!"…"`.
   Sólo normaliza espacios y repara palabras partidas por el PDF. Los `(sic …)` se conservan.
   Corre `python3 scripts/verificar_fragmentos.py`.
2. **Anclaje textual.** Un teorema `X_dice_Y : unidad.dice (txt!"frase") = true := by decide`.
3. **Modelo + teorema lógico** (si aplica). Tipos pequeños y explícitos, y el teorema enunciado
   como `¬ ∃ mundo, Cumple a mundo ∧ Cumple b mundo`.
4. **Docstring.** Explica en español el salto de "dice" a "significa". Es la parte discutible y
   tiene que quedar a la vista.
5. Registra el hallazgo en `docs/HALLAZGOS.md`.

## Reglas del kernel

- Prohibidos `sorry`, `native_decide`, `axiom` y `implemented_by` en pruebas. El CI los rechaza.
- Nada de Mathlib. Si de verdad hace falta un lema, se escribe aquí.
- Las tácticas permitidas son las de núcleo: `decide`, `decide +kernel`, `rfl`, `simp`, `omega`,
  `cases` e `induction`.
- Si `decide` se vuelve lento, achica el fragmento antes de subir `maxRecDepth`.

## Cuando hay una reforma nueva

1. `make descargar && make datos`
2. `lake build`. Lo esperado es que fallen los teoremas de `Metricas/` con cifras viejas.
3. Actualiza las cifras y explica en el PR **qué cambió en la Constitución**.
4. Si un fragmento ya no aparece en el texto, `verificar_fragmentos.py` lo marca: quizá el
   hallazgo se corrigió. 🎉 Muévelo a una sección "Resueltos" con la fecha del DOF.

## Estilo

- Identificadores en español sin acentos (`art94_p3`, `puntoColgante`). Los docstrings sí llevan acentos.
- Fechas siempre con `dof d m aaaa`.
- Humor sobre el texto, nunca sobre personas.
