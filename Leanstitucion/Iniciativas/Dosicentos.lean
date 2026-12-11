import Leanstitucion.Lenguaje.Revisa
import Leanstitucion.Lenguaje.Prueba
import Leanstitucion.Iniciativas.Pruebas

/-!
# Iniciativa: «dosicentos» → «doscientos»

Una de las erratas con `(sic)` de `Hallazgos/Sic.lean`, en el art. 123: el
texto vigente según la SCJN trae «dosicentos (sic) habitantes». La iniciativa
reemplaza la cadena tal cual está en `textoAl` al 01-01-2027, `(sic)` incluido,
y deja la palabra bien escrita y sin marca.

El kernel comprueba las dos cosas que importan: que «dosicentos (sic)» está
en el art. 123 en esa fecha, y que la historia corregida se repite desde 1917
hasta el texto resultante.
-/

namespace Leanstitucion.Iniciativas

iniciativa Dosicentos
  "Reforma que corrige la errata «dosicentos» del art. 123"
  al 20270101 where
  en art 123 reemplaza "dosicentos (sic)" por "doscientos"

#revisa Dosicentos
#prueba Dosicentos

end Leanstitucion.Iniciativas
