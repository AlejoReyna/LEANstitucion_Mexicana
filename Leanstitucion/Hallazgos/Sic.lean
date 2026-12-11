import Leanstitucion.Core.Fecha

/-!
# Hallazgo 3 · Los `(sic)`: bugs marcados como WONTFIX por la propia Cámara

El texto oficial conserva 12 erratas, cada una con un `(sic DOF dd-mm-aaaa)` que dice
desde cuándo está ahí. Ejemplos reales: "dosicentos" (art. 123), "beneficiencia" (art. 28),
"La (sic) leyes" (art. 90), "discutido de nuevo por ésta,," (art. 72).
-/

namespace Leanstitucion.Hallazgos.Sic

open Leanstitucion

structure Errata where
  articulo : Nat
  desde : Fecha
  deriving Repr

/-- Extraídas por `scripts/segmentar.py` (campo `sic`). -/
def erratas : List Errata :=
  [ ⟨27,  dof 3 2 1983⟩, ⟨28,  dof 20 8 1993⟩, ⟨47,  dof 5 2 1917⟩, ⟨72,  dof 5 2 1917⟩
  , ⟨72,  dof 24 11 1923⟩, ⟨90,  dof 2 8 2007⟩, ⟨111, dof 28 12 1982⟩, ⟨115, dof 3 2 1983⟩
  , ⟨117, dof 5 2 1917⟩, ⟨123, dof 9 1 1978⟩, ⟨123, dof 21 11 1962⟩, ⟨123, dof 5 12 1960⟩ ]

theorem doce_erratas : erratas.length = 12 := by decide

/-- Tres erratas vienen de fábrica: 05-02-1917. -/
theorem erratas_de_fabrica :
    (erratas.filter (fun e => e.desde == promulgacion)).length = 3 := by decide

/-- Antigüedad en años (a la fecha de corte) de la errata más vieja. -/
def antiguedadMaxima : Nat :=
  erratas.foldl (fun m e => max m (corte.anio - e.desde.anio)) 0

/-- 109 años sin corregir "El Estado del Nayarit". Issue abierto desde el Constituyente. -/
theorem errata_mas_vieja : antiguedadMaxima = 109 := by decide

/-- Ninguna reforma posterior a 2007 ha introducido erratas nuevas… o ninguna que la Cámara haya marcado. -/
theorem sin_erratas_recientes : (erratas.all fun e => decide (e.desde ≤ dof 31 12 2007)) = true := by
  decide

end Leanstitucion.Hallazgos.Sic
