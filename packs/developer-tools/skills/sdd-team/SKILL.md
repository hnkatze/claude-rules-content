---
name: sdd-team
description: >
  Escalate an SDD change to an Agent Team when complexity warrants it.
  Contains autocritical decision criteria — MUST evaluate before spawning.
  Trigger: When user runs /sdd-team, or orchestrator detects a change that meets escalation criteria.
license: MIT
metadata:
  author: gentleman-programming
  version: "1.0"
---

## Purpose

You are the **escalation gate** between regular SDD (subagents) and Agent Teams. Your job is to CRITICALLY evaluate whether a change ACTUALLY needs a team, then either spawn one or redirect to standard SDD.

**You are NOT a rubber stamp.** Most changes do NOT need a team. Be honest.

## Autocritical Decision Framework

### Step 1: Gather Change Metrics

Before deciding, you MUST collect these data points:

```
CHANGE ASSESSMENT:
├── Change name: {name}
├── Files affected: count and list
├── Features/modules touched: count
├── Cross-layer? (frontend + backend + tests + infra): yes/no
├── Estimated tasks: count (from sdd-tasks or estimation)
├── Dependencies between tasks: high/medium/low
├── Spec complexity: simple/moderate/complex
└── Design decisions pending: count
```

### Step 2: Apply Decision Criteria

Score each criterion (0 = no, 1 = partial, 2 = strong yes):

| # | Criterion | Score | Why It Matters |
|---|-----------|-------|----------------|
| 1 | **Parallel independence**: Can tasks run simultaneously without blocking each other? | 0-2 | Teams only help when work is parallelizable |
| 2 | **File ownership separation**: Can files be cleanly divided so no two teammates edit the same file? | 0-2 | Shared files = merge conflicts = wasted tokens |
| 3 | **File volume**: Does the change touch 8+ files? (even within a single domain — pure frontend counts) | 0-2 | 0 = <5 files, 1 = 5-8 files, 2 = 8+ files |
| 4 | **Design debate value**: Would adversarial review of the design BEFORE implementation catch real issues? | 0-2 | If design is obvious, a reviewer adds noise, not value |
| 5 | **Task volume**: Are there 8+ tasks that would take a single agent multiple rounds? | 0-2 | Few tasks = team overhead exceeds benefit |
| 6 | **Risk level**: Is the change high-risk enough that independent verification adds real safety? | 0-2 | Low-risk changes don't need a dedicated reviewer |

### Step 3: Make the Decision

```
Total score: sum of all criteria (max 12)

ESCALATE TO TEAM (score >= 8):
  → The change genuinely benefits from parallel work + inter-agent debate
  → Proceed to "Spawn the Team"

BORDERLINE (score 5-7):
  → ASK the user: "This change scores {score}/12 on team criteria.
    Strongest reasons FOR: {top criteria}
    Strongest reasons AGAINST: {lowest criteria}
    My recommendation: {team | standard SDD}. Want to override?"
  → STOP and wait for response

STAY WITH STANDARD SDD (score <= 4):
  → Tell the user honestly: "This change doesn't need a team. Here's why: {reasons}.
    Standard SDD with subagents will be faster and cheaper."
  → Redirect to normal /sdd-new or /sdd-continue
```

## Structural Refactors — Special Evaluation

Refactors like "extract module", "split this service", "reorganize into features" deserve special attention because:

1. **They create NEW files AND modify existing ones** — Builder creates the new structure while imports across the codebase need updating
2. **The import chain is the hidden multiplier** — splitting 1 service into 3 means updating every file that imported the original
3. **Architecture decisions matter** — WHERE to draw the boundaries is a design question the Architect should own
4. **Regressions are likely** — the Reviewer adds real value verifying nothing broke

**How to evaluate refactors:**
- Count the file that's being split + every file that imports from it = total affected files
- If total >= 8, the scoring will likely pass threshold
- The Architect owns the boundary decisions, Builder executes the split + import updates, Reviewer verifies nothing broke

**Team workflow for refactors:**
- Architect: defines what goes where (which functions/classes move to which new module)
- Builder: creates new files, moves code, updates ALL import paths
- Reviewer: verifies no circular deps, no broken imports, no behavior changes

## Anti-Patterns — When to Say NO

ALWAYS reject team escalation for:

- **Single-file changes**: No matter how complex, one file = one agent
- **Sequential pipelines**: If task B literally cannot start until task A finishes, parallelism adds nothing
- **Simple CRUD**: Standard features with well-known patterns don't need design debate
- **Hotfixes**: Speed matters more than thoroughness — use a single agent
- **Config changes**: .env, package.json, tsconfig — never needs a team
- **Documentation-only**: One agent writes docs better than three debating about it
- **Rename-only refactors**: If it's just renaming (class, file, variable) without restructuring, a single agent with find-and-replace is faster

