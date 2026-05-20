# API 文档

Base URL（本地）：`http://localhost:8000`
Base URL（生产）：`https://stock-insight-api.onrender.com`

所有响应统一封装：

```jsonc
// 成功
{ "ok": true,  "data": { ... } }
// 失败
{ "ok": false, "error": { "code": "BAD_SYMBOL", "message": "股票代码格式不正确" } }
```

---

## GET `/api/health`

健康检查。

**Response**
```json
{ "ok": true, "data": { "status": "healthy" } }
```

---

## GET `/api/quote?symbol={SYMBOL}`

获取指定股票的实时行情。

**Query**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `symbol` | string | ✅ | 股票代码，1-6 位，大写字母，可含 `.` `-` |

**Response 200**
```json
{
  "ok": true,
  "data": {
    "symbol": "AAPL",
    "current_price": 198.42,
    "change": -2.15,
    "change_percent": -1.07,
    "high": 201.20,
    "low": 197.80,
    "open": 200.50,
    "previous_close": 200.57,
    "timestamp": "2026-05-21T20:00:00+00:00"
  }
}
```

**错误码**
| HTTP | code | 说明 |
|------|------|------|
| 400 | `BAD_SYMBOL` | 代码格式不合法 |
| 404 | `SYMBOL_NOT_FOUND` | 未找到该股票 |
| 429 | `RATE_LIMITED` | Finnhub 限流 |
| 502 | `UPSTREAM_ERROR` | 上游数据源异常 |

---

## POST `/api/analyze`

调用 LLM 对行情数据进行结构化分析；分析结果与行情一并落入 Supabase。

**Request Body**
```json
{
  "symbol": "AAPL",
  "quote": {
    "symbol": "AAPL",
    "current_price": 198.42,
    "change": -2.15,
    "change_percent": -1.07,
    "high": 201.20,
    "low": 197.80,
    "open": 200.50,
    "previous_close": 200.57,
    "timestamp": "2026-05-21T20:00:00+00:00"
  }
}
```

**Response 200**
```json
{
  "ok": true,
  "data": {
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
}
```

**Schema 约束**
- `sentiment` 仅能取 `Bullish` / `Neutral` / `Bearish`
- `risk_level` 仅能取 `Low` / `Medium` / `High`
- `key_factors` 长度 1-8
- 后端使用 pydantic 严格校验；LLM 返回非法 JSON 时自动重试 1 次

**错误码**
| HTTP | code | 说明 |
|------|------|------|
| 429 | `LLM_RATE_LIMITED` | LLM 限流 |
| 502 | `LLM_UPSTREAM_ERROR` | LLM 网络/服务错误 |
| 502 | `LLM_FORMAT_ERROR` | LLM 输出格式无法解析 |

---

## GET `/api/history?limit={N}`

获取最近 N 条历史查询，按时间倒序。

**Query**
| 参数 | 类型 | 默认 | 范围 |
|------|------|------|------|
| `limit` | int | 10 | 1-50 |

**Response 200**
```json
{
  "ok": true,
  "data": [
    {
      "id": "9d3...",
      "symbol": "AAPL",
      "quote_data": { "symbol": "AAPL", "current_price": 198.42, "...": "..." },
      "analysis": { "summary": "...", "sentiment": "Neutral", "...": "..." },
      "llm_model": "deepseek-chat",
      "created_at": "2026-05-21T20:01:34+00:00"
    }
  ]
}
```
