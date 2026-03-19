# Copilot Instructions

## Project

md2docx is a Bash CLI tool that converts Markdown to DOCX/PDF using Pandoc with Python post-processing for table borders.

## Stack

- **Shell:** Bash (`md2docx.sh`) — CLI entry point, arg parsing, config loading, orchestration
- **Python:** `fix_tables.py` — DOCX post-processing via `python-docx`
- **Pandoc:** Document conversion engine with `reference.docx` for styling

## Architecture

Three layers with separated concerns:

1. `md2docx.sh` — orchestration (args, config, dependency checks, invokes Pandoc + Python)
2. `reference.docx` — Word template controlling fonts, headings, layout
3. `fix_tables.py` — injects cell-level borders into generated DOCX (Pandoc doesn't do this reliably)

## Conventions

- Shell scripts use `set -e` and target `bash` (not `sh`)
- Python scripts are standalone — no venv, no package structure
- Config precedence: `$HOME/.md2docxrc` < `.md2docxrc` (CWD) < CLI flags
- Output files are written next to the input file, not CWD
- The script auto-detects Pandoc v2 vs v3 for the highlight flag

## When modifying

- Keep dependencies minimal (Pandoc + python-docx only)
- Preserve the three-layer separation
- Update example configs in `examples/` if adding new config keys
- Test with `make check` for dependency validation and `make example` for a conversion run
