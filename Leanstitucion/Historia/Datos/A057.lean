-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del art. 57: 0 reformas, 0 ediciones. -/
def a057 : Historia := ⟨"57",
  ⟨0x2e65746e656c707573206e7520a1c3726967656c65206573206f697261746569706f727020726f64616e6573206164616320726f50202d2e3735202e747241, 63⟩,
  [],
  ⟨0x2e65746e656c707573206e7520a1c3726967656c65206573206f697261746569706f727020726f64616e6573206164616320726f50202d2e3735202e747241, 63⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a057_ok : a057.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a057_clasificacion : a057.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
