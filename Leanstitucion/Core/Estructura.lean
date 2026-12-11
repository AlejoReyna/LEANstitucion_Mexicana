import Leanstitucion.Core.Fecha
import Leanstitucion.Core.Texto

/-!
# Anatomía de la CPEUM

Título → Capítulo → Artículo → Unidad (párrafo, fracción, inciso, apartado, base…).

La *unidad* es el átomo: es lo que las anotaciones de la Cámara de Diputados marcan como
"Párrafo reformado DOF …" o "Fracción derogada DOF …". Medimos código muerto en unidades
y en palabras.
-/

namespace Leanstitucion

/-- Estado de vida de una unidad normativa a la fecha de corte. -/
inductive Estado
  /-- Viva y sin pendientes conocidos. -/
  | vigente
  /-- "XIV. Se deroga." — la lápida sigue en el texto. -/
  | derogada
  /-- Transitorio con fecha de caducidad ya cumplida (p. ej. los de 1917). -/
  | vencida
  /-- Vigente en el papel, pero otra unidad posterior regula lo mismo de forma incompatible. -/
  | sombreada
  /-- Viva, pero cita una institución que ya no existe. -/
  | zombi
  deriving DecidableEq, Repr, Inhabited

namespace Estado

/-- Muerte estricta: no hay lectura en la que la unidad produzca efectos hoy. -/
def esMuerta : Estado → Bool
  | .derogada | .vencida | .sombreada => true
  | .vigente | .zombi => false

/-- Muerte laxa: incluye zombis (viven, pero con un puntero roto dentro). -/
def esSospechosa : Estado → Bool
  | .vigente => false
  | _ => true

end Estado

/-- Tipos de unidad, como los nombra la propia Constitución. -/
inductive TipoUnidad
  | parrafo | fraccion | inciso | apartado | base | numeral | transitorio
  deriving DecidableEq, Repr

/-- Metadatos mínimos de una unidad: lo que el kernel necesita para contar. -/
structure MetaUnidad where
  palabras : Nat
  estado : Estado
  deriving Repr

/-- Una unidad con texto verbatim, para los hallazgos que requieren citar. -/
structure Unidad where
  articulo : Nat
  etiqueta : String
  texto : Texto
  /-- Fechas DOF de las anotaciones al pie ("Párrafo reformado DOF …"). -/
  reformas : List Fecha := []
  estado : Estado := .vigente

namespace Unidad

/-- Última vez que la unidad fue tocada; `promulgacion` si nunca. -/
def ultimaReforma (u : Unidad) : Fecha :=
  u.reformas.foldl (fun a b => if a.codigo < b.codigo then b else a) promulgacion

def dice (u : Unidad) (frase : Texto) : Bool := Texto.contiene frase u.texto

end Unidad

/-- Una referencia cruzada interna: "la fracción VIII del artículo 73". -/
structure Referencia where
  desdeArticulo : Nat
  haciaArticulo : Nat
  haciaUnidad : Option String := none
  deriving Repr

end Leanstitucion
