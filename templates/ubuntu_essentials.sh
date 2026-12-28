#!/usr/bin/env bash
# Ubuntu essentials for networking, Linux administration, DevOps and Python.
# Run as your regular user. Review --list before using --all.
set -Eeuo pipefail
trap 'printf "\nERROR: installation stopped at line %s (status %s). Review the output and rerun after fixing the issue.\n" "$LINENO" "$?" >&2' ERR

CORE=(
  ca-certificates curl wget gnupg openssl
  git rsync unzip zip tar xz-utils tree less vim nano tmux
  bash-completion jq acl file man-db manpages
  procps psmisc lsof htop sysstat ncdu strace
  lsb-release pciutils usbutils util-linux logrotate
  ufw nftables cron
)
NETWORK=(
  iproute2 iputils-ping iputils-tracepath iputils-arping
  net-tools dnsutils traceroute mtr-tiny whois
  tcpdump nmap netcat-openbsd socat iperf3 ethtool
  iftop nethogs bmon openssh-client
)
DEVOPS=(
  build-essential make cmake pkg-config shellcheck
  ansible yamllint git-lfs
)
PYTHON=(
  python3 python3-pip python3-venv python3-dev pipx
  libssl-dev libffi-dev sqlite3 libsqlite3-dev
)
# Useful extras: install only where available from configured Ubuntu repositories.
EXTRAS=(ripgrep fd-find bat fzf gh httpie libxml2-utils iotop)
PYTHON_LIBS=(
  requests httpx pyyaml rich python-dotenv
  fastapi 'uvicorn[standard]' pydantic sqlalchemy
  pytest pytest-cov ruff
  boto3 paramiko netmiko dnspython
  kubernetes docker
)

docker_mode=0; cli_mode=0; python_lab=0; ssh_server=0; upgrade=0; dry_run=0; aliases_only=0; install_aliases=1
usage() {
  cat <<'HELP'
Ubuntu essentials bootstrap
Usage: bash ubuntu-essentials.sh [options]

No flags          Install baseline tools and shell aliases.
--all             Baseline + Docker/Compose + DevOps CLIs + Python lab venv.
--docker          Install Ubuntu's Docker Engine and Compose v2 if available.
--cli             Install kubectl, Helm, Terraform and AWS CLI via Snap.
--python-lab      Create ~/.venvs/infra-devops and install project libraries.
--ssh-server      Install OpenSSH server (may start a listening service).
--upgrade         Also run apt-get upgrade (not dist-upgrade).
--aliases-only    Install aliases only, without apt, Snap, or sudo.
--no-aliases      Skip shell alias setup.
--dry-run         Print planned operations without changing the machine.
--list            List packages, libraries, and optional tools; exit.
--help            Show this help; exit.

For a fresh VM:  bash ubuntu-essentials.sh --all
For an existing Kubernetes node: use baseline or --cli, not --docker.
To select a kubectl minor Snap channel (match cluster version):
  KUBECTL_CHANNEL=1.36/stable bash ubuntu-essentials.sh --cli

Snap installs use classic confinement. Helm and Terraform snaps are
community-maintained by Snapcrafters; review publishers before installing.
Snaps may auto-update. For a version-controlled production environment,
use separately approved upstream installation methods and pinned versions.
No global pip install, firewall enablement, credentials or cluster bootstrap.
Aliases are sourced by ~/.bashrc and ~/.zshrc (or $ZDOTDIR/.zshrc).
HELP
}
list_packages() {
  printf 'Linux administration:\n  %s\n\n' "${CORE[*]}"
  printf 'Networking:\n  %s\n\n' "${NETWORK[*]}"
  printf 'DevOps and build tools:\n  %s\n\n' "${DEVOPS[*]}"
  printf 'Python:\n  %s\n\n' "${PYTHON[*]}"
  printf 'Extras (if available):\n  %s\n\n' "${EXTRAS[*]}"
  printf 'Optional container tooling:\n  docker.io, docker-compose-v2 (if available)\n\n'
  printf 'Optional Snap CLIs:\n  kubectl helm terraform aws-cli\n\n'
  printf 'Optional Python venv libraries:\n  %s\n\n' "${PYTHON_LIBS[*]}"
  printf 'Optional server:\n  openssh-server\n'
  printf 'Default shell aliases: Linux, networking, Kubernetes, Docker, Git, Python, Terraform, Helm, Ansible, AWS.\n'
}
while (( $# )); do
  case "$1" in
    --all) docker_mode=1; cli_mode=1; python_lab=1 ;;
    --docker) docker_mode=1 ;;
    --cli) cli_mode=1 ;;
    --python-lab) python_lab=1 ;;
    --ssh-server) ssh_server=1 ;;
    --upgrade) upgrade=1 ;;
    --aliases-only) aliases_only=1 ;;
    --no-aliases) install_aliases=0 ;;
    --dry-run) dry_run=1 ;;
    --list) list_packages; exit 0 ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage; exit 2 ;;
  esac
  shift
