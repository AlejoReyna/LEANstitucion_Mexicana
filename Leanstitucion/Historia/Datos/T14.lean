-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- DOF 08-07-1921: 5 ediciones. -/
def t14_r01 : Reforma := ⟨19210708, [
    ⟨11, 6, ⟨0x6164657551, 5⟩⟩,
    ⟨17, 10, ⟨0x6164696d6972707573, 9⟩⟩,
    ⟨27, 3, ⟨0x616c, 2⟩⟩,
    ⟨30, 12, ⟨0x61adc37261746572636553, 11⟩⟩,
    ⟨45, 51, ⟨0x2e616963697473754a, 9⟩⟩], 54, 0x79dfceb9bef1717df91e40962c106db2⟩

/-- Historia del transitorio 14 de 1917: 1 reformas, 5 ediciones. -/
def t14 : Historia := ⟨"T14",
  ⟨0x2e73657472412073616c6c65422079206163696c62bac350206eb3c3696363757274736e49206564207920616963697473754a206564207361adc372617465726365532073616c20736164696d6972707573206e6164657551202d2e6f3431202e747241, 100⟩,
  [t14_r01],
  ⟨0x2e616963697473754a2065642061adc3726174657263655320616c206164696d6972707573206164657551202d2e6f3431202e747241, 54⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem t14_ok : t14.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 5 mutantes, 5 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem t14_clasificacion : t14.clasificacion = ⟨5, 5, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
