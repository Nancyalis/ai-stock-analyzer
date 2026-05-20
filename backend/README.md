# Backend - FastAPI

## 本地运行

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp ../.env.example .env            # 填写真实密钥
uvicorn app.main:app --reload --port 8000
```

打开 http://localhost:8000/docs 查看 Swagger。

## 目录结构

```
app/
├── main.py              # FastAPI 入口、CORS、统一错误处理
├── config.py            # 环境变量（pydantic-settings）
├── schemas.py           # Pydantic 模型 + LLM JSON Schema
├── routers/
│   ├── quote.py         # GET  /api/quote
│   ├── analyze.py       # POST /api/analyze
│   └── history.py       # GET  /api/history
└── services/
    ├── quote_service.py     # Finnhub
    ├── llm_service.py       # DeepSeek + JSON 校验 + 重试
    └── storage_service.py   # Supabase
```
