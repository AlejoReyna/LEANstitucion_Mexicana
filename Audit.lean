import Leanstitucion
/-!
# Axiom audit

Run with `lake env lean Audit.lean` (invoked by `scripts/audit.sh`).
Every theorem below must use no axioms, or only Lean's standard ones
(`propext`, `Classical.choice`, `Quot.sound`). No `sorryAx`, no custom axioms.
-/

-- Leanstitucion/Hallazgos/Derogados.lean
#print axioms Leanstitucion.Hallazgos.Derogados.art27_seis_lapidas
#print axioms Leanstitucion.Hallazgos.Derogados.art3_cuatro_lapidas
#print axioms Leanstitucion.Hallazgos.Derogados.art105_cuatro_lapidas
#print axioms Leanstitucion.Hallazgos.Derogados.veintidos_lapidas
#print axioms Leanstitucion.Hallazgos.Derogados.art27_casi_diez_por_ciento
#print axioms Leanstitucion.Hallazgos.Derogados.art73_sin_lapidas_pero_enorme

-- Leanstitucion/Hallazgos/DistritoFederal.lean
#print axioms Leanstitucion.Hallazgos.DistritoFederal.transitorio_es_un_alias
#print axioms Leanstitucion.Hallazgos.DistritoFederal.art73_cita_a_la_ALDF
#print axioms Leanstitucion.Hallazgos.DistritoFederal.art73_menciona_DF_dos_veces
#print axioms Leanstitucion.Hallazgos.DistritoFederal.alias_DF_resuelve
#print axioms Leanstitucion.Hallazgos.DistritoFederal.alias_gobierno_resuelve
#print axioms Leanstitucion.Hallazgos.DistritoFederal.ALDF_extinta
#print axioms Leanstitucion.Hallazgos.DistritoFederal.ALDF_puntero_colgante
#print axioms Leanstitucion.Hallazgos.DistritoFederal.alias_ALDF_nunca_existio
#print axioms Leanstitucion.Hallazgos.DistritoFederal.uma_nacio_antes_que_la_cdmx

-- Leanstitucion/Hallazgos/PresidenciaSCJN.lean
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.art94_dice_dos_anios
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.art94_dice_por_votos
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.art97_dice_cuatro_anios
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.art97_prohibe_reeleccion
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.art94_art97_inconsistentes
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.mecanismos_inconsistentes
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.lex_posterior_favorece_94
#print axioms Leanstitucion.Hallazgos.PresidenciaSCJN.reformas_recientes_no_tocaron_97

-- Leanstitucion/Hallazgos/Sic.lean
#print axioms Leanstitucion.Hallazgos.Sic.doce_erratas
#print axioms Leanstitucion.Hallazgos.Sic.erratas_de_fabrica
#print axioms Leanstitucion.Hallazgos.Sic.errata_mas_vieja
#print axioms Leanstitucion.Hallazgos.Sic.sin_erratas_recientes

-- Leanstitucion/Metricas/CodigoMuerto.lean
#print axioms Leanstitucion.Metricas.total_unidades
#print axioms Leanstitucion.Metricas.total_palabras
#print axioms Leanstitucion.Metricas.palabras_muertas
#print axioms Leanstitucion.Metricas.palabras_sospechosas
#print axioms Leanstitucion.Metricas.pct_muerto_estricto
#print axioms Leanstitucion.Metricas.pct_muerto_con_zombis
#print axioms Leanstitucion.Metricas.entre_dos_y_medio_y_cuatro

-- Leanstitucion/Metricas/Transitorios.lean
#print axioms Leanstitucion.Metricas.total_transitorios
#print axioms Leanstitucion.Metricas.fechas_coherentes
#print axioms Leanstitucion.Metricas.clases
#print axioms Leanstitucion.Metricas.lecturas_dudosas
#print axioms Leanstitucion.Metricas.palabras_transitorios
#print axioms Leanstitucion.Metricas.pct_transitorios
#print axioms Leanstitucion.Metricas.palabras_documento
#print axioms Leanstitucion.Metricas.pct_documento

-- Leanstitucion/Core/Estructura.lean

-- Leanstitucion/Core/Fecha.lean
#print axioms Leanstitucion.Fecha.le_trans

-- Leanstitucion/Core/Instituciones.lean
#print axioms Leanstitucion.Institucion.extinta_monotona

-- Leanstitucion/Core/Reforma.lean
#print axioms Leanstitucion.derogar_no_borra
#print axioms Leanstitucion.reforma_local

-- Leanstitucion/Core/Texto.lean
#print axioms Leanstitucion.Texto.contiene_nil

-- Leanstitucion/Core/Transitorio.lean
