-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- Historia del art. 126: 0 reformas, 0 ediciones. -/
def a126 : Historia := ⟨"126",
  ⟨0x2e726f69726574736f702079656c20616c20726f70206f64616e696d7265746564206f206f74736575707573657250206c65206e65206f6469646e6572706d6f6320a9c3747365206f6e20657571206f6e75676c61206f676170206573726563616820a1c372646f70206f4e202d202e363231202e747241, 120⟩,
  [],
  ⟨0x2e726f69726574736f702079656c20616c20726f70206f64616e696d7265746564206f206f74736575707573657250206c65206e65206f6469646e6572706d6f6320a9c3747365206f6e20657571206f6e75676c61206f676170206573726563616820a1c372646f70206f4e202d202e363231202e747241, 120⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a126_ok : a126.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 0 mutantes, 0 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a126_clasificacion : a126.clasificacion = ⟨0, 0, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
