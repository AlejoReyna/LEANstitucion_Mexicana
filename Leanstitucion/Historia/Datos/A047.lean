-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del art. 47: 0 reformas, 0 ediciones. -/
def a047 : Historia := ⟨"47",
  ⟨0x2e6369706554206564206f69726f746972726554206c652065746e656d6c61757463612065646e6572706d6f632065757120736574696dadc36c2079206c6169726f746972726574206eb3c369736e6574786520616c20a1c372646e6574207469726179614e20296369732028206c6564206f6461747345206c45202d202e3734202e747241, 134⟩,
  [],
  ⟨0x2e6369706554206564206f69726f746972726554206c652065746e656d6c61757463612065646e6572706d6f632065757120736574696dadc36c2079206c6169726f746972726574206eb3c369736e6574786520616c20a1c372646e6574207469726179614e20296369732028206c6564206f6461747345206c45202d202e3734202e747241, 134⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a047_ok : a047.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a047_clasificacion : a047.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
