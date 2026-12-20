#!/usr/bin/env bash
# Create a brain entry from the template so the agent never has to read the template.
# Usage: scripts/gr/new-entry.sh <type> <slug> "<one-line summary>"
# Types: goal task bug decision milestone delivery request lesson
set -euo pipefail
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 1

type="${1:?usage: new-entry.sh <type> <slug> \"<summary>\"}"
slug="${2:?slug required}"
summary="${3:?summary required}"

case "$type" in
  goal) dir=context ;;
  task) dir=tasks ;;
  bug) dir=bugs ;;
  decision) dir=decisions ;;
  milestone) dir=milestones ;;
  delivery) dir=deliveries ;;
  request) dir=requests ;;
  lesson) dir=lessons ;;
  *) echo "invalid type: $type"; exit 2 ;;
esac
[[ "$slug" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "slug must be lowercase letters, digits and dashes"; exit 2; }
case "$summary" in *$'\n'*|*$'\r'*) echo "summary must be one line"; exit 2 ;; esac
[ "${#summary}" -le 120 ] || { echo "summary must be <=120 characters"; exit 2; }

day="$(date +%Y-%m-%d)"
id="$type-$(date +%Y%m%d)-$slug"
file="brain/$dir/$day-$slug.md"
[ -e "$file" ] && { echo "exists: $file"; exit 1; }
mkdir -p "brain/$dir"

content="$(cat brain/_templates/entry.md)"
content="${content//'{{id}}'/"$id"}"
content="${content//'{{type}}'/"$type"}"
content="${content//'{{date}}'/"$day"}"
content="${content//'{{summary}}'/"$summary"}"
printf '%s\n' "$content" > "$file"
echo "$file"
