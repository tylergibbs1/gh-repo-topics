#!/usr/bin/env bash
#
# Apply GitHub repo topics from a TSV mapping (repo<TAB>comma,separated,topics).
# Topics are ADDED to whatever a repo already has (idempotent). GitHub lowercases
# topic names and ignores duplicates, so re-running is safe.
#
# Usage:
#   scripts/apply-topics.sh [dry_run] [mapping_file]
#     dry_run       "true" (default) prints planned changes; "false" applies them
#     mapping_file  defaults to topics.tsv
#
# Auth: uses the gh CLI's current login, or GH_TOKEN if set. The token needs
# admin/write access to the target repos.
set -euo pipefail

OWNER="${OWNER:-tylergibbs1}"
DRY_RUN="${1:-${DRY_RUN:-true}}"
MAP="${2:-topics.tsv}"

[[ -f "$MAP" ]] || { echo "mapping file not found: $MAP" >&2; exit 1; }

applied=0 failed=0
while IFS=$'\t' read -r repo topics || [[ -n "${repo:-}" ]]; do
  # Skip blanks and comments.
  [[ -z "${repo// /}" || "$repo" == \#* ]] && continue

  args=()
  IFS=',' read -ra parts <<< "$topics"
  for t in "${parts[@]}"; do
    t="$(printf '%s' "$t" | tr '[:upper:]' '[:lower:]' | xargs)"
    [[ -n "$t" ]] && args+=(--add-topic "$t")
  done
  [[ ${#args[@]} -eq 0 ]] && continue

  if [[ "$DRY_RUN" == "true" ]]; then
    printf '[dry-run] %s <- %s\n' "$repo" "$topics"
    continue
  fi

  if gh repo edit "$OWNER/$repo" "${args[@]}" >/dev/null 2>&1; then
    printf '[ok]   %s\n' "$repo"
    applied=$((applied + 1))
  else
    printf '[FAIL] %s\n' "$repo" >&2
    failed=$((failed + 1))
  fi
done < "$MAP"

if [[ "$DRY_RUN" != "true" ]]; then
  printf '\nDone: applied=%d failed=%d\n' "$applied" "$failed"
  [[ $failed -eq 0 ]] || exit 1
fi
