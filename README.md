# dotfiles

My config files, managed with [chezmoi](https://chezmoi.io). They live in `~/code/dotfiles`.

## Set up a new machine

macOS:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
/opt/homebrew/bin/brew install chezmoi
chezmoi init --apply --source ~/code/dotfiles jakobtfr/dotfiles
```

Arch:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/jakobtfr/dotfiles/main/bootstrap-arch.sh)
```

This installs `paru`, clones and applies the dotfiles, installs everything in `packages-arch.txt`,
enables system services, and sets `zsh` as the default shell. Claude Code and herdr are installed
by hand.

## Everyday use

- `dotpull`: get the latest changes and apply them
- `dotsync "message"`: save and upload my changes

## Programs

- **macOS:** Add a program to `Brewfile` and run `dotpull` (`brew bundle` runs automatically when `Brewfile` changes).
- **Arch:** Install packages normally with `paru`, and add anything you want on a fresh machine to `packages-arch.txt`.

Some installers add lines to `~/.zshrc`. `chezmoi diff` shows those edits, and the next `dotpull`
offers to overwrite them. If a line is needed, move it to `dot_config/shell/env.zsh.tmpl` in this
repo, or to `~/.config/shell/local.zsh` if it only applies to one machine. That file isn't tracked.
