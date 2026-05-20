"""行情数据服务 - Finnhub"""
import logging
from datetime import datetime, timezone

import httpx
from fastapi import HTTPException

from app.config import get_settings
from app.schemas import Quote

logger = logging.getLogger(__name__)
FINNHUB_QUOTE_URL = "https://finnhub.io/api/v1/quote"


async def fetch_quote(symbol: str) -> Quote:
    """从 Finnhub 拉取行情。

    Finnhub /quote 返回字段：
      c=当前价, d=涨跌额, dp=涨跌幅, h=最高, l=最低, o=开盘, pc=昨收, t=时间戳(s)
    无效代码时所有数值字段为 0。
    """
    settings = get_settings()
    params = {"symbol": symbol, "token": settings.FINNHUB_API_KEY}

    async with httpx.AsyncClient(timeout=10.0) as client:
        try:
            resp = await client.get(FINNHUB_QUOTE_URL, params=params)
        except httpx.HTTPError as e:
            logger.exception("Finnhub request failed")
            raise HTTPException(status_code=502, detail="UPSTREAM_ERROR") from e

    if resp.status_code == 429:
        raise HTTPException(status_code=429, detail="RATE_LIMITED")
    if resp.status_code != 200:
        logger.warning("Finnhub non-200: %s %s", resp.status_code, resp.text)
        raise HTTPException(status_code=502, detail="UPSTREAM_ERROR")

    payload = resp.json()
    # 无效代码：c == 0 且 pc == 0
    if not payload or (payload.get("c") == 0 and payload.get("pc") == 0):
        raise HTTPException(status_code=404, detail="SYMBOL_NOT_FOUND")

    ts = payload.get("t") or 0
    return Quote(
        symbol=symbol.upper(),
        current_price=float(payload["c"]),
        change=float(payload.get("d") or 0.0),
        change_percent=float(payload.get("dp") or 0.0),
        high=float(payload.get("h") or 0.0),
        low=float(payload.get("l") or 0.0),
        open=float(payload.get("o") or 0.0),
        previous_close=float(payload.get("pc") or 0.0),
        timestamp=datetime.fromtimestamp(ts, tz=timezone.utc) if ts else datetime.now(tz=timezone.utc),
    )
