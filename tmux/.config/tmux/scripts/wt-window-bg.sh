#!/usr/bin/env bash
# prefix + W handler (background variant). Runs inside `tmux display-popup`,
# started in the current pane's directory.
# Same session creation as wt-window-fg.sh, then sends an agent + task to the
# AI window (index 3). Does NOT switch the client.
#
# Branch and task are read here rather than through tmux's command-prompt:
# its %1/%2 substitution is not escaped, so a quote in the task (e.g.
# "fix l'alignement") broke the run-shell command silently.

set -euo pipefail

# Ctrl-C at the prompts cancels cleanly (popup closes).
trap 'exit 0' INT

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  tmux display-message "🌿 wt: not a git repo - open a project first"
  exit 0
fi

# Detect agent. Precedence: $WT_AGENT > claude > opencode > error.
if [[ -n "${WT_AGENT:-}" ]]; then
  agent="$WT_AGENT"
elif command -v claude >/dev/null 2>&1; then
  agent=claude
elif command -v opencode >/dev/null 2>&1; then
  agent=opencode
else
  tmux display-message "wt-window-bg: no AI agent found (set WT_AGENT, install claude/opencode)"
  exit 1
fi

read -erp "Branch: " branch
[[ -z "$branch" ]] && exit 0
read -erp "Task:   " task

# New branch: create the worktree. Existing branch: worktrunk errors on
# --create, so fall back to a plain switch. --base=@ branches off the current
# worktree (ignored when the branch exists).
wt switch --create "$branch" --no-cd --base=@ 2>/dev/null ||
  wt switch "$branch" --no-cd

read -r repo_path worktree_path <<<"$(wt list --format=json | jq -r --arg br "$branch" '
  [
    (.items[] | select(.worktree.main).worktree.path),
    (.items[] | select(.branch == $br).worktree.path)
  ] | @tsv')"
repo=$(basename "$repo_path")

# Ensure the session exists and capture its resolved name (handles main vs WT).
session=$(~/.config/worktrunk/scripts/wt-ensure-session.sh "$repo" "$branch" "$worktree_path")

# Build the agent invocation for the session's shell (zsh). The task goes in
# single quotes: nothing expands there, not even '!' — zsh runs history
# expansion inside double quotes, so a task ending in "!" broke the command.
# An embedded ' becomes '\''.
if [[ -n "$task" ]]; then
  esc=${task//\'/\'\\\'\'}
  if [[ $agent == "opencode" ]]; then
    cmd="$agent run '$esc'"
  else
    cmd="$agent '$esc'"
  fi
else
  cmd="$agent"
fi

# Wait for the shell's first prompt in window 3 before sending the agent
# command, so the keys don't arrive while the shell is still initializing.
# Polling for the prompt character (❯, starship in zsh and nushell's vi
# insert indicator) is enough; ~4s is plenty even on cold start.
for _ in {1..40}; do
  if tmux capture-pane -t "=$session:3" -p 2>/dev/null | grep -q '❯'; then
    break
  fi
  sleep 0.1
done

tmux send-keys -t "=$session:3" "$cmd" Enter
tmux display-message "🌿 worktree '$branch' running $agent in background session"
