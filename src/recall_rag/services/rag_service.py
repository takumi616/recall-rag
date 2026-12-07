from openai import AsyncOpenAI

from recall_rag.retrieval.base import Reference, Retriever


SYSTEM_PROMPT = """あなたは学習ノートに基づいて質問に答えるアシスタントです。
以下の「コンテキスト」だけを根拠に、日本語で回答してください。
コンテキストに答えがない場合は「ノートには見つかりませんでした」と答えてください。
"""

class RagService:
    def __init__(self, openai_client: AsyncOpenAI, retriever: Retriever, chat_deployment: str):
        self._openai_client = openai_client
        self._retriever = retriever
        self._chat_deployment = chat_deployment

    async def ask(self, question: str) -> tuple[str, list[Reference]]:
        result = await self._retriever.retrieve(question)
        response = await self._openai_client.responses.create(
            model=self._chat_deployment,
            instructions=SYSTEM_PROMPT,
            input=f"# コンテキスト\n{result.context}\n\n# 質問\n{question}",
        )
        return response.output_text, result.references