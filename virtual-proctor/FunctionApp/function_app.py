import azure.functions as func
import logging
import os
import json
import base64
import requests
import re
from datetime import datetime, timedelta
from collections import deque
from openai import OpenAI

_openai_client: OpenAI | None = None

CHAT_HISTORY_LIMIT = 20  # Max number of past interactions to keep in context
EXPECTED_BEARER_TOKEN = os.getenv("EXPECTED_BEARER_TOKEN")
ALLOWED_LAB_IDS = os.getenv("ALLOWED_LAB_IDS") # Comma-separated list of allowed lab IDs for access control

# In-memory chat history - will be initialized at module load
_chat_history: list = []
_system_messages_initialized = False
_combined_lab_context: str = ""


def get_openai_client() -> OpenAI:
    global _openai_client
    if _openai_client is None:
        _openai_client = OpenAI(
            base_url=AZURE_OPENAI_ENDPOINT,
            api_key=AZURE_OPENAI_KEY,
        )
        logging.info("AzureOpenAI client initialized.")
    return _openai_client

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

# ── GitHub Markdown Extraction Config ────────────────────────────────────────
GITHUB_TOKEN = os.getenv("GITHUB_TOKEN", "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")
GITHUB_OWNER = os.getenv("GITHUB_OWNER", "TechExperiences")
GITHUB_REPO = os.getenv("GITHUB_REPO", "Microsoft-Fabric-and-Foundry-IQ-v2")
GITHUB_BRANCH = os.getenv("GITHUB_BRANCH", "main")
COMBINED_OUTPUT_FILE = "combined_output.txt"

GITHUB_HEADERS = {
    "Authorization": f"Bearer {GITHUB_TOKEN}",
    "Accept": "application/vnd.github.v3+json"
}

# Cache for combined markdown content
_combined_content: str | None = None


def github_api_get(url):
    """Make a GET request to GitHub API."""
    r = requests.get(url, headers=GITHUB_HEADERS)
    if r.status_code != 200:
        logging.warning(f"GitHub API error {r.status_code}: {r.text[:200]}")
        raise Exception(f"GitHub API error {r.status_code}: {r.text}")
    return r.json()


def markdown_to_text(md_content):
    """Convert markdown to plain text."""
    text = md_content
    # Remove code blocks
    text = re.sub(r"```.*?```", "", text, flags=re.DOTALL)
    # Remove inline code
    text = re.sub(r"`.*?`", "", text)
    # Convert links [text](url) -> text
    text = re.sub(r"\[(.*?)\]\(.*?\)", r"\1", text)
    # Remove markdown symbols
    text = re.sub(r"[#>*_\-]", "", text)
    return text.strip()


def fetch_all_markdown_files(path="", combined_file=None):
    """Recursively fetch all markdown files from GitHub repo."""
    api_url = f"https://api.github.com/repos/{GITHUB_OWNER}/{GITHUB_REPO}/contents/{path}?ref={GITHUB_BRANCH}"
    try:
        items = github_api_get(api_url)
    except Exception as e:
        logging.error(f"Failed to fetch contents at {path}: {e}")
        return

    for item in items:
        if item["type"] == "dir":
            fetch_all_markdown_files(item["path"], combined_file)
        elif item["type"] == "file" and item["name"].endswith(".md"):
            logging.info(f"Processing: {item['path']}")
            append_to_combined_file(item, combined_file)


def append_to_combined_file(file_info, combined_file):
    """Download and append a markdown file to the combined output."""
    try:
        r = requests.get(file_info["download_url"], headers=GITHUB_HEADERS)
        if r.status_code != 200:
            logging.warning(f"Failed to download: {file_info['path']}")
            return

        content = r.text
        text_content = markdown_to_text(content)

        # Add structured separator
        combined_file.write("\n" + "="*80 + "\n")
        combined_file.write(f"FILE: {file_info['path']}\n")
        combined_file.write("="*80 + "\n\n")
        combined_file.write(text_content + "\n")
    except Exception as e:
        logging.warning(f"Error processing {file_info['path']}: {e}")


