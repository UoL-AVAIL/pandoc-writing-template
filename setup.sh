#!/bin/bash
set -e

echo "Detecting platform..."

if command -v apt-get >/dev/null 2>&1; then
  echo "Installing via apt (Ubuntu/Debian/WSL)..."
  sudo apt-get update -qq
  sudo apt-get install -y pandoc
  if apt-cache show pandoc-citeproc >/dev/null 2>&1; then
    sudo apt-get install -y pandoc-citeproc
  fi
elif command -v brew >/dev/null 2>&1; then
  echo "Installing via Homebrew (macOS)..."
  brew install pandoc
else
  echo "No supported package manager found."
  echo ""
  echo "Install pandoc manually for your platform:"
  echo "  Windows: winget install --id JohnMacFarlane.Pandoc"
  echo "           or download from https://pandoc.org/installing.html"
  echo "  macOS:   brew install pandoc"
  echo "  Ubuntu:  sudo apt-get install pandoc"
  echo ""
  echo "For PDF output, also install a LaTeX distribution:"
  echo "  Windows: winget install --id MiKTeX.MiKTeX"
  echo "  macOS:   brew install --cask mactex-no-gui"
  echo "  Ubuntu:  sudo apt-get install texlive-xetex"
  exit 0
fi

echo ""
echo "Pandoc: $(pandoc --version | head -1 2>/dev/null || echo 'not found')"
echo ""
echo "For PDF output, also install a LaTeX distribution:"
echo "  macOS:   brew install --cask mactex-no-gui"
echo "  Ubuntu:  sudo apt-get install texlive-xetex"
echo ""
echo "Done. Run:  ./build.sh   or   make"
