# AI 辅助开发记录

本项目使用 **Claude Code（Opus 4.7）** 作为主要 AI 编程助手，贯穿需求、设计、编码、文档全流程。

## 工具与分工

| 阶段 | 使用工具 | 主要产出 |
|------|----------|----------|
| 需求文档 | Claude Code | `REQUIREMENTS.md`：用户故事、API 设计、Schema、验收标准 |
| 架构设计 | Claude Code | 技术选型、目录结构、`render.yaml` 蓝图 |
| 后端实现 | Claude Code | FastAPI 路由、服务层、Pydantic Schema、错误处理 |
| LLM Prompt 调优 | Claude Code | DeepSeek System Prompt + few-shot |
| 前端实现 | Claude Code / Cursor | React 组件、Tailwind 样式、API 客户端 |
| Supabase SQL | Claude Code | 建表、索引、视图 |
| 部署文档 | Claude Code | `docs/DEPLOYMENT.md` |

## 关键 Prompt 示例

### 1. 需求文档生成
> 股票分析面板（精简版）任务：使用 AI 工具构建一个全栈应用，调用 LLM 分析股票数据。核心功能：用户输入股票代码，调用免费 API 获取行情；点击按钮调用 LLM API；必须让 LLM 返回严格 JSON 格式（包含 summary、sentiment、risk_level）；存入 Supabase。技术红线：部署到 Render.com，代码提交 GitHub。请帮我写一份好的需求文档。

### 2. LLM 严格 JSON 输出
在 `backend/app/services/llm_service.py` 中：
- 使用 DeepSeek 的 `response_format: { type: "json_object" }` 强制 JSON 模式
- Pydantic `Analysis` 模型用 `Literal` 类型锁定 sentiment / risk_level 取值
- 使用 `tenacity` 在解析失败时重试 1 次

### 3. 错误统一封装
通过 `FastAPI` 的 `@app.exception_handler(HTTPException)` 把所有错误转换成 `{ ok: false, error: { code, message } }` 形式，前端按 code 处理。

## 经验记录

- DeepSeek 的 `response_format=json_object` 比依赖 prompt 约束稳定得多，但仍需 Pydantic 二次校验。
- Pydantic `Literal` 类型相当于运行时枚举校验，比手写 `if x not in [...]` 简洁。
- Render 免费实例冷启动严重，前端需做明显的 loading 态，否则用户会以为页面卡死。
- 前后端互相引用 URL 时，部署顺序需要交叉回填，blueprint 不能完全一键完成。
