# Replace Python Post-Processor with Pandoc Lua Filter

**Date:** 2026-03-19
**Status:** Approved

## Problem

md2docx depends on Python 3 and python-docx solely to fix table borders in generated DOCX files. This adds two dependencies (Python, python-docx) for a single post-processing step that runs after Pandoc. Pandoc ships with Lua filter support natively, so this dependency can be eliminated.

## Solution

Replace `fix_tables.py` with a Pandoc Lua filter (`table-borders.lua`) that applies the "Table Grid" Word style to all tables during conversion. Customize the "Table Grid" style inside `reference.docx` to use `#CCCCCC` borders at 0.5pt, matching the current Python output.

## Approach

**Chosen:** Lua filter with `custom-style` attribute + customized `reference.docx`

**Rejected alternatives:**

- Raw OpenXML injection via Lua — full XML control but complex, fragile, hard to maintain
- Per-cell AST attributes — Pandoc's DOCX writer doesn't support this reliably

## Changes

### New files

- `table-borders.lua` — Lua filter that sets `custom-style = "Table Grid"` on every `Table` element

### Modified files

- `reference.docx` — "Table Grid" style customized to use `#CCCCCC` single borders, 0.5pt
- `md2docx.sh` — Add `--lua-filter` to DOCX pandoc call; remove Python post-processing step and dependency checks
- `Makefile` — Remove python3/python-docx from `check` target; remove `fix_tables.py` from `install`/`uninstall`
- `README.md` — Remove Python from requirements; update architecture diagram and file structure
- `CLAUDE.md` — Remove Python references; update architecture and dependencies
- `AGENTS.md` — Remove `fix_tables.py` references
- `.github/copilot-instructions.md` — Remove Python references

### Deleted files

- `fix_tables.py` — Replaced by `table-borders.lua`

## Dependencies

**Before:** Pandoc, Python 3, python-docx, LaTeX (optional)
**After:** Pandoc, LaTeX (optional)

## Risks

- If a user replaces `reference.docx` without carrying over the customized "Table Grid" style, tables will get default black borders instead of `#CCCCCC`. Mitigated by documenting this in CLAUDE.md.

## Testing

- Convert `examples/sample.md` to DOCX and verify table borders render as light gray single lines in Word.
