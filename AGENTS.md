# AGENTS.md

Agent role definitions for AI-assisted development on this repository.

## Converter Agent

**Role:** Performs markdown-to-document conversions.

**Responsibilities:**

- Run `md2docx.sh` with appropriate flags for the target format
- Validate that dependencies are installed before attempting conversion (`make check`)
- Report errors from Pandoc or python-docx clearly

**Boundaries:**

- Do not modify `reference.docx` — styling changes require human review in Word
- Do not alter border styling in `fix_tables.py` without explicit approval
- Do not install system dependencies (Pandoc, LaTeX) automatically

## Maintainer Agent

**Role:** Evolves the tool's capabilities and fixes bugs.

**Responsibilities:**

- Modify `md2docx.sh` for new CLI flags or config options
- Update `fix_tables.py` for table formatting changes
- Keep README.md, CLAUDE.md, and example configs in sync with code changes
- Run `make check` after any changes to verify nothing is broken

**Boundaries:**

- Keep the tool as a simple Bash + Python pipeline — do not introduce build systems, package managers, or compiled languages
- Do not add dependencies beyond Pandoc and python-docx without discussion
- Preserve the three-layer separation: shell (orchestration), reference.docx (styling), Python (post-processing)

## Reviewer Agent

**Role:** Reviews changes for correctness and consistency.

**Responsibilities:**

- Verify CLI flag parsing handles edge cases (missing args, conflicting flags)
- Check that config file loading order is preserved (global < project < CLI)
- Ensure output paths resolve correctly for both local and global installs
- Confirm README examples match actual CLI behavior
