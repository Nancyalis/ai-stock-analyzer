# 贡献指南

## 提交规范

使用 Conventional Commits：

| 前缀 | 用途 |
|------|------|
| `feat:` | 新功能 |
| `fix:` | 缺陷修复 |
| `docs:` | 文档变更 |
| `refactor:` | 重构（不改变外部行为） |
| `style:` | 代码格式 |
| `chore:` | 构建、依赖、配置 |
| `test:` | 测试相关 |

示例：
```
feat(backend): add /api/analyze endpoint with DeepSeek
fix(frontend): handle SYMBOL_NOT_FOUND error display
docs: update deployment guide for Render blueprint
```

## 分支策略

- `main`：保护分支，仅通过 PR 合入。
- `feat/<name>` / `fix/<name>`：开发分支。

## 代码质量

- 后端：`pip install ruff && ruff check backend/app`
- 前端：`cd frontend && npm run lint`

## 提交前自检

- [ ] 所有密钥仅存在于 `.env`（已在 `.gitignore`）
- [ ] `README.md` 与 `docs/` 同步更新
- [ ] 关键改动添加 commit 说明
- [ ] 本地端到端跑通：查询 → 分析 → 历史
