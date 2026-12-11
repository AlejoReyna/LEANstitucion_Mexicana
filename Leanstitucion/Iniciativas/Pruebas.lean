import Leanstitucion.Lenguaje.Prueba
import Leanstitucion.Historia.Indice

/-!
# Pruebas: así está hoy el texto vigente de la SCJN

Cada `prueba` es un teorema `decide +kernel` sobre el texto vigente
(`textoAl … 99991231`): si la SCJN publicara otra redacción, dejaría de compilar.
Al correr `#prueba <iniciativa>`, el kernel reevalúa estas mismas afirmaciones
sobre el texto ya reformado; las que una iniciativa corrige a propósito se
reportan como «dejarían de cumplirse», que para esos casos es lo esperado.

Los offsets son en bytes UTF-8 y los fijó el generador de citas (`cita` los
busca solo; aquí quedan escritos porque la forma `prueba` acepta cualquier
expresión `Bool`).
-/

namespace Leanstitucion.Iniciativas

open Leanstitucion.Historia Leanstitucion.Historia.Datos

/-- El art. 94 dice que la presidencia de la Corte se renueva cada dos años. -/
prueba art94_dos_anios : (a094.textoAl 99991231).enPos 804 (bytes!"cada dos años")

/-- El art. 94 abre el párrafo con «La presidencia de la Corte se renovará». -/
prueba art94_presidencia : (a094.textoAl 99991231).enPos 764 (bytes!"La presidencia de la Corte se renovará")

/-- El art. 97 dice que la presidencia dura cuatro años. -/
prueba art97_cuatro_anios : (a097.textoAl 99991231).enPos 2974 (bytes!"Cada cuatro años")

/-- El art. 97 dice que al Presidente lo elige el Pleno. -/
prueba art97_pleno_elige : (a097.textoAl 99991231).enPos 2993 (bytes!"el Pleno elegirá de entre sus miembros al Presidente")

/-- El art. 73-VIII aún cita a la Asamblea Legislativa del Distrito Federal. -/
prueba art73_aldf : (a073.textoAl 99991231).enPos 3052 (bytes!"Asamblea Legislativa del Distrito Federal")

/-- El art. 123 fija la jornada máxima en ocho horas. -/
prueba art123_jornada : (a123.textoAl 99991231).enPos 868 (bytes!"La duración de la jornada máxima será de ocho horas")

/-- El art. 123 trae «dosicentos (sic)». -/
prueba art123_dosicentos : (a123.textoAl 99991231).enPos 8135 (bytes!"dosicentos (sic)")

end Leanstitucion.Iniciativas
