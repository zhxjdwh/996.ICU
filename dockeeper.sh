#!/usr/bin/env bash
# DocKeeper - Documentation enforcement tool
# Validates that project documentation is complete and up-to-date
#
# Usage:
#   bash dockeeper.sh check       - Validate all documentation
#   bash dockeeper.sh init        - Initialize documentation templates
#   bash dockeeper.sh status      - Show documentation status summary
#   bash dockeeper.sh install     - Install git pre-commit hook

set -euo pipefail

DOCS_DIR="docs"
REQUIRED_DOCS=("REQUIREMENTS.md" "DESIGN.md" "IMPLEMENTATION.md")

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
ERRORS=0
WARNINGS=0

error() {
    echo -e "${RED}ERROR:${NC} $1"
    ERRORS=$((ERRORS + 1))
}

warn() {
    echo -e "${YELLOW}WARNING:${NC} $1"
    WARNINGS=$((WARNINGS + 1))
}

ok() {
    echo -e "${GREEN}OK:${NC} $1"
}

info() {
    echo -e "INFO: $1"
}

# ============================================================
# CHECK command - Validate documentation
# ============================================================
cmd_check() {
    echo "========================================="
    echo "  DocKeeper - Documentation Validation"
    echo "========================================="
    echo ""

    # 1. Check required files exist
    echo "--- Checking required files ---"
    for doc in "${REQUIRED_DOCS[@]}"; do
        filepath="$DOCS_DIR/$doc"
        if [ ! -f "$filepath" ]; then
            error "Missing required file: $filepath"
        else
            ok "Found $filepath"
        fi
    done
    echo ""

    # 2. Check each doc for required sections
    echo "--- Checking document structure ---"

    if [ -f "$DOCS_DIR/REQUIREMENTS.md" ]; then
        check_sections "REQUIREMENTS.md" \
            "Project Overview" \
            "Functional Requirements" \
            "Non-Functional Requirements" \
            "Change Log"
    fi

    if [ -f "$DOCS_DIR/DESIGN.md" ]; then
        check_sections "DESIGN.md" \
            "Architecture Overview" \
            "Component Design" \
            "Data Design" \
            "Key Design Decisions" \
            "Change Log"
    fi

    if [ -f "$DOCS_DIR/IMPLEMENTATION.md" ]; then
        check_sections "IMPLEMENTATION.md" \
            "Project Structure" \
            "Technology Stack" \
            "Module Implementation Details" \
            "Configuration" \
            "Build & Deployment" \
            "Change Log"
    fi
    echo ""

    # 3. Check for placeholder content
    echo "--- Checking for placeholder content ---"
    for doc in "${REQUIRED_DOCS[@]}"; do
        filepath="$DOCS_DIR/$doc"
        if [ -f "$filepath" ]; then
            check_placeholders "$filepath"
        fi
    done
    echo ""

    # 4. Check last-updated dates
    echo "--- Checking update dates ---"
    for doc in "${REQUIRED_DOCS[@]}"; do
        filepath="$DOCS_DIR/$doc"
        if [ -f "$filepath" ]; then
            check_update_date "$filepath"
        fi
    done
    echo ""

    # 5. Check for unique requirement/decision IDs
    echo "--- Checking ID uniqueness ---"
    check_id_uniqueness
    echo ""

    # Summary
    echo "========================================="
    echo "  Summary"
    echo "========================================="
    echo -e "  Errors:   ${RED}$ERRORS${NC}"
    echo -e "  Warnings: ${YELLOW}$WARNINGS${NC}"
    echo ""

    if [ $ERRORS -gt 0 ]; then
        echo -e "${RED}Documentation validation FAILED${NC}"
        return 1
    elif [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}Documentation validation PASSED with warnings${NC}"
        return 0
    else
        echo -e "${GREEN}Documentation validation PASSED${NC}"
        return 0
    fi
}

check_sections() {
    local doc="$1"
    shift
    local filepath="$DOCS_DIR/$doc"

    for section in "$@"; do
        if grep -qi "$section" "$filepath"; then
            ok "$doc has section: $section"
        else
            warn "$doc missing section: $section"
        fi
    done
}

