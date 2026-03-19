#!/bin/bash
set -e

# ---------------------------------------------------------------------------
# Configuration — override via environment variable before running:
#   OUTPUT_NAME=grant BIB_FILE=grants.bib ./build.sh docx
# ---------------------------------------------------------------------------
OUTPUT_NAME="${OUTPUT_NAME:-document}"
BUILD_DIR="${BUILD_DIR:-build}"
BIB_FILE="${BIB_FILE:-references.bib}"
TEMPLATE="${TEMPLATE:-reference.docx}"
TOC_DEPTH="${TOC_DEPTH:-2}"
PDF_ENGINE="${PDF_ENGINE:-auto}"

mkdir -p "$BUILD_DIR"

# ---------------------------------------------------------------------------
# Detect citation processor (pandoc >= 2.11 has --citeproc built in)
# ---------------------------------------------------------------------------
CITEPROC_ARGS=""
if pandoc --help 2>/dev/null | grep -q -- '--citeproc'; then
  CITEPROC_ARGS="--citeproc"
elif command -v pandoc-citeproc >/dev/null 2>&1; then
  CITEPROC_ARGS="--filter pandoc-citeproc"
else
  echo "Error: no citation processor found." >&2
  echo "Install pandoc >= 2.11, or install pandoc-citeproc:" >&2
  echo "  Ubuntu/WSL: sudo apt-get install -y pandoc-citeproc" >&2
  echo "  macOS:      brew install pandoc" >&2
  echo "  Windows:    winget install --id JohnMacFarlane.Pandoc" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Use reference.docx style template if present
# ---------------------------------------------------------------------------
REF_DOC=""
if [ -f "$TEMPLATE" ]; then
  REF_DOC="--reference-doc=$TEMPLATE"
fi

# ---------------------------------------------------------------------------
# Build functions
# ---------------------------------------------------------------------------
build_docx() {
  pandoc sections/*.md \
    --toc \
    --toc-depth="$TOC_DEPTH" \
    $CITEPROC_ARGS \
    --bibliography="$BIB_FILE" \
    $REF_DOC \
    -o "$BUILD_DIR/${OUTPUT_NAME}.docx"
  echo "Built: $BUILD_DIR/${OUTPUT_NAME}.docx"
}

resolve_pdf_engine() {
  if [ "$PDF_ENGINE" != "auto" ]; then
    echo "$PDF_ENGINE"
    return 0
  fi

  for engine in xelatex pdflatex lualatex; do
    if command -v "$engine" >/dev/null 2>&1; then
      echo "$engine"
      return 0
    fi
  done

  echo ""
}

build_pdf() {
  PDF_ENGINE_RESOLVED="$(resolve_pdf_engine)"
  if [ -z "$PDF_ENGINE_RESOLVED" ]; then
    echo "Error: no LaTeX PDF engine found (xelatex, pdflatex, lualatex)." >&2
    echo "Install one, or run DOCX-only builds with: ./build.sh docx" >&2
    echo "Ubuntu/WSL: sudo apt-get install -y texlive-xetex" >&2
    echo "macOS:      brew install --cask mactex-no-gui" >&2
    echo "Windows:    winget install --id MiKTeX.MiKTeX" >&2
    exit 1
  fi

  pandoc sections/*.md \
    --toc \
    --toc-depth="$TOC_DEPTH" \
    $CITEPROC_ARGS \
    --bibliography="$BIB_FILE" \
    --pdf-engine="$PDF_ENGINE_RESOLVED" \
    -o "$BUILD_DIR/${OUTPUT_NAME}.pdf"
  echo "Built: $BUILD_DIR/${OUTPUT_NAME}.pdf (engine: $PDF_ENGINE_RESOLVED)"
}

# ---------------------------------------------------------------------------
# Target dispatch
# ---------------------------------------------------------------------------
TARGET="${1:-all}"

case "$TARGET" in
  docx)   build_docx ;;
  pdf)    build_pdf ;;
  all|"") build_docx; build_pdf ;;
  *)      echo "Usage: $0 [all|docx|pdf]" >&2; exit 1 ;;
esac
