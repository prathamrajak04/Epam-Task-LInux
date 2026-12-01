from typing import TypedDict
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from pydantic import BaseModel
from langgraph.graph import StateGraph, START, END



class LumiState(TypedDict):
    user_message: str
    lumi_response: str


def lumi_brain(state: LumiState):
    message = state["user_message"].lower()

    if "hello" in message or "hi" in message:
        response = "Hello! I am Lumi. How are you today?"

    elif "sad" in message:
        response = "I am here with you. Would you like to talk about it?"

    elif "happy" in message:
        response = "That is wonderful! Tell me what made you happy."

    else:
        response = "I am listening. Tell me more."

    return {"lumi_response": response}


graph_builder = StateGraph(LumiState)

graph_builder.add_node("lumi_brain", lumi_brain)
graph_builder.add_edge(START, "lumi_brain")
graph_builder.add_edge("lumi_brain", END)

lumi_graph = graph_builder.compile()



app = FastAPI(title="LUMORA - Lumi AI")
@app.get("/")
def home():
    return {
        "project": "LUMORA",
        "message": "Lumi AI Backend is running!",
        "status": "Online"
    }

class ChatRequest(BaseModel):
    message: str


@app.post("/chat")
def chat_with_lumi(request: ChatRequest):

    result = lumi_graph.invoke({
        "user_message": request.message,
        "lumi_response": ""
    })

    return {
        "user_message": request.message,
        "lumi_response": result["lumi_response"]
    }


@app.websocket("/ws/lumi")
async def lumi_websocket(websocket: WebSocket):

    await websocket.accept()

    print("Godot connected to Lumi!")

    try:
        while True:

          
            data = await websocket.receive_json()

            user_message = data.get("message", "")

            result = lumi_graph.invoke({
                "user_message": user_message,
                "lumi_response": ""
            })

        
            await websocket.send_json({
                "user_message": user_message,
                "lumi_response": result["lumi_response"]
            })

    except WebSocketDisconnect:
        print("Godot disconnected from Lumi.")
