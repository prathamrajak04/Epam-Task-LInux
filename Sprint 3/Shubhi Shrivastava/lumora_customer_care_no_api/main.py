from typing import TypedDict, Annotated
from langchain_core.messages import HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from langgraph.checkpoint.memory import InMemorySaver
class State(TypedDict):
    messages: Annotated[list, add_messages]
    valid: bool
def input_check(state: State):
    question = state["messages"][-1].content.strip()
    return {"valid": bool(question) and len(question) <= 500}
def support_bot(state: State):
    question = state["messages"][-1].content.lower()
    if "what is lumora" in question or "about lumora" in question:
        answer = (
            "Lumora is a 2D/2.5D game experience with a companion named Lumi. "
            "It uses interactive worlds and mini-games to encourage reflection."
        )
    elif "lumi" in question:
        answer = (
            "Lumi is Lumora's calm, lantern-like companion who guides the player "
            "through the experience."
        )
    elif "game" in question or "mini-game" in question:
        answer = (
            "Lumora includes different worlds and mini-games. These activities "
            "are designed to make the experience interactive and reflective."
        )
    elif "account" in question or "login" in question or "password" in question:
        answer = (
            "For account or login problems, please contact the Lumora support team "
            "for help. Do not share your password with anyone."
        )
    elif "problem" in question or "issue" in question or "help" in question:
        answer = (
            "I can help with basic Lumora questions. Please describe the issue "
            "you are facing, or contact the Lumora support team for further help."
        )
    elif "thank" in question:
        answer = "You're welcome. Is there anything else I can help you with?"
    else:
        answer = (
            "I do not have that information yet. Please contact the Lumora support "
            "team or ask me about Lumora, Lumi, or the mini-games."
        )
    if not answer.strip():
        answer = "Sorry, I cannot answer that right now. Please try again."
    return {"messages": [AIMessage(content=answer)]}
def reject(state: State):
    return {
        "messages": [
            AIMessage(content="Please enter a question of up to 500 characters.")
        ]
    }
builder = StateGraph(State)
builder.add_node("input_check", input_check)
builder.add_node("support_bot", support_bot)
builder.add_node("reject", reject)
builder.add_edge(START, "input_check")
builder.add_conditional_edges(
    "input_check",
    lambda state: "support_bot" if state["valid"] else "reject"
)
builder.add_edge("support_bot", END)
builder.add_edge("reject", END)
graph = builder.compile(checkpointer=InMemorySaver())
print("Lumora Customer Care Chatbot")
print("Ask a question, or type 'exit' to stop.\n")
while True:
    question = input("You: ")
    if question.strip().lower() == "exit":
        print("Bot: Thank you for contacting Lumora. Goodbye!")
        break
    result = graph.invoke(
        {"messages": [HumanMessage(content=question)]},
        {"configurable": {"thread_id": "lumora-customer"}}
    )
    print("Bot:", result["messages"][-1].content, "\n")
