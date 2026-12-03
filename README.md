# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Overview

This repository contains configuration files for:

- **Shell**: Zsh with custom aliases and completions
- **Prompt**: Starship
- **Editor**: Zed (keymap configuration)
- **Fonts**: Comic Code Ligatures, ZedMono Nerd Font
- **Tools**: zoxide, eza, fzf, fnm (Fast Node Manager), kubectl, lazygit, opencode, pnpm, nvim

## Installation

### Prerequisites

Ensure you have the following installed:

* zsh (`sudo apt install zsh`)

```bash
# macOS (using Homebrew)
brew install stow zoxide eza fzf fnm lazygit

# Starship prompt
curl -sS https://starship.rs/install.sh | sh
```

### Optional Tool Setup

The shell configuration loads Cargo (`~/.cargo/env`) and Railway (`~/.railway/env`) environment files only when they exist. Install either tool when needed; their absence will not produce shell startup errors.

For starting remote OpenCode tasks from Linear desktop, see [Linear to remote OpenCode](docs/linear-opencode.md).

### Clone and Setup

```bash
# Clone the repository
git clone https://github.com/leetdavid/dotfiles
cd ~/dotfiles

# Use stow to symlink dotfiles
stow .
```

Run Stow from the checkout so it reads `.stowrc`. With directory folding
disabled, Stow links files individually. Machine-local files in directories
such as `~/.local/bin`, `~/.codex`, and `~/.ssh` can live outside the checkout.

### Machine-local agent instructions

Put agent instructions that apply to one machine, such as where to create git
worktrees, in `~/.agents/AGENTS.local.md`. Git ignores the file. opencode loads
it through `instructions` in `opencode.json`. Claude Code and Codex read one
global file each, so link those to it:

```bash
ln -s ../.agents/AGENTS.local.md ~/.claude/CLAUDE.md
ln -s ../.agents/AGENTS.local.md ~/.codex/AGENTS.md
```

## Updating

To update dotfiles after making changes:

```bash
cd ~/dotfiles
stow -R .
```

### Repairing existing directory symlinks

If `~/.local/bin`, `~/.codex`, or `~/.ssh` already resolves into the checkout,
check for machine-local files before restowing:

```bash
git status --short --ignored --untracked-files=all -- .local/bin .codex .ssh
```

Move the machine-local files marked `??` or `!!` to a private temporary directory
outside the checkout and leave tracked files in place. Stow can link ignored
files too, so use `stow -nRv .` to check for local files in other directories
that will be unfolded. After `stow -R .`, move the saved files into the
corresponding real directories in your home. For SSH, run `chmod 700 ~/.ssh`
before restoring the keys with their original permissions.

## Managing Files

### Adding New Files

Git ignores new files by default. Existing tracked files stay tracked. To add a
new shared file:

1. Create the file at its home-relative path in the checkout.
2. Opt in for that file with `git add -f -- path/to/file`.
3. Run `stow -R .` to link it into your home directory.

### Unstowing Files

To stop managing a file with stow but keep the actual file in place:

```bash
# Unstow a specific package (e.g., "nvim")
stow -D nvim

# The file will remain at its original location (e.g., ~/.config/nvim/init.lua)
# but will no longer be symlinked to the dotfiles repo

# If you want to restore management later, re-stow the package
stow nvim
```

**Note:** After unstowing, changes to the file in `~` will no longer be reflected in the dotfiles repository.