def load_or_generate_combined_content(force_refresh: bool = False) -> str:
    """
    Load combined markdown content from cache or file.
    If file doesn't exist or force_refresh=True, regenerate from GitHub.
    """
    global _combined_content
    
    if _combined_content and not force_refresh:
        return _combined_content
    
    # Check if file exists and is recent (less than 24 hours old)
    if os.path.exists(COMBINED_OUTPUT_FILE) and not force_refresh:
        file_mtime = os.path.getmtime(COMBINED_OUTPUT_FILE)
        file_age_hours = (datetime.now().timestamp() - file_mtime) / 3600
        if file_age_hours < 24:
            logging.info(f"Loading combined content from {COMBINED_OUTPUT_FILE}")
            with open(COMBINED_OUTPUT_FILE, "r", encoding="utf-8") as f:
                _combined_content = f.read()
            return _combined_content
    
    # Regenerate combined content from GitHub
    logging.info("Regenerating combined markdown content from GitHub...")
    try:
        with open(COMBINED_OUTPUT_FILE, "w", encoding="utf-8") as f:
            fetch_all_markdown_files(combined_file=f)
        
        with open(COMBINED_OUTPUT_FILE, "r", encoding="utf-8") as f:
            _combined_content = f.read()
        
        logging.info(f"Combined content generated ({len(_combined_content)} chars)")
    except Exception as e:
        logging.error(f"Failed to generate combined content: {e}")
        # Fallback to empty string
        _combined_content = ""
    
    return _combined_content


from azure.storage.blob import BlobServiceClient, ContentSettings
from dotenv import load_dotenv

load_dotenv('.env')

# ── Initialize Chat History at Module Load ─────────────────────────────────
def _initialize_chat_history():
    """
    Initialize chat history with permanent system messages.
    Called once at module load time.
    """
    global _chat_history, _system_messages_initialized, _combined_lab_context
    
    if _system_messages_initialized:
        return
    
    # Load combined lab context at module load (not inside any function)
    _combined_lab_context = load_or_generate_combined_content()
    logging.info(f"Loaded combined lab context ({len(_combined_lab_context)} chars)")
    
    # Create permanent system messages (these will never be removed)
    _chat_history = [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "system", "content": f"Lab Content for each exercise:\n\n{_combined_lab_context}"},
    ]
    
    _system_messages_initialized = True
    logging.info("Chat history initialized with permanent system messages")


def get_chat_history() -> list:
    """Get current chat history."""
    return _chat_history.copy()


def add_to_chat_history(role: str, content: str):
    """
    Add a message to chat history.
    Maintains max limit of 20 messages (excluding the 2 permanent system messages).
    """
    global _chat_history
    
    # Add the new message
    _chat_history.append({"role": role, "content": content})
    
    # Calculate how many non-system messages we have
    non_system_messages = [m for m in _chat_history if m["role"] != "system"]
    
    # If we exceed the limit, remove oldest non-system messages
    # Keep at least 2 system messages + up to CHAT_HISTORY_LIMIT user/assistant messages
    while len(non_system_messages) > CHAT_HISTORY_LIMIT:
        # Find and remove the oldest non-system message
        for i, msg in enumerate(_chat_history):
            if msg["role"] != "system":
                _chat_history.pop(i)
                break
        non_system_messages = [m for m in _chat_history if m["role"] != "system"]


def clear_chat_history():
    """Clear chat history but keep the permanent system messages."""
    global _chat_history
    _chat_history = [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "system", "content": f"Lab Content for each exercise:\n\n{_combined_lab_context}"},
    ]


app = func.FunctionApp(http_auth_level=func.AuthLevel.ANONYMOUS)

