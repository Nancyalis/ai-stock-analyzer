import re
from fastapi import APIRouter, HTTPException, Query

from app.services.quote_service import fetch_quote

router = APIRouter(prefix="/api", tags=["quote"])

_SYMBOL_RE = re.compile(r"^[A-Z\.\-]{1,6}$")


@router.get("/quote")
async def get_quote(symbol: str = Query(..., min_length=1, max_length=8)):
    sym = symbol.strip().upper()
    if not _SYMBOL_RE.match(sym):
        raise HTTPException(status_code=400, detail="BAD_SYMBOL")
    quote = await fetch_quote(sym)
    return {"ok": True, "data": quote.model_dump(mode="json")}
