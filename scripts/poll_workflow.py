import urllib.request
import json
import time
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import publish_github as pg

def poll():
    url = "https://api.github.com/repos/Lurz0205/kaiser-shuttle/actions/runs"
    for attempt in range(60):
        try:
            req = urllib.request.Request(url, headers=pg.HEADERS)
            with urllib.request.urlopen(req, timeout=20) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            runs = data.get("workflow_runs", [])
            if runs:
                latest = runs[0]
                status = latest["status"]
                conclusion = latest.get("conclusion")
                sha = latest["head_sha"][:7]
                print(f"[{attempt+1}] Run {latest['id']} ({sha}): status={status}, conclusion={conclusion}", flush=True)
                if status == "completed":
                    if conclusion == "success":
                        print("Workflow completed with SUCCESS!", flush=True)
                        sys.exit(0)
                    else:
                        print(f"Workflow finished with {conclusion}", flush=True)
                        sys.exit(1)
        except Exception as e:
            print(f"Poll warning: {e}", flush=True)
        time.sleep(10)
    print("Timeout waiting for workflow", flush=True)
    sys.exit(2)

if __name__ == "__main__":
    poll()
