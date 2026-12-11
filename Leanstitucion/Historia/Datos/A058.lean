-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- DOF 29-04-1933: 18 ediciones. -/
def a058_r01 : Reforma := ⟨19330429, [
    ⟨10, 4, ⟨0x61726150, 4⟩⟩,
    ⟨15, 7, ⟨0x726573, 3⟩⟩,
    ⟨19, 7, ⟨0x726f64616e6553, 7⟩⟩,
    ⟨27, 2, ⟨0x6573, 2⟩⟩,
    ⟨30, 2, ⟨0x6e6572656975716572, 9⟩⟩,
    ⟨40, 7, ⟨0x736f6c, 3⟩⟩,
    ⟨44, 6, ⟨0x736f6d73696d, 6⟩⟩,
    ⟨51, 6, ⟨0x736f7469736975716572, 10⟩⟩,
    ⟨62, 2, ⟨0x657571, 3⟩⟩,
    ⟨66, 7, ⟨0x6c65206f747065637865202c6f64617475706944207265732061726170, 29⟩⟩,
    ⟨99, 9, ⟨0x616c, 2⟩⟩,
    ⟨102, 2, ⟨0x2c64616465, 5⟩⟩,
    ⟨108, 9, ⟨0x657571, 3⟩⟩,
    ⟨112, 3, ⟨0xa1c3726573, 5⟩⟩,
    ⟨118, 5, ⟨0x616c, 2⟩⟩,
    ⟨121, 4, ⟨0x6564, 2⟩⟩,
    ⟨124, 3, ⟨0x61746e69657274, 7⟩⟩,
    ⟨132, 6, ⟨0x2e6eb3c3696363656c6520616c2065642061adc364206c6520736f64696c706d756320736fb1c361206f636e69632079, 48⟩⟩], 180, 0x407f4d9a9e2626d1f2623d4885a3eb8f⟩

/-- DOF 14-02-1972: 5 ediciones. -/
def a058_r02 : Reforma := ⟨19720214, [
    ⟨19, 7, ⟨0x726f64616e6573, 7⟩⟩,
    ⟨51, 10, ⟨0x73206f7469736975716572, 11⟩⟩,
    ⟨76, 9, ⟨0x2c6f64617475706964, 9⟩⟩,
    ⟨119, 3, ⟨0x0, 0⟩⟩,
    ⟨129, 8, ⟨0x0, 0⟩⟩], 170, 0x1c532d2563cd7f0f37621b703716c355⟩

/-- DOF 29-07-1999: 3 ediciones. -/
def a058_r03 : Reforma := ⟨19990729, [
    ⟨51, 11, ⟨0x736f7469736975716572, 10⟩⟩,
    ⟨118, 0, ⟨0x20616c, 3⟩⟩,
    ⟨124, 7, ⟨0x3532, 2⟩⟩], 167, 0x16f49bb0f50fa51ba4aca2507f19972c⟩

/-- Historia del art. 58: 3 reformas, 26 ediciones. -/
def a058 : Historia := ⟨"58",
  ⟨0x2e736fb1c36120736f64206164616320646174696d20726f7020a1c37261766f6e6572206573207365726f64616e6553206564206172616da1c34320614c202e736fb1c361206f7274617563206f677261636e65207573206e6520a1c3726172756420726f64616e65732061646143202d2e3835202e747241, 121⟩,
  [a058_r01, a058_r02, a058_r03],
  ⟨0x2e6eb3c3696363656c6520616c2065642061adc364206c6520736f64696c706d756320736fb1c36120353220656420616c20a1c372657320657571202c6461646520616c206564206c65206f747065637865202c6f646174757069642072657320617261702065757120736f746973697571657220736f6d73696d20736f6c206e657265697571657220657320726f64616e6573207265732061726150202d2e3835202e747241, 167⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a058_ok : a058.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 15 mutantes, 13 rechazados,
2 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a058_clasificacion : a058.clasificacion = ⟨15, 13, 2, 0, 2⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
