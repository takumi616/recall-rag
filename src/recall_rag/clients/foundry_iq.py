from contextlib import AsyncExitStack

from azure.identity.aio import DefaultAzureCredential
from azure.search.documents.knowledgebases.aio import KnowledgeBaseRetrievalClient

from recall_rag.core.config import Settings


async def create_knowledge_base_client(stack: AsyncExitStack, settings: Settings) -> KnowledgeBaseRetrievalClient:
    credential = await stack.enter_async_context(DefaultAzureCredential())
    return await stack.enter_async_context(
        KnowledgeBaseRetrievalClient(
            endpoint=settings.foundry_iq_endpoint,
            knowledge_base_name=settings.knowledge_base_name,
            credential=credential,
        )
    )