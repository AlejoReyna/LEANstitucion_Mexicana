import Leanstitucion.Lenguaje.Iniciativa

/-!
# Avisos sobre una iniciativa (`#revisa`)

    #revisa PresidenciaCuatroAnios

No es una prueba: es lo que un lector atento miraría antes de presentar la
iniciativa. Revisa las cláusulas y el texto resultante de los artículos cambiados
y avisa de:

* **instituciones extintas** todavía nombradas: Distrito Federal, la ALDF,
  el IFE, la PGR, el Consejo de la Judicatura Federal… (en el texto insertado
  y en el artículo ya reformado);
* **«salario mínimo» como unidad** en el texto insertado: desde 2016 la unidad
  de cuenta es la UMA, y una iniciativa nueva no debería indexar con el salario;
* **texto objetivo ambiguo**: la cadena reemplazada aparece más de una vez en
  el artículo, así que la sustitución recayó en la primera aparición.

Los avisos se imprimen con `logInfo`: no rompen la compilación, pero quedan en
la salida de quien corre `lake build` sobre el archivo de la iniciativa.
-/
open Lean Elab Command Meta Term

namespace Leanstitucion.Lenguaje

/-- Frases que nombran instituciones que ya no existen (o no existen con ese nombre). -/
def institucionesExtintas : List String := [
  "Asamblea Legislativa del Distrito Federal",
  "Asamblea Legislativa de la Ciudad de México",
  "Instituto Federal Electoral",
  "Procuraduría General de la República",
  "Consejo de la Judicatura Federal",
  "Distrito Federal"]

/-- Siglas de instituciones extintas, como palabra completa. -/
def siglasExtintas : List String := ["ALDF", "IFE", "PGR", "DF"]

/-- ¿`frase` aparece en `s`? -/
def contieneFrase (s frase : String) : Bool := (s.splitOn frase).length > 1

/-- Un token sin puntuación pegada, para comparar siglas como palabra completa. -/
def limpiaToken (t : String) : String :=
  let signos : List Char := [',', '.', ';', ':', '(', ')', '¿', '?', '¡', '!']
  let cs1 := t.toList.dropWhile (fun c => signos.contains c)
  let cs2 := cs1.reverse.dropWhile (fun c => signos.contains c)
  String.ofList cs2.reverse

/-- ¿La palabra `tok` aparece como palabra completa en `s`? -/
def palabraPresente (s tok : String) : Bool :=
  (s.splitOn " ").any (fun t => limpiaToken t == tok)

/-- Avisos de instituciones extintas en `texto`, con el contexto `ctx`. -/
def avisosExtintas (ctx texto : String) : Array String := Id.run do
  let mut out : Array String := #[]
  let aldf := contieneFrase texto "Asamblea Legislativa del Distrito Federal"
    || contieneFrase texto "Asamblea Legislativa de la Ciudad de México"
  for frase in institucionesExtintas do
    -- «Distrito Federal» a secas no se avisa dos veces si ya se avisó la ALDF.
    unless frase == "Distrito Federal" && aldf do
      if contieneFrase texto frase then
        out := out.push s!"extinta      {ctx}: aún dice «{frase}»"
  for sigla in siglasExtintas do
    if palabraPresente texto sigla then
      out := out.push s!"extinta      {ctx}: aún dice «{sigla}»"
  return out

elab "#revisa " b:ident : command => do
  let some reg := IniciativaRegistro.busca (iniciativaExt.getState (← getEnv)) b.getId
    | throwErrorAt b "no hay iniciativa registrada con el nombre «{b.getId}»"
  let mut avisos : Array String := #[]
  for paso in reg.pasos do
    if paso.ocurrencias > 1 then
      avisos := avisos.push s!"ambiguo      art. {paso.numero}: «{recorta paso.viejo 60}» aparece {paso.ocurrencias} veces; se reemplazó la primera (byte {paso.posicion})"
    avisos := avisos ++ avisosExtintas s!"art. {paso.numero}, texto insertado" paso.nuevo
    let nuevoMin := paso.nuevo.toLower
    if contieneFrase nuevoMin "salario mínimo" || contieneFrase nuevoMin "salarios mínimos" then
      avisos := avisos.push s!"unidad        art. {paso.numero}: el texto insertado usa «salario mínimo»; desde 2016 la unidad es la UMA"
  -- Texto resultante de cada artículo cambiado: se reconstruye aplicando los pasos.
  let mut vistos : Array Name := #[]
  for paso in reg.pasos do
    unless vistos.contains paso.articulo do
      vistos := vistos.push paso.articulo
      let textoBytes ← liftTermElabM <| evalTextoAl (Lean.mkConst paso.articulo) (mkNatLit reg.fecha)
      let mut cur := textoDeBytes textoBytes
      for p2 in reg.pasos.filter (·.articulo == paso.articulo) do
        cur := bytesEntre cur 0 p2.posicion ++ p2.nuevo
          ++ bytesEntre cur (p2.posicion + p2.viejo.toUTF8.size) cur.toUTF8.size
      avisos := avisos ++ avisosExtintas s!"art. {paso.numero} tras la iniciativa" cur
  logInfo (m!"{reg.titulo}\n{reg.pasos.size} cláusulas al {reg.fecha}. {avisos.size} avisos" ++
    (if avisos.isEmpty then m!""
     else m!"\n" ++ MessageData.joinSep (avisos.toList.map (fun a => m!"  {a}")) m!"\n"))

end Leanstitucion.Lenguaje
