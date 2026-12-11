import Leanstitucion.Historia.Modelo

/-!
# Pruebas de mutación

`Historia.ok` dice que las ediciones reproducen el texto vigente. ¿Pero detectaría el kernel
una historia **falsa**? Para cada reforma se toma su primera edición y se rompe de cinco
maneras:

1. `desplazar`: la misma edición, un byte más adelante;
2. `omitir`: la reforma sin esa edición;
3. `alterar`: el primer byte insertado con un bit cambiado (o, si no inserta nada, un espacio);
4. `borrarDeMas`: borra un byte de más;
5. `duplicar`: la edición aplicada dos veces.

Cada mutante es una historia completa: se repite desde 1917 con la reforma rota y se compara
contra el texto vigente. Un mutante **sobrevive** si aun así llega al mismo texto. Eso pasa
cuando una reforma posterior borró el tramo afectado, o cuando el cambio no altera los bytes
(insertar "a" justo antes o justo después de otra "a").

Para no repetir 1917 una y otra vez, el prefijo de la historia se calcula una sola vez y cada
mutante sólo repite desde la reforma rota en adelante. Es la misma función, `repetir`.
-/

namespace Leanstitucion.Historia

inductive Mutacion where
  | desplazar | omitir | alterar | borrarDeMas | duplicar
  deriving Repr, DecidableEq

def Mutacion.todas : List Mutacion := [.desplazar, .omitir, .alterar, .borrarDeMas, .duplicar]

/-- La reforma con su primera edición rota. `none` si la reforma no tiene ediciones. -/
def Reforma.mutar (r : Reforma) (m : Mutacion) : Option Reforma :=
  match r.ediciones with
  | [] => none
  | e :: es =>
    let es' := match m with
      | .desplazar => { e with pos := e.pos + 1 } :: es
      | .omitir => es
      | .alterar =>
        (if e.ins.len = 0 then { e with ins := ⟨32, 1⟩ } else { e with ins := ⟨e.ins.n ^^^ 1, e.ins.len⟩ }) :: es
      | .borrarDeMas => { e with borra := e.borra + 1 } :: es
      | .duplicar => e :: e :: es
    some { r with ediciones := es' }

/-- ¿La historia con `r` roto (y el resto igual) llega todavía al texto vigente? -/
def sobrevive (t : Bytes) (r : Reforma) (resto : List Reforma) (vigente : Bytes) : Bool :=
  match repetir t (r :: resto) with
  | some f => f == vigente
  | none => false

/-- (mutantes, rechazados) para una lista de reformas a partir del texto `t`. -/
def contar (vigente : Bytes) : Bytes → List Reforma → Nat × Nat
  | _, [] => (0, 0)
  | t, r :: rs =>
    let aqui := Mutacion.todas.foldl (fun (acc : Nat × Nat) m =>
      match r.mutar m with
      | none => acc
      | some r' => (acc.1 + 1, if sobrevive t r' rs vigente then acc.2 else acc.2 + 1)) (0, 0)
    let resto := contar vigente (r.aplicar t) rs
    (aqui.1 + resto.1, aqui.2 + resto.2)

/-- (mutantes, rechazados) de toda la historia de un artículo. -/
def Historia.mutantes (h : Historia) : Nat × Nat := contar h.vigente h.original h.reformas

/-!
## Clasificación de los sobrevivientes

Un mutante es **equivalente** si, aplicado al texto que tenía la reforma original,
produce exactamente los mismos bytes: es una segunda manera de escribir el mismo
cambio (por ejemplo, desplazar una inserción junto a un byte idéntico). Un mutante
equivalente sobrevive necesariamente sin decir nada sobre el verificador: no cambió
el texto. Lo que sí pondría en duda a `Historia.ok` es un sobreviviente **no**
equivalente: una historia de verdad distinta que aun así llega al texto vigente.

`contarClasificado` repite el conteo anterior separando los casos: por cada mutante
comprueba si es equivalente y si sobrevive (`repetir` con el resto de la historia).
Los teoremas `<artículo>_clasificacion` en `Historia/Datos/` fijan, artículo por
artículo, los cinco números; el teorema total está en `Historia/TotalesMutacion.lean`.
-/

/-- ¿`r'` produce los mismos bytes que `r` sobre `t`? -/
def Reforma.equivalenteEn (t : Bytes) (r r' : Reforma) : Bool :=
  r'.aplicar t == r.aplicar t

/-- El conteo de mutantes, clasificado. -/
structure ConteoMutantes where
  /-- Mutantes generados. -/
  total : Nat
  /-- Mutantes que `repetir` rechaza (no llegan al texto vigente). -/
  rechazados : Nat
  /-- Sobrevivientes equivalentes: otra escritura del mismo cambio. -/
  supervivientesEquivalentes : Nat
  /-- Sobrevivientes no equivalentes: historias falsas que aun así llegan. -/
  supervivientesNoEquivalentes : Nat
  /-- Mutantes equivalentes en total (sobrevivan o no). -/
  equivalentes : Nat
  deriving Repr, DecidableEq

/-- Suma de conteos, campo a campo. -/
def ConteoMutantes.sumar (a b : ConteoMutantes) : ConteoMutantes :=
  ⟨a.total + b.total, a.rechazados + b.rechazados,
   a.supervivientesEquivalentes + b.supervivientesEquivalentes,
   a.supervivientesNoEquivalentes + b.supervivientesNoEquivalentes,
   a.equivalentes + b.equivalentes⟩

/-- (total, rechazados, supervivientes equivalentes, supervivientes no equivalentes,
equivalentes) para una lista de reformas a partir del texto `t`. -/
def contarClasificado (vigente : Bytes) : Bytes → List Reforma → ConteoMutantes
  | _, [] => ⟨0, 0, 0, 0, 0⟩
  | t, r :: rs =>
    let aqui := Mutacion.todas.foldl (fun (acc : ConteoMutantes) m =>
      match r.mutar m with
      | none => acc
      | some r' =>
        let eq := r.equivalenteEn t r'
        let sup := sobrevive t r' rs vigente
        { acc with
          total := acc.total + 1
          rechazados := acc.rechazados + if sup then 0 else 1
          supervivientesEquivalentes := acc.supervivientesEquivalentes + if sup && eq then 1 else 0
          supervivientesNoEquivalentes := acc.supervivientesNoEquivalentes + if sup && !eq then 1 else 0
          equivalentes := acc.equivalentes + if eq then 1 else 0 }) ⟨0, 0, 0, 0, 0⟩
    let resto := contarClasificado vigente (r.aplicar t) rs
    aqui.sumar resto

/-- La clasificación completa de los mutantes de una historia. -/
def Historia.clasificacion (h : Historia) : ConteoMutantes :=
  contarClasificado h.vigente h.original h.reformas

/-- La suma de las clasificaciones de una lista de historias. -/
def sumaClasificaciones (hs : List Historia) : ConteoMutantes :=
  (hs.map Historia.clasificacion).foldl ConteoMutantes.sumar ⟨0, 0, 0, 0, 0⟩

end Leanstitucion.Historia
