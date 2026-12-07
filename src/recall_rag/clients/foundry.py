from contextlib import AsyncExitStack

from azure.ai.projects.aio import AIProjectClient
from azure.identity.aio import DefaultAzureCredential
from openai import AsyncOpenAI

from recall_rag.core.config import Settings

async def create_foundry_clients(
    stack: AsyncExitStack, settings: Settings
) -> tuple[DefaultAzureCredential, AIProjectClient, AsyncOpenAI]:
    credential = await stack.enter_async_context(DefaultAzureCredential())
    project_client = await stack.enter_async_context(
        AIProjectClient(
            endpoint=settings.foundry_project_endpoint,
            credential=credential
        )
    )
    openai_client = project_client.get_openai_client()
    stack.push_async_callback(openai_client.close)
    return credential, project_client, openai_client