-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del art. 86: 0 reformas, 0 ediciones. -/
def a086 : Historia := ⟨"86",
  ⟨0x2e6169636e756e657220616c20a1c37261746e657365727020657320657571206c652065746e61202c6eb3c3696e5520616c206564206f736572676e6f43206c6520a1c37261636966696c616320657571202c657661726720617375616320726f7020656c626169636e756e6572207365206f6cb3c373206163696c62bac370655220616c2065642065746e65646973657250206564206f67726163206c45202d202e3638202e747241, 170⟩,
  [],
  ⟨0x2e6169636e756e657220616c20a1c37261746e657365727020657320657571206c652065746e61202c6eb3c3696e5520616c206564206f736572676e6f43206c6520a1c37261636966696c616320657571202c657661726720617375616320726f7020656c626169636e756e6572207365206f6cb3c373206163696c62bac370655220616c2065642065746e65646973657250206564206f67726163206c45202d202e3638202e747241, 170⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a086_ok : a086.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a086_clasificacion : a086.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
