import os
import logging

from mem0 import AsyncMemoryClient
from app.state import LumiState

logger = logging.getLogger(__name__)
async def memory_store(state: LumiState) -> LumiState:
    try:
        user_id = state.get("user_id")
        api_key = (
            os.getenv("mem0_api_key")
            or os.getenv("MEM0_API_KEY")
        )
        if not user_id or not api_key:
            logger.warning("Mem0 credentials or user_id missing")
            return {"memory_store_failed": True}

        client = AsyncMemoryClient(api_key=api_key)
        messages = [
            {
                "role": "user",
                "content": state["message"]
            },
            {
                "role": "assistant",
                "content": state["generatedResp"]
            }
        ]
        await client.add(
            messages,
            user_id=user_id
        )
        return {
            "memory_store_failed": False
        }
    except Exception:
        logger.exception("Memory Storage Failed")
        return {"memory_store_failed": True}