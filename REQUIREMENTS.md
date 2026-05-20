# 股票分析面板（精简版）需求文档

> 版本：v1.0
> 日期：2026-05-20
> 文档类型：产品需求文档（PRD） + 技术设计简版

---

## 1. 项目背景

构建一个轻量级的全栈 Web 应用：用户输入美股股票代码（如 `AAPL`、`TSLA`），系统拉取实时/近实时行情数据，调用 LLM 对数据进行结构化分析，并将查询与分析结果持久化到 Supabase。本项目同时作为 **AI 辅助编程能力评估** 的载体，要求全程使用 AI 工具（Cursor / Windsurf / Claude 等）协作完成。

---

## 2. 目标与非目标

### 2.1 目标
- **可用的最小闭环**：输入股票代码 → 获取行情 → AI 分析 → 展示 → 入库。
- **结构化 LLM 输出**：LLM 必须返回严格 JSON，便于前端渲染与后续二次消费。
- **可部署可访问**：在 Render.com 上线，提供公网可访问的 URL。
- **代码可追溯**：所有代码提交至 GitHub，commit 历史清晰。

### 2.2 非目标（本期不做）
- 用户注册 / 登录 / 权限体系。
- 自选股、多股票组合、回测、交易下单。
- 高频实时推送（WebSocket、行情订阅）。
- 移动端原生应用。
- 复杂图表（K 线、技术指标叠加）。

---

## 3. 用户故事

| 编号 | 角色 | 用户故事 | 优先级 |
|------|------|----------|--------|
| US-01 | 访客 | 我希望在输入框输入股票代码并提交，能看到该股票的最新行情数据 | P0 |
| US-02 | 访客 | 我希望点击"AI 分析"按钮后，能看到 LLM 给出的总结、情绪判断和风险评估 | P0 |
| US-03 | 访客 | 我希望分析结果以清晰的卡片形式展示，情绪和风险有视觉区分 | P0 |
| US-04 | 访客 | 我希望页面下方能看到最近几次的历史查询记录 | P1 |
| US-05 | 访客 | 我希望输入错误代码时能看到友好的错误提示 | P1 |
| US-06 | 访客 | 我希望页面在加载/请求时能看到 loading 状态 | P1 |

---

## 4. 功能需求

### 4.1 行情数据获取（F1）
- **输入**：股票代码（字符串，统一转大写，长度 1–6）。
- **数据源**（任选其一，建议优先级）：
  1. **Finnhub**（https://finnhub.io） — 免费 60 次/分钟，提供 quote、公司基本信息。
  2. **Alpha Vantage**（https://www.alphavantage.co） — 免费 5 次/分钟、500 次/天。
  3. **Yahoo Finance 非官方接口**（`yfinance` Python 库或 RapidAPI 代理）。
- **必须返回字段**：
  - `symbol`：股票代码
  - `current_price`：当前价格
  - `change`：涨跌额
  - `change_percent`：涨跌幅（%）
  - `high` / `low` / `open` / `previous_close`
  - `timestamp`：行情时间戳
- **错误处理**：股票代码不存在 → 返回 404 + 友好提示；API 限流 → 返回 429 + 提示稍后重试。

### 4.2 LLM 分析（F2）
- **触发方式**：行情数据加载完成后，用户点击 **"AI 分析"** 按钮触发。
- **LLM 选型**：任选其一（OpenAI GPT-4o-mini、Anthropic Claude Haiku、DeepSeek、Kimi 等）。
- **Prompt 设计要求**：
  - 使用 **System Prompt** 约束角色为"专业金融分析助手"。
  - 在 User Prompt 中注入完整行情 JSON。
  - **强制 JSON 输出**：使用 OpenAI 的 `response_format: { type: "json_object" }` 或 Claude 的 `tool_use` / prefill `{` 技巧。
  - 增加示例（few-shot）以提高稳定性。
- **LLM 必须严格返回如下 JSON Schema**：

```json
{
  "summary": "string，2–4 句话，对当前股票表现的中文总结",
  "sentiment": "Bullish | Neutral | Bearish",
  "risk_level": "Low | Medium | High",
  "key_factors": ["string", "string", "..."],
  "disclaimer": "string，免责声明"
}
```

- **后端校验**：
  - 解析失败 → 重试 1 次；二次失败 → 返回 502 + 错误提示。
  - 字段缺失或枚举值非法 → 视为失败。
- **免责声明**：LLM 输出与前端展示均需包含"本内容由 AI 生成，不构成投资建议"。

### 4.3 数据持久化（F3）
- **存储介质**：Supabase（Postgres）。
- **表设计**：

