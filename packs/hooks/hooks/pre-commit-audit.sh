#!/bin/bash
# Pre-commit audit hook
# Runs a quick check on staged files before git commit
# Trigger: PreToolUse on Bash (only when command contains "git commit")

set -euo pipefail

# Ensure jq is in PATH (winget install location)
export PATH="$PATH:$HOME/AppData/Local/Microsoft/WinGet/Links"

# Read stdin JSON
input=$(cat)

# Extract the command being run
command=$(echo "$input" | jq -r '.tool_input.command // empty')

# Only act on git commit commands
if [[ ! "$command" =~ git\ commit ]]; then
  exit 0
fi

# Get the working directory
cwd=$(echo "$input" | jq -r '.cwd // empty')
if [ -z "$cwd" ]; then
  exit 0
fi

cd "$cwd" 2>/dev/null || exit 0

# Get staged files
staged=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null)
if [ -z "$staged" ]; then
  exit 0
fi

issues=""
warn_count=0
critical_count=0

while IFS= read -r file; do
  # Skip non-existent files
  [ -f "$file" ] || continue

  # TypeScript/JavaScript checks
  if [[ "$file" =~ \.(ts|tsx|js|jsx)$ ]]; then
    # Critical: console.log left in code
    console_lines=$(grep -n "console\.log\|console\.debug" "$file" 2>/dev/null | head -3 || true)
    if [ -n "$console_lines" ]; then
      issues+="  [critical] console.log in $file:\n"
      while IFS= read -r line; do
        issues+="    $line\n"
      done <<< "$console_lines"
      ((critical_count++)) || true
    fi

    # Critical: 'any' type usage
    any_lines=$(grep -n ": any\b\|: any;" "$file" 2>/dev/null | grep -v "// eslint-disable\|// @ts-ignore\|//" | head -3 || true)
    if [ -n "$any_lines" ]; then
      issues+="  [critical] 'any' type in $file:\n"
      while IFS= read -r line; do
        issues+="    $line\n"
      done <<< "$any_lines"
      ((critical_count++)) || true
    fi

    # Warning: TODO/FIXME comments being committed
    todo_lines=$(grep -n "TODO\|FIXME\|HACK\|XXX" "$file" 2>/dev/null | head -3 || true)
    if [ -n "$todo_lines" ]; then
      issues+="  [warning] TODO/FIXME in $file:\n"
      while IFS= read -r line; do
        issues+="    $line\n"
      done <<< "$todo_lines"
      ((warn_count++)) || true
    fi
  fi

  # HTML/Template checks
  if [[ "$file" =~ \.(html|tsx|jsx|astro|vue)$ ]]; then
    # Warning: inline styles
    style_lines=$(grep -n 'style="' "$file" 2>/dev/null | head -3 || true)
    if [ -n "$style_lines" ]; then
      issues+="  [warning] Inline styles in $file (use Tailwind):\n"
      while IFS= read -r line; do
        issues+="    $line\n"
      done <<< "$style_lines"
      ((warn_count++)) || true
    fi
  fi

  # Check for secrets/sensitive data
  if grep -qiE "(password|secret|api_key|apikey|token|private_key)\s*[:=]\s*['\"][^'\"]+['\"]" "$file" 2>/dev/null; then
    issues+="  [critical] Possible secret/credential in $file\n"
    ((critical_count++)) || true
  fi

done <<< "$staged"

# Output results
if [ -n "$issues" ]; then
  # Build the JSON response with systemMessage
  message="Pre-commit audit: ${critical_count} critical, ${warn_count} warnings\n\n${issues}\nConsider fixing critical issues before committing."

  # Use systemMessage to provide feedback without blocking
  echo "{\"systemMessage\": \"$(echo -e "$message" | sed 's/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')\"}"
fi

exit 0
