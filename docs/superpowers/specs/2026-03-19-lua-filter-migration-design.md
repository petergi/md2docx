# Replace Python Post-Processor with Pandoc Lua Filter

**Date:** 2026-03-19
**Status:** Approved

## Problem

md2docx depends on Python 3 and python-docx solely to fix table borders in generated DOCX files. This adds two dependencies (Python, python-docx) for a single post-processing step that runs after Pandoc. Pandoc ships with Lua filter support natively (since v2.0), so this dependency can be eliminated.

## Solution

Replace `fix_tables.py` with a Pandoc Lua filter (`table-borders.lua`) that applies the "Table Grid" Word style to all tables during conversion. Customize the "Table Grid" style inside `reference.docx` to use `#CCCCCC` single borders, matching the current Python output.

Note: The current Python script sets `w:sz="6"` which is 6 eighth-points = 0.75pt in OOXML. The `reference.docx` Table Grid style should be configured to match this weight visually.

## Approach

**Chosen:** Lua filter with `custom-style` attribute + customized `reference.docx`

**Rejected alternatives:**

- Raw OpenXML injection via Lua — full XML control but complex, fragile, hard to maintain
- Per-cell AST attributes — Pandoc's DOCX writer doesn't support this reliably

## Changes

### New files

- `table-borders.lua` — Lua filter that sets `custom-style = "Table Grid"` on every `Table` element

### Modified files

- `reference.docx` — "Table Grid" style customized to use `#CCCCCC` single borders, ~0.75pt weight
- `md2docx.sh` — Three changes:
  1. Add `--lua-filter="$SCRIPT_DIR/table-borders.lua"` to the DOCX pandoc call (uses `$SCRIPT_DIR` for global install compatibility)
  2. Remove `FIX_SCRIPT` variable and the `python3 "$FIX_SCRIPT" "$OUTPUT_DOCX"` call with its surrounding echo lines
  3. Remove the `python3` and `python-docx` dependency checks
- `Makefile` — Remove python3/python-docx from `check` target. Replace `fix_tables.py` with `table-borders.lua` in `install`/`uninstall` targets.
- `README.md` — Remove Python from requirements; update architecture diagram, file structure, and customization section
- `CLAUDE.md` — Update architecture (two-layer: shell + Lua filter instead of three-layer with Python). Remove Python from dependencies. Update "Key Details" bullet about table borders to reference `reference.docx` style instead of `fix_tables.py` hardcoded values.
- `AGENTS.md` — Update Maintainer Agent boundary from "shell (orchestration), reference.docx (styling), Python (post-processing)" to "shell (orchestration), reference.docx (styling), Lua filter (table borders)". Replace "Update `fix_tables.py`" instruction with `table-borders.lua` equivalent.
- `.github/copilot-instructions.md` — Replace Python stack reference with Lua filter. Update architecture section.

### Deleted files

- `fix_tables.py` — Replaced by `table-borders.lua`

## Dependencies

**Before:** Pandoc, Python 3, python-docx, LaTeX (optional)
**After:** Pandoc (v2.0+), LaTeX (optional)

## Risks

- If a user replaces `reference.docx` without carrying over the customized "Table Grid" style, tables will get default black borders instead of `#CCCCCC`. Mitigated by documenting this in CLAUDE.md.
- Pandoc versions older than 2.0 do not support `--lua-filter`. The script does not currently guard against this. Acceptable risk since Pandoc 2.0 was released in 2017.

## Testing

- Convert `examples/sample.md` to DOCX and verify table borders render as light gray single lines in Word.
- Test global install path (`make install` then `md2docx examples/sample.md`) to confirm `$SCRIPT_DIR` resolution works for the Lua filter.