**表 `stock_queries`**
| 字段 | 类型 | 说明 |
|------|------|------|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | 主键 |
| `symbol` | `text` not null | 股票代码 |
| `quote_data` | `jsonb` not null | 完整行情快照 |
| `analysis` | `jsonb` | LLM 返回的 JSON（可为空，表示用户未点分析） |
| `llm_model` | `text` | 使用的模型名 |
| `created_at` | `timestamptz` default `now()` | 创建时间 |

- **索引**：`(symbol)`、`(created_at desc)`。
- **行级安全（RLS）**：本期对外不暴露 Supabase，所有写入走后端 `service_role` key，因此 RLS 可保持默认关闭或仅允许后端写入。

### 4.4 历史记录展示（F4）
- 首页底部展示最近 **10 条** 查询记录，按 `created_at` 倒序。
- 每条记录包含：股票代码、查询时间、情绪标签、当时价格。
- 点击某条记录可重新展开当时的完整分析（从 `analysis` 字段读取）。

---

## 5. 非功能需求

| 类别 | 要求 |
|------|------|
| **性能** | 行情接口 P95 < 1.5s；LLM 接口 P95 < 8s；首屏 LCP < 2.5s |
| **可用性** | Render.com 免费实例冷启动可接受；前端需有 loading / error / empty 三态 |
| **安全** | 所有第三方 API Key（行情、LLM、Supabase service_role）仅存于后端环境变量，**绝不**出现在前端代码或 GitHub 仓库 |
| **可观测** | 后端打印关键日志：请求入参、第三方 API 耗时、LLM 原始返回、异常堆栈 |
| **代码质量** | 通过 lint；关键模块有类型标注；README 完整 |
| **兼容性** | 现代浏览器（Chrome / Edge / Safari 最新两个大版本） |

---

## 6. 技术架构（建议方案，非强制）

```
┌──────────────┐      HTTPS       ┌──────────────────┐
│  Frontend    │ ───────────────► │  Backend API     │
│ React + Vite │                  │ FastAPI / Express│
│  Tailwind    │ ◄─────────────── │                  │
└──────────────┘                  └────────┬─────────┘
                                           │
                          ┌────────────────┼────────────────┐
                          ▼                ▼                ▼
                   ┌────────────┐   ┌────────────┐   ┌────────────┐
                   │ Finnhub /  │   │  LLM API   │   │  Supabase  │
                   │ AlphaVtg   │   │ (OpenAI…)  │   │ (Postgres) │
                   └────────────┘   └────────────┘   └────────────┘
```

### 6.1 推荐技术栈
- **前端**：React 18 + Vite + TypeScript + TailwindCSS + shadcn/ui + lucide-react
- **后端**：Python 3.11 + FastAPI + httpx + pydantic（或 Node.js + Express + zod）
- **数据库**：Supabase（Postgres + REST/Client SDK）
- **部署**：Render.com（前端 Static Site + 后端 Web Service，或单体 Web Service 同时托管前后端）
- **CI**：GitHub Actions（可选）跑 lint / typecheck

### 6.2 API 设计（后端）

| Method | Path | 说明 |
|--------|------|------|
| `GET` | `/api/health` | 健康检查 |
| `GET` | `/api/quote?symbol=AAPL` | 获取行情；返回 4.1 中的字段 |
| `POST` | `/api/analyze` | Body: `{ symbol, quote }`；返回 4.2 中的 JSON；同时落库 |
| `GET` | `/api/history?limit=10` | 返回最近 N 条查询记录 |

所有接口统一返回结构：
```json
{ "ok": true,  "data": { ... } }
{ "ok": false, "error": { "code": "BAD_SYMBOL", "message": "..." } }
```

### 6.3 环境变量

| 变量名 | 用途 |
|--------|------|
| `FINNHUB_API_KEY` | 行情接口密钥 |
| `LLM_API_KEY` | OpenAI / Anthropic / DeepSeek 密钥 |
| `LLM_MODEL` | 模型名，如 `gpt-4o-mini` |
| `SUPABASE_URL` | Supabase 项目 URL |
| `SUPABASE_SERVICE_ROLE_KEY` | 服务端密钥（仅后端） |
| `ALLOWED_ORIGINS` | CORS 白名单 |

---

## 7. UI / UX 设计要点

- **布局**：单页应用，垂直分区：
  1. 顶部标题 + 输入框 + 查询按钮
  2. 行情卡片（价格、涨跌、OHLC）
  3. "AI 分析" 按钮（行情就绪后激活）
  4. 分析结果卡片（summary / sentiment / risk / key_factors）
  5. 历史记录列表
- **情绪标签视觉**：Bullish=绿，Neutral=灰，Bearish=红。
- **风险标签视觉**：Low=绿底，Medium=黄底，High=红底。
- **空/错/加载态**：均要单独设计，禁止白屏。
- **响应式**：≥ 768px 双栏，< 768px 单栏堆叠。

