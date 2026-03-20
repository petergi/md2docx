# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

md2docx is a Bash CLI tool that converts Markdown files to Word (DOCX) or PDF documents using Pandoc, with a Lua filter to guarantee table borders.

## Architecture

Two-layer pipeline with separated concerns:

1. **`md2docx.sh`** — Entry point. Parses CLI args, loads `.md2docxrc` config (global then project-level), validates dependencies, invokes Pandoc with a Lua filter for table borders.
2. **`reference.docx`** — Pandoc reference doc controlling Word typography, layout, and table styling. Contains a customized "Table Grid" style with `#CCCCCC` borders. Edit this binary file in Word to change document styling.
3. **`table-borders.lua`** — Pandoc Lua filter that applies the "Table Grid" style to all tables during DOCX conversion. The actual border appearance is defined in `reference.docx`.

## Dependencies

- **Pandoc** (v2+) — document conversion engine (script auto-detects highlight flag for v2 vs v3)
- **LaTeX** (optional) — required only for PDF output (`--pdf` flag)

## Commands

```sh
# Validate all dependencies are installed
make check

# Convert example file
make example

# Basic DOCX conversion
./md2docx.sh input.md

# PDF output
./md2docx.sh --pdf input.md

# With table of contents and section numbering
./md2docx.sh --toc --number input.md

# Change syntax highlighting theme (default: tango)
./md2docx.sh --highlight zenburn input.md

# Verbose mode
./md2docx.sh -v input.md
```

## Config

Supports `.md2docxrc` config file. Loaded in order (later overrides earlier):

1. `$HOME/.md2docxrc` (global)
2. `.md2docxrc` (project-level, in CWD)
3. CLI flags (highest priority)

Key=value format:

```ini
output=docx
highlight=tango
toc=true
number=true
verbose=true
```

See `examples/` for sample config presets.

## Key Details

- The script resolves `reference.docx` and `table-borders.lua` relative to its own location via `SCRIPT_DIR`, so it works correctly when installed globally (e.g., in `~/bin/`).
- `--docx` and `--pdf` are mutually exclusive CLI flags.
- Table border styling (`#CCCCCC`) is defined in the "Table Grid" style inside `reference.docx`. If you replace `reference.docx`, ensure the Table Grid style carries over or tables will get default black borders.
- Output files are written next to the input file, not to CWD.
- Pandoc version is auto-detected: v3+ uses `--syntax-highlighting`, v2 uses `--highlight-style`.

## Code Conventions

- Shell scripts use `set -e` and `bash` (not `sh`).
- Keep the tool minimal — Pandoc is the only required dependency.
