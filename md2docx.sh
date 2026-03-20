#!/bin/bash

set -e

# -------------------------
# Defaults
# -------------------------

VERBOSE=0
HIGHLIGHT_STYLE="tango"
TOC=0
NUMBER_SECTIONS=0

OUTPUT_MODE="docx"  # default

# -------------------------
# Load config (layered)
# -------------------------

load_config() {
    local file="$1"
    
    [ ! -f "$file" ] && return
    
    while IFS='=' read -r key value; do
        [[ "$key" =~ ^#.*$ || -z "$key" ]] && continue
        
        case "$key" in
            output)
                OUTPUT_MODE="$value"
            ;;
            highlight)
                HIGHLIGHT_STYLE="$value"
            ;;
            toc)
                [[ "$value" == "true" ]] && TOC=1 || TOC=0
            ;;
            number)
                [[ "$value" == "true" ]] && NUMBER_SECTIONS=1 || NUMBER_SECTIONS=0
            ;;
            verbose)
                [[ "$value" == "true" ]] && VERBOSE=1 || VERBOSE=0
            ;;
        esac
    done < "$file"
}

# Load global first
load_config "$HOME/.md2docxrc"

# Then project-level (overrides global)
load_config ".md2docxrc"

# -------------------------
# Parse args
# -------------------------

while [[ "$1" == -* ]]; do
    case "$1" in
        -v|--verbose)
            VERBOSE=1
        ;;
        --highlight)
            shift
            if [ -z "$1" ] || [[ "$1" == -* ]]; then
                echo "❌ --highlight requires a style name"
                exit 1
            fi
            HIGHLIGHT_STYLE="$1"
        ;;
        --toc)
            TOC=1
        ;;
        --number|--number-sections)
            NUMBER_SECTIONS=1
        ;;
        --docx)
            if [ "$OUTPUT_MODE_SET" = "1" ] && [ "$OUTPUT_MODE" != "docx" ]; then
                echo "❌ Cannot use --docx and --pdf together"
                exit 1
            fi
            OUTPUT_MODE="docx"
            OUTPUT_MODE_SET=1
        ;;
        --pdf)
            if [ "$OUTPUT_MODE_SET" = "1" ] && [ "$OUTPUT_MODE" != "pdf" ]; then
                echo "❌ Cannot use --docx and --pdf together"
                exit 1
            fi
            OUTPUT_MODE="pdf"
            OUTPUT_MODE_SET=1
        ;;
        *)
            echo "Unknown option: $1"
            exit 1
        ;;
    esac
    shift
done

INPUT="$1"

# -------------------------
# Validation
# -------------------------

if [ -z "$INPUT" ]; then
    echo "Usage: md2docx [--docx|--pdf] [-v] [--highlight style] [--toc] [--number] <file.md>"
    exit 1
fi

if [ ! -f "$INPUT" ]; then
    echo "Error: File not found: $INPUT"
    exit 1
fi

INPUT_DIR=$(dirname "$INPUT")
BASENAME=$(basename "$INPUT" .md)
OUTPUT_DOCX="${INPUT_DIR}/${BASENAME}.docx"
OUTPUT_PDF="${INPUT_DIR}/${BASENAME}.pdf"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

REFERENCE_DOC="$SCRIPT_DIR/reference.docx"

# -------------------------
# Table border post-processing
# -------------------------

BORDER_XML='<w:tcBorders><w:top w:val="single" w:sz="6" w:space="0" w:color="CCCCCC"/><w:left w:val="single" w:sz="6" w:space="0" w:color="CCCCCC"/><w:bottom w:val="single" w:sz="6" w:space="0" w:color="CCCCCC"/><w:right w:val="single" w:sz="6" w:space="0" w:color="CCCCCC"/></w:tcBorders>'

fix_table_borders() {
    local docx="$1"
    local tmpdir
    tmpdir=$(mktemp -d)

    unzip -q -o "$docx" -d "$tmpdir"
    # Handle both self-closing <w:tcPr /> and open/close <w:tcPr>...</w:tcPr>
    sed -i '' "s|<w:tcPr />|<w:tcPr>${BORDER_XML}</w:tcPr>|g; s|</w:tcPr>|${BORDER_XML}</w:tcPr>|g" "$tmpdir/word/document.xml"
    (cd "$tmpdir" && zip -q -r - .) > "$docx"

    rm -rf "$tmpdir"
}

# -------------------------
# Dependency checks
# -------------------------

command -v pandoc >/dev/null || {
    echo "❌ Pandoc is not installed"
    exit 1
}

PANDOC_VERSION=$(pandoc --version | head -1 | grep -oE '[0-9]+' | head -1)
if [ "$PANDOC_VERSION" -ge 3 ] 2>/dev/null; then
    HIGHLIGHT_FLAG="--syntax-highlighting"
else
    HIGHLIGHT_FLAG="--highlight-style"
fi


# -------------------------
# Verbose logging
# -------------------------

log() {
    if [ "$VERBOSE" -eq 1 ]; then
        echo "$1"
    fi
}

log "Input: $INPUT"
log "Highlighting: $HIGHLIGHT_STYLE"
log "TOC: $TOC"
log "Number sections: $NUMBER_SECTIONS"
log "Output mode: $OUTPUT_MODE"
[ -f "$HOME/.md2docxrc" ] && log "Using global config: $HOME/.md2docxrc"
[ -f ".md2docxrc" ] && log "Using project config: .md2docxrc"

# -------------------------
# Build optional args
# -------------------------

PANDOC_OPTS=()

if [ "$TOC" -eq 1 ]; then
    PANDOC_OPTS+=(--toc)
fi

if [ "$NUMBER_SECTIONS" -eq 1 ]; then
    PANDOC_OPTS+=(--number-sections)
fi

# -------------------------
# DOCX
# -------------------------

if [ "$OUTPUT_MODE" = "docx" ]; then
    echo "  Generating DOCX..."
    
    pandoc "$INPUT" \
    -o "$OUTPUT_DOCX" \
    --from=markdown \
    --reference-doc="$REFERENCE_DOC" \
    "$HIGHLIGHT_FLAG=$HIGHLIGHT_STYLE" \
    --standalone \
    --columns=100 \
    "${PANDOC_OPTS[@]}"

    log "Fixing table borders..."
    fix_table_borders "$OUTPUT_DOCX"

    echo "   Done"
    echo "   DOCX: $OUTPUT_DOCX"
fi

# -------------------------
# PDF
# -------------------------

if [ "$OUTPUT_MODE" = "pdf" ]; then
    echo " Generating PDF..."
    
    pandoc "$INPUT" \
    -o "$OUTPUT_PDF" \
    --from=markdown \
    --standalone \
    "$HIGHLIGHT_FLAG=$HIGHLIGHT_STYLE" \
    "${PANDOC_OPTS[@]}"
    
    echo "  Done"
    echo "   PDF: $OUTPUT_PDF"
fi