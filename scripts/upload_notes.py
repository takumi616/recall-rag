import mimetypes

from azure.identity import DefaultAzureCredential
from azure.storage.blob import BlobServiceClient, ContentSettings

from recall_rag.core.config import get_settings


def main() -> None:
    settings = get_settings()
    svc = BlobServiceClient(settings.storage_account_url, credential=DefaultAzureCredential())
    container = svc.get_container_client(settings.blob_container)
    if not container.exists():
        container.create_container()

    for path in sorted(settings.local_notes_dir.rglob("*")):
        if path.suffix.lower() not in {".txt", ".md"} or not path.is_file():
            continue
        name = path.relative_to(settings.local_notes_dir).as_posix()
        ctype = mimetypes.guess_type(path.name)[0] or "text/plain"
        container.upload_blob(
            name=name,
            data=path.read_bytes(),
            overwrite=True,
            content_settings=ContentSettings(content_type=f"{ctype}; charset=utf-8"),
        )
        print(f"uploaded: {name}")

if __name__ == "__main__":
    main()
    