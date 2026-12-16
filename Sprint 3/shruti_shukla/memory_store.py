import logging
import os

from dotenv import load_dotenv
from mem0 import AsyncMemoryClient

from app.state import LumiState


logger = logging.getLogger(__name__)
load_dotenv()


async def memory_store(state: LumiState) -> LumiState:
    api_key = os.getenv("mem0_api_key")
    if not api_key:
        logger.warning("Memory store skipped: mem0_api_key is not configured")
        return {"memory_store_failed": True}

    try:
        client = AsyncMemoryClient(api_key=api_key)
        memory = [
            {"role": "user", "content": state["message"]},
            {"role": "assistant", "content": state["generatedResp"]},
        ]
        await client.add(memory, user_id=state["user_id"])
        return {"memory_store_failed": False}
    except Exception:
        logger.exception("Memory store failed")
        return {"memory_store_failed": True}


memory_storage = memory_store
