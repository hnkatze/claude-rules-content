---
name: agent-teams
description: Guide for using Claude Code Agent Teams — multiple parallel Claude Code instances coordinating via shared task list and direct messaging. Use when the user mentions "agent team", "team of agents", "parallel review", "parallel investigation", "multiple perspectives", "debate hypotheses", or asks to spawn multiple workers that need to communicate with each other. Distinguishes from subagents (sequential delegation) and SDD orchestration (sequential phases).
---

# Agent Teams — When and How

Claude Code Agent Teams = multiple **parallel** Claude Code instances (lead + teammates) with their own context windows, sharing a task list and able to message each other directly. Different from:

- **Subagents**: sequential, only report back to caller, no inter-agent communication
- **SDD workflow**: sequential phases (explore → propose → spec → design → tasks → apply → verify)
- **Agent Teams**: parallel, full inter-agent communication, shared task list with file-locking

This is enabled in `settings.json` via `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`.

---

## When to USE Agent Teams

Three concrete patterns where they win:

### 1. Multi-perspective code review

```
Create an agent team to review PR #142. Spawn three reviewers:
- One focused on security implications
- One checking performance impact
- One validating test coverage
Have them each review and report findings.
```

**Why it works**: a single reviewer anchors on one type of issue. Three reviewers in parallel each apply their own filter. Lead synthesizes at the end.

### 2. Competing hypothesis debugging (debate-style)

```
Users report the app exits after one message instead of staying connected.
Spawn 5 agent teammates to investigate different hypotheses. Have them talk
to each other to try to disprove each other's theories, like a scientific
debate. Update the findings doc with whatever consensus emerges.
```

**Why it works**: sequential investigation suffers from anchoring — first plausible theory wins. Adversarial parallel investigation (each trying to disprove the others) makes the surviving theory much more likely to be the actual root cause.

### 3. Cross-layer features without file conflicts

```
Spawn 3 teammates to implement the new notifications feature in parallel:
- Backend teammate: API endpoints + DB schema in src/server/
- Frontend teammate: UI components in src/client/components/notifications/
- Tests teammate: e2e tests in tests/notifications/
Have them coordinate on the API contract via the shared task list.
```

**Why it works**: separate file ownership = no merge conflicts. Shared task list coordinates the contract.

---

## When to NOT use Agent Teams

| Anti-pattern | Why it fails | Use instead |
|--------------|--------------|-------------|
| Sequential tasks (A blocks B blocks C) | Coordination overhead > parallel benefit | Single session or SDD |
| Edits to the same file by multiple workers | Overwrites, race conditions | Single session |
| Tasks with many cross-dependencies | Teammates wait on each other | SDD with sub-agents |
| Routine work (rename a variable, fix a typo) | Token cost not justified | Single session |
| Quick research (one library, one answer) | Subagent is cheaper and faster | Subagent (`Agent` tool) |
| You won't actively monitor | Risk of wasted effort runs unattended | Single session |

---

## Choosing team size

Default: **3-5 teammates**. Beyond that you hit diminishing returns + coordination overhead.

| Team size | When |
|-----------|------|
| 2 | Pair-style work (implementer + reviewer) |
| 3 | **Default** — covers most parallel work cleanly |
| 4-5 | Multi-domain features (frontend/backend/db/tests) |
| 6+ | Almost never. Three focused teammates beat five scattered ones. |

Aim for **5-6 tasks per teammate**. If you have 15 independent tasks, use 3 teammates.

---

## Display mode (Windows-specific)

Two modes:

- **`in-process`** (default in any terminal): all teammates in your main terminal, `Shift+Down` cycles through them. Press Enter to view a teammate's session, Escape to interrupt. **Works on Windows.**
- **`split-panes`**: requires tmux or iTerm2. **Does NOT work on Windows Terminal, VS Code's terminal, or Ghostty.** Only viable on macOS or via WSL.

For Windows users: stick with `in-process` mode. It works everywhere, no extra setup.

To force in-process for a session:
```bash
claude --teammate-mode in-process
```

