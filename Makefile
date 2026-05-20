# =============================================================================
# Stock Insight - 常用命令快捷方式
# 用法： make <target>     例： make dev / make setup / make docker-up
# =============================================================================

.PHONY: help setup dev backend frontend build clean docker-up docker-down lint

help:
	@echo "Stock Insight - Make targets"
	@echo "  make setup        一键安装前后端依赖"
	@echo "  make dev          并行启动前后端 (本地, 非 Docker)"
	@echo "  make backend      仅启动后端"
	@echo "  make frontend     仅启动前端"
	@echo "  make build        构建前端生产产物 (frontend/dist)"
	@echo "  make docker-up    docker-compose 启动 (含前后端容器)"
	@echo "  make docker-down  停止并清理 docker-compose 服务"
	@echo "  make clean        清理虚拟环境 / node_modules / dist"
	@echo "  make lint         运行后端 ruff + 前端 lint"

setup:
	@bash scripts/setup.sh

dev:
	@bash scripts/dev.sh

backend:
	@cd backend && . .venv/bin/activate && uvicorn app.main:app --reload --port 8000

frontend:
	@cd frontend && npm run dev

build:
	@cd frontend && npm run build

docker-up:
	@docker compose up --build

docker-down:
	@docker compose down -v

lint:
	@cd backend && . .venv/bin/activate && pip install ruff --quiet && ruff check app
	@cd frontend && npm run lint || true

clean:
	@rm -rf backend/.venv backend/__pycache__ backend/app/__pycache__
	@rm -rf frontend/node_modules frontend/dist
	@echo "清理完成"
