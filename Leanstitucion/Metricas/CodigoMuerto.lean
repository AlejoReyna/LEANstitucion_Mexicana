import Leanstitucion.Datos.Unidades

/-!
# Métrica · porcentaje de código muerto, calculado por el kernel

Contamos **palabras** (no caracteres: los números de fracción y las anotaciones inflarían
todo). Universo: arts. 1–136 + los 19 transitorios de 1917. Las anotaciones de reforma
("Párrafo reformado DOF …") y los transitorios de decretos de reforma quedan fuera del
universo: son el changelog, no el código.

* **Estricto** = derogadas + vencidas + sombreadas.
* **Con zombis** = estricto + unidades vivas que citan instituciones extintas.

Los teoremas de abajo fijan las cifras del texto vigente a DOF 07-10-2026. Si una reforma
las cambia, `lake build` falla aquí, y el diff del teorema *es* el diff de la Constitución.
-/

namespace Leanstitucion.Metricas

open Leanstitucion Leanstitucion.Datos

def todas : List MetaUnidad := articulos.foldr (· ++ ·) [] ++ transitorios1917

def palabrasSi (p : Estado → Bool) : Nat :=
  todas.foldl (fun acc u => if p u.estado then acc + u.palabras else acc) 0

def palabrasTotales : Nat := palabrasSi fun _ => true
def palabrasMuertas : Nat := palabrasSi Estado.esMuerta
def palabrasSospechosas : Nat := palabrasSi Estado.esSospechosa

/-- Porcentaje en puntos básicos (1 pb = 0.01 %), redondeado hacia abajo. -/
def puntosBasicos (parte total : Nat) : Nat := parte * 10000 / total

theorem total_unidades : todas.length = 1661 := by decide +kernel
theorem total_palabras : palabrasTotales = 78910 := by decide +kernel
theorem palabras_muertas : palabrasMuertas = 2155 := by decide +kernel
theorem palabras_sospechosas : palabrasSospechosas = 2886 := by decide +kernel

/-- **2.73 %** de la Constitución vigente es código muerto en sentido estricto. -/
theorem pct_muerto_estricto : puntosBasicos palabrasMuertas palabrasTotales = 273 := by
  decide +kernel

/-- **3.65 %** si contamos los zombis (referencias al DF y a la ALDF). -/
theorem pct_muerto_con_zombis : puntosBasicos palabrasSospechosas palabrasTotales = 365 := by
  decide +kernel

/-- Cota sobria para el README: menos del 4 %, más del 2.5 %. -/
theorem entre_dos_y_medio_y_cuatro :
    250 ≤ puntosBasicos palabrasMuertas palabrasTotales ∧
    puntosBasicos palabrasSospechosas palabrasTotales < 400 := by
  decide +kernel

end Leanstitucion.Metricas