---

## Key controls

| Action | How |
|--------|-----|
| Cycle teammates (in-process) | `Shift+Down` |
| View teammate's session | `Enter` (after cycling to them) |
| Interrupt teammate | `Escape` |
| Toggle task list | `Ctrl+T` |
| Send message to teammate | Cycle to them, type, send |

---

## Spawn patterns

### Specify model per teammate

```
Create a team with 4 teammates to refactor these modules in parallel.
Use Sonnet for each teammate.
```

### Require plan approval before implementation

```
Spawn an architect teammate to refactor the authentication module.
Require plan approval before they make any changes.
```

The teammate stays in plan mode until lead approves. Lead approval criteria can be steered: "only approve plans that include test coverage."

### Reuse a subagent definition as a teammate

```
Spawn a teammate using the security-reviewer agent type to audit the auth module.
```

Subagent's `tools` allowlist and `model` are honored. Subagent's body is APPENDED to teammate's system prompt (not replacing it). **Note**: `skills` and `mcpServers` from subagent frontmatter are NOT applied — teammates load skills/MCPs from project + user settings as a regular session.

---

## Cleanup (mandatory)

Always tell the LEAD to clean up — never a teammate:

```
Clean up the team
```

If teammates are still active, cleanup fails. Shut them down first:

```
Ask the researcher teammate to shut down
```

---

## Hooks for quality gates

Three team-specific hooks available in `settings.json`:

- `TeammateIdle` — fires when teammate is about to go idle. Exit code 2 sends feedback and keeps them working.
- `TaskCreated` — fires on task creation. Exit code 2 prevents creation + sends feedback.
- `TaskCompleted` — fires when marking task complete. Exit code 2 prevents completion + sends feedback.

Use these to enforce: tests must pass before task complete, no task can be marked done without verification, etc.

---

## File locations (auto-managed, do NOT edit by hand)

- Team config: `~/.claude/teams/{team-name}/config.json`
- Task list: `~/.claude/tasks/{team-name}/`

These are runtime state — Claude Code overwrites them on every state update. Don't pre-author them.

These directories are **excluded from git sync** (caches/state, not portable across machines).

---

## Token cost reality

Each teammate is a **separate Claude instance running in parallel**. A 5-teammate team using Sonnet costs roughly 5x a single Sonnet session for the same wall-clock time.

For research/review/debugging where parallel exploration adds real value, this is worth it. For routine work, it's wasteful. Be conscious before spawning.

---

## Known limitations (experimental feature)

- `/resume` and `/rewind` do NOT restore in-process teammates after restart. Lead may try to message ghost teammates. Spawn fresh ones if this happens.
- Task status can lag — teammates sometimes don't mark tasks complete, blocking dependents. Manually update or nudge.
- Shutdown is slow (teammate finishes current tool call first).
- One team per session, no nested teams, no leadership transfer.
- Permissions set at spawn time from lead's mode. Can change per-teammate after spawning, not at spawn time.

---

## Integration with existing workflows

| You're doing | Use |
|--------------|-----|
| SDD planning phases (explore, propose, spec, design) | **SDD orchestrator** (sequential) |
| One-off research or verification within current session | **Subagents** (`Agent` tool) |
| Parallel exploration with multiple perspectives | **Agent Teams** ⭐ |
| Multi-file feature where workers need to coordinate | **Agent Teams** ⭐ |
| Single linear task | **Single session** (no team) |

Agent Teams **complement** SDD and subagents — they don't replace them.

---

## Quick reference card

```
Start          → "Create an agent team to [task]. Spawn N teammates: [roles]"
Specify model  → "Use Sonnet for each teammate"
Plan gate      → "Require plan approval before changes"
Reuse subagent → "Spawn a teammate using the X agent type"
Cycle (Win)    → Shift+Down
View session   → Enter
Interrupt      → Escape
Task list      → Ctrl+T
Shutdown one   → "Ask [name] teammate to shut down"
Cleanup all    → "Clean up the team"
```
