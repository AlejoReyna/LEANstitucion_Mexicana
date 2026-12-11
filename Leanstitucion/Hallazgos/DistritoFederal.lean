import Leanstitucion.Core.Instituciones
import Leanstitucion.Datos.Fragmentos

/-!
# Hallazgo 2 · El Distrito Federal no murió: quedó *aliasado*

La reforma política de la CDMX (DOF 29-01-2016) no reescribió las menciones al Distrito
Federal. En su lugar añadió el **Transitorio Décimo Cuarto**: "todas las referencias … al
Distrito Federal deberán entenderse hechas a la Ciudad de México". Un `#define`.

El escáner encuentra 6 unidades vigentes del articulado que aún dicen "Distrito Federal"
(arts. 26, 73 ×3, 79 y 109). Para casi todas, el alias funciona. Para una, no:

> Art. 73, fr. VIII, 2o.: "El Jefe de Gobierno informará igualmente a la
> **Asamblea Legislativa del Distrito Federal** …"

Aplicar el alias da "Asamblea Legislativa de la Ciudad de México", órgano que **nunca existió**
(la ALDF fue sustituida por el *Congreso* de la Ciudad de México el 17-09-2018).
El preprocesador produce un puntero colgante.
-/

namespace Leanstitucion.Hallazgos.DistritoFederal

open Leanstitucion Leanstitucion.Datos Leanstitucion.Institucion

/-! ## Anclaje textual -/

theorem transitorio_es_un_alias :
    transitorio14_cdmx.dice (txt!"se hagan al Distrito Federal, deberán entenderse hechas a la Ciudad de México") = true := by
  decide +kernel

theorem art73_cita_a_la_ALDF :
    art73_VIII_2o.dice (txt!"informará igualmente a la Asamblea Legislativa del Distrito Federal") = true := by
  decide +kernel

/-- El 73-VIII-2o. dice "Distrito Federal" dos veces. -/
theorem art73_menciona_DF_dos_veces :
    Texto.ocurrencias (txt!"Distrito Federal") art73_VIII_2o.texto = 2 := by
  decide +kernel

/-! ## El alias funciona… -/

theorem alias_DF_resuelve : existe (aliasCDMX .distritoFederal) corte = true := by decide +kernel
theorem alias_gobierno_resuelve : existe (aliasCDMX .gobiernoDF) corte = true := by decide +kernel

/-! ## …salvo cuando no -/

theorem ALDF_extinta : existe .asambleaLegislativaDF corte = false := by decide +kernel

/-- **Puntero colgante.** Ni el nombre original ni su alias existen a la fecha de corte. -/
theorem ALDF_puntero_colgante :
    existe .asambleaLegislativaDF corte = false ∧
    existe (aliasCDMX .asambleaLegislativaDF) corte = false := by
  decide +kernel

/-- Y no es un problema de fechas: el destino del alias no existe en *ninguna* fecha. -/
theorem alias_ALDF_nunca_existio (f : Fecha) :
    existe (aliasCDMX .asambleaLegislativaDF) f = false := by
  rfl

/-! ## Condición de carrera de enero de 2016

El párrafo de la UMA (art. 26-B) se publicó el **27-01-2016**; la reforma CDMX, el
**29-01-2016**. Dos PRs que se mergearon con dos días de diferencia: el primero nació
escribiendo "Distrito Federal" para una entidad a la que le quedaban 72 horas. -/

theorem uma_nacio_antes_que_la_cdmx :
    art26_B_uma.ultimaReforma < dof 29 1 2016 ∧
    (dof 29 1 2016).codigo - art26_B_uma.ultimaReforma.codigo = 2 := by
  decide +kernel

end Leanstitucion.Hallazgos.DistritoFederal
