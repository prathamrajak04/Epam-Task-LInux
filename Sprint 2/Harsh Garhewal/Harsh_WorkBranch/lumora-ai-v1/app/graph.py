from langgraph.graph import StateGraph, START,END
from langgraph.checkpoint.memory import InMemorySaver
from state import LumiState
from nodes import (
    input_validator,
    resp_generator,
    output_validator,
    safetyfallback
)

def route_input(state: LumiState):
    return(
        "generate_response"
        if state["input_validator"] is True
        else "safe_fallback"
    )

def route_generation(state: LumiState):
    return(
        "safe_fallback"
        if state["generation_failed"] is True
        else "output_validator"
    )

def route_output(state: LumiState):
    return(
        END
        if state["output_validate"] is True
        else "safe_fallback"
    )

builder = StateGraph(LumiState)

builder.add_node("input_validator", input_validator)
builder.add_node("resp_generator", resp_generator)
builder.add_node("output_validator", output_validator)
builder.add_node("safety_fallback", safetyfallback)

builder.add_edge(START,"input_validator")

builder.add_conditional_edges(
    "input_validator",
    route_input,
    {
        "generate_response" : "resp_generator",
        "safe_fallback" : "safety_fallback"
    }
)

builder.add_conditional_edges(
    "resp_generator",
    route_generation,
    {
        "output_validator" : "output_validator",
        "safe_fallback" : "safety_fallback"
    }
)

builder.add_conditional_edges(
    "output_validator",
    route_output,
    {
        END : END,
        "safe_fallback" : "safety_fallback"
    }
)

builder.add_edge("safety_fallback",END)

buffer = InMemorySaver()
graph = builder.compile(checkpointer=buffer)