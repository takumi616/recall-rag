from azure.identity import DefaultAzureCredential
from azure.search.documents.indexes import SearchIndexClient
from azure.search.documents.indexes.models import (
    AzureBlobKnowledgeSource,
    AzureBlobKnowledgeSourceParameters,
    AzureOpenAIVectorizerParameters,
    KnowledgeBase,
    KnowledgeSourceContentExtractionMode,
    KnowledgeSourceReference,
)
from azure.search.documents.knowledgebases.models import(
    KnowledgeRetrievalMinimalReasoningEffort,
    KnowledgeRetrievalOutputMode,
    KnowledgeSourceAzureOpenAIVectorizer,
    KnowledgeSourceIngestionParameters,
    KnowledgeSourceNetworkAccessMode,
)

from recall_rag.core.config import get_settings


def main() -> None:
    settings = get_settings()
    client = SearchIndexClient(endpoint=settings.foundry_iq_endpoint, credential=DefaultAzureCredential()) 

    def model(deployment: str, name: str) -> AzureOpenAIVectorizerParameters:
        return AzureOpenAIVectorizerParameters(
            resource_url=settings.foundry_resource_endpoint,
            deployment_name=deployment,
            model_name=name
        )

    knowledge_source = AzureBlobKnowledgeSource(
        name=settings.knowledge_source_name,
        description="学習ノート(Blob)",
        azure_blob_parameters=AzureBlobKnowledgeSourceParameters(
            connection_string=f"ResourceId={settings.storage_resource_id}",
            container_name=settings.blob_container,
            folder_path=None,
            is_adls_gen2=False,
            ingestion_parameters=KnowledgeSourceIngestionParameters(
                network_access_mode=KnowledgeSourceNetworkAccessMode.PUBLIC,
                disable_image_verbalization=True,
                embedding_model=KnowledgeSourceAzureOpenAIVectorizer(
                    azure_open_ai_parameters=model(settings.embedding_deployment, settings.embedding_model_name)
                ),
                content_extraction_mode=KnowledgeSourceContentExtractionMode.MiNIMAL,           
            ),
        ),
    )
    client.create_or_update_knowledge_source(knowledge_source)

    # LLMなし(minimal) + 抽出結果のみ返す。回答生成はアプリ側のチャットモデルで行う
    knowledge_base = KnowledgeBase(
        name=settings.knowledge_base_name,
        knowledge_sources=[KnowledgeSourceReference(name=settings.knowledge_source_name)],
        retrieval_reasoning_effort=KnowledgeRetrievalMinimalReasoningEffort(),
        output_mode=KnowledgeRetrievalOutputMode.EXTRACTIVE_DATA,
    )
    client.create_or_update_knowledge_base(knowledge_base)
    print("done")

if __name__ == "__main__":
    main()