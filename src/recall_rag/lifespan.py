from contextlib import AsyncExitStack, asynccontextmanager

from fastapi import FastAPI

from recall_rag.clients.foundry import create_foundry_clients
from recall_rag.clients.foundry_iq import create_knowledge_base_client
from recall_rag.core.config import get_settings
from recall_rag.resources import AppResources
from recall_rag.retrieval.foundry_iq import FoundryIQRetriever


@asynccontextmanager
async def lifespan(app: FastAPI):
    settings = get_settings()
    async with AsyncExitStack() as stack:
        _, _, openai_client = await create_foundry_clients(stack, settings)
        knowledge_base_client = await create_knowledge_base_client(stack, settings)
        app.state.resources = AppResources(
            settings=settings,
            openai_client=openai_client,
            retriever=FoundryIQRetriever(knowledge_base_client)
        )
        yield