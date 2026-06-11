import json
import logging

import azure.functions as func
from azure.functions import AsgiMiddleware

from api.fastapi_stream import fastapi_app
from config import ALLOWED_LAB_ID
from services.ai_service import run_rag
from services.auth_service import get_user_flags, set_user_flags, validate_bearer_token
from services.blob_service import upload_to_blob
from services.cosmos_chat_history_service import (
    get_all_session_messages,
    get_sessions_by_profile,
    get_session_chat_name,
    is_valid_chat_name,
    upsert_session_chat_name,
)

app = func.FunctionApp(http_auth_level=func.AuthLevel.ANONYMOUS)


@app.route(route="labproctor_api", methods=["POST"])
def labproctor_api(req: func.HttpRequest) -> func.HttpResponse:
    """
    Accepts either:
      - JSON body:            { "query": "...", "lab_id": "..." }
      - Multipart form-data:  query=<string>, lab_id=<string>, file=<image>
    """
    logging.info("labproctor_api called.")

    try:
        is_valid, is_lab_user, is_test_user, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response
        set_user_flags(is_lab_user, is_test_user)
        IsLabUser, IsTestUser = get_user_flags()
        logging.info(f"Authenticated request. IsLabUser={IsLabUser}, IsTestUser={IsTestUser}")

        image_bytes = None
        image_content_type = None
        username = None

        if req.files:
            query = req.form.get("searchTerm", "").strip()
            session_id = req.form.get("session_id", "").strip()
            profile_id = req.form.get("profile_id", "").strip()
            chat_name = req.form.get("chat_name", "").strip() or None
            file = req.files.get("file")
            if file:
                image_bytes = file.stream.read()
                image_content_type = file.content_type
                logging.info(f"Received image: {file.filename} ({image_content_type})")
        else:
            body = req.get_json()
            query = body.get("searchTerm", "").strip()
            session_id = body.get("session_id", "").strip()
            profile_id = body.get("profile_id", "").strip()
            chat_name = body.get("chat_name", "").strip() or None
            username = body.get("username", "")

        if not query:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'searchTerm' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not session_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'session_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not profile_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'profile_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if chat_name and not is_valid_chat_name(chat_name):
            return func.HttpResponse(
                json.dumps({"error": "chat_name must be 3 to 4 words."}),
                mimetype="application/json",
                status_code=400,
            )
        if not chat_name:
            # Failsafe: reuse persisted chat name from session history/meta when frontend does not send one.
            chat_name = get_session_chat_name(session_id=session_id, profile_id=profile_id)

        answer, resolved_chat_name = run_rag(
            session_id=session_id,
            profile_id=profile_id,
            query=query,
            chat_name=chat_name,
            image_bytes=image_bytes,
            image_content_type=image_content_type,
            username=username,
        )

        answer = json.loads(answer)
        answer["chat_name"] = resolved_chat_name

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
    except Exception as exc:
        logging.exception("Unexpected error in labproctor_api.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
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

        return func.HttpResponse(
            json.dumps({"error": "Failed to upload file."}),
            mimetype="application/json",
            status_code=500,
        )

    except Exception as exc:
        logging.exception("Unexpected error in add_image_blob.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
            mimetype="application/json",
            status_code=500,
        )


@app.route(route="activate_lab", methods=["POST"])
def activate_lab(req: func.HttpRequest) -> func.HttpResponse:
    logging.info("activate_lab called.")

    try:
        is_valid, is_lab_user, is_test_user, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response
        set_user_flags(is_lab_user, is_test_user)
        IsLabUser, IsTestUser = get_user_flags()
        logging.info(f"Authenticated request. IsLabUser={IsLabUser}, IsTestUser={IsTestUser}")

        body = req.get_json()
        lab_id = body.get("lab_id", "").strip()

        if not lab_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'lab_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )

        if lab_id != ALLOWED_LAB_ID:
            return func.HttpResponse(
                json.dumps({"error": f"Invalid lab_id. Only '{ALLOWED_LAB_ID}' is allowed."}),
                mimetype="application/json",
                status_code=403,
            )

        return func.HttpResponse(
            json.dumps(
                {
                    "message": f"Lab '{lab_id}' activated successfully.",
                    "lab_id": lab_id,
                    "status": "active",
                }
            ),
            mimetype="application/json",
            status_code=200,
        )

    except Exception as exc:
        logging.exception("Error in activate_lab.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
            mimetype="application/json",
            status_code=500,
        )


@app.function_name(name="copilot_streaming_response")
@app.route(route="copilot_streaming_response/{*route}", auth_level=func.AuthLevel.ANONYMOUS)
async def copilot_streaming_response(req: func.HttpRequest) -> func.HttpResponse:
    """
    Streams responses from the Codex API via ASGI FastAPI app.
    """
    logging.info("copilot_streaming_response called.")

    try:
        is_valid, is_lab_user, is_test_user, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response
        set_user_flags(is_lab_user, is_test_user)
        IsLabUser, IsTestUser = get_user_flags()
        logging.info(f"Authenticated request. IsLabUser={IsLabUser}, IsTestUser={IsTestUser}")

        body = req.get_json()
        query = body.get("searchTerm", "").strip()
        session_id = body.get("session_id", "").strip()
        profile_id = body.get("profile_id", "").strip()
        chat_name = body.get("chat_name", "").strip() or None

        if not query:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'searchTerm' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not session_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'session_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not profile_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'profile_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if chat_name and not is_valid_chat_name(chat_name):
            return func.HttpResponse(
                json.dumps({"error": "chat_name must be 3 to 4 words."}),
                mimetype="application/json",
                status_code=400,
            )

        return await AsgiMiddleware(fastapi_app).handle_async(req)

    except json.JSONDecodeError:
        return func.HttpResponse(
            json.dumps({"error": "Invalid JSON in request body."}),
            mimetype="application/json",
            status_code=400,
        )
    except Exception as exc:
        logging.exception("Unexpected error in copilot_streaming_response.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
            mimetype="application/json",
            status_code=500,
        )


@app.route(route="get_chat_history", methods=["POST"])
def get_chat_history(req: func.HttpRequest) -> func.HttpResponse:
    logging.info("get_chat_history called.")

    try:
        is_valid, is_lab_user, is_test_user, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response
        set_user_flags(is_lab_user, is_test_user)
        IsLabUser, IsTestUser = get_user_flags()
        logging.info(f"Authenticated request. IsLabUser={IsLabUser}, IsTestUser={IsTestUser}")

        body = req.get_json()
        session_id = body.get("session_id", "").strip()
        profile_id = body.get("profile_id", "").strip()

        if not session_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'session_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not profile_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'profile_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )

        messages = get_all_session_messages(session_id=session_id, profile_id=profile_id)
        chat_name = get_session_chat_name(session_id=session_id, profile_id=profile_id)
        return func.HttpResponse(
            json.dumps(
                {
                    "session_id": session_id,
                    "profile_id": profile_id,
                    "chat_name": chat_name,
                    "messages": messages,
                },
                ensure_ascii=False,
            ),
            mimetype="application/json",
            status_code=200,
        )

    except json.JSONDecodeError:
        return func.HttpResponse(
            json.dumps({"error": "Invalid JSON in request body."}),
            mimetype="application/json",
            status_code=400,
        )
    except Exception as exc:
        logging.exception("Unexpected error in get_chat_history.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
            mimetype="application/json",
            status_code=500,
        )


