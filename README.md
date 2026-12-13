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
It also installs `tree`, `yq`, `bat`, `rsync`, `eza`, `termux-api`, Go, and the
Crossplane CLI in `~/go/bin`.
For limited storage or mobile data, run `CLONE_REPOS=0 bash setup-termux.sh`.
Select another Nerd Fonts archive with `NERD_FONT=FiraCode` on first install.

**Coming from Debian/proot?** Run setup in native Termux. If your old Bash
startup file launches Debian automatically, remove that `exec proot-distro`
line first. Save personal shell settings in `~/.bashrc.local` and review
chezmoi's prompts for existing files, including `~/.termux/termux.properties`.
Commit or copy local work from Debian separately; cloning only retrieves GitHub content.

## OpenCode on Android

Setup checks `opencode --version` before installing the pinned
[community Android build](https://github.com/Spectra010s/opencode-termux/tree/v2.4.5)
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

### Browser access

OpenCode v2 includes a web UI. Print a one-time pairing link and open it in the
phone browser:

```bash
opencode pair
```

The browser shares sessions with the terminal. For a fixed address, run
`opencode serve --hostname 0.0.0.0 --port 4096` and open `http://<phone-ip>:4096`
from another device. The v2 server has no password, so anyone who can reach that
port controls the agent. Keep it on localhost or a trusted LAN. `opencode pair
--remote` publishes the server through OpenTunnel, which exposes it to the
internet.

### Token-saving commands

Chezmoi fetches the core [Ponytail](https://github.com/DietrichGebert/ponytail)
and [Caveman](https://github.com/JuliusBrussee/caveman) skills from pinned commits
and verifies their SHA-256 checksums. OpenCode loads the full instructions on
demand. For a longer coding session, start with a task like:

```text
/lean Fix the failing YAML validation and run the relevant checks.
```

| Command | Use it for |
| --- | --- |
| `/ponytail` | The smallest complete change, reusing existing code |
| `/caveman` | Short answers that preserve technical details |
| `/lean` | Both skills plus focused file reads and shorter tool output |
| `/handoff` | A continuation prompt of up to 150 words to paste into a fresh session |

Skills add input tokens when loaded, so a direct question can be cheaper for
one-off tasks. Say `normal mode` to turn off both styles. `/handoff` only writes
a summary; start a new session yourself to drop the old context.

### Platform engineering skills

Nine [platform-skills](https://github.com/nitinjain999/platform-skills) commands
are fetched at a pinned commit, with a SHA-256 check per file. Each skill keeps
its reference guides beside `SKILL.md`; the Kubernetes baseline examples are
bundled too, and the other worked examples stay upstream.

| Skill | Use it for |
| --- | --- |
| `kubernetes` | Pod failures, RBAC, workload hardening |
| `helmchart` | Scaffold, lint and review charts; safe upgrades |
| `terraform` | Plan review, blast radius, state and IAM risk |
| `gitops` | Flux or Argo CD reconcile failures, repo audits |
| `fluxcd` | Flux resources, HelmRelease, Kustomization, migration |
| `argocd` (preview) | Applications, AppProjects, sync policy, rollback |
| `github-actions` | OIDC, SHA pinning, broken workflows |
| `checkov` | Terraform and manifest policy scans |
| `zizmor` | GitHub Actions security audit |

OpenCode loads a skill when its description matches the request, or name it:
"use the kubernetes skill to debug this pod". After editing
`home/.chezmoiexternal.toml`, apply with
`chezmoi --source "$PWD" apply --refresh-externals`. To update a skill, bump
the commit in its URL and recompute the checksum. The upstream repository also
ships `install.sh` for Claude Code, Copilot, Cursor and Codex.

## Neovim workspace

Run `proj` and then `v .` to open the project with a left file explorer and
VS Code's dark theme. The first launch needs internet: Neovim 0.12+ installs
the theme, icons, nvim-tree, fzf-lua, LSP configs and the codediff plugin
through `vim.pack`. Use `v filename` for a full-width edit or `hx` for Helix.

| Action | Keys |
| --- | --- |
| Toggle explorer | `Space e` or `Ctrl+B` (tmux uses `Ctrl+B` as its prefix) |
| Open file or expand folder / explorer help | `Enter` / `g?` |
| Move between explorer and editor | `Ctrl+W` then `h` or `l`, or tap the pane |
| Quick open / search project / switch buffer | `Ctrl+P` or `Space f` / `Space /` / `Space b` |
| Diff two files | `Space d f`, then type both paths |
| Git diff explorer | `Space d g` |
| Next / previous change / close diff | `]c` / `[c` / `q` |
| Copy change from the other side / push it over | `do` / `dp` |
| Save / quit all windows | `Ctrl+S` or `Space s` / `:qa` |

For a script or a quick one-off, run `:DiffFiles old.conf new.conf` or
`nvim -d old.conf new.conf`. The diff opens in a new tab with synced scrolling.
`codediff.nvim` downloads its Android arm64 diff library on first use.

Use `:checkhealth vim.lsp` to check language servers. To keep Helix as the
default, add `export EDITOR=hx VISUAL=hx` to `~/.bashrc.local`.

## Kubernetes (optional)

After the main setup, run from this checkout:

```bash
bash setup-kubernetes.sh
exec bash -l
```

Termux supplies mise and fzf. Mise installs kubectl, Helm, K9s and Kubie in
your home directory using `~/.config/mise/conf.d/kubernetes.toml`. The script
checks each client locally. Tested on ARM64 Termux. To update all four, run
`mise upgrade kubectl helm k9s kubie` from your home directory. If migrating
from the older installer, `type -a kubectl helm k9s kubie` shows which copies
Bash finds first.

Put a kubeconfig for a reachable
cluster at `~/.kube/config` and run `chmod 600 ~/.kube/config`. Check the API
server address: `127.0.0.1` on the phone points to the phone itself.

```bash
k config get-contexts
kc                     # pick a context and start a Kubie subshell
kcn                    # pick a namespace inside Kubie
kgp                    # pods in this namespace; kgpa for all namespaces
kge                    # recent events, newest last
kns default            # switch namespace without kubie
krolls deploy/api      # watch a rollout; kroll deploy/api restarts it
hls                    # Helm releases across namespaces
k9                     # K9s dashboard; :pods then Enter, :q to quit
exit                   # leave the Kubie shell
```

`k` and `h` are shortcuts for `kubectl` and `helm`. Resource aliases follow the
`kg`/`kd`/`kl` pattern: `kgs`, `kgd`, `kgns`, `kgsec`, `kga`, `kdp`, `kds`,
`kdd`, `kl`, `klp`, `kex`, `kaf`, `kdf`, `kpf`. Bash completion is loaded for
`kubectl` and the `k` alias. For a small lab, run k3s
on a Linux machine and manage it from Termux. Stock unrooted Android generally
lacks the container runtime and kernel access needed by kind or k3s locally.
Crossplane's CLI lives in `~/go/bin`; run `xp --help`.

## Daily shortcuts

| Action | Keys or command |
| --- | --- |
| Pick a project / jump directly | `proj` / `proj owner/repo` |
| Open Neovim / Helix / Lazygit | `v` or `nv` / `hx` / `lg` |
| Find file / search project / save in Helix | `Space f` / `Space /` / `Ctrl+S` |
| Bash history / files / directories | `Ctrl+R` / `Ctrl+T` / `Alt+C` |
| Start or reattach tmux | `t` |
| Clear screen / exit shell | `c` / `q` |
| Print PATH entries / update Termux packages | `path` / `pkgup` |
| List / tree / copy to phone clipboard | `ll` / `lt` / `copy text`, `clip` |
| Rsync with progress | `rs src/ host:dest/` |
| Switch Git branch | `gsw branch` |
| Split side by side / stacked | `Ctrl+B` then `\|` / `-` |
| Zoom pane / new window / detach | `Ctrl+B` then `z` / `c` / `d` |
| Termux new / next / previous / rename session | `Ctrl+Alt` plus `C` / `N` / `P` / `R` |

On a phone, use stacked panes and zoom the editor while typing. tmux keeps
detached sessions while its server is alive. Android can still stop background
processes. Setup installs the `termux-api` command; also install the
[Termux:API app](https://f-droid.org/packages/com.termux.api/). Then `clip`
prints the Android clipboard, and `copy text` or `pwd | copy` fills it. Neovim
uses the same clipboard.

Terminal text size is an app setting, not a dotfile. Pinch out, or press
`Ctrl+Alt+Plus` with a hardware keyboard. For a persistent size, install
[Termux:Styling](https://f-droid.org/packages/com.termux.styling/) and pick a
font size.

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
