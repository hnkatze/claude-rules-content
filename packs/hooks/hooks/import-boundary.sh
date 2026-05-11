#!/bin/bash
# Import Boundary hook
# Detects cross-feature imports that violate feature isolation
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

# Only check TypeScript/JavaScript files
if [[ ! "$file_path" =~ \.(ts|tsx|js|jsx)$ ]]; then
  exit 0
fi

# Only check files inside a features/ directory
# Extract the current feature name
if [[ "$file_path" =~ features/([^/]+)/ ]]; then
  current_feature="${BASH_REMATCH[1]}"
else
  exit 0
fi

# Check for imports from other features
cross_imports=$(grep -nE "(from|import)\s+['\"].*features/" "$file_path" 2>/dev/null | grep -v "features/$current_feature" | head -5 || true)

if [ -z "$cross_imports" ]; then
  exit 0
fi

issues="Cross-feature imports detected in feature '$current_feature':\n"
while IFS= read -r line; do
  issues+="  $line\n"
done <<< "$cross_imports"
issues+="\nFeatures must be isolated. Move shared code to shared/ or core/."

message="Import Boundary: violation in $(basename "$file_path")\n\n${issues}"
echo "{\"systemMessage\": \"$(echo -e "$message" | sed 's/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')\"}"

exit 0
