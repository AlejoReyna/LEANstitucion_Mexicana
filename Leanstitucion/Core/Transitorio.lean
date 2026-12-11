import Leanstitucion.Core.Fecha

/-!
# Transitorios de decretos de reforma

Un transitorio es código de migración: corre una vez, en la ventana entre la reforma y el
régimen definitivo. Si la ventana ya cerró, sigue impreso pero ya no ejecuta nada.

Clasificación (ver `scripts/transitorios.py`):

* `agotado`: efecto instantáneo ya consumado ("entrará en vigor al día siguiente…").
* `vencido`: tenía plazo o fecha, y ya pasó ("en un plazo de 180 días…").
* `vigente`: el plazo o la fecha aún no llega, o es un régimen permanente.
* `indeterminado`: ninguna regla aplica; requiere lectura humana. (Tras la revisión de
  `data/revision/transitorios_manual.json` no queda ninguno.)
-/

namespace Leanstitucion

inductive ClaseTransitorio
  | agotado | vencido | vigente | indeterminado
  deriving DecidableEq, Repr, Inhabited

structure Transitorio where
  publicacion : Fecha
  palabras : Nat
  clase : ClaseTransitorio
  /-- Fecha límite calculada (plazo o fecha explícita), si la hay. -/
  limite : Option Fecha := none
  /-- Clasificado por lectura con confianza media: podría estar en la otra clase. -/
  dudoso : Bool := false
  deriving Repr

namespace Transitorio

/-- Auditoría de fechas: lo que el clasificador dice debe ser coherente con el corte.
    * `vencido`/`agotado` con límite ⇒ el límite ya pasó.
    * `vigente` con límite ⇒ el límite es posterior al corte.
    * Ningún límite es anterior a la publicación del decreto. -/
def coherente (t : Transitorio) : Bool :=
  match t.clase, t.limite with
  | .vencido, some l => decide (l ≤ corte) && decide (t.publicacion ≤ l)
  | .agotado, some l => decide (l ≤ corte) && decide (t.publicacion ≤ l)
  | .vigente, some l => decide (corte < l)
  | _, _ => true

def esMuerto (t : Transitorio) : Bool :=
  match t.clase with
  | .agotado | .vencido => true
  | _ => false

end Transitorio

end Leanstitucion
