#!/usr/bin/env bash
# =============================================================================
# Stock Insight - 一键并行启动前后端 (macOS / Linux / Git Bash)
# 用法：bash scripts/dev.sh
#   - 后端：http://localhost:8000   /docs 查看 Swagger
#   - 前端：http://localhost:5173
# Ctrl+C 同时停止两个进程。
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

GREEN='\033[0;32m'; RED='\033[0;31m'; NC='\033[0m'
info() { echo -e "${GREEN}==>${NC} $*"; }
err()  { echo -e "${RED}xx${NC}  $*" >&2; }

# -------- 前置检查 --------
if [ ! -d "backend/.venv" ]; then
  err "未找到 backend/.venv，请先运行 bash scripts/setup.sh"
  exit 1
fi
if [ ! -d "frontend/node_modules" ]; then
  err "未找到 frontend/node_modules，请先运行 bash scripts/setup.sh"
  exit 1
fi
if [ ! -f "backend/.env" ]; then
  err "未找到 backend/.env，请先复制 .env.example 并填入密钥"
  exit 1
fi

PIDS=()
cleanup() {
  echo ""
  info "正在停止进程..."
  for pid in "${PIDS[@]}"; do
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null || true
    fi
  done
  wait 2>/dev/null || true
  exit 0
}
trap cleanup INT TERM

# -------- 启动后端 --------
info "启动后端 (FastAPI on :8000) ..."
(
  cd backend
  # shellcheck disable=SC1091
  if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
  else
    source .venv/Scripts/activate
  fi
  exec uvicorn app.main:app --reload --port 8000 2>&1 | sed -e 's/^/[backend] /'
) &
PIDS+=($!)

# -------- 启动前端 --------
info "启动前端 (Vite on :5173) ..."
(
  cd frontend
  exec npm run dev 2>&1 | sed -e 's/^/[frontend] /'
) &
PIDS+=($!)

info "已启动："
echo "    后端: http://localhost:8000  (Swagger: /docs)"
echo "    前端: http://localhost:5173"
echo "  按 Ctrl+C 停止全部进程"
echo ""

wait