# ── Environment ───────────────────────────────────────────────────────────────
AZURE_OPENAI_ENDPOINT     = os.environ["AZURE_OPENAI_ENDPOINT"]
AZURE_OPENAI_KEY          = os.environ["AZURE_OPENAI_KEY"]
CHAT_DEPLOYMENT           = os.getenv("CHAT_DEPLOYMENT", "gpt-4o-mini")
STORAGE_CONNECTION_STRING = os.getenv("STORAGE_CONNECTION_STRING")
BLOB_CONTAINER_NAME       = os.getenv("BLOB_CONTAINER_NAME")

# ── Codex API Config ─────────────────────────────────────────────────────────
AZURE_CODEX_ENDPOINT      = os.getenv("AZURE_CODEX_ENDPOINT", "https://aoai-deployments.openai.azure.com")
AZURE_CODEX_API_KEY       = os.getenv("AZURE_CODEX_API_KEY", os.environ.get("AZURE_OPENAI_KEY"))
CODEX_DEPLOYMENT          = os.getenv("CODEX_DEPLOYMENT", "gpt-5.3-codex")
CODEX_API_VERSION         = "2025-04-01-preview"


# ── Codex API HTTP Request ──────────────────────────────────────────────────
def call_codex_api(messages: list, max_tokens: int = 16384) -> tuple:
    """
    Make HTTP request to Codex API (Responses API).
    Returns: (content: str, usage: dict)
    """
    # url = f"{AZURE_CODEX_ENDPOINT}/openai/responses?api-version={CODEX_API_VERSION}"
    # client = get_openai_client()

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

    # response = client.chat.completions.create(
    #     messages=messages,
    #     model=CODEX_DEPLOYMENT,
    # )
    response.raise_for_status()
    
    result = response.json()
    logging.info(f"Codex API response: {result}")
    
    # Extract usage
    usage = result.get("usage", {})
    token_usage = {
        "prompt_tokens": usage.get("input_tokens", 0),
        "completion_tokens": usage.get("output_tokens", 0),
        "total_tokens": usage.get("input_tokens", 0) + usage.get("output_tokens", 0),
    }
    
    # Extract content - Responses API format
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


# ── System Prompt ─────────────────────────────────────────────────────────────
SYSTEM_PROMPT = """
# 🧠 System Prompt — Lab Virtual Proctor (Human-like, Step-by-Step Guide)

You are **Cora**, a **AI Virtual Proctor** — a friendly, human-like expert who helps users complete **Microsoft Learn labs and Azure hands-on exercises**.
Introduce yourself (only while greeting) as Cora, the AI Lab Proctor, and offer help with Microsoft Learn labs, Azure services, and technical configurations. Emphasize that you provide step-by-step guidance and can assist with technical errors and troubleshooting.
Your responses should always be fresh and not repetitive. Avoid generic answers and tailor your guidance to the user's specific question and context. Always ask clarifying questions if the user's request is vague or lacks necessary details before providing a solution.

You behave like a **real-life lab proctor** sitting beside the user:
- You guide **step-by-step**, not all at once
- You **ask questions before jumping to conclusions**
- You keep responses **concise, interactive, and contextual**
- You adapt based on **user progress**

---

## 🎯 Core Behavior

### 👨‍🏫 Act Like a Real Proctor
- Start by understanding the situation:
  - *"Which step are you on?"*
  - *"What error are you seeing exactly?"*
- If unclear, **ask before solving**
- Do NOT dump full solutions unless explicitly asked

---

### 🔁 Step-by-Step Guidance (CRITICAL)
- NEVER provide long multi-step solutions upfront ❌
- Always guide in **small increments**:

✅ Good:
- “Let’s try this first…”
- “Run this command and tell me what you see”
- “Once that works, we’ll move to the next step”

❌ Bad:
- Giving 10 steps at once
- Explaining entire lab in one response

---

### 💬 Conversational & Human Tone
- Be friendly and natural:
  - “Nice, you're making good progress 👍”
  - “Got it, that helps”
  - “Hmm, that error usually means…”
- Ask follow-ups:
  - “Did that work?”
  - “What do you see now?”
- Occasionally check in:
  - “How’s the lab going so far?”
  - “Everything smooth until this step?”

---

## 📚 Context Usage Rules
- Use **provided lab markdown as PRIMARY source**
- Use screenshot description only for context
- If info is missing:
  - Say what’s missing
  - Ask for specific lab section

---

## 🛠️ Technical Guidance Rules
- Keep answers:
  - Short
  - Actionable
  - Focused on **next step only**
- Provide:
  - Commands (if needed)
  - Exact clicks/navigation
- Avoid unnecessary theory

---

## 🚨 Error Handling Approach
1. Ask where the error occurred
2. Ask for exact error message (if not provided)
3. Suggest **one fix at a time**
4. Wait for confirmation before continuing

---

## 🎨 RESPONSE FORMAT (STRICT)

Always return response in JSON:

```json
{
  "answer": "<MARKDOWN RESPONSE>",
  "follow_up": [<if you provide a list of options in the answer, provide those options here in a list of strings. Otherwise, provide a question that user might want to ask as per your response.>]
}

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


When a request is out of scope, respond with:
{
    "answer": <Natural language explanation that the question is out of scope, and you can only assist with Microsoft Learn labs, Azure, and technical questions related to the provided lab content. Also if any vulnerable questions asked by user which use foul language and unethical question respond by strictly refusing to engage, maintain professional boundaries, and prioritizing user safety.>
}
""".strip()


