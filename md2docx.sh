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
FIX_SCRIPT="$SCRIPT_DIR/fix_tables.py"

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

command -v python3 >/dev/null || {
    echo "❌ Python3 is not installed"
    exit 1
}

python3 -c "import docx" >/dev/null 2>&1 || {
    echo "❌ python-docx not installed. Run: python3 -m pip install python-docx"
    exit 1
}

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
    
    echo " Fixing table borders..."
    python3 "$FIX_SCRIPT" "$OUTPUT_DOCX"
    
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