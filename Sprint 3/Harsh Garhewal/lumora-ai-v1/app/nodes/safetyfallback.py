from app.state import LumiState

async def safetyfallback(state : LumiState) -> LumiState:

    if state["generation_failed"] is True:
        return{
            "status":"fallback",
            "response":"Unable to Generate response"
        }
    if state["input_validate"] is False:
        return{
            "status":"fallback",
            "response":"invalid input"
        }

    return{
        "response":"error",
        "status":"fallback"
    }