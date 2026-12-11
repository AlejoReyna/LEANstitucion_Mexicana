import Leanstitucion.Datos.Transitorios
import Leanstitucion.Metricas.CodigoMuerto

/-!
# Métrica · código muerto en los transitorios de reforma, y total

Universo: los 602 transitorios de los 159 decretos de reforma publicados desde el
03-09-1993 (los que trae el PDF de la Cámara). Las cifras salen del clasificador
heurístico `scripts/transitorios.py`; lo que aporta el kernel es:

1. **auditar las fechas**: cada `vencido` tiene su límite antes del corte, cada `vigente`
   después, y ningún límite es anterior a la publicación de su decreto;
2. **hacer la aritmética**: sumas y porcentajes sobre las 602 entradas.

Lo `indeterminado` (192 transitorios) no se cuenta como muerto ni como vivo: abre un
intervalo, y el número honesto es ese intervalo.
-/

namespace Leanstitucion.Metricas

open Leanstitucion Leanstitucion.Datos

def palabrasTransitoriosSi (p : Transitorio → Bool) : Nat :=
  transitorios.foldl (fun acc t => if p t then acc + t.palabras else acc) 0

def palabrasTransitorios : Nat := palabrasTransitoriosSi fun _ => true
def palabrasTransitoriosMuertas : Nat := palabrasTransitoriosSi Transitorio.esMuerto
def palabrasTransitoriosNoVigentes : Nat := palabrasTransitoriosSi fun t => t.clase != .vigente

theorem total_transitorios : transitorios.length = 602 := by decide +kernel

/-- El kernel audita las 602 clasificaciones contra la fecha de corte. -/
theorem fechas_coherentes : transitorios.all Transitorio.coherente = true := by decide +kernel

theorem clases :
    (transitorios.filter (·.clase == .agotado)).length = 191 ∧
    (transitorios.filter (·.clase == .vencido)).length = 206 ∧
    (transitorios.filter (·.clase == .vigente)).length = 13 ∧
    (transitorios.filter (·.clase == .indeterminado)).length = 192 := by decide +kernel

theorem palabras_transitorios : palabrasTransitorios = 51441 := by decide +kernel

/-- Al menos el **64.73 %** de los transitorios de reforma está muerto. -/
theorem pct_transitorios_min :
    puntosBasicos palabrasTransitoriosMuertas palabrasTransitorios = 6473 := by decide +kernel

/-- Como mucho el **98.73 %** (si todo lo indeterminado resultara muerto). -/
theorem pct_transitorios_max :
    puntosBasicos palabrasTransitoriosNoVigentes palabrasTransitorios = 9873 := by decide +kernel

/-! ## Total: articulado + transitorios de 1917 + transitorios de reforma

Definición de [chiLEAN](https://github.com/maria-rcks/chiLEAN): una palabra está **gastada**
si regula algo que ya ocurrió (transitorios vencidos o agotados, normas superadas por otra
posterior, lápidas). No es un juicio de valor: una migración ya ejecutada está gastada aunque
haya sido necesaria. Las referencias a instituciones extintas (DF, ALDF) son *referencias
rotas*, otra categoría, y no entran en esta cuenta. -/

def palabrasDocumento : Nat := palabrasTotales + palabrasTransitorios
def muertoDocumentoMin : Nat := palabrasMuertas + palabrasTransitoriosMuertas
def muertoDocumentoMax : Nat := palabrasMuertas + palabrasTransitoriosNoVigentes

theorem palabras_documento : palabrasDocumento = 130351 := by decide +kernel

/-- **La CPEUM completa: entre 27.20 % y 40.61 % del texto está gastado.** -/
theorem pct_documento :
    puntosBasicos muertoDocumentoMin palabrasDocumento = 2720 ∧
    puntosBasicos muertoDocumentoMax palabrasDocumento = 4061 := by decide +kernel

end Leanstitucion.Metricas
