import Lean
import Leanstitucion.Historia.Indice

/-!
# Utilidades de metanivel para el lenguaje de iniciativas

Lo que necesitan `cita`, `iniciativa`, `#revisa` y `#prueba` para trabajar en tiempo
de elaboración: convertir una cadena en `Bytes` (el texto como número),

evaluar `Historia.textoAl <artículo> <fecha>` sin pasar por el kernel (para encontrar
offsets; la prueba la sigue haciendo el kernel), y buscar cadenas en el texto
evaluado: primera aparición, todas las apariciones y el fragmento más parecido
cuando una cadena no aparece.
-/
open Lean Elab Command Meta Term

namespace Leanstitucion.Lenguaje

open Leanstitucion.Historia

/-- Codifica bytes a un natural en base 256, por mitades: rápido aun para textos largos. -/
partial def codificaBytes (b : ByteArray) (lo hi : Nat) : Nat :=
  if hi ≤ lo then 0
  else if hi = lo + 1 then (b.get! lo).toNat
  else
    let mid := (lo + hi) / 2
    codificaBytes b lo mid + (codificaBytes b mid hi) <<< (8 * (mid - lo))

/-- Una cadena como `Bytes`: `⟨n, len⟩` con los bytes UTF-8 en base 256. -/
def mkBytes (s : String) : Bytes :=
  let b := s.toUTF8
  ⟨codificaBytes b 0 b.size, b.size⟩

/-- Decodifica unos `Bytes` a su cadena (sólo para imprimir y para buscar en metanivel). -/
def textoDeBytes (t : Bytes) : String :=
  (String.fromUTF8? (ByteArray.mk (t.aLista.map UInt8.ofNat).toArray)).getD "(no es UTF-8)"

/-- El literal `Bytes` de una cadena, como expresión de Lean. -/
def bytesExpr (t : Bytes) : Expr :=
  mkApp2 (mkConst ``Bytes.mk) (mkNatLit t.n) (mkNatLit t.len)

/-- El texto del artículo `a` en la fecha `f`, evaluado fuera del kernel (sólo metanivel).
La evaluación compilada (`implemented_by`) corre `textoAl` con código nativo: la
comprobación que cuenta sigue siendo el `decide +kernel` que generan `cita` e
`iniciativa`. -/
unsafe def evalTextoAlUnsafe (a f : Expr) : MetaM Bytes := do
  let e ← mkAppM ``Historia.textoAl #[a, f]
  evalExpr Bytes (mkConst ``Bytes) e

@[implemented_by evalTextoAlUnsafe]
opaque evalTextoAl (a f : Expr) : MetaM Bytes

/-- El nombre del namespace `Leanstitucion.Historia`. -/
def historiaNombre : Name :=
  (Name.anonymous.mkStr "Leanstitucion").mkStr "Historia"

/-- El nombre del namespace `Leanstitucion.Historia.Datos`. -/
def datosNombre : Name :=
  historiaNombre.mkStr "Datos"

/-- El nombre `Leanstitucion.Historia.Datos.aNNN` del artículo `n`. -/
def nombreArticulo (n : Nat) : Name :=
  let digs := if n < 10 then "00" ++ toString n
    else if n < 100 then "0" ++ toString n
    else toString n
  ((((Name.anonymous.mkStr "Leanstitucion").mkStr "Historia").mkStr "Datos").mkStr ("a" ++ digs))

/-- Primera aparición de la aguja (bytes) en el pajar, si existe. -/
def buscaBytes (pajar aguja : ByteArray) : Option Nat := Id.run do
  if aguja.size > pajar.size then return none
  for i in [0:pajar.size - aguja.size + 1] do
    let mut ok := true
    for j in [0:aguja.size] do
      if pajar.get! (i + j) != aguja.get! j then ok := false; break
    if ok then return some i
  return none

/-- Todos los offsets (en bytes) donde `q` aparece en `s` a partir de `lo`. -/
def ocurrencias (s q : String) (lo : Nat) : Array Nat := Id.run do
  let h := s.toUTF8
  let n := q.toUTF8
  let mut out := #[]
  if n.size = 0 || n.size > h.size || lo > h.size - n.size then return out
  for i in [lo:h.size + 1 - n.size] do
    let mut ok := true
    for j in [0:n.size] do
      if h.get! (i + j) != n.get! j then ok := false; break
    if ok then out := out.push i
  return out

/-- Los bytes de `s` entre los offsets `i` y `j`, como cadena. -/
def bytesEntre (s : String) (i j : Nat) : String :=
  (String.fromUTF8? (s.toUTF8.extract i j)).getD ""

/-- El fragmento de `s` que comparte el prefijo más largo (en bytes) con `q`. -/
def masParecido (s q : String) : String := Id.run do
  let h := s.toUTF8
  let n := q.toUTF8
  let mut best := (0, 0)
  for i in [0:h.size] do
    let mut k := 0
    while k < n.size && i + k < h.size && h.get! (i + k) == n.get! k do k := k + 1
    if k > best.1 then best := (k, i)
  bytesEntre s best.2 (min h.size (best.2 + best.1 + 50))

/-- Un fragmento corto para mensajes de error y avisos. -/
def recorta (s : String) (maximo : Nat) : String :=
  if s.length > maximo then (s.take (maximo - 3)).toString ++ "..." else s

end Leanstitucion.Lenguaje
