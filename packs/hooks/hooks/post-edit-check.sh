#!/bin/bash
# Post-edit validation hook
# Runs after every Write/Edit to catch violations early
# Exit 0 always — warnings only, never blocks

FILE="$1"
WARNINGS=""

# Only check .ts, .tsx, .html, .jsx, .vue, .astro, .svelte, .css, .scss files
if [[ ! "$FILE" =~ \.(ts|tsx|html|jsx|vue|astro|svelte|css|scss)$ ]]; then
  exit 0
fi

# ============================================================
# TypeScript checks (.ts, .tsx)
# ============================================================
if [[ "$FILE" =~ \.(ts|tsx)$ ]]; then

  # --- console.log ---
  MATCHES=$(grep -n "console\.log" "$FILE" 2>/dev/null | grep -v "//.*console\.log" | grep -v "\* console" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ console.log detected — remove before committing:\n$MATCHES\n\n"
  fi

  # --- any type ---
  MATCHES=$(grep -nE "(: any\b|: any;|: any,|: any\)|as any\b|<any>)" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ 'any' type detected — use proper typing (unknown, generic, or specific type):\n$MATCHES\n\n"
  fi

  # --- Legacy @Input()/@Output() decorators ---
  MATCHES=$(grep -nE "@(Input|Output)\(" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ Legacy @Input()/@Output() decorator — use input()/output() functions:\n$MATCHES\n\n"
  fi

  # --- Constructor injection ---
  MATCHES=$(grep -nE "constructor\s*\([^)]*(private|protected|readonly|public)" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ Constructor injection detected — use inject() function:\n$MATCHES\n\n"
  fi

  # --- @HostBinding / @HostListener ---
  MATCHES=$(grep -nE "@Host(Binding|Listener)\(" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ @HostBinding/@HostListener — use host object in @Component decorator:\n$MATCHES\n\n"
  fi

  # --- mutate() on signals ---
  MATCHES=$(grep -nE "\.mutate\(" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ .mutate() on signals — use .set() or .update() instead:\n$MATCHES\n\n"
  fi

fi

# ============================================================
# HTML template checks (.html)
# ============================================================
if [[ "$FILE" =~ \.html$ ]]; then

  # --- Legacy structural directives ---
  MATCHES=$(grep -nE "\*ng(If|For|Switch)" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ Legacy *ngIf/*ngFor/*ngSwitch — use @if/@for/@switch control flow:\n$MATCHES\n\n"
  fi

  # --- ngClass / ngStyle ---
  MATCHES=$(grep -nE "\[ngClass\]|\[ngStyle\]" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ [ngClass]/[ngStyle] — use [class.x]/[style.x] bindings:\n$MATCHES\n\n"
  fi

  # --- <img> without alt ---
  MATCHES=$(grep -nE "<img\b" "$FILE" 2>/dev/null | grep -v "alt=" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ <img> without alt attribute — add alt text for accessibility:\n$MATCHES\n\n"
  fi

  # --- <img src=> instead of NgOptimizedImage ---
  MATCHES=$(grep -nE "<img[^>]+\bsrc=" "$FILE" 2>/dev/null | grep -v "ngSrc" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ <img src> — use NgOptimizedImage [ngSrc] with width/height or fill:\n$MATCHES\n\n"
  fi

  # --- <div>/<span> with (click) instead of <button> ---
  MATCHES=$(grep -nE "<(div|span)\b[^>]*\(click\)" "$FILE" 2>/dev/null | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ <div>/<span> with (click) — use <button> for interactive actions:\n$MATCHES\n\n"
  fi

  # --- Icon-only buttons without aria-label ---
  MATCHES=$(grep -nE "<button\b[^>]*>" "$FILE" 2>/dev/null | grep -E "(icon|pi pi-|class=\".*icon)" | grep -v "aria-label" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ Icon button without aria-label — add aria-label for accessibility:\n$MATCHES\n\n"
  fi

  # --- Missing focus styles (outline: none without replacement) ---
  MATCHES=$(grep -nE "outline:\s*none|outline:\s*0" "$FILE" 2>/dev/null | grep -v "focus-visible" | grep -v "ring" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ outline:none without focus replacement — ensure visible focus indicator:\n$MATCHES\n\n"
  fi

  # ============================================================
  # PrimeNG specific checks
  # ============================================================

  # --- p-button icon-only without aria-label ---
  MATCHES=$(grep -nE "<p-button\b[^>]*icon=" "$FILE" 2>/dev/null | grep -v "label=" | grep -v "aria-label" | grep -v "ariaLabel" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ PrimeNG: p-button with icon but no label/aria-label — add [ariaLabel] or label:\n$MATCHES\n\n"
  fi

  # --- pButton icon-only without aria-label ---
  MATCHES=$(grep -nE "<button\b[^>]*pButton[^>]*icon=" "$FILE" 2>/dev/null | grep -v "label=" | grep -v "aria-label" | grep -v "ariaLabel" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ PrimeNG: pButton with icon but no label — add aria-label:\n$MATCHES\n\n"
  fi

  # --- p-dialog without header ---
  MATCHES=$(grep -nE "<p-dialog\b" "$FILE" 2>/dev/null | grep -v "header=" | grep -v "\[header\]" | grep -v "aria-label" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ PrimeNG: p-dialog without header — add header or aria-label for accessibility:\n$MATCHES\n\n"
  fi

  # --- p-table without dataKey (performance) ---
  MATCHES=$(grep -nE "<p-table\b" "$FILE" 2>/dev/null | grep -v "dataKey" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ PrimeNG: p-table without [dataKey] — add dataKey for selection/expansion performance:\n$MATCHES\n\n"
  fi

  # --- p-dropdown without filter on large lists ---
  MATCHES=$(grep -nE "<p-dropdown\b" "$FILE" 2>/dev/null | grep -v "filter" | grep -v "editable" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="💡 PrimeNG: p-dropdown without [filter] — consider adding filter for large option lists\n\n"
  fi

  # --- p-inputText without id (form association) ---
  MATCHES=$(grep -nE "<input\b[^>]*pInputText" "$FILE" 2>/dev/null | grep -v "\bid=" | grep -v "\[id\]" | head -3)
  if [ -n "$MATCHES" ]; then
    WARNINGS+="⚠️ PrimeNG: pInputText without id — add id for <label> association:\n$MATCHES\n\n"
  fi

fi

# ============================================================
# DESIGN.md token check (.html, .tsx, .jsx, .vue, .astro, .svelte, .css, .scss)
# Warns when raw color literals are used instead of DESIGN.md semantic tokens.
# Only runs when ./DESIGN.md exists in the current project root.
# ============================================================
if [[ "$FILE" =~ \.(html|tsx|jsx|vue|astro|svelte|css|scss)$ ]] && [ -f "./DESIGN.md" ]; then

  # Strip line comments (//...) and block comments (/* ... */) before scanning,
  # and skip @theme { ... } blocks (token definitions are allowed there).
  # Preserves line numbers via grep -n on the sanitized stream.
  SANITIZED=$(awk '
    BEGIN { in_block = 0; in_theme = 0; theme_depth = 0 }
    {
      line = $0
      # Strip /* ... */ block comments (single and multi-line)
      if (in_block) {
        idx = index(line, "*/")
        if (idx > 0) { line = substr(line, idx + 2); in_block = 0 }
        else { print ""; next }
      }
      while ((s = index(line, "/*")) > 0) {
        rest = substr(line, s + 2)
        e = index(rest, "*/")
        if (e > 0) { line = substr(line, 1, s - 1) substr(rest, e + 2) }
        else { line = substr(line, 1, s - 1); in_block = 1; break }
      }
      # Strip // line comments (simple — no string awareness)
      c = index(line, "//")
      if (c > 0) line = substr(line, 1, c - 1)

      # Skip content inside @theme { ... } blocks
      if (!in_theme && match(line, /@theme[[:space:]]*\{/)) {
        in_theme = 1; theme_depth = 1
        line = substr(line, RSTART + RLENGTH)
      }
      if (in_theme) {
        tmp = line
        for (i = 1; i <= length(tmp); i++) {
          ch = substr(tmp, i, 1)
          if (ch == "{") theme_depth++
          else if (ch == "}") { theme_depth--; if (theme_depth == 0) { in_theme = 0; line = substr(tmp, i + 1); break } }
        }
        if (in_theme) { print ""; next }
      }
      print line
    }
  ' "$FILE" 2>/dev/null)

  DESIGN_MATCHES=""

  # Hex colors: #rgb, #rrggbb, #rrggbbaa (require word boundary to skip #id)
  HEX=$(echo "$SANITIZED" | grep -nE "#[0-9a-fA-F]{3}([0-9a-fA-F]{3}([0-9a-fA-F]{2})?)?\b" 2>/dev/null | head -5)
  if [ -n "$HEX" ]; then
    DESIGN_MATCHES+="$HEX\n"
  fi

  # rgb()/rgba()/hsl()/hsla() literal color functions
  FN=$(echo "$SANITIZED" | grep -nE "\b(rgb|rgba|hsl|hsla)\s*\(" 2>/dev/null | head -5)
  if [ -n "$FN" ]; then
    DESIGN_MATCHES+="$FN\n"
  fi

  # Tailwind arbitrary color utilities: bg-[#, text-[#, border-[#, fill-[#, stroke-[#
  TW=$(echo "$SANITIZED" | grep -nE "(bg|text|border|fill|stroke|ring|outline|divide|from|to|via|accent|caret|decoration|shadow)-\[#" 2>/dev/null | head -5)
  if [ -n "$TW" ]; then
    DESIGN_MATCHES+="$TW\n"
  fi

  if [ -n "$DESIGN_MATCHES" ]; then
    WARNINGS+="⚠️ Raw color literal detected — DESIGN.md found in project root:\n"
    WARNINGS+="$(echo -e "$DESIGN_MATCHES" | sed '/^$/d')\n"
    WARNINGS+="Use a DESIGN.md semantic token instead. Run \`design-md validate\` for full audit.\n\n"
  fi
fi

# ============================================================
# Output warnings
# ============================================================
if [ -n "$WARNINGS" ]; then
  echo ""
  echo "━━━ Post-Edit Checks ━━━"
  echo -e "$WARNINGS"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━"
fi

exit 0
