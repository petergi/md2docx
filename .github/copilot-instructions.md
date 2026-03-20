# Copilot Instructions

## Project

md2docx is a Bash CLI tool that converts Markdown to DOCX/PDF using Pandoc with a Lua filter for guaranteed table borders.

## Stack

- **Shell:** Bash (`md2docx.sh`) — CLI entry point, arg parsing, config loading, orchestration
- **Lua:** `table-borders.lua` — Pandoc Lua filter applying "Table Grid" style to tables
- **Pandoc:** Document conversion engine with `reference.docx` for styling

## Architecture

1. `md2docx.sh` — orchestration (args, config, dependency checks, invokes Pandoc with Lua filter)
2. `reference.docx` — Word template controlling fonts, headings, layout, and table border styling (customized "Table Grid" style with `#CCCCCC` borders)
3. `table-borders.lua` — applies the "Table Grid" Word style to all tables during conversion

## Conventions

- Shell scripts use `set -e` and target `bash` (not `sh`)
- Config precedence: `$HOME/.md2docxrc` < `.md2docxrc` (CWD) < CLI flags
- Output files are written next to the input file, not CWD
- The script auto-detects Pandoc v2 vs v3 for the highlight flag

## When modifying

- Pandoc is the only required dependency — keep it that way
- Preserve the separation: shell (orchestration), reference.docx (styling), Lua (table borders)
- Update example configs in `examples/` if adding new config keys
- Test with `make check` for dependency validation and `make example` for a conversion run
- If replacing `reference.docx`, ensure the "Table Grid" style with `#CCCCCC` borders is preserved
