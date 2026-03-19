# Minimal Grant Example

This example shows how to use the template for a short funding application.

## Steps

1. **Copy the template** — use this repo as a GitHub template, or clone and
   reinitialise git:

   ```bash
   git clone https://github.com/your-org/pandoc-writing-template my-grant
   cd my-grant
   rm -rf .git && git init
   ```

2. **Edit `sections/00-title.md`** — set the project title, your name, and date.

3. **Fill in the sections** — work through `01-problem.md` through
   `05-timeline.md`. Remove placeholder comments as you go.

4. **Add your references** — edit `references.bib` with real BibTeX entries.
   Cite them in your markdown with `[@citekey]`.

5. **(Optional) customise the Word style** — run `make reference-docx` to
   generate the default Word template, open it, adjust fonts/styles, save, and
   re-run the build.

6. **Build**:

   ```bash
   make docx          # produces build/document.docx
   make pdf           # produces build/document.pdf
   make all           # both formats
   ```

   Override the output name:

   ```bash
   make docx OUTPUT_NAME=my-grant
   ```

## Typical Grant Section Order

| Section file | Purpose |
|---|---|
| `00-title.md` | Cover metadata (title, author, date) |
| `01-problem.md` | Problem statement and context |
| `02-approach.md` | Methods and activities |
| `03-impact.md` | Outcomes and evaluation |
| `04-budget.md` | Budget narrative and justification |
| `05-timeline.md` | Schedule, milestones, risk |
| `99-references.md` | Auto-generated bibliography (leave empty) |

Add sections by creating new numbered files (e.g. `06-team.md`). They are
included in alphabetical (numeric) order automatically.
