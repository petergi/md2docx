# md2docx

CLI tool to convert Markdown files into clean, professional Word (DOCX) or PDF documents using Pandoc — with proper code formatting and guaranteed table borders.

Why? Because Markdown is great for writing, but Word is still required for delivery. Now you don't have to choose.

## Features

- Markdown to DOCX conversion (high-quality output)
- Markdown to PDF conversion
- Syntax-highlighted code blocks
- Deterministic table borders (via Lua filter)
- Optional Table of Contents (TOC)
- Optional section numbering
- Configurable syntax highlighting themes
- Layered config files (global + project-level)
- Verbose mode for debugging
- Dependency validation

## Architecture

```text
Markdown
   |
Pandoc + reference.docx (styling) + table-borders.lua (table style)
   |
Final DOCX / PDF
```

This tool intentionally separates concerns:

| Layer | Responsibility |
| --- | --- |
| `md2docx.sh` | Orchestration — args, config, dependency checks |
| `reference.docx` | Typography, layout, and table border styling |
| `table-borders.lua` | Applies "Table Grid" style to all tables |

## Requirements

Make sure Pandoc is installed: <https://pandoc.org/installing.html>

```sh
pandoc --version
```

Or just run:

```sh
make check
```

## Installation

### Option 1: Local usage

```sh
chmod +x md2docx.sh
./md2docx.sh sample.md
```

### Option 2: Global install via Make

```sh
make install
```

This copies `md2docx`, `table-borders.lua`, and `reference.docx` to `~/bin/`. Ensure `~/bin` is in your `PATH`:

```sh
export PATH="$HOME/bin:$PATH"
```

Then use anywhere:

```sh
md2docx document.md
```

### Uninstall

```sh
make uninstall
```

## Usage

### Basic (default = DOCX)

```sh
md2docx sample.md
```

### Generate PDF

```sh
md2docx --pdf sample.md
```

### With Table of Contents

```sh
md2docx --toc sample.md
```

### TOC + numbered sections

```sh
md2docx --toc --number sample.md
```

### Change syntax highlighting

```sh
md2docx --highlight zenburn sample.md
```

### Verbose mode

```sh
md2docx -v sample.md
```

### Full example

```sh
md2docx --pdf --toc --number --highlight tango -v sample.md
```

## Configuration

md2docx supports `.md2docxrc` config files, loaded in order:

1. `$HOME/.md2docxrc` (global defaults)
2. `.md2docxrc` in current directory (project overrides)
3. CLI flags (highest priority)

```ini
output=docx
highlight=tango
toc=true
number=true
verbose=true
```

See `examples/` for sample presets (client-facing, engineering, global).

## Syntax Highlighting Styles

Common options:

- `tango` (default, clean and professional)
- `pygments`
- `zenburn`
- `kate`

List all available styles:

```sh
pandoc --list-highlight-styles
```

## Tables

Pandoc does not reliably apply table borders in DOCX output. This tool solves that with a Lua filter that applies a customized "Table Grid" Word style (light gray `#CCCCCC` borders) to all tables during conversion.

## Notes

### Word Table of Contents

The TOC in DOCX is dynamic. After opening the file in Word:

1. Right-click the TOC
2. Click **Update Field**

### PDF Rendering

PDF output depends on your Pandoc setup — may require LaTeX (e.g., `pdflatex`).

## Customization

### Word styling

Edit `reference.docx` in Word to control fonts, headings, and code block appearance.

### Table styling

Edit the "Table Grid" style inside `reference.docx` in Word to change border color, thickness, or other table appearance. The `table-borders.lua` filter applies this style to all tables.

## Project Structure

```text
md2docx/
├── md2docx.sh          # CLI script (entry point)
├── table-borders.lua   # Pandoc Lua filter for table borders
├── reference.docx      # Word style template (includes Table Grid style)
├── Makefile            # Build and workflow targets
├── examples/
│   ├── sample.md               # Example input
│   ├── .md2docxrc-clientfacing  # PDF preset
│   ├── .md2docxrc-engineering   # DOCX preset
│   └── .md2docxrc-global        # Minimal preset
├── CLAUDE.md           # AI agent instructions
├── AGENTS.md           # Agent role definitions
├── README.md
└── LICENSE
```

## License

MIT — see [LICENSE](LICENSE).

## Author

Peter Giannopoulos