@app.route(route="update_chat_name", methods=["POST"])
def update_chat_name(req: func.HttpRequest) -> func.HttpResponse:
    logging.info("update_chat_name called.")

    try:
        is_valid, is_lab_user, is_test_user, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response
        set_user_flags(is_lab_user, is_test_user)

        body = req.get_json()
        session_id = body.get("session_id", "").strip()
        profile_id = body.get("profile_id", "").strip()
        chat_name = body.get("chat_name", "").strip()

        if not session_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'session_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not profile_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'profile_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not chat_name:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'chat_name' in request."}),
                mimetype="application/json",
                status_code=400,
            )
        if not is_valid_chat_name(chat_name):
            return func.HttpResponse(
                json.dumps({"error": "chat_name must be 3 to 4 words."}),
                mimetype="application/json",
                status_code=400,
            )

        updated_name = upsert_session_chat_name(
            session_id=session_id,
            profile_id=profile_id,
            chat_name=chat_name,
        )
        return func.HttpResponse(
            json.dumps(
                {
                    "session_id": session_id,
                    "profile_id": profile_id,
                    "chat_name": updated_name,
                    "updated": True,
                },
                ensure_ascii=False,
            ),
            mimetype="application/json",
            status_code=200,
        )

    except json.JSONDecodeError:
        return func.HttpResponse(
            json.dumps({"error": "Invalid JSON in request body."}),
            mimetype="application/json",
            status_code=400,
        )
    except Exception as exc:
        logging.exception("Unexpected error in update_chat_name.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
            mimetype="application/json",
            status_code=500,
        )


@app.route(route="get_sessions", methods=["POST"])
def get_sessions(req: func.HttpRequest) -> func.HttpResponse:
    logging.info("get_sessions called.")

    try:
        is_valid, is_lab_user, is_test_user, error_response = validate_bearer_token(req)
        if not is_valid:
            return error_response
        set_user_flags(is_lab_user, is_test_user)

        body = req.get_json()
        profile_id = body.get("profile_id", "").strip()

        if not profile_id:
            return func.HttpResponse(
                json.dumps({"error": "Missing 'profile_id' in request."}),
                mimetype="application/json",
                status_code=400,
            )

        sessions = get_sessions_by_profile(profile_id=profile_id)
        return func.HttpResponse(
            json.dumps(
                {
                    "profile_id": profile_id,
                    "sessions": sessions,
                },
                ensure_ascii=False,
            ),
            mimetype="application/json",
            status_code=200,
        )

    except json.JSONDecodeError:
        return func.HttpResponse(
            json.dumps({"error": "Invalid JSON in request body."}),
            mimetype="application/json",
            status_code=400,
        )
    except Exception as exc:
        logging.exception("Unexpected error in get_sessions.")
        return func.HttpResponse(
            json.dumps({"error": f"Unexpected error: {str(exc)}"}),
            mimetype="application/json",
            status_code=500,
        )