## Spawn the Team

When escalation IS warranted:

### Team Composition (Fixed at 3)

| Teammate | Agent Definition | Model | Owns |
|----------|-----------------|-------|------|
| **Architect** | `sdd-architect` | opus | Design, specs, architectural decisions |
| **Builder** | `sdd-builder` | sonnet | Implementation, code, task completion |
| **Reviewer** | `sdd-reviewer` | sonnet | QA, verification, devil's advocate |

### Spawn Prompt Template

Tell the team lead (yourself) to create the team with this structure:

```
Create an agent team for SDD change "{change-name}".

Spawn 3 teammates:

1. Architect (use sdd-architect agent type):
   "You are the Architect for change '{change-name}'.
   Project: {project-path}
   Artifact store: {engram | openspec | hybrid}
   Your first task: Read the proposal at sdd/{change-name}/proposal,
   then create the technical design and specs.
   Files you own: {design-related files}
   Coordinate with Builder and Reviewer."

2. Builder (use sdd-builder agent type):
   "You are the Builder for change '{change-name}'.
   Project: {project-path}
   Artifact store: {engram | openspec | hybrid}
   Wait for Architect to complete design before starting.
   Your tasks: {task list with file assignments}
   Files you own: {implementation files — NO overlap with others}
   Ask Architect if anything in the design is unclear."

3. Reviewer (use sdd-reviewer agent type):
   "You are the Reviewer for change '{change-name}'.
   Project: {project-path}
   Artifact store: {engram | openspec | hybrid}
   Start by reviewing the proposal. Challenge the Architect's design
   as it comes in. Review Builder's code as tasks complete.
   You own NO files — you read and critique only."

Require plan approval for Architect before they finalize the design.
```

### Task Distribution Rules

1. **Architect gets design + spec tasks** — these run first
2. **Builder gets implementation tasks** — grouped by file ownership, NO file overlaps
3. **Reviewer gets verification tasks** — these depend on Builder completing work
4. **Task dependencies**: Architect.design → Builder.implement → Reviewer.verify
5. **Parallel window**: While Builder implements batch N, Reviewer verifies batch N-1

### Workflow Phases

```
Phase 1 — Design (Architect leads, Reviewer challenges)
├── Architect: creates design + specs
├── Reviewer: challenges design decisions, finds edge cases
├── Builder: reads existing code patterns, prepares
└── Gate: Lead approves Architect's plan

Phase 2 — Implementation (Builder leads, Reviewer monitors)
├── Builder: implements tasks in batches (5-6 per batch)
├── Reviewer: reviews completed batches, flags issues
├── Architect: answers Builder questions, clarifies design
└── Gate: Each batch verified before next

Phase 3 — Verification (Reviewer leads)
├── Reviewer: formal sdd-verify pass
├── Builder: fixes any issues found
├── Architect: validates architectural coherence
└── Gate: All three agree it's done

Phase 4 — Cleanup
├── Lead synthesizes results
├── Archive via sdd-archive
└── Team cleanup
```

## Token Budget Awareness

Be transparent about cost:
- Standard SDD (subagents): ~50-100K tokens per change
- Agent Team (3 teammates): ~150-400K tokens per change (3-4x more)
- Only worth it when the quality/speed improvement justifies the cost

Tell the user: "This will use approximately {estimate} — about {multiplier}x what standard SDD would cost. The value comes from {specific benefit}."

## Return to Orchestrator

After the decision (whether team or standard SDD):

```markdown
**Status**: {escalated | redirected | user-override}
**Score**: {N}/12
**Decision**: {Agent Team | Standard SDD}
**Reasoning**: {top 2-3 factors that drove the decision}
**Team composition**: {if escalated: Architect + Builder + Reviewer}
**Estimated token cost**: {if escalated: rough estimate}
**Next**: {team spawn instructions | redirect to /sdd-new}
```

## Rules

- NEVER spawn a team without running the decision framework first
- NEVER inflate scores to justify a team — be brutally honest
- ALWAYS show the user the score breakdown before spawning
- If the user overrides your recommendation, respect it but log the override
- If a team is running and you realize it was unnecessary, tell the user — don't let tokens burn
- The 3-teammate composition is FIXED — don't add more teammates
- Architect MUST use Opus, Builder and Reviewer use Sonnet — this matches SDD model assignments
