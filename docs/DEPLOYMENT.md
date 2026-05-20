# 部署指南

本项目部署到 **Render.com**，包含两个服务：
- `stock-insight-api`：FastAPI 后端（Web Service）
- `stock-insight-web`：React 前端（Static Site）

---

## 前置工作

### 1. 注册并获取以下密钥

| 来源 | 用途 | 获取地址 |
|------|------|----------|
| Finnhub | 行情数据 | https://finnhub.io/register |
| DeepSeek | LLM | https://platform.deepseek.com/api_keys |
| Supabase | 数据库 | https://supabase.com → 新建 Project |

### 2. 初始化 Supabase

1. 进入 Supabase Dashboard → 你的项目。
2. 左侧 **SQL Editor → New query**。
3. 粘贴 `supabase/schema.sql` 全部内容并 Run。
4. 在 **Table Editor** 中确认 `stock_queries` 表已存在。
5. 在 **Project Settings → API** 复制：
   - `Project URL` → `SUPABASE_URL`
   - `service_role` secret → `SUPABASE_SERVICE_ROLE_KEY`（⚠️ 不要泄露给前端）

### 3. 推送代码到 GitHub

```bash
git init
git add .
git commit -m "feat: initial stock insight"
git branch -M main
git remote add origin https://github.com/<YOU>/stock-insight.git
git push -u origin main
```

---

## 方式 A：使用 Blueprint 一键部署（推荐）

1. 登录 [Render Dashboard](https://dashboard.render.com)。
2. **New → Blueprint** → 选择你的 GitHub 仓库。
3. Render 自动识别根目录 `render.yaml`，会创建：
   - `stock-insight-api`
   - `stock-insight-web`
4. 首次部署时会提示输入所有 `sync: false` 的环境变量，逐项填入：

   **后端 `stock-insight-api`**：
   - `FINNHUB_API_KEY`
   - `DEEPSEEK_API_KEY`
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `ALLOWED_ORIGINS` → 前端公网地址（部署完成后回填，例如 `https://stock-insight-web.onrender.com`）

   **前端 `stock-insight-web`**：
   - `VITE_API_BASE_URL` → 后端公网地址（部署完成后回填，例如 `https://stock-insight-api.onrender.com`）

5. 等待构建完成（首次约 5-10 分钟）。
6. 因为前后端互相引用 URL，部署完成后需要：
   - 把后端 URL 填入前端 `VITE_API_BASE_URL`，**手动触发前端 Redeploy**。
   - 把前端 URL 填入后端 `ALLOWED_ORIGINS`，**手动触发后端 Redeploy**。

---

## 方式 B：手动创建两个服务

### B.1 后端 Web Service

| 字段 | 值 |
|------|----|
| Runtime | Python 3 |
| Region | Singapore（或就近） |
| Root Directory | `backend` |
| Build Command | `pip install -r requirements.txt` |
| Start Command | `uvicorn app.main:app --host 0.0.0.0 --port $PORT` |
| Health Check Path | `/api/health` |

环境变量：见上方 Blueprint 部分。

### B.2 前端 Static Site

| 字段 | 值 |
|------|----|
| Root Directory | `frontend` |
| Build Command | `npm ci && npm run build` |
| Publish Directory | `dist` |
| Rewrite | `/* → /index.html`（type: Rewrite） |

环境变量：`VITE_API_BASE_URL=https://stock-insight-api.onrender.com`

---

## 验证部署

打开前端 URL，依次测试：

1. 输入 `AAPL`，点击 **查询** → 行情卡片正常显示。
2. 点击 **AI 分析** → 数秒后显示分析卡片。
3. 刷新页面 → 历史记录区显示刚才的查询。
4. 进入 Supabase → Table Editor → `stock_queries` → 应有新增行。
5. 浏览器开发者工具 Network 面板：所有请求 2xx 状态。

---

## 常见问题

**Q1: 前端报 CORS 错误？**
A: 检查后端 `ALLOWED_ORIGINS` 是否包含前端域名，且没有结尾斜杠。

**Q2: 第一次访问巨慢？**
A: Render 免费实例休眠 15 分钟后冷启动需 10-30 秒。可在 README 中说明，或用 cron-job.org 每 10 分钟 ping `/api/health` 保活。

**Q3: AI 分析失败 `LLM_FORMAT_ERROR`？**
A: 后端已自动重试 1 次。若长期失败，检查 DeepSeek 控制台余额与模型可用性。

**Q4: 历史记录为空？**
A: 确认 Supabase `service_role` key 正确，且 SQL 脚本执行成功；查看后端日志是否有 Supabase insert 错误。
