import os
import sys
import base64
import json
import urllib.request
import urllib.error

TOKEN = os.environ.get("GH_TOKEN", "")
if not TOKEN:
    print("Error: GH_TOKEN not set in environment!", file=sys.stderr)
    sys.exit(1)

OWNER = "Lurz0205"
REPO = "kaiser-shuttle"
BASE_URL = f"https://api.github.com/repos/{OWNER}/{REPO}"

HEADERS = {
    "Authorization": f"token {TOKEN}",
    "Accept": "application/vnd.github.v3+json",
    "User-Agent": "GodotWebPublisher"
}

import time

def api_request(endpoint, data=None, method=None, retries=8):
    url = f"{BASE_URL}/{endpoint}" if not endpoint.startswith("https://") else endpoint
    payload = json.dumps(data).encode("utf-8") if data is not None else None
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, data=payload, headers=HEADERS, method=method)
            with urllib.request.urlopen(req, timeout=40) as resp:
                if resp.status in (200, 201, 202):
                    return json.loads(resp.read().decode("utf-8"))
                return {}
        except urllib.error.HTTPError as e:
            err_body = e.read().decode("utf-8")
            print(f"HTTP Error {e.code} on {url}: {err_body}", file=sys.stderr)
            raise
        except Exception as e:
            if attempt == retries - 1:
                print(f"Failed after {retries} attempts: {e}", file=sys.stderr)
                raise
            time.sleep(2.0 * (attempt + 1))

def get_files_to_commit(root_dir):
    ignore_dirs = {".godot", "build", ".git", "__pycache__", "scratch", "node_modules"}
    ignore_files = {"~KaiserShuttle.DDF", "GameCauLong_1File.exe"}
    ignore_exts = {".tmp", ".exe", ".pck", ".pyc"}
    files = []
    for dirpath, dirnames, filenames in os.walk(root_dir):
        dirnames[:] = [d for d in dirnames if d not in ignore_dirs]
        for f in filenames:
            ext = os.path.splitext(f)[1].lower()
            if ext in ignore_exts or f.startswith("~") or f in ignore_files:
                continue
            full_path = os.path.join(dirpath, f)
            rel_path = os.path.relpath(full_path, root_dir).replace("\\", "/")
            files.append((rel_path, full_path))
    return sorted(files)

import hashlib

def git_blob_sha(data: bytes) -> str:
    header = f"blob {len(data)}\0".encode("ascii")
    return hashlib.sha1(header + data).hexdigest()

def main():
    root_dir = os.path.abspath(".")
    print(f"Scanning files in {root_dir}...", flush=True)
    files = get_files_to_commit(root_dir)
    print(f"Found {len(files)} files in repository.", flush=True)

    print("Fetching parent commit...", flush=True)
    ref_data = api_request("git/ref/heads/main")
    parent_sha = ref_data["object"]["sha"]
    print(f"Parent commit SHA: {parent_sha}", flush=True)

    parent_commit = api_request(f"git/commits/{parent_sha}")
    base_tree_sha = parent_commit["tree"]["sha"]
    print(f"Base tree SHA: {base_tree_sha}", flush=True)

    print("Fetching remote tree mapping...", flush=True)
    remote_tree_data = api_request(f"git/trees/{base_tree_sha}?recursive=1")
    remote_shas = {entry["path"]: entry["sha"] for entry in remote_tree_data.get("tree", []) if entry.get("type") == "blob"}

    tree_entries = []
    changed_count = 0
    for i, (rel_path, full_path) in enumerate(files):
        with open(full_path, "rb") as fp:
            data = fp.read()
        local_sha = git_blob_sha(data)
        
        # Check if already present on remote with exact same SHA
        if rel_path in remote_shas and remote_shas[rel_path] == local_sha:
            continue
            
        print(f"Uploading modified file [{rel_path}]...", flush=True)
        content_b64 = base64.b64encode(data).decode("ascii")
        blob_res = api_request("git/blobs", {"content": content_b64, "encoding": "base64"})
        sha = blob_res["sha"]
        tree_entries.append({
            "path": rel_path,
            "mode": "100644",
            "type": "blob",
            "sha": sha
        })
        changed_count += 1
        time.sleep(0.1)

    if not tree_entries:
        print("No files modified! Everything is already up-to-date.", flush=True)
        return

    print(f"Creating git tree on top of base_tree ({changed_count} changed files)...", flush=True)
    tree_res = api_request("git/trees", {"base_tree": base_tree_sha, "tree": tree_entries})
    tree_sha = tree_res["sha"]
    print(f"Tree created: {tree_sha}", flush=True)

    msg = sys.argv[1] if len(sys.argv) > 1 else "Fix PvP controls: 100% independent input, mirrored left-side view for both players, lobby ready button with 3s countdown"
    print("Creating git commit...", flush=True)
    commit_res = api_request("git/commits", {
        "message": msg,
        "tree": tree_sha,
        "parents": [parent_sha]
    })
    commit_sha = commit_res["sha"]
    print(f"Commit created: {commit_sha}", flush=True)

    print("Updating refs/heads/main...", flush=True)
    api_request("git/refs/heads/main", {"sha": commit_sha, "force": True}, method="PATCH")
    print("Ref refs/heads/main updated successfully!", flush=True)

    print("\n[SUCCESS] Project pushed to GitHub repo: https://github.com/Lurz0205/kaiser-shuttle", flush=True)
    print("GitHub Pages Web URL: https://lurz0205.github.io/kaiser-shuttle/", flush=True)

if __name__ == "__main__":
    main()
