import base64
import json
import logging

from config import CHAT_DEPLOYMENT
from prompts.system_prompt import SYSTEM_PROMPT
from services.ai_service import get_openai_client, token_tracker, understand_image
from services.auth_service import get_user_flags
from services.cosmos_chat_history_service import append_chat_message, ensure_session_chat_name, get_model_messages


def generate_answer_stream(
    session_id: str,
    profile_id: str,
    query: str,
    history: list | None,
    chunks: list[str],
    image_description: str | None = None,
):
    """
    Streaming version of generate_answer.
    Yields SSE-formatted data lines.
    """
    client = get_openai_client()

    messages = get_model_messages(session_id, profile_id)

    if image_description:
        user_text = (
            f"Screenshot description: {image_description}\n\n---\n\n"
            f"User question: {query}\n\n---\n\n"
            f"Chat History: {str(history)}"
        )
    else:
        user_text = f"User question: {query}\n\n---\n\nChat History: {str(history)}"

    messages.append({"role": "user", "content": user_text})

    stream = client.responses.create(
        model=CHAT_DEPLOYMENT,
        instructions=SYSTEM_PROMPT,
        input=messages,
        stream=True,
    )

    usage = {"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0}
    complete_response = ""

    for event in stream:
        if hasattr(event, "usage") and event.usage:
            usage["prompt_tokens"] = getattr(event.usage, "input_tokens", 0) or 0
            usage["completion_tokens"] = getattr(event.usage, "output_tokens", 0) or 0
            usage["total_tokens"] = usage["prompt_tokens"] + usage["completion_tokens"]

        event_type = getattr(event, "type", "")
        if event_type == "response.output_text.delta":
            text = getattr(event, "delta", "")
            if text:
                complete_response += text
                payload = json.dumps({"chunk": text}, ensure_ascii=False)
                yield f"data: {payload}\n\n"

    logging.info(f"Stream answer token usage: {usage}")
    token_tracker.record(usage)
    logging.info(f"Hourly token averages: {token_tracker.get_averages()}")

    is_lab_user, is_test_user = get_user_flags()
    append_chat_message(
        session_id=session_id,
        profile_id=profile_id,
        role="user",
        content=user_text,
        token_usage={"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0},
        is_lab_user=is_lab_user,
        is_test_user=is_test_user,
    )
    append_chat_message(
        session_id=session_id,
        profile_id=profile_id,
        role="assistant",
        content=complete_response.strip(),
        token_usage=usage,
        is_lab_user=is_lab_user,
        is_test_user=is_test_user,
    )
    yield "data: [DONE]\n\n"


def run_rag_stream(
    session_id: str,
    profile_id: str,
    query: str,
    chat_name: str | None = None,
    image_bytes: bytes | None = None,
    image_content_type: str | None = None,
    history: list | None = None,
):
    """
    Streaming orchestrator.
    """
    chunks: list[str] = []
    image_description = None
    ensure_session_chat_name(
        session_id=session_id,
        profile_id=profile_id,
        query=query,
        chat_name_override=chat_name,
    )

    if image_bytes:
        media_type = image_content_type or "image/png"
        b64_image = base64.b64encode(image_bytes).decode("utf-8")
        image_description, img_usage = understand_image(query, b64_image, media_type)
        logging.info(f"Image understanding token usage (stream path): {img_usage}")
        token_tracker.record(img_usage)

    yield from generate_answer_stream(
        session_id=session_id,
        profile_id=profile_id,
        query=query,
        history=history,
        chunks=chunks,
        image_description=image_description,
    )
