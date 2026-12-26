# LDE-cli-alias-github-copilot

Shell aliases around the GitHub Copilot CLI (`copilot`) so common launch modes are a few
keystrokes: continue, resume, plan, autopilot, auto-approve, sandbox, max effort, fleet, and
one-shot queries. Everything lives in a single file,
[`github-copilot-cli.sh`](github-copilot-cli.sh), and works in zsh and bash.

This is the `copilot` counterpart of
[LDE-cli-alias-antigravity](https://github.com/carlosmarte/LDE-cli-alias-antigravity) and
[LDE-cli-alias-claude](https://github.com/carlosmarte/LDE-cli-alias-claude). The shortcut names come
from the
[GitHub Copilot CLI Aliases Guide](https://github.com/carlosmarte/LDE-agent-harness-cli-aliases/blob/main/github-copilot-cli-aliases.md).
Flags were checked against Copilot CLI 1.0.129.

## Prerequisites

Install the CLI with `npm install -g @github/copilot` or `brew install copilot-cli`, then run
`copilot login` once.

## Naming matrix

Shortcuts start with `cop`. Suffixes combine, for example `copyc` is auto-approve + continue.
Nothing redefines `copilot` itself, so scripts and `copilot <subcommand>` keep working.

| Suffix | Flag |
|---|---|
| `c` | `--continue` (most recent session) |
| `r` | `--resume` (picker, or session id / name) |
| `i` | `-i` (seed an interactive session with a prompt) |
| `l` | `--plan` |
| `a` | `--allow-all-tools --agent=$COP_AGENT` (custom agent) |
| `y` | `--allow-all-tools` (paths and URLs still ask) |
| `yy` | `--yolo` (tools, paths and URLs) |
| `s` | `--sandbox` (shell commands run in the OS-level sandbox) |
| `p` | `-s -p` (headless, prints only the response) |

> [!WARNING]
> `copy*`, `copsy*`, `copa*`, `copmaxy*`, `copx`, `copqd`, `copysc`, `copw` and `cop-fleet` run
> every tool without asking, including shell commands. `copyy` and `copyyc` also drop the path and
> URL checks. Use those two only in a disposable environment.

## Differences from the `agy` and `claude` shortcuts

- **`copp` is headless, not plan.** `agp` and `clp` start plan mode; here that is `copl`.
- **`copa` is a custom agent, not auto mode.** Autopilot mode is `copauto`.
- **`copy` is not full bypass.** It approves tools only. Full bypass is `copyy`.
- **Resume has a picker.** `copr` with no value opens it, so there is no `fzf` helper.
- **`--continue` can leave the directory.** It prefers the current branch, repository or folder but
  falls back to any session. `copsc` only resumes a session from the current directory.

| Workflow | Claude | Antigravity | Copilot |
|---|---|---|---|
| Fresh session | `cl` | `ag` | `cop` |
| Continue latest | `clc` | `agc` | `copc` |
| Resume picker / by id | `clr` | `agrf` / `agr <id>` | `copr` / `copr <id>` |
| Seed interactive prompt | `cl "prompt"` | `agi "prompt"` | `copi "prompt"` |
| Plan | `clp` | `agp` | `copl` |
| Tools approved, fresh / continue | none | none | `copy` / `copyc` |
| Full bypass, fresh / continue | `cldy` / `cldyc` | `agyy` / `agyyc` | `copyy` / `copyyc` |
| Sandboxed, auto-approved | none | `agys` / `agysc` | `copsy` / `copsyc` |
| Worktree | `clw` | none | `copw` |
| Debug session | `cld` | `agd` | `copdb` |
| Smart continue | `clsc` | `agsc` | `copsc` |
| Fast one-shot | `clq "prompt"` | `agq prompt` | `copq prompt` |

## Aliases

`copilot` below stands for `$COPILOT_BIN`, and `<tools>` stands for `--allow-all-tools`.

| Alias | Runs | What it does |
|---|---|---|
| `cop` | `copilot` | Starts a fresh session. |
| `copc` | `copilot --continue` | Continues the most recent session. |
| `copr` | `copilot --resume` | Opens the session picker, or resumes by id or name. |
| `copi` | `copilot -i` | Starts an interactive session seeded with a prompt. |
| `copl` | `copilot --plan` | Fresh session in plan mode. |
| `copauto` | `copilot --autopilot` | Autopilot mode. Requests that would prompt are denied. |
| `copy` | `copilot <tools>` | Fresh session, tools auto-approved. |
| `copyc` | `copilot <tools> --continue` | Continue, tools auto-approved. |
| `copyr` | `copilot <tools> --resume` | Picker or resume by id, tools auto-approved. |
| `copyi` | `copilot <tools> -i` | Seeded with a prompt, tools auto-approved. |
| `copyy` | `copilot --yolo` | Fresh session, tools, paths and URLs all approved. |
| `copyyc` | `copilot --yolo --continue` | Continue, tools, paths and URLs all approved. |
| `cops` | `copilot --sandbox` | Fresh sandboxed session, standard permissions. |
| `copsy` | `copilot --sandbox <tools>` | Fresh sandboxed session, tools auto-approved. |
| `copsyc` | `copilot --sandbox <tools> --continue` | Continue, sandboxed, tools auto-approved. |
| `copa` | `copilot <tools> --agent=$COP_AGENT` | Fresh session with your custom agent. |
| `copac` | `copilot <tools> --agent=$COP_AGENT --continue` | Continue with your custom agent. |
| `copp` | `copilot -s -p` | One-shot prompt, prints only the response. |
| `copj` | `copilot -s --output-format=json -p` | One-shot prompt, JSONL output. |
| `copx` | `copilot <tools> --no-ask-user -s -p` | Unattended one-shot run, tools auto-approved. |
| `cop-trust` | `copilot --trust-folder -p` | One-shot run that trusts this folder's hooks and MCP servers. |
| `cop-share` | `copilot --share=./copilot-session.md -p` | One-shot run that saves its transcript to markdown. |
| `copmax` | `copilot --reasoning-effort max` | Fresh session at `max` effort. |
| `copmaxy` | `copilot --reasoning-effort max <tools>` | `max` effort, tools auto-approved. |
| `copmaxyc` | `copilot --reasoning-effort max <tools> --continue` | Continue, `max` effort, tools auto-approved. |
| `cop-haiku` | `copilot --model=claude-haiku-5.5` | Pins the session to Claude Haiku 5.5. |
| `cop-sonnet` | `copilot --model=claude-sonnet-5.5` | Pins the session to Claude Sonnet 5.5. |
| `cop-fleet` | `copilot <tools> --fleet -i` | Runs a prompt across parallel subagents. |
| `cop-budget` | `copilot --max-ai-credits` | Caps AI credits: `cop-budget 50` (minimum 30). |
| `copd` | `copilot --add-dir` | Allows one extra directory: `copd ../sibling`. |
| `cop-safe` | `copilot --deny-tool=...` | Denies `rm` and `git push`. Add `--allow-all-tools` for a fast session that still refuses them. |
| `copls` | `copilot sessions list` | Lists saved sessions. |
| `copmcp` | `copilot mcp` | Manages MCP servers. |
| `cop-config` | `copilot config --list` | Shows your settings. |
| `cop-login` | `copilot login` | Authenticates with Copilot. |
| `cop-update` | `copilot update` | Updates the CLI. |

Supported effort levels and available models depend on your plan and the model.

## Functions

| Function | What it does |
|---|---|
| `copsc` | Resumes the latest session saved for the current directory, or starts fresh if there is none. |
| `copysc` | The same, with tools auto-approved. |
| `copq question` | One-shot headless answer at `low` effort. Tools that need approval are denied. |
| `copqd question` | One-shot headless answer at `xhigh` effort with tools auto-approved. |
| `cop-review [base]` | Reviews the diff between `base` (default `main`) and `HEAD`, printed to stdout. |
| `copw [branch]` | Creates a git worktree beside the repository and starts a session there, tools auto-approved. |
| `copdb` | Starts a session that writes debug logs to `$TMPDIR/copilot-debug-<timestamp>/` and prints the path. |

`copq` and `copqd` join all their arguments into one prompt, so quotes are optional. The `-p`
aliases (`copp`, `copj`, `copx`, `cop-trust`, `cop-share`) take one quoted prompt. To include a
file, put it in the prompt: `copp "Summarize these errors: $(cat error.log)"`.

`copw` leaves the worktree in place. Remove it with `git worktree remove <path>`.

## Custom agent

`copa` and `copac` need a custom agent, which this repo does not include. Create
`~/.copilot/agents/autonomous.agent.md` (all projects) or `.github/agents/autonomous.agent.md` (one
project), or set `COP_AGENT` to an agent you already have. See `copilot help agents`.

## Changes from the guide

- `cop-haiku` and `cop-sonnet` point at current models. `claude-sonnet-4.5` is no longer listed.
- `cop-share` adds `-p`, because `--share` only applies to non-interactive runs.
- `cop-fleet` adds `-i`, because `--fleet` needs a prompt.
- `cop-review` is a function, so the base branch can be changed.

## Configuration

Set a variable before the file is sourced to override it.

| Variable | Default | Purpose |
|---|---|---|
| `COPILOT_BIN` | `$HOME/.local/bin/copilot` if it exists, otherwise `copilot` from `PATH` | The Copilot CLI executable. |
| `COP_AGENT` | `autonomous` | The custom agent used by `copa` and `copac`. |

Paths containing spaces are supported.

## Install

The aliases are sourced from `~/.zshrc`. The recommended location for the file is
`/Users/Shared/LDE/cli-aliases/github-copilot-cli.sh` so it is shared across users on the machine.
The loader below reads only that folder; to keep the file elsewhere, source it directly.

```sh
mkdir -p /Users/Shared/LDE/cli-aliases
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-github-copilot/main/github-copilot-cli.sh \
  -o /Users/Shared/LDE/cli-aliases/github-copilot-cli.sh

# add the shared loader to ~/.zshrc, unless it is already there
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH

source ~/.zshrc
```

Or, if you have this repo cloned, source it straight from the checkout:

```sh
echo 'source /path/to/LDE-cli-alias-github-copilot/github-copilot-cli.sh' >> ~/.zshrc
```

### The `~/.zshrc` loader

One loader block in `~/.zshrc` serves every `LDE-cli-alias-*` repo. It sources each `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`, so adding another alias file needs no further `~/.zshrc` edit:

```zsh
# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
```

> [!WARNING]
> - **Add it once.** The block is shared by all `LDE-cli-alias-*` repos. Do not add one per repo.
> - **Remove older single-file lines.** If `~/.zshrc` still has a line such as
>   `[ -f /Users/Shared/LDE/cli-aliases/github-copilot-cli.sh ] && source ...`, delete it, or the file loads twice.
> - **Every `*.sh` file in the folder runs in every new terminal.** Keep only files you trust there,
>   and do not make the folder writable by other users. Other file types are ignored.
> - **Name clashes: the last file wins.** Files load in alphabetical order, so if two define the
>   same name, the later filename takes effect.
> - **Keep the files fast.** A command that runs while a file loads, such as `$(brew --prefix)` or
>   `eval "$(tool init)"`, slows down every new terminal. Put it inside a function instead.
> - **zsh only.** `(N)` is a syntax error in bash. In `~/.bashrc`, use the version below.

```bash
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh; do
  if [ -f "$_lde_alias_file" ]; then source "$_lde_alias_file"; fi
done
unset _lde_alias_file
```

### Installing with an AI agent

[`AGENTS.md`](AGENTS.md) contains step-by-step instructions for a coding agent (Claude Code,
Codex, Cursor, etc.) to install `github-copilot-cli.sh` into your `~/.zshrc`. The agent defaults to the shared
path above and asks for confirmation before downloading or editing anything.

## Update

Re-run the `curl` command above to overwrite the file with the latest version, then
`source ~/.zshrc` or open a new shell.

## Uninstall

Delete the file. Leave the loader in `~/.zshrc`, because other `LDE-cli-alias-*` files use it:

```sh
rm /Users/Shared/LDE/cli-aliases/github-copilot-cli.sh
```

## Verify

```sh
alias | grep -E '^(alias )?cop'
cop --version
alias copl         # shows the plan flag
copq say ok        # sends a real prompt and uses AI credits
```

## License

[MIT](LICENSE)
