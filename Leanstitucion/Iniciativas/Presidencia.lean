import Leanstitucion.Lenguaje.Revisa
import Leanstitucion.Lenguaje.Prueba
import Leanstitucion.Iniciativas.Pruebas

/-!
# Iniciativa: que el art. 97 diga lo mismo que el art. 94

La contradicción documentada en `Hallazgos/PresidenciaSCJN.lean`: el art. 94
(la frase entró el 15-09-2024 y se retocó el 02-06-2026) renueva la presidencia
de la Corte cada dos años, por votos; el art. 97 (la frase es del 31-12-1994)
la renueva cada cuatro, elegida por el Pleno. Esta iniciativa sigue el criterio
de *lex posterior* que la propia Constitución ya aplica en la práctica y
reescribe el párrafo del art. 97 con el mecanismo del art. 94. La dirección
contraria —tocar el art. 94— se puede escribir igual de fácil; lo que el
lenguaje garantiza es que ambas cadenas existen tal cual en el texto vigente
de la SCJN y que la historia resultante se repite desde 1917 en el kernel.

`#prueba` reporta, como era de esperarse, que las invariantes del art. 97
dejarían de cumplirse: es el punto de la reforma.
-/

namespace Leanstitucion.Iniciativas

iniciativa PresidenciaDosAnios
  "Reforma que alinea el art. 97 con el art. 94: la presidencia de la Corte se renueva cada dos años, por votación"
  al 20270101 where
  en art 97 reemplaza "Cada cuatro años, el Pleno elegirá de entre sus miembros al Presidente de la Suprema Corte de Justicia de la Nación, el cual no podrá ser reelecto para el período inmediato posterior."
    por "La presidencia de la Corte se renovará cada dos años de manera rotatoria en función del número de votos que obtenga cada candidatura en la elección respectiva, correspondiendo la presidencia a quienes alcancen mayor votación."

#revisa PresidenciaDosAnios
#prueba PresidenciaDosAnios

end Leanstitucion.Iniciativas
