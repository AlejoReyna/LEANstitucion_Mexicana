import Leanstitucion.Lenguaje.Iniciativa

/-!
# Invariantes de la Constitución (`prueba` y `#prueba`)

    /-- La presidencia de la Corte dura dos años (art. 94 vigente). -/
    prueba art94_dos_anios : (a094.textoAl 99991231).enPos 804 (bytes!"cada dos años")

Declarar una `prueba` la convierte en un teorema `decide +kernel` sobre la
Constitución vigente y la registra en el entorno. Después,

    #prueba PresidenciaCuatroAnios

reevalúa todas las pruebas registradas dentro del espacio de nombres de la
iniciativa —donde `a094` es el artículo ya reformado— usando el kernel
(`Kernel.whnf`), y reporta cuáles se mantienen y cuáles la iniciativa rompería.
No rompe la compilación: es el informe que se lee antes de decidir si la
iniciativa es aceptable.
-/
open Lean Elab Command Meta Term

namespace Leanstitucion.Lenguaje

/-- Una invariante registrada con `prueba`. -/
structure PruebaRegistro where
  nombre : Name
  doc : String
  stx : Syntax
  ns : Name
  deriving Inhabited

initialize pruebaExt : SimplePersistentEnvExtension PruebaRegistro (Array PruebaRegistro) ←
  registerSimplePersistentEnvExtension {
    addEntryFn := Array.push
    addImportedFn := fun xs => xs.foldl (· ++ ·) #[]
  }

syntax docComment "prueba " ident " : " term : command

/-- Pide al kernel que reduzca una expresión `Bool` cerrada a `true`/`false`. -/
def preguntaKernel (e : Expr) : MetaM Bool := do
  let r ← ofExceptKernelException (Kernel.whnf (← getEnv) {} e)
  if r.isConstOf ``Bool.true then return true
  if r.isConstOf ``Bool.false then return false
  throwError "el kernel no redujo la prueba a true/false: {r}"

elab_rules : command
  | `($doc:docComment prueba $n : $t) => do
    elabCommand (← `($doc:docComment theorem $n : ($t : Bool) = true := by decide +kernel))
    let d ← getDocStringText doc
    modifyEnv (pruebaExt.addEntry · {
      nombre := (← getCurrNamespace) ++ n.getId
      doc := d.trimAscii.toString
      stx := t
      ns := ← getCurrNamespace
    })

/-- Reevalúa cada prueba registrada con `b` como namespace corriente. -/
def correPruebas (b : Name) : CommandElabM (Nat × Array PruebaRegistro) := do
  let ts := pruebaExt.getState (← getEnv)
  let mut fell := #[]
  for t in ts do
    let ok ← liftTermElabM <| withTheReader Core.Context (fun c => {
      c with
        currNamespace := b,
        openDecls := .simple datosNombre [] ::
          .simple historiaNombre [] ::
          .simple t.ns [] :: c.openDecls
    }) do
      try
        let e ← elabTermEnsuringType t.stx (mkConst ``Bool)
        synthesizeSyntheticMVarsNoPostponing
        preguntaKernel (← instantiateMVars e)
      catch _ =>
        pure false
    unless ok do fell := fell.push t
  return (ts.size, fell)

elab "#prueba " b:ident : command => do
  let some reg := IniciativaRegistro.busca (iniciativaExt.getState (← getEnv)) b.getId
    | throwErrorAt b "no hay iniciativa registrada con el nombre «{b.getId}»"
  let (n, fell) ← correPruebas reg.nombre
  let lines := fell.map (fun t => m!"  ✗ {t.nombre}: {t.doc}")
  logInfo (m!"{reg.titulo}\n{n} pruebas, {n - fell.size} se mantienen, {fell.size} dejarían de cumplirse:" ++
    (if fell.isEmpty then m!" ninguna"
     else m!"\n" ++ MessageData.joinSep lines.toList m!"\n"))

end Leanstitucion.Lenguaje
