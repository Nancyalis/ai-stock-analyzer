# CI / CD 指南

本项目使用 **GitHub Actions** 做持续集成与持续部署，通过 **Render Deploy Hooks** 自动发布。

---

## 1. 总览

| Workflow | 文件 | 触发 | 作用 |
|----------|------|------|------|
| Backend CI | `.github/workflows/backend-ci.yml` | push/PR 且变更 `backend/**` | ruff lint + 导入检查 + pytest |
| Frontend CI | `.github/workflows/frontend-ci.yml` | push/PR 且变更 `frontend/**` | TypeScript 编译 + Vite 构建 |
| Deploy | `.github/workflows/deploy.yml` | push 到 `main` 或手动 | 调用 Render Deploy Hook + 健康检查 |
| Dependabot | `.github/dependabot.yml` | 每周一 | 自动提交依赖升级 PR |

设计要点：
- **只跑变更区域**：`paths` 过滤 + `dorny/paths-filter` 让前后端 CI 与部署相互独立。
- **不重复部署**：`concurrency: deploy-main` 保证同一分支同一时刻只有一次部署。
- **首次冷启动友好**：部署后 90s 才开始健康检查，并最多重试 10 次（≈ 3 分钟）。

---

## 2. 一次性配置（5 分钟）

### 2.1 获取 Render Deploy Hook

1. 打开 [Render Dashboard](https://dashboard.render.com)。
2. 进入 `stock-insight-api` 服务 → **Settings** → 滚动到 **Deploy Hook** → **Copy**。
3. 在 `stock-insight-web` 服务做同样操作。

### 2.2 在 GitHub 配置 Secrets / Variables

仓库页面 → **Settings → Secrets and variables → Actions**：

**Secrets**（敏感，加密存储）：

| 名称 | 值 |
|------|-----|
| `RENDER_BACKEND_DEPLOY_HOOK` | 后端 Deploy Hook URL |
| `RENDER_FRONTEND_DEPLOY_HOOK` | 前端 Deploy Hook URL |

**Variables**（公开，仅用于显示）：

| 名称 | 值 |
|------|-----|
| `BACKEND_PUBLIC_URL` | `https://stock-insight-api.onrender.com` |

> ⚠️ 切勿把 Deploy Hook URL 写到代码或公共 wiki 中 —— 任何人持有该 URL 都能触发部署。

### 2.3 验证

推一次小改动到 `main`：

```bash
git commit --allow-empty -m "chore: trigger CI"
git push origin main
```

进入仓库 **Actions** 标签页，你应该看到：
1. 相应的 CI workflow（仅当 `backend/` 或 `frontend/` 有变化）。
2. **Deploy to Render** workflow 运行：detect-changes → deploy-* → smoke-test。
3. 90 秒后 smoke-test 命中 `/api/health` 返回 200。

---

## 3. 手动触发部署

进入 **Actions → Deploy to Render → Run workflow**，可选择：

| 选项 | 说明 |
|------|------|
| `both` | 同时重新部署前后端 |
| `backend` | 仅后端 |
| `frontend` | 仅前端 |

适用场景：
- 修改了 Render 环境变量，需要重新启动服务
- Render 实例休眠后需手动唤醒
- 部分提交未触发自动部署但确实希望强制发布

---

## 4. 本地复现 CI

在推送前可以在本地跑一遍同样的检查：

```bash
# 后端
cd backend
. .venv/bin/activate
pip install ruff
ruff check app
ruff format --check app
python -c "from app.main import app; print(app.title)"

# 前端
cd ../frontend
npm ci
npm run build
```

或一键：

```bash
make lint
make build
```

---

## 5. 故障排查

| 现象 | 排查 |
|------|------|
| `Secret RENDER_*_DEPLOY_HOOK is not set` | 在仓库 Settings 配置 secrets |
| smoke-test 失败 | Render 冷启动 / 后端环境变量缺失。打开 Render 服务日志查看启动报错 |
| `ruff check` 报错但本地没问题 | 检查 Python 版本是否一致；CI 跑 3.11/3.12 矩阵 |
| 前端 build 报 TS 错误 | 本地跑 `npm run build` 复现，CI 不带 watch 不会忽略 TS 严格错误 |
| Dependabot PR 过多 | 在 `.github/dependabot.yml` 调小 `open-pull-requests-limit` |

---

## 6. 安全注意事项

- Deploy Hook URL **等同于半个部署密钥**，泄露请立即在 Render Dashboard 旋转。
- 不要把任何真实密钥（Finnhub / DeepSeek / Supabase）写到 workflow 文件里。
- `pull_request` 触发的 workflow **不会**拿到 secrets（GitHub 默认策略），所以 fork 的 PR 不会触发部署，这是有意为之。
