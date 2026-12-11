-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- DOF 29-04-1933: 1 ediciones. -/
def a051_r01 : Reforma := ⟨19330429, [
    ⟨110, 3, ⟨0x73657274, 4⟩⟩], 151, 0x3235e37d6533d4ba52cfabd2ea75a23d⟩

/-- DOF 06-12-1977: 5 ediciones. -/
def a051_r02 : Reforma := ⟨19771206, [
    ⟨115, 6, ⟨0x2e736fb1c361, 6⟩⟩,
    ⟨122, 3, ⟨0x726f50, 3⟩⟩,
    ⟨126, 3, ⟨0x61646163, 4⟩⟩,
    ⟨131, 10, ⟨0x6f64617475706964, 8⟩⟩,
    ⟨140, 10, ⟨0x2e65746e656c707573206e7520a1c3726967656c65206573202c6f697261746569706f7270, 37⟩⟩], 177, 0x544d931ce1e5e2a4a29c283adb85abe8⟩

/-- Historia del art. 51: 2 reformas, 6 ediciones. -/
def a051 : Historia := ⟨"51",
  ⟨0x2e736f6e61636978656d20736f6e6164616475696320736f6c20726f70202c736fb1c36120736f64206164616320646164696c61746f74207573206e6520736f7463656c65202c6eb3c36963614e20616c206564207365746e61746e6573657270657220656420a1c372646e6f706d6f6320657320736f64617475706944206564206172616da1c34320614c202d2e3135202e747241, 150⟩,
  [a051_r01, a051_r02],
  ⟨0x2e65746e656c707573206e7520a1c3726967656c65206573202c6f697261746569706f7270206f64617475706964206164616320726f50202e736fb1c3612073657274206164616320646164696c61746f74207573206e6520736f7463656c65202c6eb3c36963614e20616c206564207365746e61746e6573657270657220656420a1c372646e6f706d6f6320657320736f64617475706944206564206172616da1c34320614c202d2e3135202e747241, 177⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a051_ok : a051.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 10 mutantes, 9 rechazados,
1 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a051_clasificacion : a051.clasificacion = ⟨10, 9, 1, 0, 1⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
