#!/bin/bash
# CSS Guard hook
# Detects CSS properties that should be Tailwind utilities
# Trigger: PostToolUse on Edit|Write

set -euo pipefail

# Ensure jq is in PATH (winget install location)
export PATH="$PATH:$HOME/AppData/Local/Microsoft/WinGet/Links"

# Read stdin JSON
input=$(cat)

# Extract file path
tool_name=$(echo "$input" | jq -r '.tool_name // empty')
file_path=""

if [ "$tool_name" = "Write" ] || [ "$tool_name" = "Edit" ]; then
  file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
fi

if [ -z "$file_path" ]; then
  exit 0
fi

# Only check relevant file types
if [[ ! "$file_path" =~ \.(css|scss|less|html|tsx|jsx|astro|vue|svelte)$ ]]; then
  exit 0
fi

issues=""

# CSS/SCSS files: check for properties that should be Tailwind
if [[ "$file_path" =~ \.(css|scss|less)$ ]]; then
  # Skip tailwind directives files and global reset files
  basename=$(basename "$file_path")
  if [[ "$basename" =~ ^(globals?|tailwind|reset|normalize)\.(css|scss)$ ]]; then
    exit 0
  fi

  # Check for common CSS properties with Tailwind equivalents
  tailwind_props=$(grep -nE "^\s*(margin|padding|display|font-size|font-weight|background-color|color|border-radius|box-shadow|gap|justify-content|align-items|flex-direction|grid-template|width|height|max-width|min-height|text-align|overflow|position|z-index|opacity)\s*:" "$file_path" 2>/dev/null | head -8 || true)

  if [ -n "$tailwind_props" ]; then
    issues+="CSS properties that should be Tailwind utilities:\n"
    while IFS= read -r line; do
      issues+="  $line\n"
    done <<< "$tailwind_props"
  fi

  # Check for @apply anti-pattern (overuse)
  apply_count=$(grep -c "@apply" "$file_path" 2>/dev/null) || apply_count=0
  if [ "$apply_count" -gt 5 ]; then
    issues+="Excessive @apply usage ($apply_count instances) - use Tailwind classes directly in templates\n"
  fi
fi

# Template files: check for inline styles
if [[ "$file_path" =~ \.(html|tsx|jsx|astro|vue|svelte)$ ]]; then
  inline_styles=$(grep -n 'style="[^"]*"' "$file_path" 2>/dev/null | grep -vE 'style="{{|style="\{' | head -5 || true)
  if [ -n "$inline_styles" ]; then
    issues+="Inline styles found (use Tailwind classes instead):\n"
    while IFS= read -r line; do
      issues+="  $line\n"
    done <<< "$inline_styles"
  fi

  # Check for className with CSS modules pattern when Tailwind should be used
  css_module=$(grep -n "styles\.\|classes\.\|css\." "$file_path" 2>/dev/null | head -3 || true)
  if [ -n "$css_module" ]; then
    issues+="CSS module references found (consider Tailwind utilities):\n"
    while IFS= read -r line; do
      issues+="  $line\n"
    done <<< "$css_module"
  fi
fi

# Output feedback
if [ -n "$issues" ]; then
  message="CSS Guard: found styling that should use Tailwind utilities in $(basename "$file_path")\n\n${issues}\nProject rules: Tailwind for ALL styling, CSS only for @keyframes animations."
  echo "{\"systemMessage\": \"$(echo -e "$message" | sed 's/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')\"}"
fi

exit 0
