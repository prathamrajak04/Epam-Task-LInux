import json
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from graph import graph
from uuid import uuid4
app = FastAPI()


@app.websocket("/ws/chat")
async def chat(ws : WebSocket):
    await ws.accept()

    thread_id = str(uuid4())
    sessionconfig = {"configurable": {"thread_id":thread_id}}

    try:
        while True:
            raw_data = await ws.receive_text()
            try:
                payload = json.loads(raw_data)
            except json.JSONDecodeError:
                await ws.send_json({
                    "status":"error",
                    "response": "invalid json syntax"
                })
                continue

            result = await graph.ainvoke({
                "message":payload.get("message")
            }, config=sessionconfig)
            await ws.send_json({
                "status":result["status"],
                "response": result["response"]
            })

    except WebSocketDisconnect:
        pass
                            

            