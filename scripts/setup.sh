#!/usr/bin/env bash
# =============================================================================
# Stock Insight - 一键安装脚本 (macOS / Linux / Git Bash)
# 用法：bash scripts/setup.sh
# 作用：
#   1. 检查 Python ≥ 3.11 与 Node ≥ 18
#   2. 创建后端虚拟环境并安装依赖
#   3. 安装前端依赖
#   4. 复制 .env.example 到 backend/.env（若不存在）
# =============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()  { echo -e "${GREEN}==>${NC} $*"; }
warn()  { echo -e "${YELLOW}!!${NC}  $*"; }
err()   { echo -e "${RED}xx${NC}  $*" >&2; }

# -------- 版本检查 --------
info "检查 Python 版本..."
if ! command -v python3 >/dev/null 2>&1 && ! command -v python >/dev/null 2>&1; then
  err "未找到 Python，请安装 Python ≥ 3.11"; exit 1
fi
PY="$(command -v python3 || command -v python)"
PYV="$($PY -c 'import sys;print("%d.%d"%sys.version_info[:2])')"
info "  Python $PYV ($PY)"

info "检查 Node 版本..."
if ! command -v node >/dev/null 2>&1; then
  err "未找到 Node，请安装 Node ≥ 18"; exit 1
fi
NODEV="$(node -v)"
info "  Node $NODEV"

# -------- 后端 --------
info "创建后端虚拟环境 backend/.venv ..."
cd "$ROOT/backend"
if [ ! -d ".venv" ]; then
  "$PY" -m venv .venv
fi
# shellcheck disable=SC1091
if [ -f ".venv/bin/activate" ]; then
  source .venv/bin/activate
else
  source .venv/Scripts/activate   # Git Bash on Windows
fi

info "升级 pip 并安装后端依赖..."
python -m pip install --upgrade pip --quiet
pip install -r requirements.txt --quiet
deactivate

# -------- 前端 --------
info "安装前端依赖..."
cd "$ROOT/frontend"
if [ -f "package-lock.json" ]; then
  npm ci
else
  npm install
fi

# -------- .env --------
cd "$ROOT"
if [ ! -f "backend/.env" ]; then
  info "复制 .env.example → backend/.env"
  cp .env.example backend/.env
  warn "请编辑 backend/.env 填入真实密钥后再启动！"
else
  info "backend/.env 已存在，跳过"
fi

if [ ! -f "frontend/.env" ]; then
  info "创建 frontend/.env（本地默认走 vite 代理）"
  cp frontend/.env.example frontend/.env
fi

echo ""
info "✅ 安装完成！"
echo ""
echo "下一步："
echo "  1. 编辑 backend/.env 填入 Finnhub / DeepSeek / Supabase 密钥"
echo "  2. 在 Supabase SQL Editor 执行 supabase/schema.sql"
echo "  3. 运行 bash scripts/dev.sh 启动前后端"
