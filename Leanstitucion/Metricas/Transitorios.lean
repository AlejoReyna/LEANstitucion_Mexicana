import Leanstitucion.Datos.Transitorios
import Leanstitucion.Metricas.CodigoMuerto

/-!
# Métrica · texto gastado en los transitorios de reforma, y total

**Definición** (la de [chiLEAN](https://github.com/maria-rcks/chiLEAN)): una palabra está
*gastada* si regula algo que ya ocurrió o que otra norma ya superó. No es un juicio de valor:
una migración ya ejecutada está gastada aunque haya sido necesaria. Las referencias a
instituciones extintas (DF, ALDF) son *referencias rotas*, otra categoría.

Universo: los 602 transitorios de los 159 decretos de reforma publicados desde el 03-09-1993.

* 394 se clasificaron por reglas (`scripts/transitorios.py`).
* 208 por lectura, uno por uno (`data/revision/transitorios_manual.json`), cada uno con su
  razón: los 192 que las reglas no resolvían y 16 donde la regla se equivocaba (auditoría
  del 11-12-2026: la regla tomaba el primer plazo e ignoraba contenido que corre a 2028–2033).
  57 lecturas tienen confianza media y llevan `dudoso := true`.

El kernel:

1. **audita las fechas** de cada clasificación por reglas contra el corte y la publicación;
2. **hace la aritmética**, y además calcula la **banda de confianza**: cuánto se mueve el
   número si todas las lecturas dudosas estuvieran equivocadas en una u otra dirección.
-/

namespace Leanstitucion.Metricas

open Leanstitucion Leanstitucion.Datos

def palabrasTransitoriosSi (p : Transitorio → Bool) : Nat :=
  transitorios.foldl (fun acc t => if p t then acc + t.palabras else acc) 0

def palabrasTransitorios : Nat := palabrasTransitoriosSi fun _ => true
/-- Estimación central. -/
def palabrasTransitoriosGastadas : Nat := palabrasTransitoriosSi Transitorio.esMuerto
/-- Banda inferior: las lecturas dudosas que dijimos "gastado" en realidad están vigentes. -/
def palabrasTransitoriosGastadasMin : Nat := palabrasTransitoriosSi fun t => t.esMuerto && !t.dudoso
/-- Banda superior: las lecturas dudosas que dijimos "vigente" en realidad están gastadas. -/
def palabrasTransitoriosGastadasMax : Nat := palabrasTransitoriosSi fun t => t.esMuerto || t.dudoso

theorem total_transitorios : transitorios.length = 602 := by decide +kernel

/-- El kernel audita las 602 clasificaciones contra la fecha de corte. -/
theorem fechas_coherentes : transitorios.all Transitorio.coherente = true := by decide +kernel

theorem clases :
    (transitorios.filter (·.clase == .agotado)).length = 191 ∧
    (transitorios.filter (·.clase == .vencido)).length = 308 ∧
    (transitorios.filter (·.clase == .vigente)).length = 103 ∧
    (transitorios.filter (·.clase == .indeterminado)).length = 0 := by decide +kernel

theorem lecturas_dudosas : (transitorios.filter (·.dudoso)).length = 57 := by
  decide +kernel

theorem palabras_transitorios : palabrasTransitorios = 51315 := by decide +kernel

/-- **73.88 %** de los transitorios de reforma está gastado (banda: 70.17 %–85.12 %). -/
theorem pct_transitorios :
    puntosBasicos palabrasTransitoriosGastadas palabrasTransitorios = 7388 ∧
    puntosBasicos palabrasTransitoriosGastadasMin palabrasTransitorios = 7017 ∧
    puntosBasicos palabrasTransitoriosGastadasMax palabrasTransitorios = 8512 := by decide +kernel

/-! ## Total: articulado + transitorios de 1917 + transitorios de reforma -/

def palabrasDocumento : Nat := palabrasTotales + palabrasTransitorios
def gastadoDocumento : Nat := palabrasMuertas + palabrasTransitoriosGastadas
def gastadoDocumentoMin : Nat := palabrasMuertas + palabrasTransitoriosGastadasMin
def gastadoDocumentoMax : Nat := palabrasMuertas + palabrasTransitoriosGastadasMax

theorem palabras_documento : palabrasDocumento = 130225 := by decide +kernel

/-- **30.76 % de la CPEUM está gastado** (banda de confianza: 29.30 %–35.19 %). -/
theorem pct_documento :
    puntosBasicos gastadoDocumento palabrasDocumento = 3076 ∧
    puntosBasicos gastadoDocumentoMin palabrasDocumento = 2930 ∧
    puntosBasicos gastadoDocumentoMax palabrasDocumento = 3519 := by decide +kernel

end Leanstitucion.Metricas
