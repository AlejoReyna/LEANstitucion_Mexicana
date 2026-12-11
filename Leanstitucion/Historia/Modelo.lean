import Leanstitucion.Historia.Bytes

/-!
# La historia de un artículo, como parches

Cada versión de un artículo en la compilación cronológica de la SCJN se reduce a una lista
de ediciones sobre la versión anterior: "en el byte `pos`, borra `borra` bytes e inserta
`ins`". Las ediciones de una reforma se aplican en orden, de izquierda a derecha.

`Historia.ok` repite **todas** las reformas desde el texto original de 1917 y comprueba dos
cosas:

1. después de **cada** reforma, el texto coincide con esa versión de la SCJN: misma longitud
   y misma huella (el texto módulo el primo de Mersenne 2¹²⁷ − 1, una sola operación GMP);
2. al final, el resultado es, byte por byte, la última versión publicada por la SCJN.

La huella no es criptográfica: protege contra errores, no contra alguien que fabrique a
propósito un texto con la misma huella. Para eso está la comparación byte por byte del final.

El generador (`scripts/generar_lean_historia.py`) produce las ediciones; el kernel no confía
en él: si una sola edición está mal, `ok` da `false` y la compilación falla.
-/

namespace Leanstitucion.Historia

structure Edicion where
  pos : Nat
  borra : Nat
  ins : Bytes
  deriving Repr, DecidableEq, Inhabited

/-- El primo de Mersenne 2¹²⁷ − 1. -/
def primo : Nat := (1 <<< 127) - 1

/-- Huella de un texto: su número módulo `primo`. -/
def Bytes.huella (t : Bytes) : Nat := t.n % primo

/-- Una versión publicada: su fecha en el DOF (AAAAMMDD), sus ediciones, y la longitud y la
huella que debe tener el texto después de aplicarlas. -/
structure Reforma where
  fecha : Nat
  ediciones : List Edicion
  longitud : Nat
  huella : Nat
  deriving Repr, Inhabited

structure Historia where
  /-- "97", o "T14" para los transitorios de 1917. -/
  clave : String
  original : Bytes
  reformas : List Reforma
  /-- La última versión en la compilación de la SCJN. -/
  vigente : Bytes
  deriving Repr, Inhabited

def Edicion.aplicar (t : Bytes) (e : Edicion) : Bytes := t.empalmar e.pos e.borra e.ins

def Reforma.aplicar (t : Bytes) (r : Reforma) : Bytes := r.ediciones.foldl Edicion.aplicar t

/-- Repite las reformas y comprueba longitud y huella después de cada una. -/
def repetir : Bytes → List Reforma → Option Bytes
  | t, [] => some t
  | t, r :: rs =>
    let t' := r.aplicar t
    if t'.len == r.longitud && t'.huella == r.huella then repetir t' rs else none

namespace Historia

/-- El texto al final de la historia, si todas las versiones intermedias cuadraron. -/
def final (h : Historia) : Option Bytes := repetir h.original h.reformas

/-- La historia se puede repetir desde 1917 y termina exactamente en el texto vigente. -/
def ok (h : Historia) : Bool :=
  match h.final with
  | some t => t == h.vigente
  | none => false

/-- El texto del artículo tal como estaba en la fecha `f` (AAAAMMDD). -/
def textoAl (h : Historia) (f : Nat) : Bytes :=
  (h.reformas.filter (·.fecha ≤ f)).foldl Reforma.aplicar h.original

def numEdiciones (h : Historia) : Nat := h.reformas.foldl (fun a r => a + r.ediciones.length) 0

/-- Una fecha posterior a toda reforma: `textoAl h fechaFinal` es el texto vigente. -/
def fechaFinal : Nat := 99991231

/-- La historia que resultaría de aplicar `r` (con fecha `f`) al texto de `h` en `f`:
las reformas hasta `f` y la nueva, con `t` como texto vigente. Es lo que construye una
`iniciativa` (véase `Leanstitucion/Lenguaje/Iniciativa.lean`). -/
def reformada (h : Historia) (f : Nat) (r : Reforma) (t : Bytes) : Historia :=
  { h with reformas := (h.reformas.filter (·.fecha ≤ f)) ++ [r], vigente := t }

end Historia

end Leanstitucion.Historia
