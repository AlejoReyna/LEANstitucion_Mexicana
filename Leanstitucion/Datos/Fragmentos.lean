import Leanstitucion.Core.Estructura

/-!
# Fragmentos verbatim (curados)

Citas literales del texto vigente (DOF 07-10-2026), con el espacio en blanco normalizado y
los cortes de palabra del PDF reparados ("públi co" → "público"). Nada más se toca: los
"(sic …)" de la Cámara se conservan, porque son parte del texto oficial.

`scripts/verificar_fragmentos.py` comprueba en CI que cada fragmento sigue apareciendo,
tal cual, en el texto descargado. Si una reforma lo cambia, el CI lo detecta.
-/

-- Las citas largas son listas literales de ~500 elementos.
set_option maxRecDepth 10000

namespace Leanstitucion.Datos

def art94_p3 : Unidad where
  articulo := 94
  etiqueta := "párrafo tercero"
  reformas := [dof 31 12 1994, dof 6 6 2019, dof 15 9 2024, dof 2 6 2026]
  texto := txt!"La Suprema Corte de Justicia de la Nación se compondrá de nueve integrantes, Ministras y Ministros, y funcionará en Pleno; también, con aprobación del Pleno, podrá funcionar en dos secciones. La presidencia de la Corte se renovará cada dos años de manera rotatoria en función del número de votos que obtenga cada candidatura en la elección respectiva, correspondiendo la presidencia a quienes alcancen mayor votación."

/-- Sin anotación de reforma propia en el texto vigente. Lo atribuimos a la reforma judicial
de DOF 31-12-1994 (pendiente de confirmar contra el sumario de reformas por artículo); lo
seguro es que ni la reforma de DOF 15-09-2024 ni la de DOF 02-06-2026 lo tocaron. -/
def art97_presidencia : Unidad where
  articulo := 97
  etiqueta := "párrafo «Cada cuatro años…»"
  reformas := [dof 31 12 1994]
  estado := .sombreada
  texto := txt!"Cada cuatro años, el Pleno elegirá de entre sus miembros al Presidente de la Suprema Corte de Justicia de la Nación, el cual no podrá ser reelecto para el período inmediato posterior."

def art73_VIII_2o : Unidad where
  articulo := 73
  etiqueta := "fracción VIII, numeral 2o."
  estado := .zombi
  texto := txt!"2o. Aprobar anualmente los montos de endeudamiento que deberán incluirse en la ley de ingresos, que en su caso requiera el Gobierno del Distrito Federal y las entidades de su sector público, conforme a las bases de la ley correspondiente. El Ejecutivo Federal informará anualmente al Congreso de la Unión sobre el ejercicio de dicha deuda a cuyo efecto el Jefe de Gobierno le hará llegar el informe que sobre el ejercicio de los recursos correspondientes hubiere realizado. El Jefe de Gobierno informará igualmente a la Asamblea Legislativa del Distrito Federal, al rendir la cuenta pública."

def art26_B_uma : Unidad where
  articulo := 26
  etiqueta := "apartado B, párrafo de la UMA"
  reformas := [dof 27 1 2016]
  estado := .zombi
  texto := txt!"El organismo calculará en los términos que señale la ley, el valor de la Unidad de Medida y Actualización que será utilizada como unidad de cuenta, índice, base, medida o referencia para determinar la cuantía del pago de las obligaciones y supuestos previstos en las leyes federales, de las entidades federativas y del Distrito Federal, así como en las disposiciones jurídicas que emanen de todas las anteriores."

def art73_XXIXW : Unidad where
  articulo := 73
  etiqueta := "fracción XXIX-W"
  reformas := [dof 26 5 2015]
  estado := .zombi
  texto := txt!"XXIX-W. Para expedir leyes en materia de responsabilidad hacendaria que tengan por objeto el manejo sostenible de las finanzas públicas en la Federación, los Estados, Municipios y el Distrito Federal, con base en el principio establecido en el párrafo segundo del artículo 25;"

def art47_nayarit : Unidad where
  articulo := 47
  etiqueta := "párrafo único"
  texto := txt!"Artículo 47. El Estado del (sic DOF 05-02-1917) Nayarit tendrá la extensión territorial y límites que comprende actualmente el Territorio de Tepic."

/-- Decreto de la reforma CDMX, Transitorio Décimo Cuarto. -/
def transitorio14_cdmx : Unidad where
  articulo := 0
  etiqueta := "DOF 29-01-2016, Transitorio Décimo Cuarto"
  texto := txt!"A partir de la fecha de entrada en vigor de este Decreto, todas las referencias que en esta Constitución y demás ordenamientos jurídicos se hagan al Distrito Federal, deberán entenderse hechas a la Ciudad de México."

end Leanstitucion.Datos
