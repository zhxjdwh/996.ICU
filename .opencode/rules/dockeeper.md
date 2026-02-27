# DocKeeper - Documentation Enforcement Rules for OpenCode

## CRITICAL RULE: Documentation Must Stay Current

Every code change MUST be accompanied by corresponding documentation updates. This is non-negotiable.

## Required Documentation Files

The following files MUST exist and be maintained in `docs/`:

1. **`docs/REQUIREMENTS.md`** - Complete requirements specification
2. **`docs/DESIGN.md`** - Architecture and design decisions
3. **`docs/IMPLEMENTATION.md`** - Implementation details and technical guide

## When to Update Documentation

### REQUIREMENTS.md must be updated when:
- A new feature is added or planned
- An existing feature's behavior changes
- A feature is deprecated or removed
- Acceptance criteria change
- New constraints or dependencies are introduced

### DESIGN.md must be updated when:
- Architecture changes (new components, removed components, changed relationships)
- New design decisions are made
- API contracts change
- Data models change
- Security model changes
- A new integration is added

### IMPLEMENTATION.md must be updated when:
- New modules or files are created
- Project structure changes
- Technology stack changes (new dependencies, version upgrades)
- Configuration changes (new env vars, config files)
- Build or deployment process changes
- New integration points are added

## How to Update Documentation

### Step 1: Before making code changes
- Read the current state of all three docs to understand the project context
- Identify which sections will be affected by your changes

### Step 2: After making code changes
- Update the relevant sections in each affected doc
- Update the "Last updated" header with today's date and your name/identifier
- Add an entry to the Change Log at the bottom of each modified doc
- Ensure all cross-references between docs remain valid

### Step 3: Validate completeness
- Verify that someone reading ONLY the docs could understand:
  - WHAT the project does (REQUIREMENTS.md)
  - HOW it is designed (DESIGN.md)
  - HOW it is built and run (IMPLEMENTATION.md)

## Documentation Quality Standards

1. **No placeholder text** - Replace all template placeholders with actual content
2. **No stale information** - Remove or update outdated sections
3. **Consistent terminology** - Use the glossary in REQUIREMENTS.md
4. **Unique IDs** - All requirements (FR-xxx, NFR-xxx) and design decisions (DD-xxx) must have unique IDs
5. **Traceability** - Requirements should be traceable to design decisions and implementation modules

## Commit Message Convention

When documentation is updated, include `[docs]` in the commit message:
```
feat: add user authentication [docs]
```

If ONLY documentation is updated:
```
docs: update design for auth module
```

## Enforcement

- A pre-commit hook will check that docs/ files are modified when src/ files change
- CI will validate that documentation files are not empty and contain required sections
- Pull requests without documentation updates for code changes will be flagged
