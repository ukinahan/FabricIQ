import logging
from datetime import datetime, timezone
import re

from azure.cosmos import CosmosClient, PartitionKey, exceptions

from config import (
    CHAT_HISTORY_LIMIT,
    COSMOS_CHAT_CONTAINER_NAME,
    COSMOS_DATABASE_NAME,
    COSMOS_ENDPOINT,
    COSMOS_KEY,
)
from prompts.system_prompt import SYSTEM_PROMPT
from services.github_content_service import load_or_generate_combined_content

_cosmos_client: CosmosClient | None = None
_container = None
_combined_lab_context: str | None = None


def _utcnow_iso() -> str:
    return datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")


def _get_container():
    global _cosmos_client, _container

    if _container is not None:
        return _container

    if not COSMOS_ENDPOINT or not COSMOS_KEY:
        raise ValueError("Missing Cosmos DB configuration: COSMOS_ENDPOINT/COSMOS_KEY")

    _cosmos_client = CosmosClient(COSMOS_ENDPOINT, credential=COSMOS_KEY)
    database = _cosmos_client.create_database_if_not_exists(id=COSMOS_DATABASE_NAME)
    _container = database.create_container_if_not_exists(
        id=COSMOS_CHAT_CONTAINER_NAME,
        partition_key=PartitionKey(path="/session_id"),
    )
    return _container


def _get_system_messages() -> list[dict]:
    global _combined_lab_context
    if _combined_lab_context is None:
        _combined_lab_context = load_or_generate_combined_content()
        logging.info(f"Loaded combined lab context ({len(_combined_lab_context)} chars)")

    return [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "system", "content": f"Lab Content for each exercise:\n\n{_combined_lab_context}"},
    ]


def _get_last_sequence(session_id: str) -> int:
    container = _get_container()
    query = "SELECT TOP 1 c.sequence FROM c WHERE c.type = 'message' AND c.session_id = @sid ORDER BY c.sequence DESC"
    items = list(
        container.query_items(
            query=query,
            parameters=[{"name": "@sid", "value": session_id}],
            partition_key=session_id,
        )
    )
    if not items:
        return 0
    return int(items[0].get("sequence", 0))


def _normalize_spaces(text: str) -> str:
    return " ".join((text or "").strip().split())


def _word_count(text: str) -> int:
    return len([w for w in _normalize_spaces(text).split(" ") if w])


def _meta_id(session_id: str, profile_id: str) -> str:
    return f"{session_id}-meta-{profile_id}"


def is_valid_chat_name(chat_name: str) -> bool:
    return 3 <= _word_count(chat_name) <= 4


def _generate_chat_name_from_query(query: str) -> str:
    raw = _normalize_spaces(query)
    raw = re.sub(r"^User question:\s*", "", raw, flags=re.IGNORECASE)
    raw = re.sub(r"[^A-Za-z0-9\s]", " ", raw)
    tokens = [t for t in raw.split() if t]

    if not tokens:
        return "New Chat Session"
    if len(tokens) == 1:
        tokens.extend(["Chat", "Session"])
    elif len(tokens) == 2:
        tokens.append("Session")

    suggested = " ".join(tokens[:4]).title()
    if _word_count(suggested) < 3:
        suggested = f"{suggested} Chat".strip()
    if _word_count(suggested) > 4:
        suggested = " ".join(suggested.split()[:4])
    return suggested


def upsert_session_chat_name(session_id: str, profile_id: str, chat_name: str) -> str:
    normalized_name = _normalize_spaces(chat_name)
    if not is_valid_chat_name(normalized_name):
        raise ValueError("chat_name must be 3 to 4 words.")

    container = _get_container()
    now = _utcnow_iso()
    item = {
        "id": _meta_id(session_id, profile_id),
        "type": "session_meta",
        "session_id": session_id,
        "profile_id": profile_id,
        "chat_name": normalized_name,
        "updated_at": now,
    }

    existing = get_session_meta(session_id, profile_id)
    if existing:
        item["created_at"] = existing.get("created_at", now)
    else:
        item["created_at"] = now

    container.upsert_item(item)
    return normalized_name


