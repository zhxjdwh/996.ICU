# DocKeeper - Documentation Enforcement Rules for Roo Code

## MANDATORY: Keep Living Documentation Updated

You MUST update project documentation with every code change. This rule has the highest priority.

## Documentation Files Location

All managed documentation lives in `docs/`:
- `docs/REQUIREMENTS.md` - What the project does and why
- `docs/DESIGN.md` - How the project is architected  
- `docs/IMPLEMENTATION.md` - How the project is built and run

## Workflow for Every Task

### Before Writing Code
1. Read ALL three documentation files to understand the project
2. Use these docs as your primary source of truth for understanding the codebase
3. Identify which docs will need updates based on the planned changes

### After Writing Code
1. Update the affected documentation files
2. Update the "Last updated" line at the top of each modified doc
3. Add a Change Log entry at the bottom of each modified doc
4. Verify consistency across all three docs

## What to Update

### When adding/changing features:
- REQUIREMENTS.md: Add/update functional requirements (FR-xxx)
- DESIGN.md: Update component design, data flow, API design as needed
- IMPLEMENTATION.md: Update module details, file descriptions

### When changing architecture:
- DESIGN.md: Update architecture diagram, component descriptions, design decisions (DD-xxx)
- IMPLEMENTATION.md: Update project structure, technology stack

### When adding dependencies or config:
- IMPLEMENTATION.md: Update technology stack table, environment variables, configuration files
- REQUIREMENTS.md: Update dependencies table if it's a major external dependency

### When fixing bugs:
- IMPLEMENTATION.md: Add to troubleshooting guide if the bug was non-obvious
- Update any incorrect documentation that may have contributed to the bug

## Quality Checklist

Before completing any task, verify:
- [ ] All three docs accurately reflect the current state of the project
- [ ] No template placeholder text remains in sections you've touched
- [ ] Change logs are updated in modified docs
- [ ] A new team member could understand the project by reading these docs alone
- [ ] Cross-references between documents are valid
- [ ] Requirement IDs (FR-xxx, NFR-xxx) and Decision IDs (DD-xxx) are unique and sequential

## Self-Check Command

Run the doc validation before committing:
```bash
bash dockeeper.sh check
```

This will verify documentation completeness and flag issues.
