from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    # Foundry
    foundry_resource_endpoint: str
    foundry_project_endpoint: str
    chat_deployment: str
    chat_model_name: str
    embedding_deployment: str
    embedding_model_name: str

    # Foundry IQ
    foundry_iq_endpoint: str
    knowledge_source_name: str
    knowledge_base_name: str

    # Blob Storage
    storage_account_url: str
    storage_resource_id: str
    blob_container: str
    local_notes_dir: Path

@lru_cache
def get_settings() -> Settings:
    return Settings()

    