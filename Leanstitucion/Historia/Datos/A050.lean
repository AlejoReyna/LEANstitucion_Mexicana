-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del art. 50: 0 reformas, 0 ediciones. -/
def a050 : Historia := ⟨"50",
  ⟨0x2e7365726f64616e6573206564206172746f207920736f6461747570696420656420616e75202c736172616da1c34320736f64206e6520a1c37269646976696420657320657571202c6c6172656e6567206f736572676e6f43206e75206e6520617469736f70656420657320736f6e61636978654d20736f64696e5520736f646174734520736f6c206564206f766974616c736967656c207265646f70206c45202d2e3035202e747241, 170⟩,
  [],
  ⟨0x2e7365726f64616e6573206564206172746f207920736f6461747570696420656420616e75202c736172616da1c34320736f64206e6520a1c37269646976696420657320657571202c6c6172656e6567206f736572676e6f43206e75206e6520617469736f70656420657320736f6e61636978654d20736f64696e5520736f646174734520736f6c206564206f766974616c736967656c207265646f70206c45202d2e3035202e747241, 170⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a050_ok : a050.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a050_clasificacion : a050.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
