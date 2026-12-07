from pydantic import BaseModel, Field


class ChatRequest(BaseModel):
    question: str = Field(min_length=1, max_length=2000)

class SourceOut(BaseModel):
    id: str | None = None
    url: str | None = None

class ChatResponse(BaseModel):
    answer: str
    sources: list[SourceOut]