done

setup_aliases() {
  if (( EUID == 0 )); then
    printf 'Skipping root shell aliases. Rerun as your regular user with --aliases-only.\n'
    return 0
  fi
  local alias_dir="$HOME/.config/ubuntu-essentials"
  local alias_file="$alias_dir/aliases.sh"
  local rc zsh_rc="${ZDOTDIR:-$HOME}/.zshrc"
  local source_line='[ -r "$HOME/.config/ubuntu-essentials/aliases.sh" ] && . "$HOME/.config/ubuntu-essentials/aliases.sh"'
  mkdir -p "$alias_dir"
  if [[ ! -e "$alias_file" && ! -L "$alias_file" ]]; then
    cat > "$alias_file" <<'ALIASES'
# Ubuntu Essentials — edit here to customize; compatible with Bash and Zsh.
# Existing aliases take precedence over these defaults.

# General / Linux administration
alias cc >/dev/null 2>&1 || alias cc='clear'
alias ll >/dev/null 2>&1 || alias ll='ls -alF'
alias la >/dev/null 2>&1 || alias la='ls -A'
alias l >/dev/null 2>&1 || alias l='ls -CF'
alias .. >/dev/null 2>&1 || alias ..='cd ..'
alias ... >/dev/null 2>&1 || alias ...='cd ../..'
alias dfh >/dev/null 2>&1 || alias dfh='df -h'
alias duh >/dev/null 2>&1 || alias duh='du -h --max-depth=1'
alias mem >/dev/null 2>&1 || alias mem='free -h'
alias psg >/dev/null 2>&1 || alias psg='ps aux | grep -i'
alias jctl >/dev/null 2>&1 || alias jctl='journalctl'
alias sctl >/dev/null 2>&1 || alias sctl='systemctl'
alias aptup >/dev/null 2>&1 || alias aptup='sudo apt update'
alias aptug >/dev/null 2>&1 || alias aptug='sudo apt upgrade'

# Networking
alias ipa >/dev/null 2>&1 || alias ipa='ip -br addr'
alias ipl >/dev/null 2>&1 || alias ipl='ip -br link'
alias ipr >/dev/null 2>&1 || alias ipr='ip route'
alias ports >/dev/null 2>&1 || alias ports='ss -tuln'
alias listeners >/dev/null 2>&1 || alias listeners='sudo ss -tulpen'
alias dns >/dev/null 2>&1 || alias dns='dig +short'
alias ping4 >/dev/null 2>&1 || alias ping4='ping -4 -c 4'
alias ping6 >/dev/null 2>&1 || alias ping6='ping -6 -c 4'

# Kubernetes
alias k >/dev/null 2>&1 || alias k='kubectl'
alias kg >/dev/null 2>&1 || alias kg='kubectl get'
alias kgp >/dev/null 2>&1 || alias kgp='kubectl get pods'
alias kgpa >/dev/null 2>&1 || alias kgpa='kubectl get pods -A'
alias kgd >/dev/null 2>&1 || alias kgd='kubectl get deployments'
alias kgs >/dev/null 2>&1 || alias kgs='kubectl get services'
alias kgn >/dev/null 2>&1 || alias kgn='kubectl get nodes'
alias kgns >/dev/null 2>&1 || alias kgns='kubectl get namespaces'
alias kga >/dev/null 2>&1 || alias kga='kubectl get all'
alias kd >/dev/null 2>&1 || alias kd='kubectl describe'
alias kl >/dev/null 2>&1 || alias kl='kubectl logs'
alias klf >/dev/null 2>&1 || alias klf='kubectl logs -f'
alias kx >/dev/null 2>&1 || alias kx='kubectl config current-context'
alias kctx >/dev/null 2>&1 || alias kctx='kubectl config get-contexts'
alias ka >/dev/null 2>&1 || alias ka='kubectl apply -f'
alias ke >/dev/null 2>&1 || alias ke='kubectl edit'
alias kr >/dev/null 2>&1 || alias kr='kubectl rollout status'
alias kdr >/dev/null 2>&1 || alias kdr='kubectl create --dry-run=client -o yaml'

# Docker (requires Docker access; use sudo docker if needed)
alias d >/dev/null 2>&1 || alias d='docker'
alias dps >/dev/null 2>&1 || alias dps='docker ps'
alias dpsa >/dev/null 2>&1 || alias dpsa='docker ps -a'
alias di >/dev/null 2>&1 || alias di='docker images'
alias dl >/dev/null 2>&1 || alias dl='docker logs'
alias dc >/dev/null 2>&1 || alias dc='docker compose'
alias dcu >/dev/null 2>&1 || alias dcu='docker compose up -d'
alias dcl >/dev/null 2>&1 || alias dcl='docker compose logs -f'

# Git
alias g >/dev/null 2>&1 || alias g='git'
alias gst >/dev/null 2>&1 || alias gst='git status -sb'
alias ga >/dev/null 2>&1 || alias ga='git add'
alias gc >/dev/null 2>&1 || alias gc='git commit'
alias gcm >/dev/null 2>&1 || alias gcm='git commit -m'
alias gco >/dev/null 2>&1 || alias gco='git checkout'
alias gb >/dev/null 2>&1 || alias gb='git branch'
alias gd >/dev/null 2>&1 || alias gd='git diff'
alias gl >/dev/null 2>&1 || alias gl='git log --oneline --graph --decorate'
alias gp >/dev/null 2>&1 || alias gp='git push'
alias gpl >/dev/null 2>&1 || alias gpl='git pull'
alias gf >/dev/null 2>&1 || alias gf='git fetch'

# Python
alias py >/dev/null 2>&1 || alias py='python3'
alias pym >/dev/null 2>&1 || alias pym='python3 -m'
alias venv >/dev/null 2>&1 || alias venv='python3 -m venv .venv'
alias activate >/dev/null 2>&1 || alias activate='. .venv/bin/activate'
alias labpy >/dev/null 2>&1 || alias labpy='. "$HOME/.venvs/infra-devops/bin/activate"'
alias pyt >/dev/null 2>&1 || alias pyt='python -m pytest'

# Terraform, Helm, Ansible and AWS
alias tf >/dev/null 2>&1 || alias tf='terraform'
alias tfi >/dev/null 2>&1 || alias tfi='terraform init'
alias tfp >/dev/null 2>&1 || alias tfp='terraform plan'
alias tfv >/dev/null 2>&1 || alias tfv='terraform validate'
alias h >/dev/null 2>&1 || alias h='helm'
alias hl >/dev/null 2>&1 || alias hl='helm list'
alias ap >/dev/null 2>&1 || alias ap='ansible-playbook'
alias awswho >/dev/null 2>&1 || alias awswho='aws sts get-caller-identity'
ALIASES
  else
    printf 'Existing alias file preserved: %s\n' "$alias_file"
  fi
  if [[ ! -r "$alias_file" ]]; then
    printf 'Alias file not readable: %s\n' "$alias_file" >&2; return 1
  fi
  mkdir -p "$(dirname "$zsh_rc")"
  for rc in "$HOME/.bashrc" "$zsh_rc"; do
    if [[ ! -e "$rc" ]] || ! grep -Fxq "$source_line" "$rc"; then
      printf '\n# Ubuntu Essentials aliases\n%s\n' "$source_line" >> "$rc"
    fi
  done
  printf 'Aliases available in Bash and Zsh: %s\n' "$alias_file"
  printf 'Open a new terminal, or source the alias file directly.\n'
}

