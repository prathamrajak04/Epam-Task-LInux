import os
import logging

from mem0 import AsyncMemoryClient
from app.state import LumiState

logger = logging.getLogger(__name__)


async def memory_retrieval(state: LumiState) -> LumiState:
    try:
        user_id = state.get("user_id")
        api_key = (
            os.getenv("mem0_api_key")
            or os.getenv("MEM0_API_KEY")
        )

        if not user_id or not api_key:
            logger.warning("Mem0 credentials or user_id missing")
            return {"memory_context": ""}

        client = AsyncMemoryClient(api_key=api_key)

        results = await client.search(
            state["message"],
            filters={"user_id": user_id}
        )

        memories = results.get("results", [])

        memory_context = "\n".join(
            f"- {item['memory']} "
            f"(Relevance: {item.get('score', 0):.2f})"
            for item in memories
            if item.get("memory")
        )

        return {
            "memory_context": memory_context
        }

    except Exception:
        logger.exception("Memory Retrieval Failed")
        return {"memory_context": ""}