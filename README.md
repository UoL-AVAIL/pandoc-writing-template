# Pandoc Writing Template

A reusable, build-ready template for markdown-based writing projects — grant
applications, reports, proposals, and similar long-form documents — that
produces polished Word (DOCX) and PDF output via [pandoc](https://pandoc.org).

## Features

- Numbered section files that compose into a single document in one command
- First-class DOCX and PDF build targets with sensible defaults
- Configurable output name, build directory, bibliography, style template, and
  TOC depth — all overridable without editing source files
- Automatic pandoc citation processor detection (pandoc >= 2.11 or fallback to
  pandoc-citeproc)
- Conditional Word style template — applied if `reference.docx` is present,
  skipped gracefully if not
- Cross-platform: works on Linux, macOS, and Windows (WSL)

---

## Prerequisites

| Tool | Purpose | Minimum version |
|------|---------|-----------------|
| [pandoc](https://pandoc.org/installing.html) | Document conversion | 2.11+ |
| A LaTeX distribution | PDF output only | any recent |

**Install pandoc:**

```bash
# Ubuntu / Debian / WSL
sudo apt-get install pandoc

# macOS
brew install pandoc

# Windows
winget install --id JohnMacFarlane.Pandoc
```

**Install LaTeX (for PDF output):**

```bash
# Ubuntu / WSL
sudo apt-get install texlive-xetex

# macOS
brew install --cask mactex-no-gui

# Windows
winget install --id MiKTeX.MiKTeX
```

Or run `./setup.sh` on Linux/macOS for an automated install.

---

## Quickstart

```bash
# 1. Clone (or use this repo as a GitHub template)
git clone https://github.com/your-org/pandoc-writing-template my-project
cd my-project

# 2. Edit sections/
#    - Set title, author, date in sections/00-title.md
#    - Fill in sections 01–05, add references to references.bib

# 3. Build
make all          # DOCX + PDF → build/document.docx, build/document.pdf
make docx         # DOCX only
make pdf          # PDF only
```

---

## Build Commands

| Command | Output |
|---------|--------|
| `make all` | Both DOCX and PDF |
| `make docx` | `build/document.docx` |
| `make pdf` | `build/document.pdf` |
| `make clean` | Remove the `build/` directory |
| `make reference-docx` | Generate default `reference.docx` for style customisation |
| `./build.sh` | Same as `make all` (shell alternative) |
| `./build.sh docx` | DOCX only |
| `./build.sh pdf` | PDF only |

---

## Configuration

All build parameters have sensible defaults and can be overridden without
editing any files — pass them on the command line or set them as environment
variables before running the build.

| Variable | Default | Description |
|----------|---------|-------------|
| `OUTPUT_NAME` | `document` | Base name for output files (no extension) |
| `BUILD_DIR` | `build` | Output directory |
| `BIB_FILE` | `references.bib` | Path to BibTeX bibliography |
| `TEMPLATE` | `reference.docx` | Word style template (skipped if absent) |
| `TOC_DEPTH` | `2` | Heading depth included in table of contents |
| `PDF_ENGINE` | `auto` | PDF engine (`auto`, `xelatex`, `pdflatex`, `lualatex`) |

**Examples:**

```bash
# make
make docx OUTPUT_NAME=my-grant TOC_DEPTH=3

# shell
OUTPUT_NAME=my-grant BIB_FILE=my-refs.bib ./build.sh docx
```

---

## Customising Sections

Sections live in `sections/` and are included in alphabetical (numeric) order.
The default set for a grant application is:

| File | Purpose |
|------|---------|
| `00-title.md` | YAML frontmatter — title, author, date |
| `01-problem.md` | Problem statement and context |
| `02-approach.md` | Methods, activities, team |
| `03-impact.md` | Outcomes, evaluation, dissemination |
| `04-budget.md` | Budget narrative and justification |
| `05-timeline.md` | Timeline, milestones, risk |
| `99-references.md` | Auto-populated bibliography (leave as-is) |

**Add a section:** create a new numbered file, e.g. `06-team.md`. It is picked
up automatically on the next build.

**Remove a section:** delete or rename the file (prefix with `_` to exclude it
from the glob without deleting it, e.g. `_04-budget.md`).

**Reorder sections:** rename the leading number, e.g. rename `05-timeline.md`
to `03-timeline.md` to move it before impact.

---

## Citations and Bibliography

Add references to `references.bib` in BibTeX format. Cite them in your
markdown with `[@citekey]`. Pandoc generates the bibliography automatically
in the `99-references.md` section.

```markdown
This finding is supported by recent evidence [@author2024example].
```

The starter `references.bib` includes commented format examples for articles,
technical reports, and web resources.

---

## Word Style Template

The build uses `reference.docx` to control fonts, paragraph styles, and layout
in the DOCX output. If the file is absent, pandoc uses its built-in defaults.

**To create or customise a style template:**

```bash
make reference-docx   # generates pandoc's default reference.docx
```

Then open `reference.docx` in Word, modify the Heading 1, Heading 2, Normal,
and other styles to match your requirements (e.g. a funder's house style), and
save. The next build will apply those styles automatically.

The file is tracked by git by default. To exclude it (e.g. if it is large or
contains proprietary branding), uncomment the relevant line in `.gitignore`.

---

## Troubleshooting

**`Error: no citation processor found`**
Pandoc version is older than 2.11 and `pandoc-citeproc` is not installed. Run
`./setup.sh` or install manually (see Prerequisites above).

**PDF build fails with a LaTeX error**
Ensure a LaTeX distribution is installed (see Prerequisites). Try switching
engines: `make pdf PDF_ENGINE=pdflatex`.

If `PDF_ENGINE=auto`, the build tries `xelatex`, then `pdflatex`, then
`lualatex`.

If you do not need PDF yet, run DOCX only: `make docx` or `./build.sh docx`.

**Sections appear in the wrong order**
File order is determined alphabetically. Ensure section filenames have
consistent zero-padded numeric prefixes (`01-`, `02-`, ...).

**Build directory not created**
Run `mkdir -p build` manually, or check that your `make` version supports
order-only prerequisites (`|`).