if (( aliases_only && ! install_aliases )); then
  echo '--aliases-only and --no-aliases cannot be combined.' >&2; exit 2
fi
if (( aliases_only && (docker_mode || cli_mode || python_lab || ssh_server || upgrade) )); then
  echo '--aliases-only cannot be combined with package installation flags.' >&2; exit 2
fi
# Preview works without Ubuntu or sudo and does not make network calls.
if (( dry_run )); then
  if (( aliases_only )); then
    printf 'Would install shell aliases only; no packages or shell files changed.\n'
  else
    list_packages
    printf '\nPlanned flags: Docker=%s CLI=%s Python venv=%s SSH server=%s Upgrade=%s Aliases=%s\n' \
      "$docker_mode" "$cli_mode" "$python_lab" "$ssh_server" "$upgrade" "$install_aliases"
    printf 'Would update package metadata and install baseline packages. No changes made.\n'
  fi
  exit 0
fi
if (( aliases_only )); then
  if (( EUID == 0 )); then echo 'Run --aliases-only as your regular user, without sudo.' >&2; exit 1; fi
  setup_aliases
  exit 0
fi

if [[ ! -r /etc/os-release ]]; then echo 'Cannot identify OS.' >&2; exit 1; fi
# shellcheck disable=SC1091
source /etc/os-release
if [[ "${ID:-}" != ubuntu ]]; then
  echo 'This script is intended for Ubuntu, not Debian or another distribution.' >&2
  exit 1