def get_session_meta(session_id: str, profile_id: str) -> dict | None:
    container = _get_container()
    query = (
        "SELECT TOP 1 c.id, c.session_id, c.profile_id, c.chat_name, c.created_at, c.updated_at "
        "FROM c WHERE c.type = 'session_meta' AND c.session_id = @sid AND c.profile_id = @pid"
    )
    items = list(
        container.query_items(
            query=query,
            parameters=[
                {"name": "@sid", "value": session_id},
                {"name": "@pid", "value": profile_id},
            ],
            partition_key=session_id,
        )
    )
    return items[0] if items else None


def get_session_chat_name(session_id: str, profile_id: str) -> str | None:
    meta = get_session_meta(session_id, profile_id)
    if not meta:
        return None
    return meta.get("chat_name")


def ensure_session_chat_name(
    session_id: str,
    profile_id: str,
    query: str | None = None,
    chat_name_override: str | None = None,
) -> str:
    if chat_name_override:
        return upsert_session_chat_name(session_id, profile_id, chat_name_override)

    existing_name = get_session_chat_name(session_id, profile_id)
    if existing_name:
        return existing_name

    generated = _generate_chat_name_from_query(query or "")
    return upsert_session_chat_name(session_id, profile_id, generated)


def append_chat_message(
    session_id: str,
    profile_id: str,
    role: str,
    content: str,
    token_usage: dict | None = None,
    is_lab_user: bool = False,
    is_test_user: bool = False,
) -> dict:
    container = _get_container()
    sequence = _get_last_sequence(session_id) + 1

    item = {
        "id": f"{session_id}-{sequence}",
        "type": "message",
        "session_id": session_id,
        "profile_id": profile_id,
        "sequence": sequence,
        "role": role,
        "content": content,
        "created_at": _utcnow_iso(),
        "token_usage": token_usage or {"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0},
        "is_lab_user": is_lab_user,
        "is_test_user": is_test_user,
    }

    try:
        container.create_item(item)
    except exceptions.CosmosHttpResponseError as exc:
        logging.error(f"Failed to write chat message to Cosmos DB: {exc}")
        raise

    return item


def get_recent_session_messages(session_id: str, profile_id: str, limit: int | None = None) -> list[dict]:
    container = _get_container()
    max_items = limit or CHAT_HISTORY_LIMIT
    query = (
        f"SELECT TOP {max_items} c.role, c.content, c.sequence "
        "FROM c WHERE c.type = 'message' AND c.session_id = @sid AND c.profile_id = @pid ORDER BY c.sequence DESC"
    )
    items = list(
        container.query_items(
            query=query,
            parameters=[
                {"name": "@sid", "value": session_id},
                {"name": "@pid", "value": profile_id},
            ],
            partition_key=session_id,
        )
    )

    items.sort(key=lambda item: item.get("sequence", 0))
    return [{"role": item["role"], "content": item["content"]} for item in items]


def get_model_messages(session_id: str, profile_id: str) -> list[dict]:
    return _get_system_messages() + get_recent_session_messages(session_id, profile_id, CHAT_HISTORY_LIMIT)


def get_all_session_messages(session_id: str, profile_id: str) -> list[dict]:
    container = _get_container()
    query = (
        "SELECT c.id, c.session_id, c.profile_id, c.sequence, c.role, c.content, c.created_at, "
        "c.token_usage, c.is_lab_user, c.is_test_user "
        "FROM c WHERE c.type = 'message' AND c.session_id = @sid AND c.profile_id = @pid "
        "ORDER BY c.sequence ASC"
    )
    items = list(
        container.query_items(
            query=query,
            parameters=[
                {"name": "@sid", "value": session_id},
                {"name": "@pid", "value": profile_id},
            ],
            partition_key=session_id,
        )
    )
    return items


def get_sessions_by_profile(profile_id: str) -> list[dict]:
    container = _get_container()
    query = (
        "SELECT c.chat_name, c.updated_at "
        "FROM c WHERE c.type = 'session_meta' AND c.profile_id = @pid "
        "ORDER BY c.updated_at DESC"
    )
    items = list(
        container.query_items(
            query=query,
            parameters=[{"name": "@pid", "value": profile_id}],
            enable_cross_partition_query=True,
        )
    )
    return [{"chat_name": item.get("chat_name")} for item in items if item.get("chat_name")]
