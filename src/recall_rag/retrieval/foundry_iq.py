import asyncio
import logging

from azure.search.documents.knowledgebases.aio import KnowledgeBaseRetrievalClient
from azure.search.documents.knowledgebases.models import (
    KnowledgeBaseRetrievalRequest,
    KnowledgeRetrievalMinimalReasoningEffort,
    KnowledgeRetrievalOutputMode,
    KnowledgeRetrievalSemanticIntent,
)

from recall_rag.retrieval.base import Reference, RetrievalResult


logger = logging.getLogger(__name__)

class FoundryIQRetriever:
    def __init__(self, client: KnowledgeBaseRetrievalClient) -> None:
        self._client = client

    async def retrieve(self, query: str) -> RetrievalResult:
        request = KnowledgeBaseRetrievalRequest(
            intents=[KnowledgeRetrievalSemanticIntent(search=query)],
            retrieval_reasoning_effort=KnowledgeRetrievalMinimalReasoningEffort(),
            output_mode=KnowledgeRetrievalOutputMode.EXTRACTIVE_DATA,
        )

        response = await self._client.retrieve(
            retrieval_request=request
        )
        logger.info("retrieval response: %s", response.as_dict())

        # ハイブリッドで走ったかの確認用（クエリ種別・所要時間）
        for record in response.activity or []:
            logger.info("activity: %s", record.as_dict() if hasattr(record, "as_dict") else record)

        texts = [
            item.text
            for msg in (response.response or [])
            for item in (msg.content or [])
            if getattr(item, "text", None)
        ]
        refs = []
        for r in response.references or []:
            rid = getattr(r, "id", None)
            refs.append(
                Reference(
                    id=str(rid) if rid is not None else None,
                    url=getattr(r, "blob_url", None) or getattr(r, "url", None),
                )
            )
        return RetrievalResult(context="\n\n".join(texts), references=refs)