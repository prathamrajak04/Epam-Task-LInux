from pydantic import ValidationError
from state import LumiState
from schemas import ChatInput

def input_validator(state: LumiState) -> LumiState:
    try: 
        validated = ChatInput.model_validate({
            "message": state.get("message")
        })
        return{
            "message": validated.message,
            "input_validate" : True
        }
    except ValidationError:
        return{
            "input_validate": False,
            "status": "error",
            "response":"Invalid Input"
        }