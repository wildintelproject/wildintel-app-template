#!/usr/bin/env bash
set -euo pipefail

BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

ok()   { echo -e "${GREEN}  OK  $*${NC}"; }
warn() { echo -e "${YELLOW}  !!  $*${NC}"; }
err()  { echo -e "${RED}  XX  $*${NC}" >&2; }

echo ""
echo -e "${BOLD}==> __APP_NAME__ -- setup${NC}"
echo ""

# -- uv --------------------------------------------------------------------------

if command -v uv &>/dev/null; then
    ok "uv $(uv --version)"
else
    warn "uv not found. Installing..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
    if command -v uv &>/dev/null; then
        ok "uv $(uv --version) installed."
        warn "Restart your terminal (or run: source ~/.bashrc) so uv is available in new sessions."
    else
        err "Could not install uv. Visit https://docs.astral.sh/uv/getting-started/installation/"
        exit 1
    fi
fi

# -- Python dependencies -----------------------------------------------------------

echo ""
echo "==> Installing dependencies..."
uv sync
ok "Dependencies installed."

# -- Optional: frontend (Node.js / npm) --------------------------------------------
# Delete this block if __APP_NAME__ has no frontend/ directory.
#
# echo ""
# if ! command -v node &>/dev/null; then
#     err "Node.js not found. Install it from https://nodejs.org/ (v18+)"
#     warn "Skipping frontend install."
# else
#     NODE_VERSION=$(node -e "process.stdout.write(process.versions.node)")
#     NODE_MAJOR=${NODE_VERSION%%.*}
#     if (( NODE_MAJOR < 18 )); then
#         err "Node.js ${NODE_VERSION} is too old. v18+ required."
#         warn "Skipping frontend install."
#     else
#         ok "Node.js ${NODE_VERSION}"
#         echo ""
#         echo "==> Installing frontend dependencies..."
#         npm install --prefix frontend
#         ok "Frontend dependencies installed."
#     fi
# fi

# -- Summary --------------------------------------------------------------------

echo ""
echo "==> Done. Next steps:"
echo ""
echo "    uv run cli --help          <- see available commands"
echo "    uv run cli docs serve      <- serve docs locally"
echo "    uv run cli test            <- run the test suite"
echo ""
