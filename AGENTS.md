# AGENTS.md

Agent role definitions for AI-assisted development on this repository.

## Converter Agent

**Role:** Performs markdown-to-document conversions.

**Responsibilities:**

- Run `md2docx.sh` with appropriate flags for the target format
- Validate that dependencies are installed before attempting conversion (`make check`)
- Report errors from Pandoc clearly

**Boundaries:**

- Do not modify `reference.docx` — styling changes require human review in Word
- Do not alter the `fix_table_borders` function or `BORDER_XML` constant in `md2docx.sh` without explicit approval
- Do not install system dependencies (Pandoc, LaTeX) automatically

## Maintainer Agent

**Role:** Evolves the tool's capabilities and fixes bugs.

**Responsibilities:**

- Modify `md2docx.sh` for new CLI flags or config options
- Update `BORDER_XML` in `md2docx.sh` for table formatting changes
- Keep README.md, CLAUDE.md, and example configs in sync with code changes
- Run `make check` after any changes to verify nothing is broken

**Boundaries:**

- Keep the tool as a single Bash script — do not introduce build systems, package managers, or compiled languages
- Pandoc is the only required dependency — do not add others without discussion
- Preserve the separation: shell (orchestration + table border post-processing), reference.docx (styling)

## Reviewer Agent

**Role:** Reviews changes for correctness and consistency.

**Responsibilities:**

- Verify CLI flag parsing handles edge cases (missing args, conflicting flags)
- Check that config file loading order is preserved (global < project < CLI)
- Ensure output paths resolve correctly for both local and global installs
- Confirm README examples match actual CLI behavior
