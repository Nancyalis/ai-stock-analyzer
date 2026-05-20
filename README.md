# 📈 Stock Insight - AI 股票分析面板

> 一个轻量级全栈应用：输入美股代码，拉取实时行情，调用 LLM 输出结构化分析，并持久化到 Supabase。

![backend-ci](https://github.com/your-username/stock-insight/actions/workflows/backend-ci.yml/badge.svg)
![frontend-ci](https://github.com/your-username/stock-insight/actions/workflows/frontend-ci.yml/badge.svg)
![deploy](https://github.com/your-username/stock-insight/actions/workflows/deploy.yml/badge.svg)
![python](https://img.shields.io/badge/python-3.11-blue)
![react](https://img.shields.io/badge/react-18-blue)
![license](https://img.shields.io/badge/license-MIT-lightgrey)

> 📌 将上方 badge 中的 `your-username` 替换为你的 GitHub 用户名 / 组织名。

---

## ✨ 功能特性

- 🔍 **行情查询**：输入股票代码（如 `AAPL`、`TSLA`、`NVDA`），获取实时价格、涨跌幅、OHLC。
- 🤖 **AI 智能分析**：调用 DeepSeek 大模型，返回严格 JSON：总结、情绪（Bullish/Neutral/Bearish）、风险等级（Low/Medium/High）、关键因素。
- 💾 **数据持久化**：每次查询与分析自动写入 Supabase Postgres。
- 📜 **历史记录**：首页展示最近 10 条查询，可回看完整分析。
- 🎨 **现代 UI**：React + TailwindCSS，响应式布局，三态（loading / error / empty）齐全。

---

## 🏗️ 技术栈

| 层 | 技术 |
|----|------|
| 前端 | React 18 + Vite + TypeScript + TailwindCSS + lucide-react |
| 后端 | Python 3.11 + FastAPI + httpx + pydantic |
| 数据库 | Supabase (Postgres) |
| LLM | DeepSeek (`deepseek-chat`) |
| 行情数据 | Finnhub (主) / Alpha Vantage (备) |
| 部署 | Render.com |

---

## 🚀 在线 Demo

- 🌐 **前端**：`https://stock-insight-web.onrender.com`（部署后替换）
- 🔌 **后端 API**：`https://stock-insight-api.onrender.com`（部署后替换）

> ⚠️ Render 免费实例存在冷启动，首次访问可能等待 10-30 秒。

---

## 📂 项目结构

```
stock-insight/
├── backend/                    # FastAPI 后端
│   ├── app/
│   │   ├── main.py             # 应用入口
│   │   ├── config.py           # 环境变量
│   │   ├── schemas.py          # Pydantic 模型
│   │   ├── routers/            # API 路由
│   │   │   ├── quote.py
│   │   │   ├── analyze.py
│   │   │   └── history.py
│   │   └── services/           # 业务逻辑
│   │       ├── quote_service.py
│   │       ├── llm_service.py
│   │       └── storage_service.py
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/                   # React 前端
│   ├── src/
│   │   ├── App.tsx
│   │   ├── components/
│   │   ├── hooks/
│   │   └── lib/
│   ├── package.json
│   ├── vite.config.ts
│   └── tailwind.config.js
├── supabase/
│   └── schema.sql              # 建表脚本
├── docs/
│   ├── API.md                  # 接口文档
│   └── DEPLOYMENT.md           # 部署指南
├── .env.example
├── render.yaml                 # Render 部署蓝图
├── REQUIREMENTS.md             # 需求文档
└── README.md
```

---

## 🛠️ 本地开发

### 前置条件
- Node.js ≥ 18
- Python ≥ 3.11
- 一个 Supabase 项目
- Finnhub API Key（[免费申请](https://finnhub.io/register)）
- DeepSeek API Key（[免费申请](https://platform.deepseek.com/)）

### 🚀 一键启动（推荐）

```bash
# 1. 安装依赖（创建虚拟环境 + 安装前后端依赖 + 复制 .env）
bash scripts/setup.sh          # Windows: scripts\setup.bat
# 或： make setup

# 2. 编辑 backend/.env 填入真实密钥

# 3. 在 Supabase SQL Editor 执行 supabase/schema.sql

# 4. 并行启动前后端
bash scripts/dev.sh            # Windows: scripts\dev.bat
# 或： make dev
```

启动成功后：
- 后端：http://localhost:8000  (Swagger: `/docs`)
- 前端：http://localhost:5173

### 🐳 使用 Docker（可选）

```bash
docker compose up --build      # 或： make docker-up
docker compose down -v         # 或： make docker-down
```

### 🔧 Make 命令速查

| 命令 | 说明 |
|------|------|
| `make setup` | 一键安装前后端依赖 |
| `make dev` | 并行启动前后端 |
| `make backend` / `make frontend` | 单独启动 |
| `make build` | 构建前端生产产物 |
| `make docker-up` / `make docker-down` | Docker 启停 |
| `make lint` | 后端 ruff + 前端 lint |
| `make clean` | 清理 venv / node_modules / dist |

### 手动方式

<details>
<summary>展开查看分步骤说明</summary>

```bash
# 后端
cd backend
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp ../.env.example .env            # 填写密钥
uvicorn app.main:app --reload --port 8000

# 前端（新终端）
cd frontend
npm install
npm run dev
```

</details>

---

## 📡 API 速览

| Method | Path | 说明 |
|--------|------|------|
| `GET` | `/api/health` | 健康检查 |
| `GET` | `/api/quote?symbol=AAPL` | 获取行情 |
| `POST` | `/api/analyze` | 调用 LLM 分析并落库 |
| `GET` | `/api/history?limit=10` | 历史记录 |

完整请求/响应示例见 [docs/API.md](docs/API.md)。

---

## 🌐 部署到 Render

详细步骤见 [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) 与 [docs/CI.md](docs/CI.md)。简要流程：

1. Push 代码到 GitHub。
2. Render Dashboard → New → Blueprint，选择本仓库，识别 `render.yaml`。
3. 在 Render 后台配置环境变量。
4. 获取两个服务的 **Deploy Hook URL**，配置到 GitHub Secrets。
5. 后续 push 到 `main` 时 GitHub Actions 自动触发部署 + 健康检查。

---

## 🤖 关于 AI 辅助开发

本项目使用 **Claude Code** + **Cursor** 协作完成：
- 需求文档与架构设计：Claude 4.7
- 后端 FastAPI 骨架与 LLM Prompt 调优：Claude Code
- 前端组件与样式：Cursor
- Supabase SQL 与部署脚本：Claude Code

关键 Prompt 与对话片段见 `docs/AI_USAGE.md`（可选）。

---

## 📸 截图

| 输入页 | 行情 + AI 分析 | 历史记录 |
|--------|---------------|----------|
| _(截图位置)_ | _(截图位置)_ | _(截图位置)_ |

---

## ⚠️ 免责声明

本应用所有 AI 生成内容仅供学习与技术演示，**不构成任何投资建议**。请勿据此进行实际投资决策。

---

## 📄 License

[MIT](LICENSE) © 2026
