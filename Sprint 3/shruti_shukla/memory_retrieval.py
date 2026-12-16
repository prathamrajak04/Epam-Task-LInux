import logging
import os

from dotenv import load_dotenv
from mem0 import AsyncMemoryClient

from app.state import LumiState


logger = logging.getLogger(__name__)
load_dotenv()


async def memory_retrieval(state: LumiState) -> LumiState:
    api_key = os.getenv("mem0_api_key")
    if not api_key:
        logger.warning("Memory retrieval skipped: mem0_api_key is not configured")
        return {
            "memory_context": "",
            "memory_retrieval_failed": True,
        }

    try:
        client = AsyncMemoryClient(api_key=api_key)
        memories = await client.search(
            state["message"],
            filters={"user_id": state["user_id"]},
        )

        results = memories.get("results", []) if isinstance(memories, dict) else []
        memory_context = "\n".join(
            f"- {item['memory']} (Relevance: {float(item.get('score', 0.0)):.2f})"
            for item in results
            if isinstance(item, dict) and item.get("memory")
        )
        return {
            "memory_context": memory_context,
            "memory_retrieval_failed": False,
        }
    except Exception:
        logger.exception("Memory retrieval failed")
        return {
            "memory_context": "",
            "memory_retrieval_failed": True,
        }


memory_retriever = memory_retrieval
