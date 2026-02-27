# DocKeeper - Living Documentation for AI-Collaborative Projects

## The Problem

Long-running projects with many collaborators (both human and AI) accumulate thousands of changes over time. When a new team member or AI agent joins, they face:

- No clear picture of what the project does (requirements)
- No understanding of why things were designed a certain way (design decisions)
- No guide to how things are built and run (implementation details)

The result: duplicated effort, broken assumptions, and slow onboarding.

## The Solution

DocKeeper enforces **three living documents** that must be updated with every code change:

| Document | Purpose | Answers |
|----------|---------|---------|
| [`docs/REQUIREMENTS.md`](docs/REQUIREMENTS.md) | Requirements specification | What does this project do and why? |
| [`docs/DESIGN.md`](docs/DESIGN.md) | Architecture and design | How is it designed and why those choices? |
| [`docs/IMPLEMENTATION.md`](docs/IMPLEMENTATION.md) | Implementation guide | How is it built, configured, and run? |

These three documents together give any new contributor (human or AI) a complete understanding of the project.

## How It Works

DocKeeper operates at multiple layers:

### 1. AI Agent Rules (Automatic Enforcement)

Rules files tell AI coding assistants to read and update docs with every change:

- **OpenCode**: `.opencode/rules/dockeeper.md` - Rules for [OpenCode](https://github.com/opencode-ai/opencode) agents
- **Roo Code**: `.roo/rules/dockeeper.md` - Rules for [Roo Code](https://github.com/RooVetGit/Roo-Code) agents

These rules instruct AI agents to:
1. Read all three docs before making changes (to understand context)
2. Update relevant docs after making changes
3. Maintain change logs and update dates
4. Validate documentation completeness

### 2. Git Pre-Commit Hook (Developer Warning)

A git hook warns developers when they commit code changes without updating documentation:

```bash
# Install the hook
bash dockeeper.sh install
```

### 3. CI/CD Check (Pull Request Gate)

A GitHub Actions workflow template is provided at [`docs/ci-doc-check.yml.template`](docs/ci-doc-check.yml.template). Copy it to enable CI validation:

```bash
mkdir -p .github/workflows
cp docs/ci-doc-check.yml.template .github/workflows/doc-check.yml
```

The workflow:
- Checks that all three doc files exist
- Warns if code changes lack documentation updates
- Validates document structure and completeness

### 4. CLI Validation Tool

A bash script for manual validation:

```bash
# Validate all documentation
bash dockeeper.sh check

# Show documentation status
bash dockeeper.sh status

# Initialize templates (for new projects)
bash dockeeper.sh init

# Install git hooks
bash dockeeper.sh install
```

## Quick Start

### For a New Project

```bash
# 1. Copy DocKeeper files to your project
cp -r docs/ your-project/docs/
cp dockeeper.sh your-project/
cp -r .opencode/ your-project/.opencode/
cp -r .roo/ your-project/.roo/
cp -r .github/workflows/doc-check.yml your-project/.github/workflows/

# 2. Fill in the documentation templates
# Edit docs/REQUIREMENTS.md, docs/DESIGN.md, docs/IMPLEMENTATION.md

# 3. Install the git hook
cd your-project
bash dockeeper.sh install

# 4. Validate
bash dockeeper.sh check
```

### For an Existing Project

```bash
# 1. Copy the files (same as above)

# 2. Fill in docs based on current project state
# This is a one-time effort - have an AI agent help you by running:
#   "Read the entire codebase and fill in docs/REQUIREMENTS.md, 
#    docs/DESIGN.md, and docs/IMPLEMENTATION.md"

# 3. From now on, every change must update docs
bash dockeeper.sh install
```

## Adapting for Other AI Tools

DocKeeper's rules can be adapted for any AI coding tool that supports custom instructions or rules:

| Tool | Rules Location | Format |
|------|---------------|--------|
| OpenCode | `.opencode/rules/` | Markdown |
| Roo Code | `.roo/rules/` | Markdown |
| Cursor | `.cursor/rules/` | Markdown |
| GitHub Copilot | `.github/copilot-instructions.md` | Markdown |
| Aider | `.aider/conventions.md` | Markdown |
| Cline | `.clinerules` | Markdown |

To add support for another tool, copy the rules from `.opencode/rules/dockeeper.md` and place them in the appropriate location for your tool.

## Document Structure

### REQUIREMENTS.md
- Project overview and vision
- Functional requirements (FR-001, FR-002, ...)
- Non-functional requirements (NFR-001, NFR-002, ...)
- Constraints and dependencies
- Glossary of terms
- Change log

### DESIGN.md
- Architecture overview with diagrams
- Component design (responsibilities, interfaces, dependencies)
- Data design (models, flow, storage)
- API design
- Security design
- Key design decisions (DD-001, DD-002, ...) with rationale
- Change log

### IMPLEMENTATION.md
- Project structure (directory layout)
- Technology stack
- Module implementation details
- Configuration (env vars, config files)
- Build and deployment process
- Testing strategy
- Integration points
- Troubleshooting guide
- Change log

## FAQ

**Q: Won't this slow down development?**
A: The initial setup takes effort, but once established, keeping docs updated with each change is incremental. AI agents do most of the heavy lifting automatically.

**Q: What if the docs get out of sync?**
A: The CI check and pre-commit hook catch this. Run `bash dockeeper.sh check` to validate at any time.

**Q: Can I customize the document templates?**
A: Yes. The templates are starting points. Add, remove, or modify sections to fit your project. Just keep the core structure (requirements, design, implementation) intact.

**Q: How does this help AI agents specifically?**
A: AI agents with large context windows can read all three docs and immediately understand the full project scope. Without these docs, they'd need to read the entire codebase, which is slow and often incomplete.
