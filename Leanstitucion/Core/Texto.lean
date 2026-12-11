import Lean

/-!
# El texto como secuencia de puntos de código

Las cadenas `String` de Lean están optimizadas para el compilador, no para el kernel:
pedirle al kernel que razone sobre `"…".toList` es pedirle que decodifique UTF-8 a mano.

Así que la Constitución entra al kernel como `List Nat` (un punto de código Unicode por
elemento). El elaborador `txt!"…"` hace la conversión **en tiempo de elaboración**, de modo
que el término que ve el kernel ya es una lista literal de números. A partir de ahí,
"el artículo 97 dice X" es una búsqueda de subsecuencia que el kernel ejecuta él solito.
-/

namespace Leanstitucion

abbrev Texto := List Nat

open Lean Elab Term in
/-- `txt!"Cada cuatro años"` : `Texto`, ya desplegado a puntos de código. -/
elab "txt!" s:str : term => do
  let nat := Lean.mkConst ``Nat
  let nil := mkApp (Lean.mkConst ``List.nil [Level.zero]) nat
  let cons := mkApp (Lean.mkConst ``List.cons [Level.zero]) nat
  return s.getString.toList.foldr (fun c acc => mkApp2 cons (mkRawNatLit c.toNat) acc) nil

namespace Texto

/-- ¿`p` es prefijo de `s`? Recursión estructural: el kernel la reduce sin ayuda. -/
def empiezaCon : Texto → Texto → Bool
  | [], _ => true
  | _ :: _, [] => false
  | x :: xs, y :: ys => Nat.beq x y && empiezaCon xs ys

/-- ¿`aguja` aparece como subsecuencia contigua de `pajar`? -/
def contiene (aguja : Texto) : Texto → Bool
  | [] => aguja.isEmpty
  | h :: t => empiezaCon aguja (h :: t) || contiene aguja t

/-- Número de apariciones (posiblemente traslapadas). -/
def ocurrencias (aguja : Texto) : Texto → Nat
  | [] => 0
  | h :: t => (if empiezaCon aguja (h :: t) then 1 else 0) + ocurrencias aguja t

/-- De vuelta a `String`, sólo para imprimir. (No es instancia de `ToString` a propósito:
`Texto` es `List Nat` y chocaría con la instancia de listas.) -/
def aCadena (t : Texto) : String := String.ofList (t.map Char.ofNat)

theorem contiene_nil (s : Texto) : contiene [] s = true := by
  cases s <;> rfl

end Texto

-- Prueba de humo: el kernel lee.
example : Texto.contiene (txt!"Nayarit") (txt!"El Estado del (sic DOF 05-02-1917) Nayarit") = true := by decide

end Leanstitucion
