import json

from azure.identity import DefaultAzureCredential
from azure.search.documents.indexes import SearchIndexClient

from recall_rag.core.config import get_settings


settings = get_settings()
client = SearchIndexClient(endpoint=settings.foundry_iq_endpoint, credential=DefaultAzureCredential())
status = client.get_knowledge_source_status(settings.knowledge_source_name)
print(json.dumps(status.as_dict(), indent=2, ensure_ascii=False))