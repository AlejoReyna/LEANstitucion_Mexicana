-- GENERADO por scripts/generar_lean_historia.py desde la compilación de la SCJN. No editar.
import Leanstitucion.Historia.Mutacion

set_option maxRecDepth 100000

namespace Leanstitucion.Historia.Datos
open Leanstitucion.Historia

/-- DOF 29-01-2016: 3 ediciones. -/
def a120_r01 : Reforma := ⟨20160129, [
    ⟨5, 6, ⟨0x2d2e303231, 5⟩⟩,
    ⟨15, 12, ⟨0x736572616c75746974, 9⟩⟩,
    ⟨32, 7, ⟨0x736176697461726564656620736564616469746e652073616c20656420736f7669747563656a652073657265646f70, 47⟩⟩], 144, 0x1611540dda4fb98ad6739bc3ee69dd85⟩

/-- Historia del art. 120: 1 reformas, 3 ediciones. -/
def a120 : Historia := ⟨"120",
  ⟨0x2e73656c61726564656620736579656c2073616c2072696c706d7563207265636168207920726163696c627570206120736f646167696c626f206ea1c374736520736f646174734520736f6c206564207365726f64616e7265626f4720736f4c202d202e303231202e747241, 108⟩,
  [a120_r01],
  ⟨0x2e73656c61726564656620736579656c2073616c2072696c706d7563207265636168207920726163696c627570206120736f646167696c626f206ea1c374736520736176697461726564656620736564616469746e652073616c20656420736f7669747563656a652073657265646f7020736f6c20656420736572616c7574697420736f4c202d2e303231202e747241, 144⟩⟩

/-- Repetir las reformas desde 1917 pasa por cada versión de la SCJN y llega, byte por byte, al texto vigente. -/
theorem a120_ok : a120.ok = true := by decide +kernel

/-- Clasificación de mutantes de este artículo: 5 mutantes, 5 rechazados,
0 sobrevivientes equivalentes y 0 no equivalentes. -/
theorem a120_clasificacion : a120.clasificacion = ⟨5, 5, 0, 0, 0⟩ := by decide +kernel

end Leanstitucion.Historia.Datos