check_placeholders() {
    local filepath="$1"
    local filename
    filename=$(basename "$filepath")

    # Check for common placeholder patterns
    local placeholder_count=0
    placeholder_count=$(grep -cE '\[Project Name\]|\[Author\]|\[Name\]|\[e\.g\.,|\[description\]|\[version\]|\[purpose\]|\[path\]' "$filepath" 2>/dev/null || echo "0")

    if [ "$placeholder_count" -gt 5 ]; then
        warn "$filename contains $placeholder_count placeholder entries - please fill in project-specific content"
    elif [ "$placeholder_count" -gt 0 ]; then
        info "$filename has $placeholder_count placeholder(s) remaining"
    else
        ok "$filename has no placeholder content"
    fi
}

check_update_date() {
    local filepath="$1"
    local filename
    filename=$(basename "$filepath")

    if grep -q "Last updated:.*YYYY-MM-DD" "$filepath"; then
        warn "$filename has never been updated (date is still YYYY-MM-DD)"
    elif grep -q "Last updated:" "$filepath"; then
        local date_str
        date_str=$(grep "Last updated:" "$filepath" | head -1 | sed 's/.*Last updated: \([0-9-]*\).*/\1/')
        if [ -n "$date_str" ] && [ "$date_str" != "YYYY-MM-DD" ]; then
            ok "$filename last updated: $date_str"
        fi
    else
        warn "$filename missing 'Last updated' header"
    fi
}

check_id_uniqueness() {
    if [ ! -f "$DOCS_DIR/REQUIREMENTS.md" ]; then
        return
    fi

    # Check FR IDs
    local fr_ids
    fr_ids=$(grep -oP '(?<![N])FR-[0-9]+' "$DOCS_DIR/REQUIREMENTS.md" 2>/dev/null | sort || true)
    local fr_dupes
    fr_dupes=$(echo "$fr_ids" | uniq -d)
    if [ -n "$fr_dupes" ]; then
        error "Duplicate functional requirement IDs found: $fr_dupes"
    else
        ok "All FR-xxx IDs are unique"
    fi

    # Check NFR IDs
    local nfr_ids
    nfr_ids=$(grep -oE 'NFR-[0-9]+' "$DOCS_DIR/REQUIREMENTS.md" 2>/dev/null | sort || true)
    local nfr_dupes
    nfr_dupes=$(echo "$nfr_ids" | uniq -d)
    if [ -n "$nfr_dupes" ]; then
        error "Duplicate non-functional requirement IDs found: $nfr_dupes"
    else
        ok "All NFR-xxx IDs are unique"
    fi

    # Check DD IDs in DESIGN.md
    if [ -f "$DOCS_DIR/DESIGN.md" ]; then
        local dd_ids
        dd_ids=$(grep -oE 'DD-[0-9]+' "$DOCS_DIR/DESIGN.md" 2>/dev/null | sort || true)
        local dd_dupes
        dd_dupes=$(echo "$dd_ids" | uniq -d)
        if [ -n "$dd_dupes" ]; then
            error "Duplicate design decision IDs found: $dd_dupes"
        else
            ok "All DD-xxx IDs are unique"
        fi
    fi
}

# ============================================================
# INIT command - Initialize documentation templates
# ============================================================
cmd_init() {
    echo "Initializing DocKeeper documentation..."

    if [ -d "$DOCS_DIR" ]; then
        echo "docs/ directory already exists."
        for doc in "${REQUIRED_DOCS[@]}"; do
            if [ -f "$DOCS_DIR/$doc" ]; then
                echo "  Skipping $doc (already exists)"
            else
                echo "  Would create $doc - but template source not available in this mode"
            fi
        done
    else
        echo "Creating docs/ directory and templates..."
        mkdir -p "$DOCS_DIR"
        echo "Please copy the template files from the DocKeeper repository into docs/"
    fi

    echo ""
    echo "Next steps:"
    echo "  1. Fill in project-specific content in each doc"
    echo "  2. Run 'bash dockeeper.sh check' to validate"
    echo "  3. Run 'bash dockeeper.sh install' to set up git hooks"
}

