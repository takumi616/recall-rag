from fastapi import APIRouter, Depends

from recall_rag.dependencies import RagServiceDep
from recall_rag.schemas.chat import ChatRequest, ChatResponse, SourceOut


router = APIRouter(tags=["chat"])

@router.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest, rag_service: RagServiceDep) -> ChatResponse:
    answer, references = await rag_service.ask(request.question)
    return ChatResponse(
        answer=answer,
        sources=[SourceOut(id=reference.id, url=reference.url) for reference in references]
    )