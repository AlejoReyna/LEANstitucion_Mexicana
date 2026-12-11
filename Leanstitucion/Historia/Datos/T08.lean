-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del transitorio 8 de 1917: 0 reformas, 0 ediciones. -/
def t08 : Historia := ⟨"T8",
  ⟨0x2e726f676976206e652073656c617574636120736579656c2073616c20612065736f646ea1c374656a7573202c7365746e6569646e6570206e6572656976757473652065757120736f7261706d6120736f6c20a1c37265766c6f736572202c6eb3c36963614e20616c20656420616963697473754a206564206574726f4320616d657270755320614c202d2e6f38202e747241, 147⟩,
  [],
  ⟨0x2e726f676976206e652073656c617574636120736579656c2073616c20612065736f646ea1c374656a7573202c7365746e6569646e6570206e6572656976757473652065757120736f7261706d6120736f6c20a1c37265766c6f736572202c6eb3c36963614e20616c20656420616963697473754a206564206574726f4320616d657270755320614c202d2e6f38202e747241, 147⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem t08_ok : t08.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem t08_clasificacion : t08.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
