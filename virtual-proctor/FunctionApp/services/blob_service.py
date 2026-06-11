import logging

from azure.storage.blob import BlobServiceClient, ContentSettings

from config import BLOB_CONTAINER_NAME, STORAGE_CONNECTION_STRING


def upload_to_blob(file_data: bytes, file_name: str, content_type: str) -> str | None:
    try:
        blob_service = BlobServiceClient.from_connection_string(STORAGE_CONNECTION_STRING)
        container = blob_service.get_container_client(BLOB_CONTAINER_NAME)
        container.upload_blob(
            name=file_name,
            data=file_data,
            overwrite=True,
            content_settings=ContentSettings(content_type=content_type),
        )
        return (
            f"https://{blob_service.account_name}.blob.core.windows.net/"
            f"{BLOB_CONTAINER_NAME}/{file_name}"
        )
    except Exception as exc:
        logging.error(f"Blob upload error: {exc}")
        return None
