-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- DOF 06-04-1990: 1 ediciones. -/
def t19_r01 : Reforma := ⟨19900406, [
    ⟨0, 213, ⟨0x2d2e4f4e45564f4e4f4d49434544, 14⟩⟩], 14, 0x2d2e4f4e45564f4e4f4d49434544⟩

/-- Historia del transitorio 19 de 1917: 1 reformas, 1 ediciones. -/
def t19 : Historia := ⟨"T19",
  ⟨0x2e6eb3c3696e5520616c206564206f736572676e6f43202e48206c612061727574616c736967654c2056494c20616c206564206f73656365722072656d697270206c6564207269747261702061206eb3c3696375746974736e6f432061747365206564203837206f6c7563adc3747241206c656420736f6e696d72a9c37420736f6c206e6520736f72626d65696d203733206e6f6320a1c37261726765746e692065732065746e656e616d726550206eb3c36973696d6f4320614c202d2e204f4e45564f4e204f4d49434544204f4c554349545241, 213⟩,
  [t19_r01],
  ⟨0x2d2e4f4e45564f4e4f4d49434544, 14⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem t19_ok : t19.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 5 mutantes, 3 rechazados,
2 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem t19_clasificacion : t19.clasificacion = ⟨5, 3, 2, 0, 2⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
