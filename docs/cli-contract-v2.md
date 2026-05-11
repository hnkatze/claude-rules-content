# Manifest Schema v2 — CLI Consumer Contract

**Audience**: Maintainer of [`@hnkatze/claude-rules`](https://www.npmjs.com/package/@hnkatze/claude-rules) CLI implementing v2 support.
**Owner**: `claude-rules-content` repository (this file is the source of truth for the contract).
**Status**: Proposed for CLI v2.

This document is the formal contract between the content repository (this repo, which ships packs) and the CLI repository (separate repo, which installs them). The CLI is the only consumer of this contract — if you change something here, the CLI is the one that breaks.

---

## 1. Compatibility model

- **v1 packs** (no `schemaVersion` field, or `schemaVersion: 1`) MUST continue to work with CLI v2 unchanged.
- **v2 packs** declare `"schemaVersion": 2` at the top level of `manifest.json`.
- CLI v1 (current production CLI) ignores unknown manifest fields, so v2 packs installed via CLI v1 degrade gracefully: rules + skills + mcps still install, but `agents`, `hooks`, `settings` are silently skipped. Users get a partial install, not a crash.
- CLI v2 MUST branch on `schemaVersion === 2` (or presence of any v2-only field) to enable new behaviors. Default = v1.

---

## 2. Pack folder layout (v2)

```
packs/<pack-name>/
├── manifest.json
├── rules/                  # mirrored 1:1 to ~/.claude/rules/
│   └── *.md
├── skills/                 # mirrored 1:1 to ~/.claude/skills/
│   ├── <skill-name>/
│   │   ├── SKILL.md
│   │   └── references/*.md (optional)
│   └── _shared/            # reserved directory, see §6
├── agents/                 # NEW v2: mirrored 1:1 to ~/.claude/agents/
│   └── *.md
└── hooks/                  # NEW v2: scripts mirrored to ~/.claude/hooks/
    └── *.sh
```

Mirroring rules:
- `rules/*.md` → `~/.claude/rules/*.md`
- `skills/<name>/` → `~/.claude/skills/<name>/` (recursive)
- `agents/*.md` → `~/.claude/agents/*.md`
- `hooks/*.sh` → `~/.claude/hooks/*.sh` (preserve executable bit on Unix; on Windows, no-op)

---

## 3. Manifest schema v2 (formal)

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "type": "object",
  "required": ["name", "version", "description"],
  "properties": {
    "schemaVersion": { "type": "integer", "enum": [1, 2], "default": 1 },
    "name":          { "type": "string", "pattern": "^[a-z][a-z0-9-]*$" },
    "version":       { "type": "string", "pattern": "^\\d+\\.\\d+\\.\\d+$" },
    "description":   { "type": "string" },
    "tags":          { "type": "array", "items": { "type": "string" } },
    "dependencies":  { "type": "array", "items": { "type": "string" } },
    "meta":          { "type": "boolean", "default": false },

    "rules":   { "type": "array", "items": { "type": "string" } },
    "skills":  { "type": "array", "items": { "type": "string" } },
    "mcps":    { "type": "array", "items": { "$ref": "#/$defs/mcp" } },

    "agents":  { "type": "array", "items": { "type": "string" } },

    "hooks": {
      "type": "object",
      "properties": {
        "scripts":  { "type": "array", "items": { "type": "string" } },
        "settings": { "type": "array", "items": { "$ref": "#/$defs/hookSetting" } }
      }
    },

    "settings": {
      "type": "object",
      "properties": {
        "env":                    { "type": "object", "additionalProperties": { "type": "string" } },
        "permissions": {
          "type": "object",
          "properties": {
            "allow": { "type": "array", "items": { "type": "string" } }
          },
          "additionalProperties": false
        },
        "extraKnownMarketplaces": { "type": "object" },
        "enabledPlugins":         { "type": "object", "additionalProperties": { "type": "boolean" } }
      },
      "additionalProperties": false
    }
  },

  "$defs": {
    "mcp": {
      "type": "object",
      "required": ["name", "command", "args"],
      "properties": {
        "name":    { "type": "string" },
        "command": { "type": "string" },
        "args":    { "type": "array", "items": { "type": "string" } },
        "env":     { "type": "object" }
      }
    },
    "hookSetting": {
      "type": "object",
      "required": ["event", "command"],
      "properties": {
        "event":         { "type": "string", "enum": ["PostToolUse", "PreToolUse", "SessionStart", "UserPromptSubmit"] },
        "matcher":       { "type": "string" },
        "command":       { "type": "string" },
        "statusMessage": { "type": "string" },
        "timeout":       { "type": "integer", "minimum": 1 }
      }
    }
  }
}
```

### Validation rules CLI MUST enforce

1. Every path in `rules`, `skills`, `agents`, `hooks.scripts` MUST resolve to an existing file/directory inside the pack folder. Missing file = installation error, NOT silent skip.
2. Every `hooks.settings[].command` that references a script file (e.g. `bash ~/.claude/hooks/foo.sh`) SHOULD have a corresponding entry in `hooks.scripts[]` for the same pack. CLI MAY warn but not fail if mismatched (allows referencing pre-existing scripts).
3. `settings.permissions` MUST NOT contain `deny`, `defaultMode`, or any field other than `allow`. Reject the pack at validation time.
4. `settings` MUST NOT contain `language`, `outputStyle`, `voice`, `voiceEnabled`, `statusLine`, `skipDangerousModePermissionPrompt`. These are personal/destructive — reject the pack at validation time.

---

## 4. Install / uninstall semantics

### Install

For each pack, in dependency order:

1. Copy `rules/*` → `~/.claude/rules/` (overwrite OK — file is owned by whichever pack last wrote it).
2. Copy `skills/*` → `~/.claude/skills/` (recursive).
3. Copy `agents/*` → `~/.claude/agents/`.
4. Copy `hooks/*` → `~/.claude/hooks/` (preserve `chmod +x` on Unix).
5. Merge `mcps[]` into `~/.claude/.mcp.json` (existing behavior).
6. Merge `settings` block into `~/.claude/settings.json` with the rules in §5.

### Uninstall

Reverse of install:

1. Remove `rules/*` files that were owned by this pack (per-file tracking via install manifest, see §5.2).
2. Remove `skills/<name>/` directories.
3. Remove `agents/*` files.
4. Remove `hooks/*` scripts.
5. Remove `mcps[]` entries by name.
6. Remove `settings` entries that carry this pack's `_packOrigin` marker (see §5).

---

## 5. Settings merge rules

The `settings` block of the pack manifest is the most sensitive surface. Two principles:

1. **Additive only** — packs never overwrite scalar values they did not introduce.
2. **Ownership-tagged** — every entry the CLI injects carries a marker so uninstall is deterministic.

### 5.1 Merge semantics per field

| Field | Merge rule | Conflict handling |
|-------|-----------|-------------------|
| `env.<KEY>` | Last-write-wins, but CLI WARNS if a key is already set to a different value | Warn, do not fail |
| `permissions.allow[]` | Set union (deduplicate exact-string matches) | No conflict possible |
| `extraKnownMarketplaces` (object) | Shallow merge by key. If key exists with different value, WARN | Warn, do not fail |
| `enabledPlugins.<plugin>` | Last-write-wins. Boolean values, low risk | Silent |
| `hooks.settings[]` (from `hooks` block) | Append to consumer's `settings.json` → `hooks.<event>` array | Deduplicate by exact-string `command` match |

### 5.2 Ownership marker — DECISION: Option B

**The CLI MUST inject a `_packOrigin: "<pack-name>"` marker into each settings entry it adds.**

Rationale: Option A (opaque diff on uninstall) requires the CLI to keep a snapshot of pre-install state, which is fragile across CLI versions and machine moves. Option B (marker in the data) is self-describing — any user can read `settings.json` and see which pack owns which entry, and uninstall is a simple filter operation.

Examples after install:

```jsonc
// ~/.claude/settings.json
{
  "permissions": {
    "allow": [
      { "rule": "Bash(git *)", "_packOrigin": "git" },
      { "rule": "mcp__context7__*", "_packOrigin": "core-mcps" }
    ]
  },
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          { "type": "command", "command": "bash ~/.claude/hooks/css-guard.sh", "_packOrigin": "hooks" }
        ]
      }
    ]
  },
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": { "value": "1", "_packOrigin": "agent-system" }
  }
}
```

Notes:
- For `permissions.allow[]`, CLI MAY use the shape `{ "rule": "...", "_packOrigin": "..." }` OR maintain a parallel ownership map (`_ownership.permissions.allow["Bash(git *)"] = "git"`). The wire format is the CLI's choice — the content repo only guarantees that one pack = one origin.
- For `enabledPlugins` (boolean scalars), CLI MAY track ownership in `_ownership.enabledPlugins.<name> = "<pack>"`.
- The `_` prefix signals to Claude Code that these fields are CLI bookkeeping and should be ignored by the runtime.

On uninstall, CLI removes any entry where `_packOrigin === <pack-being-removed>`. If a user has hand-edited an entry to remove the marker, CLI treats it as user-owned and leaves it alone.

---

## 6. `_shared/` directory handling

SDD phase skills reference shared conventions via relative path:

```
~/.claude/skills/sdd-design/SKILL.md  →  ../_shared/sdd-phase-common.md
~/.claude/skills/sdd-apply/SKILL.md   →  ../_shared/strict-tdd.md
```

After install, these MUST resolve correctly.

**Convention**: `_shared/` is a reserved directory under `skills/`. A pack MAY ship files under `skills/_shared/` and the CLI mirrors them at `~/.claude/skills/_shared/` exactly as if they were a regular skill subdirectory.

Today only the `sdd` pack ships `skills/_shared/`. If a future pack needs to ship into `_shared/`:

- The pack MAY declare `"provides": ["skills/_shared"]` in its manifest (forward-looking field, not yet enforced).
- The CLI MUST detect collisions (two packs writing the same file under `_shared/`) and warn.
- For now, only `sdd` owns `_shared/`. Other packs that depend on `sdd` get `_shared/` transitively.

**No special-casing required in CLI v2** — `_shared/` is just a directory under `skills/` that gets mirrored. The convention is documented so future packs don't fragment it.

---

## 7. Hook contract

### 7.1 Script files

Hook scripts live at `packs/<pack>/hooks/<name>.sh` and are installed to `~/.claude/hooks/<name>.sh`.

Requirements for scripts:
1. **Idempotent**: safe to run multiple times. CLI does not track invocation state.
2. **stdin or argv contract documented**: some hooks (`post-edit-check.sh`) take a file path via `$1`; others read JSON from stdin. The hook author MUST document which.
3. **Exit code semantics**: `0` = pass, non-zero = warning surfaced to user. Hooks SHOULD NOT block user actions hard except for safety-critical checks (none today qualify).

### 7.2 Settings entries

Each script SHOULD have a corresponding entry in `hooks.settings[]`:

```json
{
  "event": "PostToolUse",
  "matcher": "Write|Edit",
  "command": "bash ~/.claude/hooks/css-guard.sh",
  "statusMessage": "Checking Tailwind compliance...",
  "timeout": 10
}
```

The CLI translates each entry into the consumer's `settings.json` `hooks.<event>[]` shape:

```json
{
  "matcher": "Write|Edit",
  "hooks": [
    { "type": "command", "command": "bash ~/.claude/hooks/css-guard.sh", "_packOrigin": "hooks", "timeout": 10 }
  ]
}
```

### 7.3 Platform assumption

All v2 hook scripts are bash. **Windows users MUST have Git Bash or WSL on PATH.** CLI v2 SHOULD detect bash availability at install time and warn if absent.

PowerShell variants are out of scope for v2 and may be added later via a `hooks.scripts[]` entry pointing to a `.ps1` file with a separate settings entry using `powershell -File` as the command. The schema permits this; v2 packs do not exercise it.

### 7.4 `post-edit-check.sh` — DECISION: Option A (ship as-is)

`post-edit-check.sh` contains a mix of generic checks (`console.log`, secrets) AND Angular-specific checks (`@Input()`, `@Output()`, constructor injection). 

**Decision**: ship it as a single script in the `hooks` pack and document the framework-specific behavior in the pack's README.

Rationale:
- Splitting into `post-edit-check.sh` + `post-edit-check-angular.sh` doubles the settings entries and forces the user to make a choice they shouldn't have to make.
- The Angular-specific checks emit *suggestions*, not failures. On non-Angular projects they produce no output (the regex patterns simply don't match). False positives in non-Angular projects are effectively zero; the cost is one extra grep per file edit.
- If the Angular noise ever becomes a real problem (it isn't today), a future revision can do internal framework detection (`test -f angular.json`) and skip those blocks. This is a script-internal change, not a packaging change.

The pack's README will explicitly call out the framework-aware behavior so users understand what they're installing.

---

## 8. Backwards compatibility — formal rules

1. **v1 packs unchanged**: CLI v2 MUST install v1 packs (`schemaVersion: 1` or absent) using v1 behavior. No agents, no hooks, no settings — just rules + skills + mcps.
2. **v2 packs on CLI v1**: Graceful degradation. CLI v1 ignores unknown fields, so users on the old CLI get a partial install (rules + skills + mcps). They miss agents/hooks/settings until they upgrade. The pack README SHOULD note "requires `@hnkatze/claude-rules >= 2.0.0` for full functionality".
3. **Manifest field deprecations**: None planned for v2. All v1 fields stay required where they were.
4. **Schema bumps after v2**: Any future v3 MUST maintain v1 + v2 install paths. The `schemaVersion` discriminant is the contract.

---

## 9. Meta-pack convention

Existing `*-stack` meta-packs (`angular-stack`, `flutter-stack`, `nextjs-stack`, `astro-stack`) stay **unchanged**. They remain lean (technology rules + framework MCPs) and do not pull in SDD/audit/git-workflow.

A NEW optional meta-pack `dx-stack` bundles:

```
dx-stack dependencies:
  - sdd
  - audit
  - git-workflow
  - developer-tools
  - agent-system
  - hooks
  - code-quality
  - git
  - core-mcps
```

Recommended setup for "the works":

```bash
npx claude-rules add dx-stack angular-stack
```

This separation keeps the technology stacks installable on their own without forcing the heavy DX surface on every user.

---

## 10. Reference: pack inventory for v2

New packs (8): `sdd`, `audit`, `git-workflow`, `developer-tools`, `agent-system`, `go-testing`, `hooks`, `personal`.
New meta-pack (1): `dx-stack`.
Updated existing packs (4): `git` (add `build-verification.md`), `nextjs` (add `next-devtools` MCP), `astro` (add `astro-docs` MCP), `tailwind` (add `shadcn` + `magic-ui` MCPs).

Detailed file-by-file pack contents live in the spec (`sdd/stack-sync-v2/spec`), not here. This document is the CLI contract — the spec is the content inventory.

---

## 11. Open items for CLI repo

These are CLI-implementation concerns that the content repo flags but does not own:

- Pack-install order with dependency resolution (topological sort over `dependencies[]`).
- Concurrent-install collision handling on shared files (e.g. two packs touching `~/.claude/settings.json`).
- Rollback on partial-install failure.
- Bash detection on Windows and remediation messaging.
- Lockfile format for tracking installed packs (CLI's choice; not specified here).
