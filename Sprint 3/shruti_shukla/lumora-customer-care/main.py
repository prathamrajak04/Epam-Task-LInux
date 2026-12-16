import os
from typing import Annotated, TypedDict

from dotenv import load_dotenv
from langchain_core.messages import AnyMessage
from langchain_google_genai import ChatGoogleGenerativeAI 
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph
from langgraph.graph.message import add_messages

from faq_data import FAQ_DATA

load_dotenv()

api_key = os.getenv("GEMINI_API_KEY")
if not api_key:
    raise ValueError("Add your Gemini key to the .env file first.")

model = ChatGoogleGenerativeAI(
    model=os.getenv("GEMINI_MODEL", "gemini-3.5-flash-lite"),
    google_api_key=api_key,
)


class ChatState(TypedDict):
    messages: Annotated[list[AnyMessage], add_messages]
    question: str
    answer: str


def chat(state: ChatState) -> dict:
    question = state["question"].strip()
    clean = question.lower().strip("?!. ")

    if not question:
        answer = "Hey there! Looks like you didn't type anything. How can I help?"
    elif clean in ["hi", "hello", "hey"]:
        answer = "Hi! Welcome to Lumora Customer Care. Ask me anything about Lumora or Lumi."
    elif clean in ["thanks", "thank you"]:
        answer = "You're welcome! Let me know if you need anything else."
    else:
        fact = None
        for key, value in FAQ_DATA.items():
            if key.lower().strip("?!. ") == clean:
                fact = value
                break

        if fact is None:
            answer = "I'm not sure about that yet, and I don't want to guess. You can ask me about Lumora or Lumi!"
        else:
            prompt = [
                (
                    "system",
                    "You are a friendly customer care helper for Lumora. "
                    f"Reply warmly in 1 or 2 short sentences using only this fact: {fact}",
                )
            ]
            prompt += state["messages"][-4:]
            prompt.append(("human", question))

            try:
                result = model.invoke(prompt)
                answer = result.content
                if not isinstance(answer, str) or not answer.strip():
                    answer = fact
            except Exception:
                answer = fact

    return {
        "question": question,
        "answer": answer,
        "messages": [
            {"role": "user", "content": question},
            {"role": "assistant", "content": answer},
        ],
    }


graph = StateGraph(ChatState)
graph.add_node("chat", chat)
graph.add_edge(START, "chat")
graph.add_edge("chat", END)
bot = graph.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "lumora-demo"}}
print("Hi! Welcome to Lumora Customer Care. Type 'exit' to stop.")

while True:
    question = input("You: ")
    if question.strip().lower() == "exit":
        print("Lumora Care: Bye! Take care.")
        break

    result = bot.invoke({"question": question, "messages": []}, config)
    print("Lumora Care:", result["answer"], "\n")
