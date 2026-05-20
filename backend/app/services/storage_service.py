"""Supabase 存储服务"""
import logging
from functools import lru_cache
from typing import Optional

from supabase import Client, create_client

from app.config import get_settings
from app.schemas import Analysis, Quote

logger = logging.getLogger(__name__)


@lru_cache
def _client() -> Client:
    s = get_settings()
    return create_client(s.SUPABASE_URL, s.SUPABASE_SERVICE_ROLE_KEY)


def save_query(
    symbol: str,
    quote: Quote,
    analysis: Optional[Analysis] = None,
    llm_model: Optional[str] = None,
) -> dict:
    row = {
        "symbol": symbol.upper(),
        "quote_data": quote.model_dump(mode="json"),
        "analysis": analysis.model_dump(mode="json") if analysis else None,
        "llm_model": llm_model,
    }
    res = _client().table("stock_queries").insert(row).execute()
    return res.data[0] if res.data else row


def list_recent(limit: int = 10) -> list[dict]:
    limit = max(1, min(limit, 50))
    res = (
        _client()
        .table("stock_queries")
        .select("id, symbol, quote_data, analysis, llm_model, created_at")
        .order("created_at", desc=True)
        .limit(limit)
        .execute()
    )
    return res.data or []
