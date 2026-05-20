import logging

from fastapi import APIRouter, HTTPException

from app.config import get_settings
from app.schemas import AnalyzeRequest
from app.services.llm_service import LLMFormatError, analyze_quote
from app.services.storage_service import save_query

router = APIRouter(prefix="/api", tags=["analyze"])
logger = logging.getLogger(__name__)


@router.post("/analyze")
async def post_analyze(req: AnalyzeRequest):
    sym = req.symbol.strip().upper()
    try:
        analysis = await analyze_quote(sym, req.quote)
    except LLMFormatError:
        raise HTTPException(status_code=502, detail="LLM_FORMAT_ERROR")

    settings = get_settings()
    try:
        save_query(sym, req.quote, analysis, settings.LLM_MODEL)
    except Exception:
        logger.exception("Supabase insert failed (non-fatal)")
        # 入库失败不阻塞分析结果返回

    return {"ok": True, "data": analysis.model_dump()}