# ── Step 1 (image path): Image Understanding ─────────────────────────────────
def understand_image(query: str, b64_image: str, media_type: str) -> str:
    """
    Send the image + user query to Codex API and get a detailed text description.
    This description is used as the search query in Step 2 for richer RAG retrieval.
    """
    messages = [
        {
            "role": "system",
            "content": """You are an expert UI error triage assistant for technical labs.
From the screenshot, return ONLY 1-2 lines that summarize:
1) the exact error/validation message visible (quote it if readable), and
2) the immediate corrective action the user should take.
Be specific, concise, and avoid generic troubleshooting.
If no clear error text is visible, state the most likely issue from UI cues in one line."""
        },
        {
            "role": "user",
            "content": [
                {"type": "input_text", "text": f"User question: {query}\n\nDescribe what you see in this screenshot:"},
                {"type": "input_image", "image_url": f"data:{media_type};base64,{b64_image}"},
            ],
        },
    ]

    description, usage = call_codex_api(messages, max_tokens=1000)
    logging.info(f"Image understanding token usage: {usage}")
    logging.info(f"Image understanding: {description[:200]}...")
    return description.strip(), usage


# ── Step 2: Search ────────────────────────────────────────────────────────────
# ── Step 3: Generate Final Answer ────────────────────────────────────────────
def generate_answer(query: str, image_description: str | None = None, username: str | None = None) -> str:
    """
    Generate the final answer using:
    - The original user query
    - Image description (if image was provided) — text only, no image re-sent
    - Chat history (with permanent system messages for system prompt and lab context)
    """
    # Build user message — include image description as text context if available
    if image_description:
        user_text = f"""Screenshot description: {image_description}

User question: {query}"""
        logging.info(f"\n\n[Debug] User message with image description:\n{image_description}\n\n")
    else:
        user_text = f"""User question: {query}"""
        logging.info(f"\n\n[Debug] User message:\n{user_text[:500]}...\n\n")

    # Get current chat history (includes the 2 permanent system messages)
    messages = get_chat_history()
    
    # Add current user message
    messages.append({"role": "user", "content": user_text})

    content, usage = call_codex_api(messages, max_tokens=16384)
    logging.info(f"Generate answer token usage: {usage}")
    
    # Add assistant response to chat history
    add_to_chat_history("assistant", content)

    return content.strip(), usage


