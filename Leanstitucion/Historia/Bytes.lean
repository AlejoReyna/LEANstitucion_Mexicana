/-!
# El texto como un solo número

Para repetir dentro del kernel las 16,000 ediciones de la historia de la CPEUM, el texto
no puede ser una `List Nat`: cada corte y cada pegado recorrerían la lista elemento por
elemento. Aquí un texto es **un número natural**: sus bytes UTF-8 en base 256, el primer
byte en la posición menos significativa.

Cortar y pegar se vuelve aritmética:

* los primeros `i` bytes son `n % 2^(8i)`;
* lo que sigue después del byte `j` es `n >>> 8j`;
* pegar `b` en la posición `i` es `b <<< 8i`.

El kernel de Lean ejecuta `%`, `>>>`, `<<<`, `+` y `==` sobre `Nat` con GMP, así que una
operación sobre un artículo de 100 KB cuesta microsegundos. La idea es la de
[leanvidhan](https://github.com/Kuberwastaken/leanvidhan) y
[chiLEAN](https://github.com/maria-rcks/chiLEAN); el código es propio.

La longitud va aparte (`len`), porque un número no recuerda sus ceros a la izquierda.
-/

namespace Leanstitucion.Historia

/-- Un texto: `n` codifica los bytes en base 256 (byte 0 = dígito menos significativo). -/
structure Bytes where
  n : Nat
  len : Nat
  deriving Repr, DecidableEq, Inhabited

namespace Bytes

def vacio : Bytes := ⟨0, 0⟩

/-- `2^(8k)`: el "peso" del byte `k`. -/
@[inline] def peso (k : Nat) : Nat := 1 <<< (8 * k)

/-- Los primeros `i` bytes. -/
def tomar (t : Bytes) (i : Nat) : Bytes := ⟨t.n % peso i, min i t.len⟩

/-- Todo a partir del byte `j`. -/
def soltar (t : Bytes) (j : Nat) : Bytes := ⟨t.n >>> (8 * j), t.len - j⟩

/-- Concatenación. -/
def unir (a b : Bytes) : Bytes := ⟨a.n + (b.n <<< (8 * a.len)), a.len + b.len⟩

instance : Append Bytes := ⟨unir⟩

/-- Los `k` bytes que empiezan en `i`. -/
def tramo (t : Bytes) (i k : Nat) : Bytes := (t.soltar i).tomar k

/-- En la posición `i`, borra `d` bytes e inserta `ins`. -/
def empalmar (t : Bytes) (i d : Nat) (ins : Bytes) : Bytes :=
  ⟨t.n % peso i + (ins.n <<< (8 * i)) + ((t.n >>> (8 * (i + d))) <<< (8 * (i + ins.len))),
   t.len - d + ins.len⟩

/-- ¿`aguja` está en la posición `i`? Una comparación de números: el kernel la hace con GMP. -/
def enPos (t : Bytes) (i : Nat) (aguja : Bytes) : Bool :=
  i + aguja.len ≤ t.len && (t.n >>> (8 * i)) % peso aguja.len == aguja.n

/-- Divide `t` en bytes, partiendo por mitades: O(n log n) en vez de O(n²). -/
def aLista (t : Bytes) : List Nat :=
  go t.n t.len (Nat.log2 t.len + 2)
where
  go (n len fuel : Nat) : List Nat :=
    match fuel with
    | 0 => (List.range len).map fun k => (n >>> (8 * k)) % 256
    | fuel + 1 =>
      if len ≤ 64 then (List.range len).map fun k => (n >>> (8 * k)) % 256
      else
        let h := len / 2
        go (n % peso h) h fuel ++ go (n >>> (8 * h)) (len - h) fuel

/-- ¿La lista `p` es prefijo de `s`? -/
def prefijo : List Nat → List Nat → Bool
  | [], _ => true
  | _ :: _, [] => false
  | x :: xs, y :: ys => x == y && prefijo xs ys

/-- ¿`aguja` aparece en `pajar`? Búsqueda directa sobre listas de bytes. -/
def aparece (aguja : List Nat) : List Nat → Bool
  | [] => aguja.isEmpty
  | h :: t => prefijo aguja (h :: t) || aparece aguja t

/-- ¿`aguja` aparece en algún lugar de `t`? -/
def contiene (t aguja : Bytes) : Bool := aparece aguja.aLista t.aLista

end Bytes

end Leanstitucion.Historia
