# claude-rules-content

Contenido versionado de las rules, skills y MCPs personales de [@hnkatze](https://github.com/hnkatze) para Claude Code.

Este repo lo consume el CLI [`@hnkatze/claude-rules`](https://github.com/hnkatze/claude-rules), que baja e instala los packs en cada proyecto.

## Concepto

Un **pack** es una unidad versionable que puede contener:

- `rules/`  → archivos `.md` que se copian a `.claude/rules/`
- `skills/` → carpetas de skill que se copian a `.claude/skills/`
- `agents/` → archivos de agent que se copian a `.claude/agents/` (futuro)
- `mcps`   → declarados en el manifest, se mergean en `.mcp.json` del proyecto

El CLI **mirror-ea** la estructura del pack a `.claude/`. Convención sobre configuración.

## Packs disponibles (14)

### Stacks (rules + skills relevantes)

| Pack         | Contenido                                                                  |
| ------------ | -------------------------------------------------------------------------- |
| `typescript` | rules: typescript.md · skills: typescript-standards                        |
| `tailwind`   | rules: tailwind.md · skills: responsive                                    |
| `angular`    | rules: angular.md, angular-structure.md · skills: angular, angular-developer (27 refs) |
| `flutter`    | rules: flutter.md, flutter-stack.md, flutter-structure.md · skills: flutter (4 refs) |
| `nextjs`     | rules: nextjs-structure.md                                                 |
| `astro`      | rules: astro-structure.md                                                  |

### Cross-cutting

| Pack             | Contenido                                                       |
| ---------------- | --------------------------------------------------------------- |
| `accessibility`  | rules: accessibility.md (WCAG 2.1 AA)                           |
| `error-handling` | rules: error-handling.md (HTTP, async state)                    |
| `git`            | rules: git.md (Conventional Commits)                            |
| `code-quality`   | skills: code-quality-best-practices, code-conventions           |

### Meta-packs (bundles)

| Pack            | Instala                                                                      |
| --------------- | ---------------------------------------------------------------------------- |
| `angular-stack` | angular + tailwind + typescript + accessibility + error-handling + git + code-quality |
| `flutter-stack` | flutter + accessibility + git + code-quality                                 |
| `nextjs-stack`  | nextjs + tailwind + typescript + accessibility + error-handling + git + code-quality |
| `astro-stack`   | astro + tailwind + typescript + accessibility + git + code-quality           |

## Estructura de un pack

```
packs/<pack-name>/
├── manifest.json
├── rules/                  → mirror a .claude/rules/
│   └── *.md
├── skills/                 → mirror a .claude/skills/
│   └── <skill-name>/
│       ├── SKILL.md
│       └── references/*.md
└── (futuro) agents/        → mirror a .claude/agents/
```

## Manifest schema

```json
{
  "name": "angular",
  "version": "1.0.0",
  "description": "...",
  "tags": ["framework", "spa"],
  "dependencies": ["typescript", "tailwind"],
  "meta": false,
  "mcps": []
}
```

- `meta: true` → pack sin contenido propio, solo agrupa deps (bundles)
- `mcps: []`   → array de configs MCP a mergear en `.mcp.json` del proyecto

## Uso (con el CLI)

```bash
npx @hnkatze/claude-rules init                # inicializa .claude/ + claude-rules.json
npx @hnkatze/claude-rules available           # lista packs disponibles
npx @hnkatze/claude-rules add angular-stack   # instala bundle completo
npx @hnkatze/claude-rules sync                # instala según claude-rules.json
npx @hnkatze/claude-rules update              # actualiza todo
npx @hnkatze/claude-rules doctor              # diagnostica drift
```

## Versionado

- Cada pack tiene su `version` en `manifest.json` (semver)
- `claude-rules.lock.json` pinea versions exactas + checksums por proyecto
- `update` respeta semver según el rango declarado en `claude-rules.json`

## Licencia

MIT
