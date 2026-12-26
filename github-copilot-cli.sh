# GitHub Copilot CLI (copilot) shell shortcuts (zsh / bash). Source this file from ~/.zshrc or ~/.bashrc.

# ------------------------------------------------------------------------------
# Copilot — Base Variables (set before sourcing to override)
# ------------------------------------------------------------------------------
if [ -z "${COPILOT_BIN:-}" ]; then
  if [ -x "$HOME/.local/bin/copilot" ]; then
    COPILOT_BIN="$HOME/.local/bin/copilot"
  else
    COPILOT_BIN="copilot"   # fall back to whatever is on PATH
  fi
fi
COP_AGENT="${COP_AGENT:-autonomous}"   # custom agent used by copa / copac

# Aliases below are single-quoted so the variables expand when the alias runs.
# That keeps argument boundaries intact, including paths that contain spaces.
# Nothing here redefines `copilot` itself, so scripts and `copilot <subcommand>` keep working.

# ------------------------------------------------------------------------------
# Core Shortcuts (Consistent Naming Matrix)
#   c  = --continue (most recent session)
#   r  = --resume   (picker, or by session id / name)
#   i  = -i         (seed an interactive session with a prompt)
#   l  = --plan
#   a  = --allow-all-tools --agent=$COP_AGENT
#   y  = --allow-all-tools (paths and URLs still ask)
#   yy = --yolo            (tools + paths + URLs)
#   s  = --sandbox  (shell commands run in the OS-level sandbox)
#   p  = -s -p      (headless, prints only the response)
# ------------------------------------------------------------------------------
alias cop='"$COPILOT_BIN"'   # fresh session
alias copc='"$COPILOT_BIN" --continue'   # continue the most recent session
alias copr='"$COPILOT_BIN" --resume'   # session picker, or resume by id / name
alias copi='"$COPILOT_BIN" -i'   # interactive session seeded with a prompt

# Execution Modes
alias copl='"$COPILOT_BIN" --plan'   # fresh session in plan mode
alias copauto='"$COPILOT_BIN" --autopilot'   # autopilot mode, standard permissions

# Auto-approve Tools
alias copy='"$COPILOT_BIN" --allow-all-tools'   # tools auto-approved, fresh
alias copyc='"$COPILOT_BIN" --allow-all-tools --continue'   # tools auto-approved, continue
alias copyr='"$COPILOT_BIN" --allow-all-tools --resume'   # tools auto-approved, picker / resume by id
alias copyi='"$COPILOT_BIN" --allow-all-tools -i'   # tools auto-approved, seeded with a prompt

# Bypass Everything (YOLO: tools, paths and URLs)
alias copyy='"$COPILOT_BIN" --yolo'   # YOLO fresh
alias copyyc='"$COPILOT_BIN" --yolo --continue'   # YOLO continue

# Sandboxed
alias cops='"$COPILOT_BIN" --sandbox'   # sandboxed, standard permissions
alias copsy='"$COPILOT_BIN" --sandbox --allow-all-tools'   # sandboxed, tools auto-approved
alias copsyc='"$COPILOT_BIN" --sandbox --allow-all-tools --continue'   # the same, continue

# Custom agent (needs ~/.copilot/agents/<name>.agent.md or .github/agents/<name>.agent.md)
alias copa='"$COPILOT_BIN" --allow-all-tools --agent="$COP_AGENT"'   # custom agent, fresh
alias copac='"$COPILOT_BIN" --allow-all-tools --agent="$COP_AGENT" --continue'   # custom agent, continue

# ------------------------------------------------------------------------------
# Scripting (Non-Interactive): each takes one quoted prompt
# ------------------------------------------------------------------------------
alias copp='"$COPILOT_BIN" -s -p'   # print only the response
alias copj='"$COPILOT_BIN" -s --output-format=json -p'   # JSONL output
alias copx='"$COPILOT_BIN" --allow-all-tools --no-ask-user -s -p'   # unattended, tools auto-approved
alias cop-trust='"$COPILOT_BIN" --trust-folder -p'   # trust this folder's config for one run
alias cop-share='"$COPILOT_BIN" --share=./copilot-session.md -p'   # one run, transcript saved to markdown

