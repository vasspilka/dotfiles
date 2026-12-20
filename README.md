# Dotfiles

Personal cross-platform dotfiles (macOS primary, Linux supported). Everything is symlinked to `~` via `install.sh`.

## Quick Start

```bash
# Link dotfiles only
./install.sh

# Fresh machine — install dependencies first
./install.sh --with-deps
```

`--with-deps` installs: Homebrew (mac), Oh My Zsh, Antigen, Starship, mise, fzf, jq, TPM.

After linking, restart your shell or `source ~/.zshrc`.

## What's Included

| File / Dir | Purpose |
|---|---|
| `.zshrc` | Zsh config — platform detection, PATH, plugins (Antigen), aliases |
| `.config/starship.toml` | Starship prompt (right-aligned clock) |
| `.config/cship.toml` | Claude Code statusline config |
| `.config/alacritty/` | Alacritty terminal config |
| `.tmux.conf` | tmux — `C-a` prefix, vi copy mode, TPM plugins |
| `.gitconfig` | Git — LFS, nvim editor, aliases (`lg`, `c`, `p`) |
| `.tool-versions` | mise-managed runtimes (erlang, elixir, rust, node, python, ruby) |
| `.vimrc` | Vim/Neovim base config |
| `.gitignore_global` | Global gitignore |
| `.claude/` | Claude Code config — global instructions, settings, keybindings, hooks, skills |
| `.pi/agent/` | Pi config — settings, shared global instructions, extensions |
| `install.sh` | Idempotent installer with platform detection |

## Shell Aliases

**Elixir/Phoenix** — `mt` (test), `ms` (server), `mxs` (iex server), `mck` (format+credo+dialyzer+test), `ashremigrate`

**Git** — `gamend`, `gitdeletemerged`

**Tools** — `dk`/`dkc` (docker), `cc` (claude), `e` (nvim)

## Secrets

Machine-local config goes in `~/.zprofile` — sourced by `.zshrc` but never symlinked or committed.

Claude Code/Pi auth, sessions, caches, histories, and other runtime state are intentionally not synced (for example `~/.claude.json`, `~/.pi/agent/auth.json`, and session directories).

## Vasilis Toolkit

Install from GitHub with the Codex CLI, then start a new session.

```sh
codex plugin marketplace add vasspilka/dotfiles
codex plugin add vasilis-toolkit@vasspilka
```

Run `./plugins/vasilis-toolkit/build.py` with Python 3 to refresh the packaged
skills and generate a versioned ZIP beside the script. Commit the packaged
skills with their sources for Git installs. The ZIP is ignored by Git.

### Codex Cloud

For a personal installation, upload `plugins/vasilis-toolkit/vasilis-toolkit-0.2.0.zip`
in ChatGPT on the web under **Plugins → Add ZIP file** if available. Install
the plugin, start a new Cloud chat and type `$` to find `deep-review` or `browser-qa`.

Alternatively, add `vasspilka/dotfiles` to your Cloud environment and run the
following from the dotfiles checkout in its setup chat. Use one installation
method per environment to avoid duplicates.

```sh
mkdir -p "$HOME/.agents/skills"
cp -R plugins/vasilis-toolkit/skills/. "$HOME/.agents/skills/"
```

This updates matching files, so check for personal edits first. Publish the
environment and test in a new task. Repeat after pulling toolkit updates.

### Updating the toolkit

Edit the originals in `.claude/skills/`. List skill directories in `SKILLS`
and any required scripts or references in `SUPPORT_FILES` in the builder.
Bump the version in `plugins/vasilis-toolkit/plugin.json` and rebuild before
uploading an update. The toolkit includes the Phoenix version of `qa-check`.
