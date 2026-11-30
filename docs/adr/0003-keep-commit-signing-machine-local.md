# Keep commit signing machine-local

Commit signing depends on per-device credentials, so it does not belong in the shared dotfiles. The shared `.gitconfig` carries only machine-agnostic settings; each device enables signing in `~/.gitconfig.local` (gitignored, included at the end of `.gitconfig` so its values win) with whatever key and signing program that device uses.

The previous setup hard-coded `gpg.ssh.program = /Applications/1Password.app/...` and a 1Password signing key in the shared file, which made `git commit` fail on every machine without that exact macOS app. Removing it means signing is opt-in per device: on a device with a new dedicated signing key, the key, `gpg.format`, and `commit.gpgsign` go in `~/.gitconfig.local`.

## Considered Options

- Keeping the signing program in the shared file would keep macOS working but breaks every other machine at commit time, which is how the config was broken before.
- `includeIf` cannot condition on operating system, so per-OS sections in the shared file are not possible; a machine-local include is the mechanism git actually provides.
- Disabling signing entirely would be simpler but loses signed commits on devices that do have keys.
