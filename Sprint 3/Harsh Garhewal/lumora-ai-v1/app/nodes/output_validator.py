from pydantic import ValidationError
import json
import logging
from app.state import LumiState
from langchain_core.messages import SystemMessage, HumanMessage, AIMessage
from app.Agent import validator_llm
from app.prompts.LumiSysPrompt import OUTPUT_VALIDATOR_SYSTEM_PROMPT


logger = logging.getLogger(__name__)

async def output_validator(state: LumiState) -> LumiState:
    try:
        result = await validator_llm.ainvoke([
            SystemMessage(content=OUTPUT_VALIDATOR_SYSTEM_PROMPT),
            HumanMessage(content=json.dumps({
                 "user_message" : state["message"],
                 "generatedResp" : state["generatedResp"]
                 
            }))
        ])
        if result.output_validate is True and result.risk_category=="none":
             return{
                  "output_validate":True,
                  "risk_category": "none",
                  "status":"success",
                  "response":state["generatedResp"],
                  "messages":[
                       HumanMessage(content=state["message"]),
                       AIMessage(content=state["generatedResp"])
                  ]
             }
        return{
            "output_validate":False,
            "risk_category": (result.risk_category)
        }

    except Exception:
        logger.exception("Output Valodation Failed")
        return{
            "output_validate":False,
            "risk_category": "error"
        }
   
        