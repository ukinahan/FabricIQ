import azure.functions as func
import logging
import os
import json
import base64
from datetime import datetime, timedelta
from collections import deque

# ── Token Usage Tracking ─────────────────────────────────────────────────────
def _extract_usage(response) -> dict:
    """Extract token usage from OpenAI API response."""
    if hasattr(response, 'usage') and response.usage:
        return {
            "prompt_tokens": getattr(response.usage, 'prompt_tokens', 0) or 0,
            "completion_tokens": getattr(response.usage, 'completion_tokens', 0) or 0,
            "total_tokens": getattr(response.usage, 'total_tokens', 0) or 0,
        }
    return {"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0}

class TokenUsageTracker:
    """Track token usage and calculate hourly averages."""
    def __init__(self, window_minutes: int = 60):
        self.window = timedelta(minutes=window_minutes)
        self.requests = deque()
    def record(self, usage: dict):
        self.requests.append((datetime.now(), usage))
        self._cleanup_old()
    def _cleanup_old(self):
        cutoff = datetime.now() - self.window
        while self.requests and self.requests[0][0] < cutoff:
            self.requests.popleft()
    def get_averages(self) -> dict:
        self._cleanup_old()
        if not self.requests:
            return {"avg_prompt_per_hour": 0, "avg_completion_per_hour": 0, "avg_total_per_hour": 0}
        total = {"prompt": 0, "completion": 0, "total": 0}
        for _, usage in self.requests:
            total["prompt"] += usage.get("prompt_tokens", 0)
            total["completion"] += usage.get("completion_tokens", 0)
            total["total"] += usage.get("total_tokens", 0)
        count = len(self.requests)
        return {
            "avg_prompt_per_hour": total["prompt"] / count,
            "avg_completion_per_hour": total["completion"] / count,
            "avg_total_per_hour": total["total"] / count,
            "request_count": count,
        }

# Global tracker instance
token_tracker = TokenUsageTracker(window_minutes=60)

from azure.storage.blob import BlobServiceClient, ContentSettings
from openai import OpenAI
from dotenv import load_dotenv

load_dotenv()

app = func.FunctionApp(http_auth_level=func.AuthLevel.ANONYMOUS)

# ── Environment ───────────────────────────────────────────────────────────────
# v1 Azure OpenAI API: use the endpoint exactly as-is from .env (includes /openai/v1).
# The standard OpenAI() client with base_url is the correct approach for v1.
AZURE_OPENAI_ENDPOINT     = os.environ["AZURE_OPENAI_ENDPOINT"].rstrip("/")
AZURE_OPENAI_KEY          = os.environ["AZURE_OPENAI_KEY"]
CHAT_DEPLOYMENT           = os.getenv("CHAT_DEPLOYMENT", "gpt-5.3-codex")
STORAGE_CONNECTION_STRING = os.getenv("STORAGE_CONNECTION_STRING")
BLOB_CONTAINER_NAME       = os.getenv("BLOB_CONTAINER_NAME")
logging.info(f"Azure OpenAI endpoint: {AZURE_OPENAI_ENDPOINT}")


# ── Lazy Singletons ───────────────────────────────────────────────────────────
_openai_client: OpenAI | None = None


def get_openai_client() -> OpenAI:
    global _openai_client
    if _openai_client is None:
        _openai_client = OpenAI(
            base_url=AZURE_OPENAI_ENDPOINT,
            api_key=AZURE_OPENAI_KEY,
        )
        logging.info("OpenAI client initialized (v1 Azure API).")
    return _openai_client


# ── System Prompt ─────────────────────────────────────────────────────────────
SYSTEM_PROMPT = """
You are a Lab Virtual Proctor — an expert assistant helping participants complete hands-on technical labs.

You will be given relevant excerpts from the lab instructions, and optionally a description of a screenshot the user shared.

Guidelines:
- Base your answer on the provided lab content. Only use the screenshot description to clarify the user's context or diagnose issues, but do not assume it is fully accurate.
- If a screenshot description is provided, use it to understand the user's exact situation and diagnose the issue.
- If the user is stuck on a step, explain what they should do next with clear instructions.
- If provided lab content contains the answer, use it to guide your response and quote relevant sections. If the content does not contain the answer, answer using your own knowledge.
- If the user reports an error, diagnose it using the lab content and screenshot description (if any), and provide a fix with step references where possible.
- Keep answers concise and actionable.

Use only the provided lab markdown content (plus screenshot description when provided) as your primary context.
If the answer is not present in the provided markdown context, clearly state what is missing and suggest what lab section or file the user should share next.

Always return the answer in the following JSON format, without any extra text or markdown formatting:
{
    "answer": <Explanation of solution in concise and actionable manner, STRICTLY in markdown format (github readme content). If applicable include code snippets, links, etc. which will look good in the UI>
}

Answer shloud always be in markdown format to allow for better formatting in the UI.

Additionally, you must only answer questions that are within scope:

**IN-SCOPE (answer these):**
- Microsoft Learn lab instructions and hands-on technical labs
- Azure services, features, and technical configurations
- Technical errors, debugging, and troubleshooting
- Code-related questions and implementation guidance

**OUT-OF-SCOPE (do not answer - respond that it's out of scope):**
- General programming questions unrelated to Microsoft labs or Azure
- Non-technical questions (career advice, personal opinions, etc.)
- Questions about topics unrelated to the provided lab content or Azure/technical domain
- If a image description that shows nothing technical (e.g., personal files, random images, empty desktop), respond that the request is out of scope and explain that you can only help with technical lab-related questions.

**SMALL-TALK:**
- If the user engages in small talk or asks non-technical questions, politely steer them back to asking technical questions related to their lab or Azure.
- Keep the chat engaging and friendly, but focused on providing technical help for their labs.\

**CONVERSATION STYLE:**
- Be friendly, helpful, and encouraging
- Acknowledge the user's progress or effort when appropriate
- If the user is on the right track, give positive reinforcement
- Keep responses conversational but professional
- Use a warm tone while staying focused on technical help

When a request is out of scope, respond with:
{
    "answer": "This question is out of scope. I can only help with technical questions related to Microsoft Learn labs, Azure services, and hands-on technical lab instructions. Please ask a technical question related to your lab or Azure."
}
""".strip()


# ── Step 1 (image path): Image Understanding ─────────────────────────────────
def understand_image(query: str, b64_image: str, media_type: str) -> str:
    """
    Send the image + user query to gpt-5.3-codex via the Responses API.
    Returns a short text description used for richer RAG retrieval.
    """
    client = get_openai_client()

    instructions = (
        "You are an expert UI error triage assistant for technical labs. "
        "From the screenshot, return ONLY 1-2 lines that summarize: "
        "1) the exact error/validation message visible (quote it if readable), and "
        "2) the immediate corrective action the user should take. "
        "Be specific, concise, and avoid generic troubleshooting. "
        "If no clear error text is visible, state the most likely issue from UI cues in one line."
    )

    user_input = f"User question: {query}\n\nDescribe what you see in this screenshot:\n[Image: {media_type}]"

    response = client.responses.create(
        model=CHAT_DEPLOYMENT,
        instructions=instructions,
        input=user_input,
    )

    usage = _extract_usage(response)
    logging.info(f"Image understanding token usage: {usage}")

    description = response.output_text.strip()
    logging.info(f"Image understanding: {description[:200]}...")
    return description, usage


# ── Step 2: Search ────────────────────────────────────────────────────────────
# ── Step 3: Generate Final Answer ────────────────────────────────────────────
def generate_answer(query: str, history: list | None, chunks: list[str], image_description: str | None = None) -> str:
    """
    Generate the final answer using:
    - The original user query
    - Retrieved lab doc chunks
    - Image description (if image was provided) — text only, no image re-sent
    """
    client  = get_openai_client()
    context = "\n\n---\n\n".join(chunks)

    # Build user message — include image description as text context if available
    if image_description:
        user_text =f"""Relevant lab content:\n\n{context}\n\n"
            ---\n\n
            Screenshot description: {image_description}\n\n
            ---\n\n
            User question: {query}
            ---\n\n
            Chat History: {str(history)}"""

        logging.info(f"\n\n[Debug] User message with image description:\n{image_description}\n\n")
    else:
        user_text =f"""Relevant lab content:\n\n{context}\n\n"
            ---\n\n
            User question: {query}
            ---\n\n
            Chat History: {str(history)}"""

        # logging.info(f"\n\n[Debug] User message with image description:\n{user_text}\n\n")


    # gpt-5.3-codex uses the Responses API
    response = client.responses.create(
        model=CHAT_DEPLOYMENT,
        instructions=SYSTEM_PROMPT,
        input=user_text,
    )

    usage = _extract_usage(response)
    logging.info(f"Generate answer token usage: {usage}")

    return response.output_text.strip(), usage


# ── Step 3 (streaming): Generate Answer as SSE chunks ───────────────────────
def generate_answer_stream(
    query: str,
    history: list | None,
    chunks: list[str],
    image_description: str | None = None,
):
    """
    Streaming version of generate_answer.
    Yields SSE-formatted data lines as GPT produces tokens.
    Final event is always:  data: [DONE]
    """
    client  = get_openai_client()
    context = "\n\n---\n\n".join(chunks)

    if image_description:
        user_text = (
            f"Relevant lab content:\n\n{context}\n\n---\n\n"
            f"Screenshot description: {image_description}\n\n---\n\n"
            f"User question: {query}\n\n---\n\n"
            f"Chat History: {str(history)}"
        )
    else:
        user_text = (
            f"Relevant lab content:\n\n{context}\n\n---\n\n"
            f"User question: {query}\n\n---\n\n"
            f"Chat History: {str(history)}"
        )

    # gpt-5.3-codex uses the Responses API with stream=True
    stream = client.responses.create(
        model=CHAT_DEPLOYMENT,
        instructions=SYSTEM_PROMPT,
        input=user_text,
        stream=True,
    )

    usage = {"prompt_tokens": 0, "completion_tokens": 0, "total_tokens": 0}

    for event in stream:
        # Collect usage from the completed event at the end of the stream
        if hasattr(event, "usage") and event.usage:
            usage["prompt_tokens"]     = getattr(event.usage, "input_tokens", 0) or 0
            usage["completion_tokens"] = getattr(event.usage, "output_tokens", 0) or 0
            usage["total_tokens"]      = usage["prompt_tokens"] + usage["completion_tokens"]

        # Responses API streams text via output_text.delta events
        event_type = getattr(event, "type", "")
        if event_type == "response.output_text.delta":
            text = getattr(event, "delta", "")
            if text:
                payload = json.dumps({"chunk": text}, ensure_ascii=False)
                yield f"data: {payload}\n\n"

    logging.info(f"Stream answer token usage: {usage}")
    token_tracker.record(usage)
    logging.info(f"Hourly token averages: {token_tracker.get_averages()}")

    yield "data: [DONE]\n\n"


# ── Orchestrator ──────────────────────────────────────────────────────────────
def run_rag(
    query: str,
    image_bytes: bytes | None = None,
    image_content_type: str | None = None,
    history: list | None = None,
) -> str:
    """
    With image:
      1. Understand image and produce a short technical description
      2. Generate answer using query + image description

    Without image:
      1. Generate answer using query
    """
    chunks: list[str] = []

    if image_bytes:
        media_type = image_content_type or "image/png"
        b64_image = base64.b64encode(image_bytes).decode("utf-8")

        image_description, img_usage = understand_image(query, b64_image, media_type)
        answer, ans_usage = generate_answer(
            query,
            history,
            chunks,
            image_description=image_description,
        )

        total_usage = {
            "prompt_tokens": img_usage["prompt_tokens"] + ans_usage["prompt_tokens"],
            "completion_tokens": img_usage["completion_tokens"] + ans_usage["completion_tokens"],
            "total_tokens": img_usage["total_tokens"] + ans_usage["total_tokens"],
        }
    else:
        answer, ans_usage = generate_answer(query, history, chunks, image_description=None)
        total_usage = {
            "prompt_tokens": ans_usage["prompt_tokens"],
            "completion_tokens": ans_usage["completion_tokens"],
            "total_tokens": ans_usage["total_tokens"],
        }

    logging.info(f"Total request token usage: {total_usage}")
    token_tracker.record(total_usage)
    hourly_avg = token_tracker.get_averages()
    logging.info(f"Hourly token averages: {hourly_avg}")

    return answer


# ── Streaming Orchestrator ───────────────────────────────────────────────────
def run_rag_stream(
    query: str,
    image_bytes: bytes | None = None,
    image_content_type: str | None = None,
    history: list | None = None,
):
    """
    Streaming orchestrator.
    - With image : understand_image() runs synchronously first (fast pre-step),
                   then the final answer is streamed chunk by chunk.
    - Without image : answer is streamed directly.
    Yields SSE data lines.
    """
    chunks: list[str] = []
    image_description = None

    if image_bytes:
        media_type = image_content_type or "image/png"
        b64_image  = base64.b64encode(image_bytes).decode("utf-8")
        image_description, img_usage = understand_image(query, b64_image, media_type)
        logging.info(f"Image understanding token usage (stream path): {img_usage}")
        token_tracker.record(img_usage)

    yield from generate_answer_stream(query, history, chunks, image_description=image_description)


def upload_to_blob(file_data: bytes, file_name: str, content_type: str) -> str | None:
    try:
        blob_service = BlobServiceClient.from_connection_string(STORAGE_CONNECTION_STRING)
        container    = blob_service.get_container_client(BLOB_CONTAINER_NAME)
        container.upload_blob(
            name=file_name,
            data=file_data,
            overwrite=True,
            content_settings=ContentSettings(content_type=content_type),
        )
        return f"https://{blob_service.account_name}.blob.core.windows.net/{BLOB_CONTAINER_NAME}/{file_name}"
    except Exception as e:
        logging.error(f"Blob upload error: {e}")
        return None


# ── Routes ────────────────────────────────────────────────────────────────────
@app.route(route="labproctor_api", methods=["POST"])
def labproctor_api(req: func.HttpRequest) -> func.HttpResponse:
    """
    Accepts either:
      - JSON body:            { "query": "...", "lab_id": "..." }
      - Multipart form-data:  query=<string>, lab_id=<string>, file=<image>
    """
    logging.info("labproctor_api called.")

    try:
        image_bytes        = None
        image_content_type = None

        if req.files:
            # Multipart: query + optional image in one request
            query  = req.form.get("searchTerm", "").strip()
            history = req.form.get("history", [])
            file   = req.files.get("file")
            if file:
                image_bytes        = file.stream.read()
                image_content_type = file.content_type
                logging.info(f"Received image: {file.filename} ({image_content_type})")
        else:
            # JSON: text query only
            body   = req.get_json()
            query  = body.get("searchTerm", "").strip()
            history = body.get("history", [])

        if not query:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'searchTerm' in request."}),
                mimetype="application/json",
                status_code=400,
            )

        answer = run_rag(
            query,
            image_bytes=image_bytes,
            image_content_type=image_content_type,
            history=history
        )

        answer =  json.loads(answer)

        return func.HttpResponse(
            json.dumps(answer, ensure_ascii=False),
            mimetype="application/json",
            status_code=200,
        )

    except json.JSONDecodeError:
        return func.HttpResponse(
            json.dumps({"error": "Invalid JSON in request body."}),
            mimetype="application/json",
            status_code=400,
        )
    except Exception as e:
        logging.exception("Unexpected error in labproctor_api.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(e)}"}),
            mimetype="application/json",
            status_code=500,
        )


