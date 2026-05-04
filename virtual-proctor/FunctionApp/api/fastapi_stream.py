from fastapi import FastAPI, Request
from fastapi.responses import StreamingResponse

from services.stream_service import run_rag_stream

fastapi_app = FastAPI()


@fastapi_app.post("/labproctor_stream")
async def labproctor_stream_fastapi(request: Request):
    body = await request.json()

    query = body.get("searchTerm", "").strip()
    session_id = body.get("session_id", "").strip()
    profile_id = body.get("profile_id", "").strip()
    chat_name = body.get("chat_name", "").strip() or None

    if not query:
        return {"error": "Missing searchTerm"}
    if not session_id:
        return {"error": "Missing session_id"}
    if not profile_id:
        return {"error": "Missing profile_id"}

    def event_generator():
        for chunk in run_rag_stream(
            session_id=session_id,
            profile_id=profile_id,
            query=query,
            chat_name=chat_name,
        ):
            yield chunk

    return StreamingResponse(event_generator(), media_type="text/event-stream")
