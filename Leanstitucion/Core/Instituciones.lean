import Leanstitucion.Core.Fecha

/-!
# Registro de instituciones (con fecha de nacimiento y defunción)

Muchas "contradicciones" de la CPEUM no son lógicas sino temporales: el texto apunta a un
órgano que ya no existe. Esto es un *puntero colgante* en el sentido más literal.
-/

namespace Leanstitucion

inductive Institucion
  | distritoFederal
  | ciudadDeMexico
  | gobiernoDF
  | gobiernoCDMX
  | asambleaLegislativaDF
  /-- Lo que resulta de aplicar mecánicamente el alias DF ↦ CDMX a la ALDF.
      **Nunca existió**: el órgano se llama *Congreso de la Ciudad de México*. -/
  | asambleaLegislativaCDMX
  | congresoCDMX
  | institutoFederalElectoral
  | institutoNacionalElectoral
  | procuraduriaGeneral
  | fiscaliaGeneral
  | consejoJudicaturaFederal
  | organoAdministracionJudicial
  | tribunalDisciplinaJudicial
  deriving DecidableEq, Repr, Inhabited

namespace Institucion

/-- `none` = nunca existió. `some (nace, muere?)`. Fechas de entrada en funciones. -/
def vida : Institucion → Option (Fecha × Option Fecha)
  | .distritoFederal              => some (dof 18 11 1824, some (dof 30 1 2016))
  | .ciudadDeMexico               => some (dof 30 1 2016, none)
  | .gobiernoDF                   => some (dof 18 11 1824, some (dof 30 1 2016))
  | .gobiernoCDMX                 => some (dof 30 1 2016, none)
  | .asambleaLegislativaDF        => some (dof 14 11 1988, some (dof 17 9 2018))
  | .asambleaLegislativaCDMX      => none
  | .congresoCDMX                 => some (dof 17 9 2018, none)
  | .institutoFederalElectoral    => some (dof 11 10 1990, some (dof 4 4 2014))
  | .institutoNacionalElectoral   => some (dof 4 4 2014, none)
  | .procuraduriaGeneral          => some (dof 5 2 1917, some (dof 20 12 2018))
  | .fiscaliaGeneral              => some (dof 20 12 2018, none)
  | .consejoJudicaturaFederal     => some (dof 31 12 1994, some (dof 1 9 2025))
  | .organoAdministracionJudicial => some (dof 1 9 2025, none)
  | .tribunalDisciplinaJudicial   => some (dof 1 9 2025, none)

/-- ¿Existe `i` en la fecha `f`? -/
def existe (i : Institucion) (f : Fecha) : Bool :=
  match i.vida with
  | none => false
  | some (nace, none) => decide (nace ≤ f)
  | some (nace, some muere) => decide (nace ≤ f) && decide (f < muere)

/-- Extinta en `f`: tuvo fecha de defunción y ésta ya pasó. -/
def ExtintaEn (i : Institucion) (f : Fecha) : Prop :=
  ∃ nace muere, i.vida = some (nace, some muere) ∧ muere ≤ f

/-- Lo muerto, muerto está: la extinción es monótona en el tiempo. -/
theorem extinta_monotona {i : Institucion} {f g : Fecha}
    (h : ExtintaEn i f) (hfg : f ≤ g) : ExtintaEn i g := by
  obtain ⟨nace, muere, hv, hm⟩ := h
  exact ⟨nace, muere, hv, Fecha.le_trans hm hfg⟩

end Institucion

/-- **Transitorio Décimo Cuarto, DOF 29-01-2016**: "todas las referencias que en esta
Constitución … se hagan al Distrito Federal, deberán entenderse hechas a la Ciudad de México".

Es un `#define DISTRITO_FEDERAL CIUDAD_DE_MEXICO` a nivel de preprocesador. -/
def aliasCDMX : Institucion → Institucion
  | .distritoFederal       => .ciudadDeMexico
  | .gobiernoDF            => .gobiernoCDMX
  | .asambleaLegislativaDF => .asambleaLegislativaCDMX
  | i => i

end Leanstitucion
