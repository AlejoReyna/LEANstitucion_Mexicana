import Leanstitucion.Datos.Fragmentos

/-!
# Hallazgo 1 · Art. 94 vs Art. 97: ¿cada cuánto se renueva la presidencia de la Corte?

* **Art. 94, párr. 3** (reformado DOF 15-09-2024 y DOF 02-06-2026): la presidencia "se renovará
  **cada dos años** de manera rotatoria en función del número de votos que obtenga cada
  candidatura en la elección respectiva".
* **Art. 97** (intacto desde 1994): "**Cada cuatro años**, el **Pleno elegirá** de entre sus
  miembros al Presidente … el cual no podrá ser reelecto para el período inmediato posterior."

Dos reformas judiciales parcharon el 94 y ninguna hizo `grep` del 97. Este archivo demuestra:

1. que el kernel lee ambas frases en el texto (anclaje textual), y
2. que **no existe** presidencia alguna que cumpla las dos reglas (inconsistencia lógica).

Además, con *lex posterior derogat priori* se resuelve a favor del 94; pero el 97 sigue ahí,
compilando, como un `if (false)` que nadie se atreve a borrar.
-/

namespace Leanstitucion.Hallazgos.PresidenciaSCJN

open Leanstitucion.Datos

/-! ## 1. Anclaje textual: el kernel lee la Constitución -/

theorem art94_dice_dos_anios :
    art94_p3.dice (txt!"La presidencia de la Corte se renovará cada dos años de manera rotatoria") = true := by
  decide +kernel

theorem art94_dice_por_votos :
    art94_p3.dice (txt!"en función del número de votos que obtenga cada candidatura") = true := by
  decide +kernel

theorem art97_dice_cuatro_anios :
    art97_presidencia.dice (txt!"Cada cuatro años, el Pleno elegirá de entre sus miembros") = true := by
  decide +kernel

theorem art97_prohibe_reeleccion :
    art97_presidencia.dice (txt!"no podrá ser reelecto para el período inmediato posterior") = true := by
  decide +kernel

/-! ## 2. Modelo lógico -/

inductive Mecanismo
  /-- Elección interna: los ministros votan entre sí. -/
  | eleccionDelPleno
  /-- Rotación según la votación popular de la elección judicial. -/
  | rotacionPorVotacionPopular
  deriving DecidableEq, Repr

structure Regla where
  periodoAnios : Nat
  mecanismo : Mecanismo
  deriving Repr

/-- Lo que dice el art. 94 (por el anclaje de arriba). -/
def art94 : Regla := ⟨2, .rotacionPorVotacionPopular⟩
/-- Lo que dice el art. 97 (por el anclaje de arriba). -/
def art97 : Regla := ⟨4, .eleccionDelPleno⟩

/-- Un periodo concreto de presidencia de la SCJN (años calendario). -/
structure Presidencia where
  inicio : Nat
  fin : Nat
  mecanismo : Mecanismo

abbrev Cumple (r : Regla) (p : Presidencia) : Prop :=
  p.fin - p.inicio = r.periodoAnios ∧ p.mecanismo = r.mecanismo

/-- **Teorema principal.** Ninguna presidencia puede satisfacer simultáneamente los
artículos 94 y 97. No es una tensión interpretativa: es `2 = 4`. -/
theorem art94_art97_inconsistentes : ¬ ∃ p : Presidencia, Cumple art94 p ∧ Cumple art97 p := by
  intro ⟨p, ⟨hp94, _⟩, ⟨hp97, _⟩⟩
  have h : (2 : Nat) = 4 := hp94.symm.trans hp97
  exact absurd h (by decide)

/-- Y por si alguien propone "presidencias de duración flexible": el mecanismo de
designación también choca, de forma independiente. -/
theorem mecanismos_inconsistentes : ¬ ∃ p : Presidencia, Cumple art94 p ∧ Cumple art97 p := by
  intro ⟨p, ⟨_, hm94⟩, ⟨_, hm97⟩⟩
  have h : Mecanismo.rotacionPorVotacionPopular = Mecanismo.eleccionDelPleno := hm94.symm.trans hm97
  exact absurd h (by decide)

/-! ## 3. Resolución por *lex posterior* -/

/-- La última reforma del párrafo del 94 es posterior a la del párrafo del 97. -/
theorem lex_posterior_favorece_94 :
    art97_presidencia.ultimaReforma < art94_p3.ultimaReforma := by
  decide +kernel

/-- Las reformas judiciales de 2024 y 2026 tocaron el 94 sin tocar el 97. -/
theorem reformas_recientes_no_tocaron_97 :
    (art97_presidencia.reformas.all fun f => decide (f < dof 15 9 2024)) = true := by
  decide +kernel

end Leanstitucion.Hallazgos.PresidenciaSCJN
