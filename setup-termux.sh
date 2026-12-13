#!/data/data/com.termux/files/usr/bin/bash
# Native Termux bootstrap. Run from a checkout or as a standalone download.
set -euo pipefail

repo=termux-dotfiles
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
export PATH="$HOME/go/bin:$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin"
cd "$HOME"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

warn() { printf 'Warning: %s\n' "$*" >&2; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }
download() { curl -fsSL --retry 2 --connect-timeout 15 "$@"; }

install_packages() {
    pkg update -y
    pkg upgrade -y
    pkg install -y openssh git curl jq chezmoi helix neovim ripgrep fd fzf tar gzip coreutils findutils \
        tree yq bat rsync eza termux-api
    local p
    for p in clang make nodejs npm lazygit starship tmux \
             xz-utils unzip ruff lua-language-server mise bun golang; do
        if [[ $(dpkg-query -W -f='${Status}' "$p" 2>/dev/null) != 'install ok installed' ]]; then
            pkg install -y "$p" || warn "Could not install $p"
        fi
    done
}

install_crossplane() {
    command -v crossplane >/dev/null 2>&1 && return
    go install github.com/crossplane/cli/v2/cmd/crossplane@latest ||
        warn 'Could not install Crossplane CLI'
}

github_login() {
    # GitHub returns exit status 1 even after successful SSH authentication.
    local output
    output=$(ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 "$@" -T git@github.com 2>&1 || true)
    github_user=$(sed -n 's/^Hi \([a-zA-Z0-9-]*\)!.*/\1/p' <<<"$output")
    [[ -n $github_user ]] || printf '%s\n' "$output" >&2
}

configure_git() {
    local profile name id
    github_login -o BatchMode=yes
    if [[ -z $github_user ]]; then
        if [[ -f id_rsa.key && ! -e .ssh/id_rsa && ! -L .ssh/id_rsa ]]; then
            mkdir -p .ssh
            chmod 700 .ssh
            chmod 600 id_rsa.key
            mv -n id_rsa.key .ssh/id_rsa
        fi
        github_login
    fi
    [[ -n $github_user ]] || die 'Check ssh -T git@github.com or provide ~/id_rsa.key. Existing keys are never replaced.'
    printf 'GitHub: %s\n' "$github_user"
    profile=$(download "https://api.github.com/users/$github_user")
    name=$(jq -er '.name // .login' <<<"$profile")
    id=$(jq -er '.id | numbers' <<<"$profile")
    git config --global user.name "$name"
    git config --global user.email "$id+$github_user@users.noreply.github.com"
    git config --global init.defaultBranch main
    git config --global push.autoSetupRemote true
    git config --global pull.rebase false
}

apply_dotfiles() {
    local source="$projects/$repo"
    if [[ -f $script_dir/.chezmoiroot && -f $script_dir/home/dot_bashrc ]]; then
        source=$script_dir
    elif [[ ! -d $source ]]; then
        git clone "git@github.com:$github_user/$repo.git" "$source"
    fi
    [[ -f $source/.chezmoiroot ]] || die "Expected a dotfiles checkout in $source"
    printf 'Applying dotfiles from %s\n' "$source"
    chezmoi --source "$source" apply
}

install_opencode() {
    local url=https://raw.githubusercontent.com/Spectra010s/opencode-termux/v2.4.5/install.sh
    if ! opencode --version 2>/dev/null; then
        # The Android installer checks the architecture, SDK and release checksums.
        local sha=2e83f45583d66ec6b35ecfda291d5113f05bfe01eb7547c5a87acc73efc08196
        download "$url" -o "$tmp/install.sh" || return 1
        printf '%s  %s\n' "$sha" "$tmp/install.sh" | sha256sum -c - || return 1
        sh "$tmp/install.sh" || return 1
        hash -r
        opencode --version || return 1
    fi
}

configure_opencode() {
    local dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode" config staged model=${OPENCODE_MODEL:-}
    config="$dir/opencode.json"
    # Only migrate the empty override from older bootstraps. Leave custom keys alone.
    if [[ -L $config || -f $dir/opencode.jsonc ]]; then
        warn "Review OpenRouter settings manually in $dir (symlink or JSONC)"
    elif [[ -f $config ]]; then
        staged=$(mktemp "$dir/.opencode.XXXXXX")
        if ! jq -s --arg model "$model" '
            def empty_override:
                . == "" or (. == "{env:OPENROUTER_API_KEY}" and (env.OPENROUTER_API_KEY // "") == "");
            if length == 1 and (.[0] | type == "object") then .[0] else error("Invalid config") end
            | . as $old
            | if $model != "" then .model = $model else . end
            | if (.provider.openrouter.options.apiKey | empty_override) then
                del(.provider.openrouter.options.apiKey)
                | if .provider.openrouter.options == {} then del(.provider.openrouter.options) else . end
                | if .provider.openrouter == {} then del(.provider.openrouter) else . end
                | if .provider == {} then del(.provider) else . end
              else . end
            | select(. != $old)' "$config" > "$staged"; then
            warn "Review $config manually (expected a single JSON object)"
            rm -f "$staged"
        elif [[ -s $staged ]]; then
            mv "$staged" "$config"
        else
            rm -f "$staged"
        fi
    elif [[ -n $model ]]; then
        mkdir -p "$dir"
        jq -n --arg model "$model" '{"$schema":"https://opencode.ai/config.json", model:$model}' > "$config"
    fi
    printf 'First use: opencode auth login (choose OpenRouter), then /models in OpenCode.\n'
}

install_font() {
    local font=${NERD_FONT:-JetBrainsMono} file
    [[ ! -e .termux/font.ttf ]] || return 0
    download "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$font.tar.xz" -o "$tmp/font.tar.xz" || return 1
    tar -xJf "$tmp/font.tar.xz" -C "$tmp" || return 1
    file=$(find "$tmp" -name '*NerdFontMono-Regular.ttf' -print -quit)
    [[ -n $file ]] || file=$(find "$tmp" -name '*NerdFont-Regular.ttf' -print -quit)
    [[ -n $file ]] && install -Dm644 "$file" .termux/font.ttf
}

clone_repos() {
    local page=1 data names name
    while true; do
        data=$(download "https://api.github.com/users/$github_user/repos?type=owner&per_page=100&page=$page") || return 1
        names=$(jq -r '.[].name' <<<"$data") || return 1
        while IFS= read -r name; do
            [[ -n $name && ! -e $projects/$name ]] || continue
            git clone "git@github.com:$github_user/$name.git" "$projects/$name" </dev/null || warn "Could not clone $name"
        done <<<"$names"
        [[ $(jq length <<<"$data") == 100 ]] || break
        ((page+=1))
    done
}

install_packages
install_crossplane
configure_git
projects="$HOME/projects/GitHub.com/$github_user"
mkdir -p "$projects"
apply_dotfiles
if install_opencode; then
    configure_opencode
else
    warn 'OpenCode unavailable. Check Android 9+, aarch64 and free space, then rerun.'
fi
if [[ -f .config/mise/config.toml ]]; then
    mise install || warn 'Some mise tools may require glibc. Prefer native Termux packages.'
fi
npm install -g bash-language-server yaml-language-server typescript typescript-language-server \
    vscode-langservers-extracted || warn 'Check language servers with hx --health'
install_font || warn 'Could not install Nerd Font'
termux-reload-settings || warn 'Reopen Termux to reload settings'
if [[ ${CLONE_REPOS:-1} == 1 ]]; then
    clone_repos || warn 'Could not finish listing GitHub repositories'
fi
printf 'Setup complete. Start a new shell with exec bash -l, then try proj and v .\n'
