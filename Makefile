.PHONY: all docx pdf clean reference-docx

# ---------------------------------------------------------------------------
# Configuration — override on the command line or via environment:
#   make docx OUTPUT_NAME=grant BIB_FILE=grants.bib
# ---------------------------------------------------------------------------
OUTPUT_NAME ?= document
BUILD_DIR   ?= build
BIB_FILE    ?= references.bib
TEMPLATE    ?= reference.docx
TOC_DEPTH   ?= 2
PDF_ENGINE  ?= auto

REF_DOC_FLAG = $(if $(wildcard $(TEMPLATE)),--reference-doc=$(TEMPLATE),)

CITEPROC = $(shell \
  if pandoc --help 2>/dev/null | grep -q -- '--citeproc'; then \
    echo --citeproc; \
  elif command -v pandoc-citeproc >/dev/null 2>&1; then \
    echo --filter pandoc-citeproc; \
  fi)

SECTIONS = $(wildcard sections/*.md)

ifeq ($(PDF_ENGINE),auto)
PDF_ENGINE_RESOLVED := $(shell \
	if command -v xelatex >/dev/null 2>&1; then \
		echo xelatex; \
	elif command -v pdflatex >/dev/null 2>&1; then \
		echo pdflatex; \
	elif command -v lualatex >/dev/null 2>&1; then \
		echo lualatex; \
	fi)
else
PDF_ENGINE_RESOLVED := $(PDF_ENGINE)
endif

# ---------------------------------------------------------------------------
# Targets
# ---------------------------------------------------------------------------
all: docx pdf

docx: $(BUILD_DIR)/$(OUTPUT_NAME).docx

pdf: $(BUILD_DIR)/$(OUTPUT_NAME).pdf

$(BUILD_DIR)/$(OUTPUT_NAME).docx: $(SECTIONS) | $(BUILD_DIR)
	pandoc $(SECTIONS) \
	  --toc \
	  --toc-depth=$(TOC_DEPTH) \
	  $(CITEPROC) \
	  --bibliography=$(BIB_FILE) \
	  $(REF_DOC_FLAG) \
	  -o $@
	@echo "Built: $@"

$(BUILD_DIR)/$(OUTPUT_NAME).pdf: $(SECTIONS) | $(BUILD_DIR)
	@if [ -z "$(PDF_ENGINE_RESOLVED)" ]; then \
	  echo "Error: no LaTeX PDF engine found (xelatex, pdflatex, lualatex)."; \
	  echo "Install one, or run DOCX-only builds with: make docx"; \
	  echo "Ubuntu/WSL: sudo apt-get install -y texlive-xetex"; \
	  echo "macOS:      brew install --cask mactex-no-gui"; \
	  echo "Windows:    winget install --id MiKTeX.MiKTeX"; \
	  exit 1; \
	fi
	pandoc $(SECTIONS) \
	  --toc \
	  --toc-depth=$(TOC_DEPTH) \
	  $(CITEPROC) \
	  --bibliography=$(BIB_FILE) \
	  --pdf-engine=$(PDF_ENGINE_RESOLVED) \
	  -o $@
	@echo "Built: $@ (engine: $(PDF_ENGINE_RESOLVED))"

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Generate pandoc's default reference.docx — then customise styles as needed
reference-docx:
	pandoc --print-default-data-file reference.docx > reference.docx
	@echo "Generated default reference.docx — open in Word and customise styles"

clean:
	rm -rf $(BUILD_DIR)
