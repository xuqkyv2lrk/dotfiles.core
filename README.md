<div align="center">
<img src="./dotfile.png" alt="dotfiles.core" width="140px" />
<h3>dotfiles.core</h3>
<p>Program configurations for zsh, vim, tmux, and more — managed with GNU Stow.</p>
<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-BSD%203--Clause-blue.svg" alt="License" /></a>
  <a href="https://gitlab.com/wd2nf8gqct/dotfiles.core"><img src="https://img.shields.io/badge/GitLab-Main-orange.svg?logo=gitlab" alt="GitLab" /></a>
  <a href="https://github.com/xuqkyv2lrk/dotfiles.core"><img src="https://img.shields.io/badge/GitHub-Mirror-black.svg?logo=github" alt="GitHub Mirror" /></a>
  <a href="https://codeberg.org/iw8knmadd5/dotfiles.core"><img src="https://img.shields.io/badge/Codeberg-Mirror-2185D0.svg?logo=codeberg" alt="Codeberg Mirror" /></a>
</p>
<p>
  <a href="https://archlinux.org"><img src="https://img.shields.io/badge/Arch%20Linux-1793D1?logo=arch-linux&logoColor=fff&style=flat" alt="Arch Linux" /></a>
  <a href="https://ubuntu.com"><img src="https://img.shields.io/badge/Ubuntu-E95420?style=flat&logo=ubuntu&logoColor=white" alt="Ubuntu" /></a>
</p>
</div>

## What is this?

Configuration files for the programs I use daily. Each directory is a [GNU Stow](https://www.gnu.org/software/stow/) package that symlinks its contents into `$HOME`.

For full machine setup — package installation, hardware configuration, and bootstrapping — see [dotfiles.bootstrap](https://gitlab.com/wd2nf8gqct/dotfiles.bootstrap), or run `bash <(curl -fsSL dots.ethi.cz/boot)` on a fresh machine.

## Usage

```bash
git clone https://gitlab.com/wd2nf8gqct/dotfiles.core.git ~/.dotfiles.core
cd ~/.dotfiles.core
```

Stow everything at once:

```bash
stow */
```

Or stow individual modules:

```bash
stow vim
stow zsh
stow tmux
```

To switch all dotfiles repos (and submodules) from HTTPS to SSH after stowing `zsh`:

```bash
dotfiles-use-ssh
```

Prompts for a remote prefix — enter `git@gitlab.com` or an SSH config alias (e.g. `gitlab`).
Applies to all dotfiles repos and any submodules in one shot.

## Cheatsheets

`.cheatsheets/` holds one Markdown file per tool covering its keybindings
(plus a few non-obvious defaults). It's dot-prefixed on purpose so `stow */`
skips it — nothing in there gets symlinked into `$HOME`.

View one with `cheat <tool>` (renders via `glow`, defined in
`zsh/.config/zsh/functions.zsh`), or run `cheat` with no argument to list
what's available.

## Git hooks

`.git-hooks/` holds two hooks that `gitconfig` turns on for every repo: `commit-msg` rejects messages that credit an AI
tool or a co-author, and `pre-push` stops unsigned commits of our own. They need git 2.54 or later and run beside a
repo's own hooks. `claude/.claude/CLAUDE.md` is the one rules file for all agents; the `gemini` package links it for
Antigravity.

`.agent-guard/` sits in front of `ssh`, `scp`, `kubectl`, `helm`, `flux`, `rsync` and `rm` for coding agents. The `agy` and
`claude` functions in `functions.zsh` put it first on `PATH`. It refuses deletes on servers and on the cluster, and
recursive deletes of whole project or media folders, so we can let agents run everything else without prompts. It
catches slips by matching command text; it is not a sandbox.

When it refuses something we do want, the agent gives us a code. We run `agent-ok <code>` in our own terminal, read the
full command and confirm, and the agent can then run exactly that command once within 10 minutes. `agent-ok` does not
work from inside an agent, not even with `!`. Scripts copied with `scp` or `rsync` are checked too, when they are named
in the command; scripts inside a copied folder are not.

An agent can also ask ahead: with `AGENT_GUARD_ASK=1` in front, a command that needs approval is recorded but not run,
and our approval then lasts 2 hours. It still counts once and only for exactly that command. Agents may delete single
items directly inside `~/downloads/agent-tmp` on a server without asking; wildcards and deeper paths are still refused.

For a phone alert when something waits, we put `PUSHOVER_TOKEN=` and `PUSHOVER_USER=` in
`~/.config/agent-guard/pushover.env`. The alert holds the code and the program name, never the command itself.

`agy` in the same folder starts Antigravity and, when it closes, stops the half-started copies it can leave spinning at
full CPU.

## Repository layout

Each directory is an independent stow package. Stowing it symlinks its contents into `$HOME`.

| Package | Description |
|---------|-------------|
| `bat` | bat (cat with syntax highlighting) |
| `btop` | btop system monitor |
| `cava` | cava audio visualizer |
| `claude` | Claude Code settings |
| `delta` | git-delta diff viewer |
| `doom` | Doom Emacs |
| `fastfetch` | fastfetch system info |
| `gemini` | Antigravity rules, linked to the ones in `claude` |
| `ghostty` | Ghostty terminal (Linux and macOS) |
| `gitconfig` | git settings |
| `mpd` | MPD music daemon |
| `ncmpcpp` | ncmpcpp MPD client |
| `ncspot` | ncspot Spotify client |
| `ohmyposh` | Oh My Posh shell themes |
| `tmux` | tmux multiplexer |
| `vim` | Vim |
| `yazi` | yazi file manager |
| `zsh` | zsh shell |

## License

BSD 3-Clause License. See [LICENSE](LICENSE) file.
