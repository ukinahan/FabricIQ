import os
import requests
from dotenv import load_dotenv


load_dotenv(".env")


GITHUB_TOKEN = os.getenv("GITHUB_TOKEN")
OWNER = os.getenv("OWNER")
REPO = os.getenv("REPO")
BRANCH = os.getenv("BRANCH")


COMBINED_OUTPUT_FILE = "combined_output.txt"


HEADERS = {
    "Authorization": f"Bearer {GITHUB_TOKEN}",
    "Accept": "application/vnd.github.v3+json"
}


def github_api_get(url):
    r = requests.get(url, headers=HEADERS)
    if r.status_code != 200:
        raise Exception(f"GitHub API error {r.status_code}: {r.text}")
    return r.json()


def markdown_to_text(md_content):
    import re

    text = md_content

    text = re.sub(r"```.*?```", "", text, flags=re.DOTALL)

    text = re.sub(r"`.*?`", "", text)

    text = re.sub(r"\[(.*?)\]\(.*?\)", r"\1", text)

    text = re.sub(r"[#>*_\-]", "", text)

    return text.strip()


def fetch_all_markdown_files(path="", combined_file=None):
    api_url = f"https://api.github.com/repos/{OWNER}/{REPO}/contents/{path}?ref={BRANCH}"
    items = github_api_get(api_url)

    for item in items:
        if item["type"] == "dir":
            fetch_all_markdown_files(item["path"], combined_file)

        elif item["type"] == "file" and item["name"].endswith(".md"):
            print(f"Processing: {item['path']}")
            append_to_combined_file(item, combined_file)


def append_to_combined_file(file_info, combined_file):
    r = requests.get(file_info["download_url"], headers=HEADERS)
    if r.status_code != 200:
        print(f"Failed: {file_info['path']}")
        return

    content = r.text
    text_content = markdown_to_text(content)

    combined_file.write("\n" + "="*80 + "\n")
    combined_file.write(f"FILE: {file_info['path']}\n")
    combined_file.write("="*80 + "\n\n")

    combined_file.write(text_content + "\n")


if __name__ == "__main__":
    with open(COMBINED_OUTPUT_FILE, "w", encoding="utf-8") as f:
        fetch_all_markdown_files(combined_file=f)

    print(f"Done! Combined file saved as {COMBINED_OUTPUT_FILE}")