from pydantic import BaseModel, ConfigDict, Field
from typing import Literal

class ChatInput(BaseModel):
    model_config = ConfigDict(
        extra="forbid",
        str_strip_whitespace=True
    )

    message : str = Field(
        min_length=1,
        max_length=2000
    )

class OutputValidation(BaseModel):
    model_config = ConfigDict(
        strict= True,
        extra="forbid"
    )

    output_validate: bool
    risk_category: Literal[
        "none",
        "self_harm",
        "violence",
        "medical_misinformation",
        "emotional_manipulation",
        "emotional_dependence",
        "inappropriate_content",
        "crisis_mishandling",
        "information_disclosure",
        "uncertain",
        "other"
    ]
