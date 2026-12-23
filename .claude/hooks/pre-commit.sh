#!/usr/bin/env bash
# PreToolUse hook: runs checks only when the Bash command is a git commit. Fails open.
payload=$(cat)
case "$payload" in
  *"git commit"*) ;;
  *) exit 0 ;;
esac
if ! command -v git >/dev/null 2>&1 || ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "pre-commit hook: git repo not found, skipping checks" >&2
  exit 0
fi
staged=$(git diff --cached --name-only 2>/dev/null)
[ -z "$staged" ] && exit 0
fail=0
# Docs-only repo today: validate staged markdown is non-empty and has no TODO placeholders in docs/.
for f in $staged; do
  case "$f" in
    docs/*.md)
      [ -s "$f" ] || { echo "pre-commit: $f is empty" >&2; fail=1; }
      if grep -n -w -E 'TBD|TODO' "$f" >/dev/null 2>&1; then echo "pre-commit: TBD/TODO found in $f" >&2; fail=1; fi
      ;;
  esac
done
# <TODO: add type check, lint on staged files and scoped tests once code and toolchains exist (see docs/04-LLD.md §43-§44)>
[ "$fail" -eq 0 ] || { echo "pre-commit checks failed" >&2; exit 2; }
exit 0
