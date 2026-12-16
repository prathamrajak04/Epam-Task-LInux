import os
from dotenv import load_dotenv
from langchain_google_genai import ChatGoogleGenerativeAI

load_dotenv()

api_key = os.getenv("GEMINI_API_KEY")

if not api_key:
    raise ValueError("Gemini API key not found. Check your .env file.")

model = ChatGoogleGenerativeAI(
    model="gemini-3.5-flash-lite",
    google_api_key=api_key
)
from typing import TypedDict, Annotated
from langchain_core.messages import AnyMessage
from langgraph.graph.message import add_messages
from langgraph.graph import StateGraph, START, END
from faq_data import faq_data
from langgraph.checkpoint.memory import InMemorySaver

class ChatState(TypedDict):
    messages: Annotated[list[AnyMessage], add_messages]
    user_message: str
    bot_response: str


def input_guardrail(state: ChatState):
    message = state["user_message"].strip()

    if not message:
        return {
            "bot_response": "Please enter a message."
        }

    if len(message) > 1000:
        return {
            "bot_response": "Your message is too long. Please keep it under 1000 characters."
        }

    return {
        "user_message": message,
        "bot_response": ""
    }



def generate_response(state: ChatState):
    message = state["user_message"].strip()

    # Search for the question in FAQ data
    question = message.lower().rstrip("?.!")

    faq_answer = faq_data.get(question)

    # If answer is not available
    if faq_answer is None:
        answer = "Sorry, I don't have confirmed information about this yet."

    else:
        prompt = f"""
        You are the LUMORA Customer Care Assistant.

        Use only this verified FAQ answer:
        {faq_answer}

        Answer the user's question simply and politely.
        Do not add any extra information.

        User Question: {message}
        """

        response = model.invoke(prompt)
        answer = response.content

        if isinstance(answer, list):
            answer = " ".join(
                block.get("text", "")
                for block in answer
                if isinstance(block, dict)
            )

    return {
        "bot_response": answer,
        "messages": [
            {"role": "user", "content": message},
            {"role": "assistant", "content": answer}
        ]
    }


def output_guardrail(state: ChatState):
    answer = state["bot_response"]

    # Convert Gemini's content blocks into normal text
    if isinstance(answer, list):
        answer = " ".join(
            block.get("text", "")
            for block in answer
            if isinstance(block, dict)
        )

    # Check whether the response is empty
    if not answer or not answer.strip():
        return {
            "bot_response": "Sorry, I could not generate a response. Please try again."
        }

    # Check whether the response is too long
    if len(answer) > 3000:
        return {
            "bot_response": "Sorry, the response is too long. Please ask a shorter question."
        }

    return {
        "bot_response": answer
    }

# Decide where to go after input validation
def check_input(state: ChatState):
    if state.get("bot_response"):
        return "end"

    return "generate"


# Create the graph
builder = StateGraph(ChatState)

# Add nodes
builder.add_node("input_guardrail", input_guardrail)
builder.add_node("generate_response", generate_response)
builder.add_node("output_guardrail", output_guardrail)

# Connect the nodes
builder.add_edge(START, "input_guardrail")

builder.add_conditional_edges(
    "input_guardrail",
    check_input,
    {
        "generate": "generate_response",
        "end": END
    }
)

builder.add_edge("generate_response", "output_guardrail")
builder.add_edge("output_guardrail", END)

# Compile the graph
memory = InMemorySaver()

chatbot = builder.compile(
    checkpointer=memory
)


if __name__ == "__main__":

    config = {
        "configurable": {
            "thread_id": "user_1"
        }
    }

    while True:
        user_input = input("You: ")

        if user_input.lower() == "exit":
            break

        result = chatbot.invoke(
            {
                "user_message": user_input,
                "messages": []
            },
            config=config
        )

        print("\nCustomer Care Bot:", result.get("bot_response", ""))
        print("Messages saved:", len(result["messages"]))