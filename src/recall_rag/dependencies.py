from typing import Annotated

from fastapi import Depends, Request

from recall_rag.resources import AppResources
from recall_rag.services.rag_service import RagService


def get_resources(request: Request) -> AppResources:
    # lifespanでapp.state.resourcesに格納したもの
    return request.app.state.resources

ResourcesDep = Annotated[AppResources, Depends(get_resources)]


def get_rag_service(resources: ResourcesDep) -> RagService:
    # 軽量なのでリクエストごとに生成してよい（重いクライアントはresources側で共有済み）
    return RagService(
        openai_client=resources.openai_client,
        retriever=resources.retriever,
        chat_deployment=resources.settings.chat_deployment,
    )

RagServiceDep = Annotated[RagService, Depends(get_rag_service)]