# ============================================================
# STATUS command - Show documentation summary
# ============================================================
cmd_status() {
    echo "========================================="
    echo "  DocKeeper - Documentation Status"
    echo "========================================="
    echo ""

    for doc in "${REQUIRED_DOCS[@]}"; do
        filepath="$DOCS_DIR/$doc"
        if [ -f "$filepath" ]; then
            local lines words
            lines=$(wc -l < "$filepath")
            words=$(wc -w < "$filepath")
            local last_updated
            last_updated=$(grep "Last updated:" "$filepath" | head -1 | sed 's/.*Last updated: //' | sed 's/ |.*//')

            echo "  $doc"
            echo "    Lines: $lines | Words: $words"
            echo "    Last updated: ${last_updated:-unknown}"
            echo ""
        else
            echo "  $doc"
            echo "    Status: MISSING"
            echo ""
        fi
    done

    # Show git stats for docs
    if git rev-parse --is-inside-work-tree &>/dev/null; then
        echo "--- Recent documentation changes ---"
        git log --oneline -10 -- docs/ 2>/dev/null || echo "  No git history for docs/"
    fi
}

# ============================================================
# INSTALL command - Install git pre-commit hook
# ============================================================
cmd_install() {
    local hook_dir=".git/hooks"
    local hook_file="$hook_dir/pre-commit"

    if [ ! -d "$hook_dir" ]; then
        error "Not a git repository (no .git/hooks directory found)"
        return 1
    fi

    # Check if hook already exists
    if [ -f "$hook_file" ]; then
        if grep -q "DocKeeper" "$hook_file"; then
            echo "DocKeeper pre-commit hook is already installed."
            return 0
        fi
        echo "Existing pre-commit hook found. Appending DocKeeper check..."
        echo "" >> "$hook_file"
    else
        echo "Creating pre-commit hook..."
        echo "#!/usr/bin/env bash" > "$hook_file"
        chmod +x "$hook_file"
    fi

    cat >> "$hook_file" << 'HOOK_EOF'

# ---- DocKeeper Pre-Commit Check ----
# Check if source code files are being committed without doc updates

# Get staged files
STAGED_FILES=$(git diff --cached --name-only)

# Check if any non-doc code files are staged
CODE_CHANGED=0
for file in $STAGED_FILES; do
    case "$file" in
        docs/*|*.md|.github/*|.opencode/*|.roo/*|dockeeper.sh|.gitignore)
            continue
            ;;
        *)
            CODE_CHANGED=1
            break
            ;;
    esac
done

if [ $CODE_CHANGED -eq 1 ]; then
    # Check if any documentation files are also staged
    DOCS_CHANGED=0
    for file in $STAGED_FILES; do
        case "$file" in
            docs/REQUIREMENTS.md|docs/DESIGN.md|docs/IMPLEMENTATION.md)
                DOCS_CHANGED=1
                break
                ;;
        esac
    done

    if [ $DOCS_CHANGED -eq 0 ]; then
        echo ""
        echo "========================================="
        echo "  DocKeeper Warning"
        echo "========================================="
        echo ""
        echo "  You are committing code changes without updating documentation."
        echo "  Please consider updating:"
        echo "    - docs/REQUIREMENTS.md  (if requirements changed)"
        echo "    - docs/DESIGN.md        (if design changed)"
        echo "    - docs/IMPLEMENTATION.md (if implementation details changed)"
        echo ""
        echo "  To skip this check: git commit --no-verify"
        echo "  To validate docs:   bash dockeeper.sh check"
        echo ""
        # Warning only - don't block the commit
        # To make it blocking, uncomment the next line:
        # exit 1
    fi
fi
# ---- End DocKeeper ----
HOOK_EOF

    echo "DocKeeper pre-commit hook installed successfully."
    echo ""
    echo "The hook will warn when code changes are committed without doc updates."
    echo "To make it blocking, edit .git/hooks/pre-commit and uncomment 'exit 1'."
}

# ============================================================
# Main entry point
# ============================================================
case "${1:-help}" in
    check)
        cmd_check
        ;;
    init)
        cmd_init
        ;;
    status)
        cmd_status
        ;;
    install)
        cmd_install
        ;;
    help|--help|-h)
        echo "DocKeeper - Documentation enforcement tool"
        echo ""
        echo "Usage: bash dockeeper.sh <command>"
        echo ""
        echo "Commands:"
        echo "  check    Validate all documentation files"
        echo "  init     Initialize documentation templates"
        echo "  status   Show documentation status summary"
        echo "  install  Install git pre-commit hook"
        echo "  help     Show this help message"
        ;;
    *)
        echo "Unknown command: $1"
        echo "Run 'bash dockeeper.sh help' for usage information."
        exit 1
        ;;
esac
