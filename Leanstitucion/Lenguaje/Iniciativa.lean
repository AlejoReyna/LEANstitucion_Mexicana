import Leanstitucion.Lenguaje.Bytes
import Leanstitucion.Historia.Indice

/-!
# Iniciativas de reforma (`iniciativa`)

    iniciativa PresidenciaCuatroAnios "…" al 20270101 where
      en art 94 reemplaza "cada dos años" por "cada cuatro años"

El elaborador trabaja sobre el texto del artículo según la SCJN en la fecha dada
(`Historia.textoAl`). Cada cláusula busca su texto viejo en el texto que dejan las
anteriores (la primera aparición, en bytes; `#revisa` avisa si aparece más de una
vez) y falla si no está: no se puede reemplazar lo que el artículo no dice.

Si la elaboración acepta, genera un espacio de nombres con la iniciativa adentro:

* por cada cláusula, un teorema `aNNN_existe_k` que prueba por `decide +kernel`
  que el texto reemplazado está, en esa posición, en el texto previo;
* por cada artículo cambiado, `aNNN`: la historia reformada (`Historia.reformada`)
  y el teorema `aNNN_ok` de que se repite desde 1917 hasta el texto resultante;
* `fecha`, `titulo`, `cambiados` y el registro en el entorno que leen `#revisa`
  y `#prueba`.
-/
open Lean Elab Command Meta Term

namespace Leanstitucion.Lenguaje

open Leanstitucion.Historia

/-- Un paso de una iniciativa: en el artículo `numero` (nombre completo `articulo`),
a partir del byte `posicion`, se reemplaza `viejo` por `nuevo`. `ocurrencias` es
cuántas veces aparecía `viejo` en el texto sobre el que se aplicó el paso. -/
structure PasoRegistro where
  articulo : Name
  numero : Nat
  posicion : Nat
  ocurrencias : Nat
  viejo : String
  nuevo : String
  deriving Inhabited

/-- Lo que quedó registrado de una iniciativa, para `#revisa` y `#prueba`. -/
structure IniciativaRegistro where
  nombre : Name
  titulo : String
  fecha : Nat
  pasos : Array PasoRegistro
  /-- Nombres completos de las historias reformadas, dentro del espacio de la iniciativa. -/
  cambiados : Array Name
  deriving Inhabited

initialize iniciativaExt : SimplePersistentEnvExtension IniciativaRegistro (Array IniciativaRegistro) ←
  registerSimplePersistentEnvExtension {
    addEntryFn := Array.push
    addImportedFn := fun xs => xs.foldl (· ++ ·) #[]
  }

declare_syntax_cat pasoIni (behavior := both)

syntax "en" &"art " num &" reemplaza " str &" por " str : pasoIni

syntax (name := iniciativaCmd) (docComment)? "iniciativa " ident str " al " num " where"
  (ppLine pasoIni)+ : command

/-- `a094`, el nombre corto del artículo `n`. -/
def nombreCorto (n : Nat) : String :=
  "a" ++ if n < 10 then "00" ++ toString n
    else if n < 100 then "0" ++ toString n
    else toString n

