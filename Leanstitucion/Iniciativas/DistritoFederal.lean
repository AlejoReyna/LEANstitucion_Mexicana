import Leanstitucion.Lenguaje.Revisa
import Leanstitucion.Lenguaje.Prueba
import Leanstitucion.Iniciativas.Pruebas

/-!
# Iniciativa: fuera la ALDF del art. 73-VIII

El hallazgo de `Hallazgos/DistritoFederal.lean` en forma de reforma: la fracción
VIII del art. 73 todavía manda informar a la «Asamblea Legislativa del Distrito
Federal». Por el alias de 2016 eso se lee «Asamblea Legislativa de la Ciudad de
México», un órgano que nunca existió; desde el 17-09-2018 es el Congreso de la
Ciudad de México. La segunda cláusula limpia, en la misma fracción, al Gobierno
del Distrito Federal.

`#revisa` avisa que el art. 73 todavía dice «Distrito Federal» dos veces más,
como entidad genérica junto a estados y municipios: esas menciones también
deberían decir Ciudad de México, pero ya son otra iniciativa — y el aviso queda
registrado aquí para que no se pierda.
-/

namespace Leanstitucion.Iniciativas

iniciativa CongresoCDMX
  "Reforma que sustituye en el art. 73-VIII las referencias al Distrito Federal y a su Asamblea Legislativa"
  al 20270101 where
  en art 73 reemplaza "el Gobierno del Distrito Federal" por "el Gobierno de la Ciudad de México"
  en art 73 reemplaza "a la Asamblea Legislativa del Distrito Federal" por "al Congreso de la Ciudad de México"

#revisa CongresoCDMX
#prueba CongresoCDMX

end Leanstitucion.Iniciativas
