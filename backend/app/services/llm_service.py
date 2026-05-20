"""LLM 分析服务 - DeepSeek（OpenAI 兼容协议）"""
import json
import logging

import httpx
from fastapi import HTTPException
from pydantic import ValidationError
from tenacity import retry, retry_if_exception_type, stop_after_attempt, wait_fixed

from app.config import get_settings
from app.schemas import Analysis, Quote

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """你是一名严谨的金融分析助手。你将收到一只股票的实时行情 JSON，请基于这些数据做简要分析。
你的输出必须是严格的 JSON 对象，字段如下：
- summary: string，2-4 句中文总结
- sentiment: 仅能取 "Bullish" | "Neutral" | "Bearish"
- risk_level: 仅能取 "Low" | "Medium" | "High"
- key_factors: string[]，3-5 条关键因素
- disclaimer: 固定为 "本内容由 AI 生成，不构成投资建议。"
不要输出任何 JSON 之外的文字、注释或 Markdown 代码块。"""


class LLMFormatError(Exception):
    """LLM 返回格式不符合 schema，可重试"""


def _build_user_prompt(symbol: str, quote: Quote) -> str:
    return (
        f"股票代码：{symbol}\n"
        f"行情数据：\n{quote.model_dump_json(indent=2)}"
    )


@retry(
    stop=stop_after_attempt(2),
    wait=wait_fixed(1),
    retry=retry_if_exception_type(LLMFormatError),
    reraise=True,
)
async def analyze_quote(symbol: str, quote: Quote) -> Analysis:
    settings = get_settings()
    url = f"{settings.DEEPSEEK_BASE_URL}/chat/completions"
    headers = {
        "Authorization": f"Bearer {settings.DEEPSEEK_API_KEY}",
        "Content-Type": "application/json",
    }
    body = {
        "model": settings.LLM_MODEL,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": _build_user_prompt(symbol, quote)},
        ],
        "response_format": {"type": "json_object"},
        "temperature": 0.3,
        "max_tokens": 600,
    }

    async with httpx.AsyncClient(timeout=30.0) as client:
        try:
            resp = await client.post(url, headers=headers, json=body)
        except httpx.HTTPError as e:
            logger.exception("DeepSeek request failed")
            raise HTTPException(status_code=502, detail="LLM_UPSTREAM_ERROR") from e

    if resp.status_code == 429:
        raise HTTPException(status_code=429, detail="LLM_RATE_LIMITED")
    if resp.status_code != 200:
        logger.warning("DeepSeek non-200: %s %s", resp.status_code, resp.text)
        raise HTTPException(status_code=502, detail="LLM_UPSTREAM_ERROR")

    data = resp.json()
    try:
        content = data["choices"][0]["message"]["content"]
        parsed = json.loads(content)
        return Analysis(**parsed)
    except (KeyError, json.JSONDecodeError, ValidationError) as e:
        logger.warning("LLM output invalid: %s | raw=%s", e, data)
        raise LLMFormatError(str(e)) from e
