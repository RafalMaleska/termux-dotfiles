#!/data/data/com.termux/files/usr/bin/bash
# Optional Kubernetes clients, separate from personal mise settings.
set -euo pipefail

pkg update -y
pkg install -y mise fzf
cd "$HOME"
config="${XDG_CONFIG_HOME:-$HOME/.config}/mise/conf.d/kubernetes.toml"
if [[ -f $config ]]; then
    mise install kubectl helm k9s kubie
else
    mise use --path "$config" kubectl helm k9s kubie
fi
mise exec -- kubectl version --client
mise exec -- helm version --short
mise exec -- k9s version --short
mise exec -- kubie --version
mkdir -pm700 "$HOME/.kube"
printf 'Place your kubeconfig in ~/.kube/config, then reload Bash with exec bash -l.\n'
