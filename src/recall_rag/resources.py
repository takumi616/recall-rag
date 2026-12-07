from dataclasses import dataclass

from openai import AsyncOpenAI

from recall_rag.core.config import Settings
from recall_rag.retrieval.base import Retriever


@dataclass(slots=True)
class AppResources:
    settings: Settings
    openai_client: AsyncOpenAI
    retriever: Retriever
