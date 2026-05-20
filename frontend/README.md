# Frontend - React + Vite

## 本地运行

```bash
npm install
npm run dev
```

打开 http://localhost:5173。Vite dev server 已配置 `/api` 代理到 `http://localhost:8000`，本地开发无需设置 `VITE_API_BASE_URL`。

## 生产构建

```bash
npm run build
# 产物在 dist/
npm run preview   # 本地预览构建产物
```

## 部署到 Render Static Site

- Build Command：`npm ci && npm run build`
- Publish Directory：`dist`
- 环境变量：`VITE_API_BASE_URL=https://stock-insight-api.onrender.com`
- 添加 rewrite 规则：`/* -> /index.html`（SPA 路由）
