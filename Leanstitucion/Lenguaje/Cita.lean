import Leanstitucion.Lenguaje.Bytes
import Leanstitucion.Historia.Indice

/-!
# Citas que no pueden estar mal (`cita`)

    cita presidencia_dos_anios : art 94 dice "cada dos años de manera rotatoria"
    cita presidencia_cuatro : art 97 al 19941231 dice "Cada cuatro años, el Pleno elegirá"

Sin fecha, la cita es al texto vigente (`fechaFinal`); con `al AAAAMMDD`, al texto
del artículo en esa fecha, según la compilación cronológica de la SCJN.

El elaborador evalúa el texto en metanivel, busca el offset en bytes de la cadena y
genera un teorema

    theorem presidencia_dos_anios :
        (a094.textoAl 99991231).enPos <offset> (bytes!"…") = true := by decide +kernel

`enPos` compara números en base 256, así que el kernel lo decide con aritmética GMP.
Si una sola palabra de la cita cambiara en la SCJN, el archivo dejaría de compilar.
-/
open Lean Elab Command Meta Term

namespace Leanstitucion.Lenguaje

syntax (name := citaCmd) (docComment)? "cita " ident " : " &"art " num (&"al " num)? &" dice " str : command

elab_rules : command
  | `($[$doc:docComment]? cita $n : art $num $[al $fechaTok]? dice $q) => do
    let numero := num.getNat
    unless 1 ≤ numero && numero ≤ 136 do
      throwErrorAt num "no hay artículo {numero} en la CPEUM (1 a 136)"
    let f := match fechaTok with | some t => t.getNat | none => 99991231
    let artExpr := Lean.mkConst (nombreArticulo numero)
    let texto ← liftTermElabM <| evalTextoAl artExpr (mkNatLit f)
    let palabras := textoDeBytes texto
    let some pos := buscaBytes palabras.toUTF8 q.getString.toUTF8
      | throwErrorAt q "cita: el art. {numero} no dice \"{q.getString}\" al {f}. Lo más parecido: \"{masParecido palabras q.getString}\""
    let artId : Ident := mkIdent (nombreArticulo numero)
    let fT : TSyntax `term := ⟨Syntax.mkNumLit (toString f)⟩
    let pT : TSyntax `term := ⟨Syntax.mkNumLit (toString pos)⟩
    elabCommand (← `($[$doc:docComment]? theorem $n :
      ((($artId).textoAl $fT).enPos $pT (bytes!$q)) = true := by decide +kernel))

end Leanstitucion.Lenguaje
