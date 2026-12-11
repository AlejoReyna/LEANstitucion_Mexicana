import Leanstitucion.Lenguaje.Metanivel

/-!
# `bytes!"…"`: una cadena como `Historia.Bytes`

    (bytes!"cada dos años") : Leanstitucion.Historia.Bytes

El elaborador codifica la cadena a su número en base 256 en tiempo de elaboración,
así que el término que ve el kernel ya es un literal `⟨n, len⟩`: nada de decodificar
UTF-8 dentro del kernel. Es el mismo truco que `txt!` en `Core/Texto.lean`, pero
para el modelo de la historia, donde el texto es un solo número.
-/
open Lean Elab Term

namespace Leanstitucion.Lenguaje

elab "bytes!" s:str : term => do
  let t := mkBytes s.getString
  return bytesExpr t

end Leanstitucion.Lenguaje
