#!/usr/bin/env bash
# One-Ply Prosperity: one-command setup for macOS (and Linux).
#
#   Open Terminal and paste:
#       curl -fsSL https://raw.githubusercontent.com/One-Ply/.github/main/install.sh | bash
#
# No questions (your Mac password may be asked once, for installing apps). It installs Homebrew, Git,
# uv (Python), Tailscale and VS Code if missing, signs you in to the team network, downloads the team
# repos to ~/prosperity, installs willy, and checks everything. Safe to run again any time.
set -u
SITE="https://prosperity.tailb04e6a.ts.net"
ORG="https://github.com/One-Ply"
REPOS="imc-prosperity-5 prosperity-research"
DIR="${PROSPERITY_DIR:-$HOME/prosperity}"
OS="$(uname)"
step() { printf "\n\033[36m[%s/7] %s\033[0m\n" "$1" "$2"; }
ok()   { printf "      \033[32mOK\033[0m  %s\n" "$1"; }
warn() { printf "      \033[33m!!\033[0m  %s\n" "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
TS="tailscale"; [ "$OS" = "Darwin" ] && [ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ] && TS="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
ts_state() { "$TS" status --json 2>/dev/null | python3 -c 'import json,sys;print(json.load(sys.stdin).get("BackendState",""))' 2>/dev/null; }

echo "One-Ply Prosperity setup. Sit back: this takes 5-10 minutes the first time."

step 1 "Package manager + Git"
if [ "$OS" = "Darwin" ]; then
  if ! have brew; then
    echo "      Installing Homebrew (your Mac password is asked once)..."
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
  fi
  have git || brew install git
  brew list --cask git-credential-manager >/dev/null 2>&1 || brew install --cask git-credential-manager   # GitHub sign-in in the browser
else
  have git || { sudo apt-get update -qq && sudo apt-get install -y -qq git; }
fi
have git || { warn "Git didn't install. Run this again."; exit 1; }
ok "$(git --version)"

step 2 "uv (installs Python and packages for you)"
have uv || curl -LsSf https://astral.sh/uv/install.sh | sh >/dev/null 2>&1
export PATH="$HOME/.local/bin:$PATH"
have uv || { warn "uv didn't install. Open a new Terminal and run this again."; exit 1; }
ok "$(uv --version)"

step 3 "Tailscale (the team's private network)"
if [ "$OS" = "Darwin" ]; then
  [ -d /Applications/Tailscale.app ] || brew install --cask tailscale
  TS="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
  open -a Tailscale
  if [ "$(ts_state)" != "Running" ]; then
    echo "      The Tailscale app opened: allow it if macOS asks, click 'Log in', sign in with GitHub"
    echo "      (the account that got the team invite) and click Connect. Waiting..."
  fi
else
  have tailscale || curl -fsSL https://tailscale.com/install.sh | sh
  [ "$(ts_state)" = "Running" ] || { echo "      Open the link below, sign in with GitHub and click Connect:"; sudo tailscale up & }
fi
for _ in $(seq 1 180); do [ "$(ts_state)" = "Running" ] && break; sleep 2; done
[ "$(ts_state)" = "Running" ] || { warn "Not signed in to Tailscale yet. Finish the sign-in, then run this again."; exit 1; }
ok "on the team network"

step 4 "Team repos -> $DIR"
echo "      If a GitHub window pops up, sign in with your GitHub account."
mkdir -p "$DIR" && cd "$DIR" || exit 1
for r in $REPOS; do
  if [ -d "$r/.git" ]; then
    git -C "$r" pull --ff-only -q && ok "$r updated" || warn "$r has local changes, left as is"
  elif git clone -q "$ORG/$r.git"; then ok "$r downloaded"
  elif [ "$r" = "imc-prosperity-5" ]; then warn "Couldn't download $r. Accept the One-Ply invite at github.com/One-Ply first, then run this again."; exit 1
  else warn "$r not available to you yet, skipped"; fi
done

step 5 "willy and the Python packages (first time: a few minutes)"
cd "$DIR/imc-prosperity-5" || exit 1
uv tool install --editable . --force -q >/dev/null 2>&1
uv tool update-shell >/dev/null 2>&1 || true
uv sync -q
have willy && ok "willy installed" || warn "willy installed; it works in a NEW Terminal"
"$HOME/.local/bin/willy" run worker --autostart on >/dev/null 2>&1 && ok "backtest helper on: this laptop runs teammates' backtests on spare CPU (stop any time: willy run worker --stop)"

step 6 "VS Code (editor) and its Python + Jupyter extensions"
if [ "$OS" = "Darwin" ]; then
  [ -d "/Applications/Visual Studio Code.app" ] || brew install --cask visual-studio-code
  export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
fi
if have code; then
  code --install-extension ms-python.python --force >/dev/null 2>&1
  code --install-extension ms-toolsai.jupyter --force >/dev/null 2>&1
  ok "VS Code ready"
else warn "VS Code not installed (optional): https://code.visualstudio.com"; fi

step 7 "Checking everything"
"$HOME/.local/bin/willy" run doctor

printf "\n\033[32mAll set!\033[0m\n"
echo "  Your team folder: $DIR"
have code && code "$DIR/imc-prosperity-5"
(open "$SITE" 2>/dev/null || xdg-open "$SITE" 2>/dev/null) &
echo "  Next time, in a terminal:  willy  (lists every command)   ·   willy run update  (get the latest)"
