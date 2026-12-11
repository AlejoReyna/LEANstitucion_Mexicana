import Leanstitucion.Lenguaje.Cita

/-!
# Citas de ejemplo

Cada `cita` es un teorema `decide +kernel` de que esas palabras están, byte por
byte, en el artículo en la fecha indicada, según la compilación de la SCJN.
Sin fecha, la cita es al texto vigente.
-/

namespace Leanstitucion.Iniciativas

/-- El art. 94 vigente renueva la presidencia cada dos años, por votos. -/
cita presidencia_dos_anios : art 94 dice "La presidencia de la Corte se renovará cada dos años de manera rotatoria"

/-- El art. 97, en su versión de 1994, la renovaba cada cuatro años, por el Pleno. -/
cita presidencia_cuatro_1994 : art 97 al 19941231 dice "Cada cuatro años, el Pleno elegirá de entre sus miembros al Presidente"

/-- El art. 73-VIII vigente aún cita a la Asamblea Legislativa del Distrito Federal. -/
cita aldf_en_art73 : art 73 dice "informará igualmente a la Asamblea Legislativa del Distrito Federal"

/-- El art. 123 vigente trae la errata «dosicentos (sic)». -/
cita dosicentos_en_art123 : art 123 dice "cuando su población exceda de dosicentos (sic) habitantes"

end Leanstitucion.Iniciativas
