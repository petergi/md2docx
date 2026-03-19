.DEFAULT_GOAL := help

SCRIPT := ./md2docx.sh
SAMPLE := examples/sample.md

## help: Display this help message
help:
	@echo "md2docx - Markdown to DOCX/PDF converter"
	@echo ""
	@grep -E '^## [a-zA-Z_-]+:' $(MAKEFILE_LIST) \
		| awk '{target=substr($$2,1,length($$2)-1); $$1=$$2=""; sub(/^[[:space:]]+/,""); printf "  \033[36m%-20s\033[0m %s\n", target, $$0}'
	@echo ""

## check: Validate that all required dependencies are installed
check:
	@echo "Checking dependencies..."
	@command -v pandoc >/dev/null && echo "  pandoc: $$(pandoc --version | head -1)" || (echo "  pandoc: MISSING" && exit 1)
	@command -v python3 >/dev/null && echo "  python3: $$(python3 --version)" || (echo "  python3: MISSING" && exit 1)
	@python3 -c "import docx" 2>/dev/null && echo "  python-docx: OK" || (echo "  python-docx: MISSING (run: python3 -m pip install python-docx)" && exit 1)
	@echo "All dependencies OK."

## example: Convert the sample markdown to DOCX
example: check
	$(SCRIPT) $(SAMPLE)

## example-pdf: Convert the sample markdown to PDF
example-pdf: check
	$(SCRIPT) --pdf $(SAMPLE)

## install: Install md2docx to ~/bin
install:
	@mkdir -p $(HOME)/bin
	@cp $(SCRIPT) $(HOME)/bin/md2docx
	@cp fix_tables.py $(HOME)/bin/fix_tables.py
	@cp reference.docx $(HOME)/bin/reference.docx
	@chmod +x $(HOME)/bin/md2docx
	@echo "Installed to ~/bin/md2docx"
	@echo "Ensure ~/bin is in your PATH."

## uninstall: Remove md2docx from ~/bin
uninstall:
	@rm -f $(HOME)/bin/md2docx $(HOME)/bin/fix_tables.py $(HOME)/bin/reference.docx
	@echo "Uninstalled md2docx from ~/bin"

## lint: Run shellcheck on md2docx.sh (if installed)
lint:
	@command -v shellcheck >/dev/null && shellcheck $(SCRIPT) || echo "shellcheck not installed (brew install shellcheck)"

## clean: Remove generated output files
clean:
	@find . -name '*.docx' ! -name 'reference.docx' -delete
	@find . -name '*.pdf' -delete
	@echo "Cleaned generated files."

.PHONY: help check example example-pdf install uninstall lint clean
