# Termux · phone to desktop

Native Android development in Bash. Pick a repository with `proj`, keep a shell
and editor together with `t`, and launch OpenCode with `oc`. The same setup works
on a touchscreen or with a keyboard and mouse on DeX.

## Install

1. Install [Termux from F-Droid](https://f-droid.org/packages/com.termux/).
   Keep projects under Termux home so Git, symlinks and executables work.
2. Set up [GitHub SSH](https://docs.github.com/en/authentication/connecting-to-github-with-ssh).
   The script accepts existing SSH identities or imports `~/id_rsa.key` when
   `~/.ssh/id_rsa` is absent. For a new phone you can generate a dedicated key:

   ```bash
   pkg update && pkg install git openssh
   ssh-keygen -t ed25519
   cat ~/.ssh/id_ed25519.pub
   ```

   Add the **public** line to [GitHub SSH keys](https://github.com/settings/keys).
   Check `ssh -T git@github.com` for the `Hi username!` greeting.
3. From this checkout, run:

   ```bash
   bash setup-termux.sh
   exec bash -l
   ```

   To start without a checkout, download the script instead. It clones
   `termux-dotfiles` from the detected GitHub account, so fork this repo first
   if you're using a different account.

   ```bash
   curl -fsSL https://raw.githubusercontent.com/RafalMaleska/termux-dotfiles/main/setup-termux.sh -o ~/setup-termux.sh
   bash ~/setup-termux.sh
   exec bash -l
   ```

Setup upgrades Termux packages, sets global Git identity from your GitHub profile
and no-reply address, applies `home/` with chezmoi, installs language servers and
JetBrains Mono Nerd Font, and clones missing public repos into
`~/projects/GitHub.com/<owner>/`. Existing repositories and fonts are skipped.
For limited storage or mobile data, run `CLONE_REPOS=0 bash setup-termux.sh`.
Select another Nerd Fonts archive with `NERD_FONT=FiraCode` on first install.

**Coming from Debian/proot?** Run setup in native Termux. If your old Bash
startup file launches Debian automatically, remove that `exec proot-distro`
line first. Save personal shell settings in `~/.bashrc.local` and review
chezmoi's prompts for existing files, including `~/.termux/termux.properties`.
Commit or copy local work from Debian separately; cloning only retrieves GitHub content.

## OpenCode on Android

Setup checks `opencode --version` before installing the pinned
[community Android build](https://github.com/Spectra010s/opencode-termux/tree/v2.2.5)
in `~/.local/bin`. The installer requires ARM64 Android 9+ and room to unpack
the release. Setup checks the installer digest; the installer verifies the archive and binary.

```bash
opencode auth login    # select OpenRouter once
proj                   # pick a repository
oc                     # use /models to select a model
```

For a smaller interface try `opencode mini`. OpenCode manages credentials locally.
To set a default, pass `OPENCODE_MODEL=openrouter/<vendor>/<model>` (replace both
placeholders) when running setup. Otherwise your existing model is preserved.
Setup removes empty legacy OpenRouter overrides from plain `opencode.json`.
For JSONC or symlinked configs, review empty `apiKey` overrides manually if you
see “Missing Authentication header”.

If `opencode` isn't found, try `~/.local/bin/opencode --version` and reload Bash.
Check `opencode service status` and `opencode api get /api/info` for service issues.

## Daily shortcuts

| Action | Keys or command |
| --- | --- |
| Pick a project / jump directly | `proj` / `proj owner/repo` |
| Open Helix / Neovim / Lazygit | `v` / `nv` / `lg` |
| Find file / search project / save in Helix | `Space f` / `Space /` / `Ctrl+S` |
| Bash history / files / directories | `Ctrl+R` / `Ctrl+T` / `Alt+C` |
| Start or reattach tmux | `t` |
| Split side by side / stacked | `Ctrl+B` then `\|` / `-` |
| Zoom pane / new window / detach | `Ctrl+B` then `z` / `c` / `d` |
| Termux new / next / previous / rename session | `Ctrl+Alt` plus `C` / `N` / `P` / `R` |

On a phone, use stacked panes and zoom the editor while typing. tmux keeps
detached sessions while its server is alive. Android can still stop background
processes. For Neovim clipboard integration, install the matching
[Termux:API app](https://f-droid.org/packages/com.termux.api/) and `pkg install termux-api`.

Use `hx --health` or `hx --health typescript` to check editor support. Native
packages provide clangd, Ruff and Lua language tooling; npm supplies Bash, YAML,
TypeScript and web language servers. If `~/.config/mise/config.toml` exists,
setup runs `mise install`. Prefer `pkg` for binaries that require a Linux libc.

## Update from this checkout

The bootstrap uses this checkout directly, even if you have a separate default
chezmoi source. `.chezmoiroot` maps `home/dot_bashrc` to `~/.bashrc`, etc.
Run these from the repository root to preview and apply changes:

```bash
git pull --ff-only
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
termux-reload-settings
exec bash -l
```

Edit files under `home/` and commit them here. For an existing tmux server,
reload with `tmux source-file ~/.tmux.conf`. Rerun setup for package changes.
