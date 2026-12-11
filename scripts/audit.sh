#!/usr/bin/env bash
# Mechanical audit of LEANstitución Mexicana:
# - zero `sorry`, `native_decide`, custom `axiom` or `@[extern` in the Lean sources
# - every proof in Hallazgos/ and Metricas/ goes through the kernel (`decide`, not `native_decide`)
# - Audit.lean: every theorem uses no axioms or only Lean's standard ones
# - the PDF behind data/processed/ is the one recorded in data/MANIFEST.json
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

fail=0
check_absent() {
  if grep -rnE "$2" Leanstitucion/ Leanstitucion.lean Main.lean Audit.lean 2>/dev/null; then
    echo "FAIL: forbidden $1 found"; fail=1
  else
    echo "OK: zero $1"
  fi
}

check_absent "sorry" '\bsorry\b'
check_absent "native_decide" '\bnative_decide\b'
check_absent "custom axiom" '^[[:space:]]*axiom\b'
check_absent "@[extern" '@\[extern'

# Every theorem defined in the project is listed in Audit.lean.
missing=0
for f in Leanstitucion/Hallazgos/*.lean Leanstitucion/Metricas/*.lean Leanstitucion/Core/*.lean; do
  for t in $(grep -oE "^theorem [A-Za-z0-9_']+" "$f" | awk '{print $2}'); do
    if ! grep -qE "#print axioms [A-Za-z.]*\.$t\$" Audit.lean; then
      echo "FAIL: $f: theorem $t is not in Audit.lean"; missing=1
    fi
  done
done
[ "$missing" = 0 ] && echo "OK: every theorem is listed in Audit.lean" || fail=1

out=$(lake env lean Audit.lean 2>&1)
n=$(echo "$out" | grep -cE "depends on axioms|does not depend on any axioms" || true)
if echo "$out" | grep -E "error|depends on axioms" | grep -vE "depends on axioms: \[((propext|Classical\.choice|Quot\.sound)(, )?)+\]"; then
  echo "FAIL: non-standard axiom or error in Audit.lean"; fail=1
else
  echo "OK: $n theorems, standard axioms only ($(echo "$out" | grep -c 'does not depend on any axioms') use none)"
fi

want=$(python3 -c "import json;print(json.load(open('data/MANIFEST.json'))['files'][0]['sha256'])")
have=$(python3 -c "import json;print(json.load(open('data/processed/extraccion.json'))['fuente_sha256'])")
if [ "$want" = "$have" ]; then
  echo "OK: data/processed/ comes from the PDF in data/MANIFEST.json (${want:0:12}…)"
else
  echo "FAIL: data/processed/ was built from ${have:0:12}…, manifest says ${want:0:12}…"; fail=1
fi

exit "$fail"
