
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

from app.state import LumiState
from app.nodes.input_validator import input_validator
from app.nodes.memory_retrieval import memory_retrieval
from app.nodes.resp_generator import resp_generator
from app.nodes.output_validator import output_validator
from app.nodes.memory_store import memory_store
from app.nodes.safetyfallback import safetyfallback


def route_input(state: LumiState):
    if state["input_validate"] is True:
        return "memory_retrieval"
    return "safe_fallback"


def route_generation(state: LumiState):
    if state["generation_failed"] is True:
        return "safe_fallback"
    return "output_validator"


def route_output(state: LumiState):
    if state["output_validate"] is True:
        return "memory_store"
    return "safe_fallback"


builder = StateGraph(LumiState)

# Register nodes
builder.add_node("input_validator", input_validator)
builder.add_node("memory_retrieval", memory_retrieval)
builder.add_node("resp_generator", resp_generator)
builder.add_node("output_validator", output_validator)
builder.add_node("memory_store", memory_store)
builder.add_node("safety_fallback", safetyfallback)

# Starting point
builder.add_edge(START, "input_validator")

# Input validation
builder.add_conditional_edges(
    "input_validator",
    route_input,
    {
        "memory_retrieval": "memory_retrieval",
        "safe_fallback": "safety_fallback"
    }
)

# Memory retrieval to response generation
builder.add_edge("memory_retrieval", "resp_generator")

# Response generation
builder.add_conditional_edges(
    "resp_generator",
    route_generation,
    {
        "output_validator": "output_validator",
        "safe_fallback": "safety_fallback"
    }
)

# Output validation
builder.add_conditional_edges(
    "output_validator",
    route_output,
    {
        "memory_store": "memory_store",
        "safe_fallback": "safety_fallback"
    }
)

# Memory storage and safety fallback
builder.add_edge("memory_store", END)
builder.add_edge("safety_fallback", END)

buffer = InMemorySaver()
graph = builder.compile(checkpointer=buffer)
