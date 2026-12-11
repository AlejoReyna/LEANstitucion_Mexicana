PY ?= python3
PDF ?= $(lastword $(sort $(wildcard data/raw/*/CPEUM.pdf)))
SCJN ?= $(lastword $(sort $(wildcard data/raw/scjn/*)))

.PHONY: descargar descargar-scjn datos lean reporte auditar todo limpiar

descargar:
	$(PY) scripts/descargar_cpeum.py

descargar-scjn:
	$(PY) scripts/descargar_scjn.py

datos:
	@test -n "$(PDF)" || (echo "No hay PDF en data/raw/. Corre 'make descargar' o pasa PDF=ruta"; exit 1)
	@test -n "$(SCJN)" || (echo "No hay PDFs de la SCJN en data/raw/scjn/. Corre 'make descargar-scjn'"; exit 1)
	$(PY) scripts/extraer_texto.py $(PDF)
	$(PY) scripts/segmentar.py
	$(PY) scripts/escanear_codigo_muerto.py
	$(PY) scripts/historial_reformas.py
	$(PY) scripts/transitorios.py
	$(PY) scripts/historia_scjn.py $(SCJN)
	$(PY) scripts/cotejar_fuentes.py
	$(PY) scripts/generar_lean_historia.py
	$(PY) scripts/generar_lean.py
	$(PY) scripts/generar_lean_transitorios.py
	$(PY) scripts/verificar_fragmentos.py
	$(PY) scripts/readme_assets.py

lean:
	lake build

reporte: lean
	lake exe reporte

auditar: lean
	bash scripts/audit.sh

todo: datos reporte auditar

limpiar:
	rm -rf .lake