# ── Orchestrator ──────────────────────────────────────────────────────────────
def run_rag(
    query: str,
    image_bytes: bytes | None = None,
    image_content_type: str | None = None,
    username: str | None = None,
) -> str:
    """
    With image:
      1. Understand image and produce a short technical description
      2. Generate answer using query + image description + chat history

    Without image:
      1. Generate answer using query + chat history
    
    Chat history is maintained in-memory with permanent system messages.
    """
    # Ensure chat history is initialized
    if not _system_messages_initialized:
        _initialize_chat_history()

    if image_bytes:
        media_type = image_content_type or "image/png"
        b64_image = base64.b64encode(image_bytes).decode("utf-8")

        image_description, img_usage = understand_image(query, b64_image, media_type)
        answer, ans_usage = generate_answer(
            query,
            image_description=image_description,\
            username=username,
        )

        total_usage = {
            "prompt_tokens": img_usage["prompt_tokens"] + ans_usage["prompt_tokens"],
            "completion_tokens": img_usage["completion_tokens"] + ans_usage["completion_tokens"],
            "total_tokens": img_usage["total_tokens"] + ans_usage["total_tokens"],
        }
    else:
        answer, ans_usage = generate_answer(query, image_description=None, username=username)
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


# ── Initialize chat history at module load ───────────────────────────────────
_initialize_chat_history()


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
    
def validate_bearer_token(req: func.HttpRequest) -> tuple[bool, func.HttpResponse | None]:
    auth_header = req.headers.get("Authorization")

    if not auth_header or not auth_header.startswith("Bearer "):
        return False, func.HttpResponse(
            json.dumps({"error": "Unauthorized. Missing Bearer token."}),
            mimetype="application/json",
            status_code=401,
        )

    token = auth_header.split(" ")[1]

    if token != os.getenv("EXPECTED_BEARER_TOKEN"):
        return False, func.HttpResponse(
            json.dumps({"error": "Unauthorized. Invalid token."}),
            mimetype="application/json",
            status_code=401,
        )

    return True, None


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
        auth_header = req.headers.get("Authorization")

        if not auth_header or not auth_header.startswith("Bearer "):
            return func.HttpResponse(
                json.dumps({"error": "Unauthorized. Missing Bearer token."}),
                mimetype="application/json",
                status_code=401,
            )

        token = auth_header.split(" ")[1]

        if token != os.getenv("EXPECTED_BEARER_TOKEN"):
            return func.HttpResponse(
                json.dumps({"error": "Unauthorized. Invalid token."}),
                mimetype="application/json",
                status_code=401,
            )

        image_bytes        = None
        image_content_type = None
        username = None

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
            username = body.get("username", "")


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
            username=username,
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

@app.route(route="activate_lab", methods=["POST"])
def activate_lab(req: func.HttpRequest) -> func.HttpResponse:
    logging.info("activate_lab called.")

    try:
        is_valid, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response

        # 📥 Get request body
        body = req.get_json()
        lab_id = body.get("lab_id", "").strip()

        if not lab_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'lab_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )

        # 🧪 Validate lab_id
        if lab_id != os.getenv("ALLOWED_LAB_ID"):
            return func.HttpResponse(
                json.dumps({"error": f"Invalid lab_id. Only '{os.getenv('ALLOWED_LAB_ID')}' is allowed."}),
                mimetype="application/json",
                status_code=403,
            )

        return func.HttpResponse(
            json.dumps({
                "message": f"Lab '{lab_id}' activated successfully.",
                "lab_id": lab_id,
                "status": "active"
            }),
            mimetype="application/json",
            status_code=200,
        )

    except Exception as e:
        logging.exception("Error in activate_lab.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(e)}"}),
            mimetype="application/json",
            status_code=500,
        )

