import Leanstitucion

open Leanstitucion Leanstitucion.Metricas

def pct (pb : Nat) : String :=
  let r := pb % 100
  s!"{pb / 100}.{if r < 10 then "0" else ""}{r} %"

def main : IO Unit := do
  IO.println "LEANstitución Mexicana · reporte"
  IO.println s!"  texto vigente a:          {corte}"
  IO.println s!"  unidades analizadas:      {todas.length}"
  IO.println s!"  palabras:                 {palabrasTotales}"
  IO.println s!"  articulado gastado:       {pct (puntosBasicos palabrasMuertas palabrasTotales)}"
  IO.println s!"  … + referencias rotas:   {pct (puntosBasicos palabrasSospechosas palabrasTotales)}"
  IO.println s!"  transitorios de reforma:  {Datos.transitorios.length} ({pct (puntosBasicos palabrasTransitoriosMuertas palabrasTransitorios)} – {pct (puntosBasicos palabrasTransitoriosNoVigentes palabrasTransitorios)} gastados)"
  IO.println s!"  CPEUM completa:           {pct (puntosBasicos muertoDocumentoMin palabrasDocumento)} – {pct (puntosBasicos muertoDocumentoMax palabrasDocumento)} gastado (def. chiLEAN)"
  IO.println s!"  lápidas \"Se deroga.\":     {Hallazgos.Derogados.derogadasTotales}"
  IO.println s!"  erratas (sic):            {Hallazgos.Sic.erratas.length}"
  IO.println "  contradicciones demostradas: Art. 94 ⟂ Art. 97 (presidencia SCJN)"
  IO.println "  punteros colgantes:          Art. 73-VIII-2o → Asamblea Legislativa del DF"
