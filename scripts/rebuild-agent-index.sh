#!/usr/bin/env bash
# Rebuild the AGENT-INDEX.md after installing new agents
set -uo pipefail

AGENTS_DIR="${HOME}/.claude/agents"
INDEX_FILE="${AGENTS_DIR}/AGENT-INDEX.md"

echo "# Available Agents Index" > "$INDEX_FILE"
echo "" >> "$INDEX_FILE"
echo "Auto-generated index of all installed agents." >> "$INDEX_FILE"
echo "" >> "$INDEX_FILE"

find "$AGENTS_DIR" -name "*.md" \
  -not -name "README.md" \
  -not -name "CONTRIBUTING.md" \
  -not -name "LICENSE" \
  -not -name "AGENT-INDEX.md" \
  -not -name "QUICKSTART.md" | while read -r f; do
  name=$(grep "^name:" "$f" | head -1 | sed 's/^name: //')
  desc=$(grep "^description:" "$f" | head -1 | sed 's/^description: //' | cut -c1-150)
  # Get category from parent dir, or filename prefix for flat files
  rel=$(echo "$f" | sed "s|${AGENTS_DIR}/||")
  if echo "$rel" | grep -q '/'; then
    category=$(echo "$rel" | cut -d'/' -f1)
  else
    category=$(echo "$rel" | sed 's/-.*//')
  fi
  [ -n "$name" ] && echo "- **${name}** [${category}]: ${desc}"
done | sort -u -t']' -k1,1 >> "$INDEX_FILE"

count=$(grep -c "^\- \*\*" "$INDEX_FILE" || true)
echo "Agent index rebuilt: ${count} agents"