elab_rules : command
  | `($[$doc:docComment]? iniciativa $b $titulo al $dia where $cs*) => do
    let f := dia.getNat
    let fT : TSyntax `term := ⟨Syntax.mkNumLit (toString f)⟩
    let ns ← getCurrNamespace
    let mut textos : Std.HashMap Name String := {}
    let mut terminos : Std.HashMap Name (TSyntax `term) := {}
    let mut ediciones : Std.HashMap Name (Array (TSyntax `term)) := {}
    let mut orden : Array (Name × String) := #[]
    let mut pasos : Array PasoRegistro := #[]
    let bn := b.getId
    elabCommand (← `(namespace $b))
    elabCommand (← `(def fecha : Nat := $fT))
    elabCommand (← `(def titulo : String := $titulo))
    let mut idx := 0
    for c in cs do
      let `(pasoIni| en art $num reemplaza $viejo por $nuevo) := c | throwUnsupportedSyntax
      idx := idx + 1
      let numero := num.getNat
      unless 1 ≤ numero && numero ≤ 136 do
        throwErrorAt num "no hay artículo {numero} en la CPEUM (1 a 136)"
      let clave := nombreArticulo numero
      let corto := nombreCorto numero
      if !textos.contains clave then
        let textoBytes ← liftTermElabM <| evalTextoAl (Lean.mkConst clave) (mkNatLit f)
        textos := textos.insert clave (textoDeBytes textoBytes)
        let baseId : Ident := mkIdent clave
        let t0 : TSyntax `term := ← `(($baseId).textoAl $fT)
        terminos := terminos.insert clave t0
        ediciones := ediciones.insert clave #[]
        orden := orden.push (clave, corto)
      let cur := textos[clave]!
      let viejoStr := viejo.getString
      let nuevoStr := nuevo.getString
      let occs := ocurrencias cur viejoStr 0
      if occs.isEmpty then
        throwErrorAt viejo "iniciativa {bn}: el art. {numero} no dice \"{recorta viejoStr 60}\" al {f}. Lo más parecido: \"{masParecido cur viejoStr}\""
      let pos := occs[0]!
      let pT : TSyntax `term := ⟨Syntax.mkNumLit (toString pos)⟩
      let oldLenT : TSyntax `term := ⟨Syntax.mkNumLit (toString viejoStr.toUTF8.size)⟩
      let tAntes := terminos[clave]!
      let existeId : Ident := mkIdent (Name.mkStr Name.anonymous (s!"{corto}_existe_{idx}"))
      elabCommand (← `(theorem $existeId :
        (($tAntes).enPos $pT (bytes!$viejo)) = true := by decide +kernel))
      textos := textos.insert clave
        (bytesEntre cur 0 pos ++ nuevoStr ++ bytesEntre cur (pos + viejoStr.toUTF8.size) cur.toUTF8.size)
      let tDespues : TSyntax `term := ← `(($tAntes).empalmar $pT $oldLenT (bytes!$nuevo))
      terminos := terminos.insert clave tDespues
      let edT : TSyntax `term := ← `(Leanstitucion.Historia.Edicion.mk $pT $oldLenT (bytes!$nuevo))
      ediciones := ediciones.insert clave ((ediciones[clave]!).push edT)
      pasos := pasos.push ⟨clave, numero, pos, occs.size, viejoStr, nuevoStr⟩
    let mut cambiados : Array Name := #[]
    for (clave, corto) in orden do
      let baseId : Ident := mkIdent clave
      let amdId : Ident := mkIdent (Name.mkStr Name.anonymous corto)
      let eds := ediciones[clave]!
      let finalT := terminos[clave]!
      elabCommand (← `(def $amdId : Leanstitucion.Historia.Historia :=
        ($baseId).reformada $fT ⟨$fT, [$eds,*], ($finalT).len, ($finalT).huella⟩ $finalT))
      let okId : Ident := mkIdent (Name.mkStr Name.anonymous (corto ++ "_ok"))
      elabCommand (← `(theorem $okId : ($amdId).ok = true := by decide +kernel))
      cambiados := cambiados.push ((ns ++ bn).append (Name.mkStr Name.anonymous corto))
    let ids := cambiados.map (fun n => (mkIdent n : TSyntax `term))
    elabCommand (← `(def cambiados : List Leanstitucion.Historia.Historia := [$ids,*]))
    elabCommand (← `(end $b))
    modifyEnv (iniciativaExt.addEntry · {
      nombre := ns ++ bn, titulo := titulo.getString, fecha := f,
      pasos := pasos, cambiados })

/-- Busca una iniciativa registrada por nombre corto o completo. -/
def IniciativaRegistro.busca (r : Array IniciativaRegistro) (b : Name) :
    Option IniciativaRegistro :=
  r.find? (fun reg => reg.nombre == b || reg.nombre.isSuffixOf b || b.isSuffixOf reg.nombre)

end Leanstitucion.Lenguaje
