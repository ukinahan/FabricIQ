import logging
import os
import re
from datetime import datetime

import requests

from config import (
    COMBINED_OUTPUT_FILE,
    GITHUB_BRANCH,
    GITHUB_OWNER,
    GITHUB_REPO,
    GITHUB_TOKEN,
)

GITHUB_HEADERS = {
    "Authorization": f"Bearer {GITHUB_TOKEN}",
    "Accept": "application/vnd.github.v3+json",
}

_combined_content: str | None = None


def github_api_get(url):
    """Make a GET request to GitHub API."""
    response = requests.get(url, headers=GITHUB_HEADERS)
    if response.status_code != 200:
        logging.warning(f"GitHub API error {response.status_code}: {response.text[:200]}")
        raise Exception(f"GitHub API error {response.status_code}: {response.text}")
    return response.json()


def markdown_to_text(md_content):
    """Convert markdown to plain text."""
    text = md_content
    text = re.sub(r"```.*?```", "", text, flags=re.DOTALL)
    text = re.sub(r"`.*?`", "", text)
    text = re.sub(r"\[(.*?)\]\(.*?\)", r"\1", text)
    text = re.sub(r"[#>*_\-]", "", text)
    return text.strip()


def append_to_combined_file(file_info, combined_file):
    """Download and append a markdown file to the combined output."""
    try:
        response = requests.get(file_info["download_url"], headers=GITHUB_HEADERS)
        if response.status_code != 200:
            logging.warning(f"Failed to download: {file_info['path']}")
            return

        content = response.text
        text_content = markdown_to_text(content)

        combined_file.write("\n" + "=" * 80 + "\n")
        combined_file.write(f"FILE: {file_info['path']}\n")
        combined_file.write("=" * 80 + "\n\n")
        combined_file.write(text_content + "\n")
    except Exception as exc:
        logging.warning(f"Error processing {file_info['path']}: {exc}")


def fetch_all_markdown_files(path="", combined_file=None):
    """Recursively fetch all markdown files from GitHub repo."""
    api_url = (
        f"https://api.github.com/repos/{GITHUB_OWNER}/{GITHUB_REPO}/contents/{path}?ref={GITHUB_BRANCH}"
    )
    try:
        items = github_api_get(api_url)
    except Exception as exc:
        logging.error(f"Failed to fetch contents at {path}: {exc}")
        return

    for item in items:
        if item["type"] == "dir":
            fetch_all_markdown_files(item["path"], combined_file)
        elif item["type"] == "file" and item["name"].endswith(".md"):
            logging.info(f"Processing: {item['path']}")
            append_to_combined_file(item, combined_file)


def load_or_generate_combined_content(force_refresh: bool = False) -> str:
    """
    Load combined markdown content from cache or file.
    If file doesn't exist or force_refresh=True, regenerate from GitHub.
    """
    global _combined_content

    if _combined_content and not force_refresh:
        return _combined_content

    if os.path.exists(COMBINED_OUTPUT_FILE) and not force_refresh:
        file_mtime = os.path.getmtime(COMBINED_OUTPUT_FILE)
        file_age_hours = (datetime.now().timestamp() - file_mtime) / 3600
        if file_age_hours < 24:
            logging.info(f"Loading combined content from {COMBINED_OUTPUT_FILE}")
            with open(COMBINED_OUTPUT_FILE, "r", encoding="utf-8") as handle:
                _combined_content = handle.read()
            return _combined_content

    logging.info("Regenerating combined markdown content from GitHub...")
    try:
        with open(COMBINED_OUTPUT_FILE, "w", encoding="utf-8") as handle:
            fetch_all_markdown_files(combined_file=handle)

        with open(COMBINED_OUTPUT_FILE, "r", encoding="utf-8") as handle:
            _combined_content = handle.read()

        logging.info(f"Combined content generated ({len(_combined_content)} chars)")
    except Exception as exc:
        logging.error(f"Failed to generate combined content: {exc}")
        _combined_content = ""

    return _combined_content
