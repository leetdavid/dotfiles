# Keep shell config cross-platform with conventions, not per-machine files

One set of `.zshenv`/`.zshrc` is shared by macOS, Windows (MINGW64), and Linux, so every edit must work on all three without per-machine forks. Four conventions keep that true:

- Home-relative paths are written `$HOME/...`, never `/Users/david/...`, so the config is username- and OS-agnostic.
- OS-specific values (Homebrew prefix, `PNPM_HOME`) are resolved once in a platform block at the top of `.zshenv`; `brew shellenv` picks the right prefix on macOS and Linuxbrew.
- Optional tools are guarded (`(( $+commands[tool] ))`, `[[ -f ... ]]`) so a machine without rust, fnm, zoxide, or fzf starts cleanly instead of erroring.
- All PATH additions go through `path_add`, which only adds existing directories, and `typeset -U path` keeps PATH free of duplicates.

Genuinely machine-only setup (local binaries, work-specific env) goes in `~/.zshrc.local`, which is gitignored and sourced last so it wins. The MINGW64 block keeps its `/c/Users/david` literals for now: `installzshrc` writes to both `~` and `/c/Users/david`, which suggests `$HOME` differs from the Windows profile on that box, so the conversion needs verifying there first.

## Considered Options

- Splitting the config into `~/.config/zsh/` modules with per-OS files would scale better but adds indirection the ~200-line config does not need yet.
- A templating manager (chezmoi) would handle per-machine values formally but would mean migrating off stow for little gain.
- Per-machine copies of the whole dotfiles would drift apart immediately and lose the shared-history benefit of the single repo.
