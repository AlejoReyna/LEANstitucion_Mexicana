import Leanstitucion.Datos.Unidades

/-!
# Hallazgo 4 · El cementerio: unidades "Se deroga."

Derogar en la CPEUM no borra: deja una lápida ("XIV. Se deroga.") para no renumerar las
fracciones siguientes, porque otras leyes las citan por número. Es exactamente la razón por
la que los ABI estables nunca reutilizan un número de syscall.

El art. 27 (régimen de la tierra) es el panteón principal: 6 fracciones derogadas
(X–XIV y XVI), herencia de la reforma agraria de DOF 06-01-1992.
-/

namespace Leanstitucion.Hallazgos.Derogados

open Leanstitucion Leanstitucion.Datos

def derogadas (a : List MetaUnidad) : Nat :=
  (a.filter fun u => u.estado == .derogada).length

def derogadasTotales : Nat :=
  articulos.foldl (fun acc a => acc + derogadas a) 0

theorem art27_seis_lapidas : derogadas art27 = 6 := by decide +kernel
theorem art3_cuatro_lapidas : derogadas art3 = 4 := by decide +kernel
theorem art105_cuatro_lapidas : derogadas art105 = 4 := by decide +kernel

theorem veintidos_lapidas : derogadasTotales = 22 := by decide +kernel

/-- Casi el 10 % de las unidades del art. 27 son lápidas (6 de 61 → 9 % redondeando abajo). -/
theorem art27_casi_diez_por_ciento : derogadas art27 * 100 / art27.length = 9 := by decide +kernel

/-- El artículo más largo (art. 73, 103 unidades) no tiene una sola lápida:
ahí no se deroga, se agrega `XXIX-A … XXIX-Z` y se sigue. -/
theorem art73_sin_lapidas_pero_enorme : derogadas art73 = 0 ∧ art73.length = 103 := by decide +kernel

end Leanstitucion.Hallazgos.Derogados