fi
printf '\nDetected %s (%s).\n' "${PRETTY_NAME:-Ubuntu}" "$(dpkg --print-architecture)"
if (( EUID == 0 )); then
  ROOT=()
  if (( python_lab )); then
    echo 'Run as a regular user (without sudo) for --python-lab or --all.' >&2
    exit 1
  fi
else
  command -v sudo >/dev/null || { echo 'sudo is required.' >&2; exit 1; }
  ROOT=(sudo)
fi
if (( docker_mode )); then
  # Avoid replacing a runtime used by an existing kubeadm or distribution cluster.
  if command -v kubelet >/dev/null || [[ -d /etc/kubernetes/manifests ]] ||
     [[ -e /var/lib/kubelet/config.yaml ]] || command -v k3s >/dev/null ||
     command -v microk8s >/dev/null; then
    echo 'Existing Kubernetes node detected. Rerun without --docker/--all.' >&2
    exit 1
  fi
  if ! command -v docker >/dev/null &&
     dpkg-query -W -f='${db:Status-Status}\n' containerd.io 2>/dev/null | grep -qx installed; then
    echo 'Upstream containerd.io detected; refusing to replace it with Ubuntu Docker dependencies.' >&2
    exit 1
  fi
fi

apt_do() { "${ROOT[@]}" env DEBIAN_FRONTEND=noninteractive apt-get "$@"; }
has_candidate() {
  apt-cache policy "$1" | awk '/Candidate:/ && $2 != "(none)" {found=1} END {exit !found}'
}
warn() { printf 'WARNING: %s\n' "$*" >&2; }
printf '\n[1/5] Updating Ubuntu package metadata\n'
apt_do update
if (( upgrade )); then apt_do upgrade -y; fi

printf '\n[2/5] Installing baseline packages\n'
required=("${CORE[@]}" "${NETWORK[@]}" "${DEVOPS[@]}" "${PYTHON[@]}")
# Some Ubuntu releases use a different name for the DNS utilities.
if ! has_candidate dnsutils && has_candidate bind9-dnsutils; then
  for i in "${!required[@]}"; do
    [[ "${required[i]}" != dnsutils ]] || required[i]=bind9-dnsutils
  done
fi
missing=()
for p in "${required[@]}"; do
  if ! has_candidate "$p"; then missing+=("$p"); fi
