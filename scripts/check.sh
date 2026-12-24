#!/usr/bin/env bash
# Checks the skills before a release: links, front matter, sizes. Changes nothing.
#   ./scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."
bad=0
err() { echo "ERROR: $*" >&2; bad=1; }

# 1. Every relative link in the skills and the README points at a real file.
while IFS=: read -r file link; do
  link="${link#](}"; link="${link%)}"; link="${link%%#*}"
  [[ -z "$link" || "$link" == http* || -e "$(dirname "$file")/$link" ]] || err "$file links to missing $link"
done < <(grep -roE '\]\([^) ]+\)' skills README.md --include='*.md')

# 2. Front matter loads, and each SKILL.md stays small.
for f in skills/*/SKILL.md; do
  name="$(basename "$(dirname "$f")")"
  desc="$(sed -n 's/^description: //p' "$f" | head -n 1 | tr -d '\r')"
  tr -d '\r' < "$f" | grep -qx "name: $name" || err "$f: name is not $name"
  [[ -n "$desc" && ${#desc} -le 1024 ]] || err "$f: description is missing or over 1024 characters"
  [[ "$desc" != *": "* ]] || err "$f: ': ' in the description breaks the YAML"
  # Claude Code keeps only the first 5,000 tokens (about 20,000 bytes) of a skill after compaction.
  bytes="$(wc -c < "$f")"
  [[ $bytes -le 20000 ]] || err "$f: $bytes bytes, over 20000"
  printf '%-13s SKILL.md ~%5d tokens, description ~%3d\n' "$name" $((bytes / 4)) $((${#desc} / 4))
done

[[ $bad -eq 0 ]] && echo "check: ok"
exit $bad
