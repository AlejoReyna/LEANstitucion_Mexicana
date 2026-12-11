-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del art. 80: 0 reformas, 0 ediciones. -/
def a080 : Historia := ⟨"80",
  ⟨0x222e736f6e61636978654d20736f64696e5520736f646174734520736f6c2065642065746e656469736572502220a1c372616e696d6f6e656420657320657571202c6f7564697669646e69206f6c6f73206e75206e65206eb3c3696e5520616c206564206f7669747563656a45207265646f50206f6d6572707553206c6564206f6963696372656a65206c6520617469736f706564206553202d2e3038202e747241, 162⟩,
  [],
  ⟨0x222e736f6e61636978654d20736f64696e5520736f646174734520736f6c2065642065746e656469736572502220a1c372616e696d6f6e656420657320657571202c6f7564697669646e69206f6c6f73206e75206e65206eb3c3696e5520616c206564206f7669747563656a45207265646f50206f6d6572707553206c6564206f6963696372656a65206c6520617469736f706564206553202d2e3038202e747241, 162⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a080_ok : a080.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a080_clasificacion : a080.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
