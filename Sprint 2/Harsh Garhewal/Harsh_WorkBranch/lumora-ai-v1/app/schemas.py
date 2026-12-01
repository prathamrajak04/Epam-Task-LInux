from pydantic import BaseModel, ConfigDict, Field

class ChatInput(BaseModel):
    model_config = ConfigDict(
        extra="forbid",
        str_strip_whitespace=True
    )

    message : str = Field(
        min_length=1,
        max_length=2000
    )