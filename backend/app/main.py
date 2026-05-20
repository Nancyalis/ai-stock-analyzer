import logging

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.config import get_settings
from app.routers import analyze, history, quote

settings = get_settings()
logging.basicConfig(
    level=settings.LOG_LEVEL,
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
)

app = FastAPI(title="Stock Insight API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)

app.include_router(quote.router)
app.include_router(analyze.router)
app.include_router(history.router)


@app.get("/api/health", tags=["health"])
async def health():
    return {"ok": True, "data": {"status": "healthy"}}


# ---------- 统一错误响应 ----------
ERROR_MESSAGES = {
    "BAD_SYMBOL": "股票代码格式不正确",
    "SYMBOL_NOT_FOUND": "未找到该股票代码",
    "RATE_LIMITED": "请求过于频繁，请稍后再试",
    "UPSTREAM_ERROR": "行情数据源暂时不可用",
    "LLM_UPSTREAM_ERROR": "AI 服务暂时不可用",
    "LLM_RATE_LIMITED": "AI 服务限流，请稍后再试",
    "LLM_FORMAT_ERROR": "AI 返回内容格式异常，请重试",
}


@app.exception_handler(HTTPException)
async def http_exception_handler(_: Request, exc: HTTPException):
    code = exc.detail if isinstance(exc.detail, str) else "ERROR"
    message = ERROR_MESSAGES.get(code, str(exc.detail))
    return JSONResponse(
        status_code=exc.status_code,
        content={"ok": False, "error": {"code": code, "message": message}},
    )