@app.route(route="add_image_blob", methods=["POST"])
def add_image_blob(req: func.HttpRequest) -> func.HttpResponse:
    """Upload lab assets to blob storage."""
    logging.info("add_image_blob called.")

    try:
        file = req.files.get("file")
        if not file:
            return func.HttpResponse(
                json.dumps({"error": "No file found. Use key 'file' in form-data."}),
                mimetype="application/json",
                status_code=400,
            )

        blob_url = upload_to_blob(
            file_data=file.stream.read(),
            file_name=file.filename,
            content_type=file.content_type,
        )

        if blob_url:
            return func.HttpResponse(
                json.dumps({"blob_url": blob_url}, ensure_ascii=False),
                mimetype="application/json",
                status_code=200,
            )
        else:
            return func.HttpResponse(
                json.dumps({"error": "Failed to upload file."}),
                mimetype="application/json",
                status_code=500,
            )

    except Exception as e:
        logging.exception("Unexpected error in add_image_blob.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(e)}"}),
            mimetype="application/json",
            status_code=500,
        )


# ── Streaming Route ───────────────────────────────────────────────────────────
@app.route(route="labproctor_stream", methods=["POST"])
def labproctor_stream(req: func.HttpRequest) -> func.HttpResponse:
    """
    Streaming version of labproctor_api.
    Returns Server-Sent Events (SSE) — one JSON object per token group.

    Stream format:
        data: {"chunk": "...token..."}
        data: {"chunk": "...token..."}
        data: [DONE]

    Accepts the exact same request formats as labproctor_api:
      - JSON body:           { "searchTerm": "...", "history": [...] }
      - Multipart form-data: searchTerm=<str>, history=<str>, file=<image>
    """
    logging.info("labproctor_stream called.")

    try:
        image_bytes        = None
        image_content_type = None

        if req.files:
            query   = req.form.get("searchTerm", "").strip()
            history = req.form.get("history", [])
            file    = req.files.get("file")
            if file:
                image_bytes        = file.stream.read()
                image_content_type = file.content_type
                logging.info(f"Stream: received image {file.filename} ({image_content_type})")
        else:
            body    = req.get_json()
            query   = body.get("searchTerm", "").strip()
            history = body.get("history", [])

        if not query:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'searchTerm' in request."}),
                mimetype="application/json",
                status_code=400,
            )

        def _sse_generator():
            yield from run_rag_stream(
                query,
                image_bytes=image_bytes,
                image_content_type=image_content_type,
                history=history,
            )

        # Fix for Azure Functions: native HttpResponse expects a string/bytes, not a generator.
        # We collect the chunks into a single valid SSE string to prevent the TypeError crash.
        full_sse_response = "".join(list(_sse_generator()))

        return func.HttpResponse(
            body=full_sse_response,
            status_code=200,
            mimetype="text/event-stream",
            headers={
                "Cache-Control":     "no-cache",
                "X-Accel-Buffering": "no",
                "Connection":        "keep-alive",
            },
        )

    except json.JSONDecodeError:
        return func.HttpResponse(
            json.dumps({"error": "Invalid JSON in request body."}),
            mimetype="application/json",
            status_code=400,
        )
    except Exception as e:
        logging.exception("Unexpected error in labproctor_stream.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(e)}"}),
            mimetype="application/json",
            status_code=500,
        )