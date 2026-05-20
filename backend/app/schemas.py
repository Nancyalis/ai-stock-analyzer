from datetime import datetime
from typing import Literal, Optional
from pydantic import BaseModel, Field


# ---------- 通用响应封装 ----------
class ApiError(BaseModel):
    code: str
    message: str


class ApiResponse(BaseModel):
    ok: bool
    data: Optional[dict] = None
    error: Optional[ApiError] = None


# ---------- 行情 ----------
class Quote(BaseModel):
    symbol: str
    current_price: float
    change: float
    change_percent: float
    high: float
    low: float
    open: float
    previous_close: float
    timestamp: datetime


# ---------- LLM 分析（严格 schema） ----------
Sentiment = Literal["Bullish", "Neutral", "Bearish"]
RiskLevel = Literal["Low", "Medium", "High"]


class Analysis(BaseModel):
    summary: str = Field(..., min_length=1, max_length=600)
    sentiment: Sentiment
    risk_level: RiskLevel
    key_factors: list[str] = Field(..., min_length=1, max_length=8)
    disclaimer: str


# ---------- 请求 / 响应 ----------
class AnalyzeRequest(BaseModel):
    symbol: str
    quote: Quote


class HistoryItem(BaseModel):
    id: str
    symbol: str
    quote_data: dict
    analysis: Optional[dict] = None
    llm_model: Optional[str] = None
    created_at: datetime