# ------------------------------------------------------------------------------
# Model, Effort, Parallelism & Cost
# ------------------------------------------------------------------------------
alias copmax='"$COPILOT_BIN" --reasoning-effort max'   # max effort fresh
alias copmaxy='"$COPILOT_BIN" --reasoning-effort max --allow-all-tools'   # max effort, tools auto-approved
alias copmaxyc='"$COPILOT_BIN" --reasoning-effort max --allow-all-tools --continue'   # the same, continue
alias cop-haiku='"$COPILOT_BIN" --model=claude-haiku-5.5'   # pin a fast model
alias cop-sonnet='"$COPILOT_BIN" --model=claude-sonnet-5.5'   # pin a balanced model
alias cop-fleet='"$COPILOT_BIN" --allow-all-tools --fleet -i'   # parallel subagents, seeded with a prompt
alias cop-budget='"$COPILOT_BIN" --max-ai-credits'   # cap AI credits for the session (minimum 30)

# ------------------------------------------------------------------------------
# Safety & Scope
# ------------------------------------------------------------------------------
alias copd='"$COPILOT_BIN" --add-dir'   # allow one extra directory
alias cop-safe='"$COPILOT_BIN" --deny-tool="shell(rm)" --deny-tool="shell(git push)"'   # deny rm and git push

# ------------------------------------------------------------------------------
# Subcommand & Inspection Helpers
# ------------------------------------------------------------------------------
alias copls='"$COPILOT_BIN" sessions list'   # list saved sessions
alias copmcp='"$COPILOT_BIN" mcp'   # manage MCP servers
alias cop-config='"$COPILOT_BIN" config --list'   # show settings
alias cop-login='"$COPILOT_BIN" login'   # authenticate
alias cop-update='"$COPILOT_BIN" update'   # update the CLI

# ------------------------------------------------------------------------------
# Smart Functions (Handle edge cases aliases cannot)
# ------------------------------------------------------------------------------
# Drop same-named aliases from other alias files, or the definitions below fail to parse.
unalias copsc copysc copq copqd copw copdb cop-review 2>/dev/null

# Smart Continue: resumes the latest session saved for this directory, or starts fresh.
# Unlike --continue, it never falls back to a session from another directory.
copsc() {
  local sid
  sid=$("$COPILOT_BIN" sessions list --cwd "$PWD" --limit 1 2>/dev/null \
    | awk -F '\t' 'NR == 2 && $1 != "-" { print $1 }')
  if [ -n "$sid" ]; then
    "$COPILOT_BIN" --resume="$sid" "$@"
  else
    "$COPILOT_BIN" "$@"
  fi
}

# Smart Continue with tools auto-approved
copysc() {
  copsc --allow-all-tools "$@"
}

# Quick one-shot headless query: low effort, tools that need approval are denied.
# All arguments are joined into the prompt, so quotes are optional.
copq() {
  "$COPILOT_BIN" --reasoning-effort low --no-ask-user -s -p "$*"
}

# Deep one-shot headless query: xhigh effort, tools auto-approved
copqd() {
  "$COPILOT_BIN" --reasoning-effort xhigh --allow-all-tools --no-ask-user -s -p "$*"
}

# Review the current branch against a base branch (default: main), printed to stdout
cop-review() {
  "$COPILOT_BIN" -s -p "Review the diff between ${1:-main} and HEAD for bugs, risks, and missing tests. Be specific with file and line references."
}

# New git worktree beside the repository, with tools auto-approved: copw [branch]
copw() {
  local root branch dir
  root=$(git rev-parse --show-toplevel) || return
  branch="${1:-copilot/$(date +%Y%m%d-%H%M%S)}"
  dir="$(dirname "$root")/$(basename "$root")-$(printf '%s' "$branch" | tr '/' '-')"
  git worktree add -b "$branch" "$dir" && (cd "$dir" && "$COPILOT_BIN" --allow-all-tools)
}

# Debug session: writes debug logs to a timestamped directory and prints its path
copdb() {
  local logdir
  logdir="${TMPDIR:-/tmp}"
  logdir="${logdir%/}/copilot-debug-$(date +%Y%m%d-%H%M%S)"
  echo "Logging copilot session to: $logdir"
  "$COPILOT_BIN" --log-level debug --log-dir "$logdir" "$@"
}
