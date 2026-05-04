from collections import deque
from datetime import datetime, timedelta


def extract_usage(response) -> dict:
    """Extract token usage from OpenAI API response."""
    if hasattr(response, "usage") and response.usage:
        return {
            "prompt_tokens": getattr(response.usage, "prompt_tokens", 0) or 0,
            "completion_tokens": getattr(response.usage, "completion_tokens", 0) or 0,
            "total_tokens": getattr(response.usage, "total_tokens", 0) or 0,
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
            return {
                "avg_prompt_per_hour": 0,
                "avg_completion_per_hour": 0,
                "avg_total_per_hour": 0,
            }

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
