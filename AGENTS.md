# AGENTS.md

Instructions for AI coding agents working in or with this repository.

## What this repo is

A single shell file, `github-copilot-cli.sh`, that defines `cop*` aliases and seven small
functions around the GitHub Copilot CLI (`copilot`). There is no build, no tests, and no
dependencies. See `README.md` for what each shortcut does.

## Task: install `github-copilot-cli.sh` into the user's `~/.zshrc`

When a user asks you to install, set up, or enable the Copilot aliases, follow this
procedure. **Do not download, write, or edit anything until the user has confirmed the plan in
step 2.**

### 1. Decide the install path

- **Default:** `/Users/Shared/LDE/cli-aliases/github-copilot-cli.sh`
- Use the default unless the user names a different location.
- The default directory may not exist yet. Plan to create it with `mkdir -p`.

### 2. Ask and confirm before doing anything

Present the plan to the user in one short message and wait for an explicit yes. The plan must
state:

1. The source: `https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-github-copilot/main/github-copilot-cli.sh`
   (or the local checkout path if the repo is already cloned on this machine).
2. The destination file (the default path above, or the user's override).
3. That the shared loader block (step 4) will be appended to `~/.zshrc`, unless it is already
   there. It sources every `*.sh` file in the directory, not only `github-copilot-cli.sh`, so list any other
   `*.sh` files already present.
4. Whether the destination file already exists and will be overwritten.
5. Whether `~/.zshrc` already contains the loader (if so, you will not add a duplicate), or an
   older line that sources only `github-copilot-cli.sh` (if so, ask whether to remove it).
6. Whether any other sourced file defines the same names. Check with
   `grep -nE '(alias )?cop[a-z-]*(=|\(\))' ~/.zshrc "$(dirname "$DEST")"/*.sh`. Whichever file is sourced
   last wins, so name each overlap and say which definition will take effect.
7. Whether any shortcut shadows an installed command. Check with
   `command -v cop copy copa copd copp`, and say so if anything is found.

Offer the user the chance to change the destination path. If the user declines or does not
answer, stop. Do not proceed on an assumed yes.

### 3. Pull the file

Only after confirmation:

```sh
mkdir -p "$(dirname "$DEST")"
curl -fsSL https://raw.githubusercontent.com/carlosmarte/LDE-cli-alias-github-copilot/main/github-copilot-cli.sh -o "$DEST"
```

If the repo is already cloned locally, copying `github-copilot-cli.sh` from the checkout is acceptable instead
of `curl`. If `curl` fails, report the error and stop. Do not fall back to writing the aliases
from memory.

Sanity-check the download before installing it: the file should be plain text containing only
comments, the `COPILOT_BIN` and `COP_AGENT` assignments, `alias cop...` lines, one `unalias` line, and
the functions `copsc`, `copysc`, `copq`, `copqd`, `cop-review`, `copw` and `copdb`. If it contains anything else, stop and show it
to the user.

### 4. Wire it into `~/.zshrc`

All `LDE-cli-alias-*` repos share one loader block, which sources every `*.sh` file in
`/Users/Shared/LDE/cli-aliases/`. First check what is already there:

```sh
grep -nE 'github-copilot-cli\.sh|cli-aliases' ~/.zshrc
```

- **The loader, or another loop over that directory, is present:** do not add it again.
- **A line sources only `github-copilot-cli.sh`:** with the loader, the file would load twice. Ask the user
  whether to remove that line, and remove nothing else.
- **No loader:** append it:

```sh
grep -qF '>>> LDE cli-aliases loader >>>' ~/.zshrc || cat >> ~/.zshrc <<'ZSH'

# >>> LDE cli-aliases loader >>>
# Sources every LDE-cli-alias-* file; (N) = no error when the folder is empty or missing
for _lde_alias_file in /Users/Shared/LDE/cli-aliases/*.sh(N); do
  source "$_lde_alias_file"
done
unset _lde_alias_file
# <<< LDE cli-aliases loader <<<
ZSH
```

**Warnings. Tell the user about any that apply:**

- **Add it once.** Never add a second loader or a per-repo `source` line for this directory.
- **Every `*.sh` file in the directory runs in every new terminal.** Name any file there that you
  did not install, and do not make the directory writable by other users.
- **Name clashes: the last file wins.** Files load in alphabetical order.
- **Keep the files fast.** Commands that run while a file loads slow down every new terminal.
- **zsh only.** `(N)` is a syntax error in bash. For `~/.bashrc`, use the bash version in
  `README.md`.

If the user chose a destination outside that directory, the loader will not find it. Append a
guarded line for that file instead: `[ -f "/their/path/github-copilot-cli.sh" ] && source "/their/path/github-copilot-cli.sh"`.

Append only, apart from an older line the user agreed to remove. Do not rewrite or reorder other
content in `~/.zshrc`, and do not touch `~/.zprofile`, `~/.bashrc`, or any other shell file unless
the user asks.

### 5. Check the prerequisites

```sh
command -v copilot || ls -l "$HOME/.local/bin/copilot"
ls ~/.copilot/agents .github/agents 2>/dev/null
```

- If the Copilot CLI is not installed, say so. The aliases are harmless but will not run. Do not
  install it unless the user asks.
- If there is no `autonomous` agent, tell the user that `copa` and `copac` need one, or need
  `COP_AGENT` set to an existing agent. Do not create an agent unless the user asks.

### 6. Verify

Load the file in a clean zsh so the user's current shell and other alias files are not involved:

```sh
zsh -fc 'source "$1" && alias | grep -cE "^cop" && whence -w copsc copysc copq copqd cop-review copw copdb' _ "$DEST"
```

Expect `36`, followed by seven lines ending in `function`. Then tell the user to run
`source ~/.zshrc` or open a new terminal, and show them `copc` and `copl` as the two shortcuts to
try first.

Do not launch an interactive session, a headless query (`copp`, `copj`, `copx`, `copq`, `copqd`,
`cop-trust`, `cop-share`, `cop-review`), `copw`, `cop-login` or `cop-update` to verify the install.
Those start real sessions, spend AI credits, create branches, change the login or change the
installed CLI.

### Summary of guard rails

- Default destination: `/Users/Shared/LDE/cli-aliases/github-copilot-cli.sh`.
- Always ask and confirm before pulling the file and before editing `~/.zshrc`.
- Never overwrite an existing destination file or `~/.zshrc` line without saying so first.
- Append to `~/.zshrc`; never rewrite it. Add the shared loader at most once.
- Never remove the shared loader when uninstalling a single alias file.
- Never delete or edit another alias file to resolve a name overlap without the user's say-so.

## Task: update an existing install

Re-run step 3 to the same destination (confirm first, since it overwrites), then step 6.
`~/.zshrc` does not need to change.

## Task: uninstall

Confirm first, then delete the destination file. Leave the loader in `~/.zshrc`, because other
`LDE-cli-alias-*` files use it. Remove only a line that sources `github-copilot-cli.sh` by name, if there is one.

## Using the shortcuts as an agent

Shell aliases are not loaded in the non-interactive shells agents run commands in. If a user
asks you to run one, run the underlying `copilot` command from the README table instead. Do not add
`--allow-all-tools`, `--allow-all` or `--yolo` to a command unless the user asked for the shortcut
that includes it.

## Editing `github-copilot-cli.sh`

- Keep the naming matrix: `cop` prefix, then `c`, `r`, `i`, `l`, `a`, `y`, `yy`, `s`, `p` suffixes.
  Longer, less frequent shortcuts use `cop-<word>`.
- Never define an alias or function named `copilot`. It would shadow the binary.
- Keep each alias on one line, single-quoted, with a trailing `#` comment. Single quotes make
  `$COPILOT_BIN` expand when the alias runs, which keeps paths with spaces intact.
- Use a function only when an alias cannot do the job, and add its name to the `unalias` line.
- Keep flags that take the user's next argument (`-p`, `-i`, `--resume`, `--add-dir`,
  `--max-ai-credits`) last.
- The file must keep working in both zsh and bash.
- Check every flag against `copilot --help`, and every model against `copilot help config`, before
  adding it. To check that flags parse without starting a session, append `help billing`, leaving out
  `-p`, `-i` and `--resume`.
- Keep the README tables and the expected alias count in step 6 in sync with the file.
