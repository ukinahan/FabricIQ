import json

import azure.functions as func

from config import EXPECTED_BEARER_TOKEN_LAB_USE, EXPECTED_BEARER_TOKEN_TEST_USE

IsLabUser = False
IsTestUser = False


def validate_bearer_token(req: func.HttpRequest) -> tuple[bool, bool, bool, func.HttpResponse | None]:
    auth_header = req.headers.get("Authorization")

    if not auth_header or not auth_header.startswith("Bearer "):
        return False, False, False, func.HttpResponse(
            json.dumps({"error": "Unauthorized. Missing Bearer token."}),
            mimetype="application/json",
            status_code=401,
        )

    token = auth_header.split(" ")[1]
    is_lab_user = token == EXPECTED_BEARER_TOKEN_LAB_USE
    is_test_user = token == EXPECTED_BEARER_TOKEN_TEST_USE

    if not (is_lab_user or is_test_user):
        return False, False, False, func.HttpResponse(
            json.dumps({"error": "Unauthorized. Invalid token."}),
            mimetype="application/json",
            status_code=401,
        )

    return True, is_lab_user, is_test_user, None


def set_user_flags(is_lab_user: bool, is_test_user: bool):
    global IsLabUser, IsTestUser
    IsLabUser = is_lab_user
    IsTestUser = is_test_user


def get_user_flags() -> tuple[bool, bool]:
    return IsLabUser, IsTestUser