done
if (( ${#missing[@]} )); then
  printf 'Required packages missing from configured repositories: %s\n' "${missing[*]}" >&2
  echo 'Check Ubuntu release support and whether the Universe repository is enabled.' >&2
  exit 1
fi
# Keep iperf3 as an on-demand diagnostic tool rather than an always-on server.
if ! dpkg-query -W -f='${db:Status-Status}\n' iperf3 2>/dev/null | grep -qx installed; then
  printf 'iperf3 iperf3/start_daemon boolean false\n' | "${ROOT[@]}" debconf-set-selections
fi
apt_do install -y "${required[@]}"
extra_available=()
for p in "${EXTRAS[@]}"; do
  if has_candidate "$p"; then extra_available+=("$p"); else warn "Optional package unavailable: $p"; fi
done
if (( ${#extra_available[@]} )); then apt_do install -y "${extra_available[@]}"; fi
if (( ssh_server )); then apt_do install -y openssh-server; fi

printf '\n[3/5] Container tooling\n'
if (( docker_mode )); then
  if command -v docker >/dev/null; then
    printf 'Existing Docker CLI detected; leaving its installation unchanged.\n'
  else
    if ! has_candidate docker.io; then
      echo 'docker.io missing from Ubuntu repositories.' >&2; exit 1
    fi
    docker_pkgs=(docker.io)
    if has_candidate docker-compose-v2; then docker_pkgs+=(docker-compose-v2); fi
    apt_do install -y "${docker_pkgs[@]}"
  fi
  docker --version
  if ! docker compose version; then
    warn 'Compose v2 unavailable. Install the matching Compose plugin for your Docker distribution.'
  fi
  printf 'Docker access: use sudo docker; this script does not grant docker-group membership.\n'
else
  printf 'Skipped. Add --docker for a standalone lab VM.\n'
fi

printf '\n[4/5] Kubernetes and cloud CLI tools\n'
if (( cli_mode )); then
  printf 'Installing classic Snaps: kubectl, Helm, Terraform, AWS CLI.\n'
  printf 'Helm and Terraform use community-maintained Snapcrafters packages.\n'
  if ! command -v snap >/dev/null; then apt_do install -y snapd; fi
  "${ROOT[@]}" timeout 180 snap wait system seed.loaded
  cli_names=(kubectl helm terraform aws)
  snap_names=(kubectl helm terraform aws-cli)
  for i in "${!snap_names[@]}"; do
    name="${snap_names[i]}"
    executable="${cli_names[i]}"
    if command -v "$executable" >/dev/null || "${ROOT[@]}" snap list "$name" >/dev/null 2>&1; then
      printf '%s already installed; leaving it unchanged.\n' "$name"
      continue
    fi
    args=(install "$name" --classic)
    if [[ "$name" == kubectl && -n "${KUBECTL_CHANNEL:-}" ]]; then
      args+=("--channel=$KUBECTL_CHANNEL")
    fi
    "${ROOT[@]}" snap "${args[@]}"
  done
  export PATH="$PATH:/snap/bin"
else
  printf 'Skipped. Add --cli to install cluster and cloud clients.\n'
fi

printf '\n[5/5] Python environment\n'
if (( python_lab )); then
  VENV="$HOME/.venvs/infra-devops"
  if [[ -e "$VENV" && ! -f "$VENV/pyvenv.cfg" ]]; then
    echo "Refusing to overwrite existing non-venv path: $VENV" >&2; exit 1
  fi
  mkdir -p "$HOME/.venvs"
  if [[ ! -f "$VENV/pyvenv.cfg" ]]; then python3 -m venv "$VENV"; fi
  "$VENV/bin/python" -m pip install --upgrade pip
  "$VENV/bin/python" -m pip install "${PYTHON_LIBS[@]}"
  "$VENV/bin/python" -m pip check
  printf 'Activate with: source %s/bin/activate\n' "$VENV"
  printf 'Libraries are installed only inside this venv; pin dependencies per project.\n'
else
  printf 'Skipped optional lab venv. Create project venvs with python3 -m venv .venv.\n'
fi

if (( install_aliases )); then
  printf '\n=== Shell aliases ===\n'
  setup_aliases
fi

printf '\n=== Verification ===\n'
for cmd in ip ping dig tcpdump nmap iperf3 ssh git ansible python3 pipx jq shellcheck; do
  if command -v "$cmd" >/dev/null; then printf 'OK  %s\n' "$cmd"; else warn "Missing command: $cmd"; fi
done
if (( cli_mode )); then
  for cmd in kubectl helm terraform aws; do
    if command -v "$cmd" >/dev/null; then printf 'OK  %s\n' "$cmd"; else warn "Missing command: $cmd"; fi
  done
fi
git --version
python3 --version
ansible --version | sed -n '1p'
printf '\nBootstrap completed. No firewall rules, credentials, or Kubernetes cluster were configured.\n'
if [[ -f /var/run/reboot-required ]]; then warn 'Ubuntu reports that a reboot is required.'; fi
