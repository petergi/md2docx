# Copilot Instructions

## Project

md2docx is a Bash CLI tool that converts Markdown to DOCX/PDF using Pandoc with shell post-processing for guaranteed table borders.

## Stack

- **Shell:** Bash (`md2docx.sh`) — CLI entry point, arg parsing, config loading, orchestration, table border injection
- **Pandoc:** Document conversion engine with `reference.docx` for styling

## Architecture

1. `md2docx.sh` — orchestration (args, config, dependency checks, invokes Pandoc, post-processes DOCX to inject cell-level borders via unzip/sed/zip)
2. `reference.docx` — Word template controlling fonts, headings, layout

## Conventions

- Shell scripts use `set -e` and target `bash` (not `sh`)
- Config precedence: `$HOME/.md2docxrc` < `.md2docxrc` (CWD) < CLI flags
- Output files are written next to the input file, not CWD
- The script auto-detects Pandoc v2 vs v3 for the highlight flag

## When modifying

- Pandoc is the only required dependency — keep it that way
- Preserve the separation: shell (orchestration + post-processing), reference.docx (styling)
- Update example configs in `examples/` if adding new config keys
- Test with `make check` for dependency validation and `make example` for a conversion run
- Table borders are injected via `BORDER_XML` constant in `md2docx.sh` — edit there to change color/weight
