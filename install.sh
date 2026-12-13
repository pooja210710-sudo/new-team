#!/usr/bin/env bash
set -euo pipefail

REPO="${YOUR_TEAM_REPO:-soraysharma7-stack/your-team-}"
BRANCH="${YOUR_TEAM_BRANCH:-main}"
INSTALL_DIR="${YOUR_TEAM_DIR:-$HOME/.local/share/your-team/app}"
BIN_DIR="${YOUR_TEAM_BIN_DIR:-$HOME/.local/bin}"

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js 20+ is required. Install it from https://nodejs.org/ and re-run." >&2
  exit 1
fi
NODE_MAJOR="$(node -v | sed 's/^v//' | cut -d. -f1)"
if [ "$NODE_MAJOR" -lt 20 ]; then
  echo "Node.js 20+ is required (found $(node -v))." >&2
  exit 1
fi

mkdir -p "$(dirname "$INSTALL_DIR")" "$BIN_DIR"
if command -v git >/dev/null 2>&1; then
  if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" pull --ff-only
  else
    rm -rf "$INSTALL_DIR"
    git clone --depth 1 --branch "$BRANCH" "https://github.com/$REPO.git" "$INSTALL_DIR"
  fi
else
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz" -o "$TMP_DIR/repo.tar.gz"
  tar -xzf "$TMP_DIR/repo.tar.gz" -C "$TMP_DIR"
  EXTRACTED="$(find "$TMP_DIR" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  [ -n "$EXTRACTED" ] || { echo "Downloaded archive was empty." >&2; exit 1; }
  rm -rf "$INSTALL_DIR"
  mv "$EXTRACTED" "$INSTALL_DIR"
fi

if [ ! -f "$INSTALL_DIR/.env" ]; then
  cp "$INSTALL_DIR/.env.your-team.example" "$INSTALL_DIR/.env"
  echo "Created $INSTALL_DIR/.env. Edit AI_API_KEY and AI_MODEL before running."
fi

LAUNCHER="$BIN_DIR/your-team"
cat > "$LAUNCHER" <<EOF_LAUNCHER
#!/usr/bin/env bash
set -euo pipefail
cd "$INSTALL_DIR"
if command -v xdg-open >/dev/null 2>&1; then xdg-open http://127.0.0.1:8799 >/dev/null 2>&1 & fi
exec node server/dev-server.mjs
EOF_LAUNCHER
chmod +x "$LAUNCHER"

case ":${PATH}:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Add $BIN_DIR to your PATH if the 'your-team' command is not found." ;;
esac

echo "Your Team installed to $INSTALL_DIR"
echo "Run 'your-team'. Local URL: http://127.0.0.1:8799"
