/-!
# Fechas del Diario Oficial de la Federación

Una fecha es un `Nat` con forma `AAAAMMDD`. Es feo, pero tiene una virtud enorme:
el kernel de Lean compara `Nat` con aritmética de precisión arbitraria nativa, así que
"esta reforma es posterior a aquella" se demuestra con `decide` en microsegundos.
-/

namespace Leanstitucion

structure Fecha where
  codigo : Nat
  deriving DecidableEq, Repr, Inhabited

namespace Fecha

def ofDMA (d m a : Nat) : Fecha := ⟨a * 10000 + m * 100 + d⟩

def anio (f : Fecha) : Nat := f.codigo / 10000
def mes  (f : Fecha) : Nat := (f.codigo / 100) % 100
def dia  (f : Fecha) : Nat := f.codigo % 100

instance : LT Fecha := ⟨fun a b => a.codigo < b.codigo⟩
instance : LE Fecha := ⟨fun a b => a.codigo ≤ b.codigo⟩
instance decLt (a b : Fecha) : Decidable (a < b) := inferInstanceAs (Decidable (a.codigo < b.codigo))
instance decLe (a b : Fecha) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.codigo ≤ b.codigo))

private def dos (n : Nat) : String := if n < 10 then s!"0{n}" else toString n
instance : ToString Fecha := ⟨fun f => s!"{dos f.dia}-{dos f.mes}-{f.anio}"⟩

theorem le_trans {a b c : Fecha} (h₁ : a ≤ b) (h₂ : b ≤ c) : a ≤ c :=
  Nat.le_trans h₁ h₂

end Fecha

/-- `dof 15 9 2024` se lee igual que en las anotaciones del texto vigente: "DOF 15-09-2024". -/
def dof (d m a : Nat) : Fecha := Fecha.ofDMA d m a

/-- Fecha de corte de esta formalización: última reforma publicada en el PDF fuente. -/
def corte : Fecha := dof 7 10 2026

/-- Publicación original. -/
def promulgacion : Fecha := dof 5 2 1917

example : promulgacion < corte := by decide

end Leanstitucion
