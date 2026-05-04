import base64
import logging

import requests
from openai import OpenAI

from config import (
    AZURE_CODEX_API_KEY,
    AZURE_CODEX_ENDPOINT,
    AZURE_OPENAI_ENDPOINT,
    AZURE_OPENAI_KEY,
    CODEX_DEPLOYMENT,
)
from models.token_usage import TokenUsageTracker
from services.auth_service import get_user_flags
from services.cosmos_chat_history_service import (
    append_chat_message,
    ensure_session_chat_name,
    get_model_messages,
)

_openai_client: OpenAI | None = None
token_tracker = TokenUsageTracker(window_minutes=60)


def get_openai_client() -> OpenAI:
    global _openai_client
    if _openai_client is None:
        _openai_client = OpenAI(
            base_url=AZURE_OPENAI_ENDPOINT,
            api_key=AZURE_OPENAI_KEY,
        )
        logging.info("AzureOpenAI client initialized.")
    return _openai_client


def call_codex_api(messages: list, max_tokens: int = 16384) -> tuple:
    """
    Make HTTP request to Codex API (Responses API).
    Returns: (content: str, usage: dict)
    """
    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {AZURE_CODEX_API_KEY}",
    }

    payload = {
        "input": messages,
        "model": CODEX_DEPLOYMENT,
    }

    logging.info(f"Calling Codex API: {AZURE_CODEX_ENDPOINT}")

    response = requests.post(AZURE_CODEX_ENDPOINT, headers=headers, json=payload)
    response.raise_for_status()

    result = response.json()
    logging.info(f"Codex API response: {result}")

    usage = result.get("usage", {})
    token_usage = {
        "prompt_tokens": usage.get("input_tokens", 0),
        "completion_tokens": usage.get("output_tokens", 0),
        "total_tokens": usage.get("input_tokens", 0) + usage.get("output_tokens", 0),
    }

    output = result.get("output", [])
    if output and len(output) > 0:
        content_items = output[0].get("content", [])
        if content_items and len(content_items) > 0:
            content = content_items[0].get("text", "")
        else:
            content = ""
    else:
        content = ""

    return content, token_usage


def understand_image(query: str, b64_image: str, media_type: str) -> tuple[str, dict]:
    """
    Send image + user query to Codex API and get a short technical description.
    """
    messages = [
        {
            "role": "system",
            "content": """
                You are an expert UI error triage assistant for technical labs.
                From the screenshot, return ONLY 1-2 lines that summarize:
                1) the exact error/validation message visible (quote it if readable), and
                2) the immediate corrective action the user should take.
                Be specific, concise, and avoid generic troubleshooting.
                If no clear error text is visible, state the most likely issue from UI cues in one line.
            """,
        },
        {
            "role": "user",
            "content": [
                {
                    "type": "input_text",
                    "text": f"User question: {query}\n\nDescribe what you see in this screenshot:",
                },
                {"type": "input_image", "image_url": f"data:{media_type};base64,{b64_image}"},
            ],
        },
    ]

    description, usage = call_codex_api(messages, max_tokens=1000)
    logging.info(f"Image understanding token usage: {usage}")
    logging.info(f"Image understanding: {description[:200]}...")
    return description.strip(), usage


def generate_answer(
    session_id: str,
    profile_id: str,
    query: str,
    image_description: str | None = None,
    username: str | None = None,
) -> tuple[str, dict]:
    """
    Generate final answer using query + optional image context + chat history.
    """
    if image_description:
        user_text = f"""Screenshot description: {image_description}

User question: {query}"""
        logging.info(f"\n\n[Debug] User message with image description:\n{image_description}\n\n")
    else:
        user_text = f"""User question: {query}"""
        logging.info(f"\n\n[Debug] User message:\n{user_text[:500]}...\n\n")

    messages = get_model_messages(session_id, profile_id)
    messages.append({"role": "user", "content": user_text})

    content, usage = call_codex_api(messages, max_tokens=16384)
    logging.info(f"Generate answer token usage: {usage}")

    is_lab_user, is_test_user = get_user_flags()
    append_chat_message(
        session_id=session_id,
        profile_id=profile_id,
        role="user",
        content=query,
        token_usage={"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0},
        is_lab_user=is_lab_user,
        is_test_user=is_test_user,
    )
    append_chat_message(
        session_id=session_id,
        profile_id=profile_id,
        role="assistant",
        content=content,
        token_usage=usage,
        is_lab_user=is_lab_user,
        is_test_user=is_test_user,
    )
    return content.strip(), usage


def run_rag(
    session_id: str,
    profile_id: str,
    query: str,
    chat_name: str | None = None,
    image_bytes: bytes | None = None,
    image_content_type: str | None = None,
    username: str | None = None,
) -> tuple[str, str]:
    """
    Orchestrates image understanding (if present) and answer generation.
    """
    resolved_chat_name = ensure_session_chat_name(
        session_id=session_id,
        profile_id=profile_id,
        query=query,
        chat_name_override=chat_name,
    )

    if image_bytes:
        media_type = image_content_type or "image/png"
        b64_image = base64.b64encode(image_bytes).decode("utf-8")

        image_description, img_usage = understand_image(query, b64_image, media_type)
        answer, ans_usage = generate_answer(
            session_id=session_id,
            profile_id=profile_id,
            query=query,
            image_description=image_description,
            username=username,
        )

        total_usage = {
            "prompt_tokens": img_usage["prompt_tokens"] + ans_usage["prompt_tokens"],
            "completion_tokens": img_usage["completion_tokens"] + ans_usage["completion_tokens"],
            "total_tokens": img_usage["total_tokens"] + ans_usage["total_tokens"],
        }
    else:
        answer, ans_usage = generate_answer(
            session_id=session_id,
            profile_id=profile_id,
            query=query,
            image_description=None,
            username=username,
        )
        total_usage = {
            "prompt_tokens": ans_usage["prompt_tokens"],
            "completion_tokens": ans_usage["completion_tokens"],
            "total_tokens": ans_usage["total_tokens"],
        }

    logging.info(f"Total request token usage: {total_usage}")
    token_tracker.record(total_usage)
    hourly_avg = token_tracker.get_averages()
    logging.info(f"Hourly token averages: {hourly_avg}")

    return answer, resolved_chat_name
