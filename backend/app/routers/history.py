from fastapi import APIRouter, Query

from app.services.storage_service import list_recent

router = APIRouter(prefix="/api", tags=["history"])


@router.get("/history")
async def get_history(limit: int = Query(10, ge=1, le=50)):
    rows = list_recent(limit)
    return {"ok": True, "data": rows}
