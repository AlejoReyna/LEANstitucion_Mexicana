import Leanstitucion.Core.Estructura

/-!
# Reformas como parches

Un decreto de reforma es, literalmente, un parche: "se reforma el párrafo tercero del
artículo 94…". Modelamos la Constitución en una fecha como función de identificadores de
unidad a texto, y un decreto como lista de operaciones sobre ella.

v0.1: sólo la maquinaria y los decretos de los hallazgos. La reconstrucción completa
(≈ 260 decretos desde 1921) la alimenta `scripts/historial_reformas.py`.
-/

namespace Leanstitucion

/-- Identificador estable de unidad: artículo + etiqueta ("p3", "VIII.2o", "B.p6"). -/
structure IdUnidad where
  articulo : Nat
  etiqueta : String
  deriving DecidableEq, Repr

inductive Operacion
  | reforma (id : IdUnidad) (nuevo : Texto)
  | adiciona (id : IdUnidad) (nuevo : Texto)
  | deroga (id : IdUnidad)

structure Decreto where
  publicacion : Fecha
  titulo : String
  operaciones : List Operacion

/-- Una versión de la Constitución: qué texto tiene cada unidad (si existe). -/
abbrev Version := IdUnidad → Option Texto

/-- Lápida que deja una derogación. -/
def lapida : Texto := txt!"Se deroga."

def Operacion.aplicar : Operacion → Version → Version
  | .reforma id t,  v => fun j => if j = id then some t else v j
  | .adiciona id t, v => fun j => if j = id then some t else v j
  | .deroga id,     v => fun j => if j = id then some lapida else v j

def Decreto.aplicar (d : Decreto) (v : Version) : Version :=
  d.operaciones.foldl (fun acc op => op.aplicar acc) v

/-- Historial: lista de decretos en orden de publicación. -/
abbrev Historial := List Decreto

def Historial.versionEn (h : Historial) (base : Version) (f : Fecha) : Version :=
  ((List.filter (fun d : Decreto => decide (d.publicacion ≤ f)) h).foldl (fun v d => d.aplicar v) base)

/-- Derogar no borra: la unidad sigue "existiendo" con texto de lápida. Por eso el código
muerto se acumula y nunca se recolecta. -/
theorem derogar_no_borra (id : IdUnidad) (v : Version) :
    (Operacion.deroga id).aplicar v id = some lapida := by
  simp [Operacion.aplicar]

/-- Un decreto que toca `id` no altera ninguna otra unidad (localidad de los parches). -/
theorem reforma_local (id j : IdUnidad) (t : Texto) (v : Version) (h : j ≠ id) :
    (Operacion.reforma id t).aplicar v j = v j := by
  simp [Operacion.aplicar, h]

end Leanstitucion
