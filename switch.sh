#!/usr/bin/env bash
#
# switch.sh — flip the live site between the two states of the secret-word challenge.
#
#   ./switch.sh open     # challenge running: secret word is live, reward available
#   ./switch.sh closed   # challenge ended: word removed, "already claimed" message
#
# How it works: the two full versions of index.html live on the branches
# `challenge-open` and `challenge-closed`. This script copies the chosen
# version onto `main` (what GitHub Pages serves), commits, and pushes.
# No force-push, no history rewriting. The secret word only ever exists on
# the `challenge-open` branch — it never lands on the live site when closed.
#
set -euo pipefail

MODE="${1:-}"
case "$MODE" in
  open)   SRC="challenge-open" ;;
  closed) SRC="challenge-closed" ;;
  *)
    echo "Usage: ./switch.sh open|closed"
    echo "  open    -> secret-word challenge is running (word live, reward available)"
    echo "  closed  -> challenge ended (word removed, 'already claimed' message)"
    exit 1
    ;;
esac

cd "$(dirname "$0")"

echo "Fetching latest..."
git fetch -q origin
git checkout -q main
git pull -q --ff-only origin main || true

# Pull just index.html from the chosen state branch onto main.
git checkout -q "origin/$SRC" -- index.html

if git diff --cached --quiet -- index.html; then
  echo "Live site is already in the '$MODE' state. Nothing to do."
  git reset -q
  exit 0
fi

git commit -q -m "Switch live site to $MODE state"
git push -q origin main

echo "Live site switched to '$MODE'. GitHub Pages will redeploy in ~1 minute."