---

## 8. 验收标准（DoD）

应用须同时满足以下条件方可视为完成：

1. **功能完整**
   - [ ] 输入合法股票代码可返回行情。
   - [ ] 点击"AI 分析"返回符合 Schema 的 JSON 并正确渲染。
   - [ ] 每次成功的查询与分析均落入 Supabase `stock_queries` 表。
   - [ ] 历史记录区可见最近 10 条。

2. **健壮性**
   - [ ] 非法股票代码、API 限流、LLM 失败均有用户可读的错误提示，不出现裸异常。
   - [ ] LLM 返回非 JSON 时有重试与降级。

3. **部署**
   - [ ] 在 Render.com 部署成功，提供可访问的公网 URL。
   - [ ] 环境变量在 Render 后台配置，仓库内无任何密钥明文。

4. **代码**
   - [ ] GitHub 仓库 public（或对评审者开放），含完整 README：项目简介、技术栈、本地启动步骤、环境变量说明、部署步骤、在线 Demo 链接、截图。
   - [ ] commit 历史粒度合理（≥ 5 个有意义的 commit）。

5. **演示材料**
   - [ ] 在 README 或单独文档中提供：在线 URL、测试用股票代码（如 AAPL / TSLA / NVDA）、关键截图或 30 秒以内 GIF。

---

## 9. 里程碑与排期建议（参考，3–5 天工作量）

| Day | 产出 |
|-----|------|
| D1 | 初始化前后端骨架；接入行情 API；完成 `/api/quote` |
| D2 | 接入 LLM；产出稳定 JSON；完成 `/api/analyze` |
| D3 | Supabase 建表 + 落库；历史记录接口与 UI |
| D4 | UI 打磨、错误态、响应式；端到端联调 |
| D5 | Render 部署、README、录制 Demo |

---

## 10. 风险与缓解

| 风险 | 影响 | 缓解措施 |
|------|------|----------|
| 行情 API 限流 / 字段差异 | 数据缺失 | 选定一家主用 + 一家备用；统一在后端做字段归一化 |
| LLM 输出非 JSON | 前端崩溃 | `response_format=json_object` + Pydantic 校验 + 一次重试 + 降级文案 |
| Render 免费实例冷启动慢 | 首次访问 10s+ | README 说明冷启动现象；或使用 cron 保活（可选） |
| 密钥泄露 | 账单 / 安全风险 | 仅后端持有密钥；`.env` 加入 `.gitignore`；提交前 `git secrets` 扫描 |
| LLM 给出投资建议被误读 | 合规风险 | 强制 `disclaimer` 字段 + 前端固定免责横幅 |

---

## 11. 交付清单

提交时需同时给出：

1. **GitHub 仓库地址**（含完整源码与 README）
2. **Render.com 在线访问地址**
3. **Supabase 表结构截图**（或 SQL 文件）
4. **3 张以上运行截图**：输入页、行情页、分析结果页
5. **使用的 AI 工具说明**：列出哪些步骤使用了 Cursor / Claude / Windsurf 等，附 1–2 段关键 Prompt 作为佐证

---

## 附录 A：示例 LLM Prompt

**System：**
```
你是一名严谨的金融分析助手。你将收到一只股票的实时行情 JSON，请基于这些数据做简要分析。
你的输出必须是严格的 JSON 对象，字段如下：
- summary: string，2–4 句中文总结
- sentiment: 仅能取 "Bullish" | "Neutral" | "Bearish"
- risk_level: 仅能取 "Low" | "Medium" | "High"
- key_factors: string[]，3–5 条关键因素
- disclaimer: 固定为 "本内容由 AI 生成，不构成投资建议。"
不要输出任何 JSON 之外的文字、注释或 Markdown 代码块。
```

**User：**
```
股票代码：AAPL
行情数据：
{
  "current_price": 198.42,
  "change": -2.15,
  "change_percent": -1.07,
  "high": 201.20,
  "low": 197.80,
  "open": 200.50,
  "previous_close": 200.57,
  "timestamp": "2026-05-20T20:00:00Z"
}
```

**期望输出示例：**
```json
{
  "summary": "AAPL 今日小幅回落，收于 198.42 美元，跌幅约 1.07%。盘中波动温和，未跌破近期支撑位。",
  "sentiment": "Neutral",
  "risk_level": "Medium",
  "key_factors": [
    "短线跌幅有限，未破关键支撑",
    "成交量未见放大，情绪偏观望",
    "大盘整体环境需结合宏观因素判断"
  ],
  "disclaimer": "本内容由 AI 生成，不构成投资建议。"
}
```
