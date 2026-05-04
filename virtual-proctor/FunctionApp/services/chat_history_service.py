import logging

from config import CHAT_HISTORY_LIMIT
from prompts.system_prompt import SYSTEM_PROMPT
from services.github_content_service import load_or_generate_combined_content

_chat_history: list = []
_system_messages_initialized = False
_combined_lab_context: str = ""


def initialize_chat_history():
    """Initialize chat history with permanent system messages."""
    global _chat_history, _system_messages_initialized, _combined_lab_context

    if _system_messages_initialized:
        return

    _combined_lab_context = load_or_generate_combined_content()
    logging.info(f"Loaded combined lab context ({len(_combined_lab_context)} chars)")

    _chat_history = [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "system", "content": f"Lab Content for each exercise:\n\n{_combined_lab_context}"},
    ]

    _system_messages_initialized = True
    logging.info("Chat history initialized with permanent system messages")


def is_initialized() -> bool:
    return _system_messages_initialized


def get_chat_history() -> list:
    """Get current chat history."""
    return _chat_history.copy()


def add_to_chat_history(role: str, content: str):
    """Add a message to chat history with cap excluding system messages."""
    global _chat_history

    _chat_history.append({"role": role, "content": content})

    non_system_messages = [msg for msg in _chat_history if msg["role"] != "system"]
    while len(non_system_messages) > CHAT_HISTORY_LIMIT:
        for index, msg in enumerate(_chat_history):
            if msg["role"] != "system":
                _chat_history.pop(index)
                break
        non_system_messages = [msg for msg in _chat_history if msg["role"] != "system"]


def clear_chat_history():
    """Clear chat history but keep permanent system messages."""
    global _chat_history
    _chat_history = [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "system", "content": f"Lab Content for each exercise:\n\n{_combined_lab_context}"},
    ]
