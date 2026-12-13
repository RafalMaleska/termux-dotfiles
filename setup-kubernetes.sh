#!/data/data/com.termux/files/usr/bin/bash
# Optional native Termux clients for an existing Kubernetes cluster.
set -euo pipefail

pkg update -y
pkg install -y kubectl helm k9s fzf curl coreutils
export PATH="$HOME/.local/bin:$PATH"

install_kubie() {
    if command -v kubie >/dev/null; then
        kubie --version
        return
    fi

    # Kubie publishes standalone Linux builds but isn't in termux-main.
    local arch sha version=v0.28.1
    case $(dpkg --print-architecture) in
        aarch64) arch=arm64; sha=d2677f344e3bf0691795b79c7d03c602db6e5fbece03537f89f8c722c262303a ;;
        arm) arch=arm32; sha=6ce7642f8a997a36b348bbf42382876ae6060922052d371fb1a6589710f9c43c ;;
        x86_64) arch=amd64; sha=9586a0d1014202e193f3f8c04537007ac87f874518f29f8c9be03f1d2de43c62 ;;
        *) printf 'No Kubie build for this architecture. Use kubectl config instead.\n' >&2; return ;;
    esac
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    curl -fsSL --retry 2 --connect-timeout 15 \
        "https://github.com/sbstp/kubie/releases/download/$version/kubie-linux-$arch" -o "$tmp/kubie"
    printf '%s  %s\n' "$sha" "$tmp/kubie" | sha256sum -c -
    chmod 755 "$tmp/kubie"
    "$tmp/kubie" --version
    install -Dm755 "$tmp/kubie" "$HOME/.local/bin/kubie"
}

install_kubie
mkdir -pm700 "$HOME/.kube"
printf 'Place your kubeconfig in ~/.kube/config, then reload Bash with exec bash -l.\n'
