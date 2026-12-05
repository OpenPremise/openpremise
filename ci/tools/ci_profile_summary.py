"""Report the service's completed job and step clocks, with optional spec group measurements."""
import argparse
import datetime
import hashlib
import io
import json
import math
import os
from pathlib import Path
import sys
import urllib.parse
import urllib.request
import zipfile


LIMIT = 300
MAX_BYTES = 1024 * 1024


def seconds(start, finish):
    if start is None or finish is None:
        return None
    def stamp(value):
        return datetime.datetime.fromisoformat(value.replace("Z", "+00:00"))
    value = (stamp(finish) - stamp(start)).total_seconds()
    if value < 0:
        raise ValueError("negative duration")
    return value


def report(job, attempt, groups, limit=LIMIT):
    elapsed = seconds(job["started_at"], job["completed_at"])
    if elapsed is None and job["conclusion"] == "success":
        raise ValueError("successful job has no clock")
    steps = [{"name": s["name"], "result": s["conclusion"],
              "seconds": seconds(s.get("started_at"), s.get("completed_at"))} for s in job.get("steps", [])]
    return {"job": job["name"], "id": job["id"], "attempt": attempt,
            "conclusion": job["conclusion"], "wall_seconds": elapsed, "steps": steps,
            "group_seconds": groups, "over_five_minutes": elapsed is not None and elapsed > limit}


def write_report(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    lines = [json.dumps(k) + ": " + json.dumps(v, allow_nan=False) for k, v in data.items()]
    path.write_text("{\n" + ",\n".join(lines) + "\n}\n", encoding="utf-8")


class Redirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if urllib.parse.urlsplit(newurl).scheme != "https":
            raise ValueError("insecure artifact redirect")
        redirected = super().redirect_request(req, fp, code, msg, headers, newurl)
        if redirected:
            redirected.remove_header("Authorization")
        return redirected


def request(path):
    repo = os.environ["GITHUB_REPOSITORY"]
    url = "https://api.github.com/repos/" + repo + "/actions/" + path
    req = urllib.request.Request(url, headers={"Authorization": "Bearer " + os.environ["GH_TOKEN"],
                                              "Accept": "application/vnd.github+json"})
    with urllib.request.build_opener(Redirect).open(req, timeout=30) as response:
        data = response.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES:
        raise ValueError("response exceeds size limit")
    return data


def pages(path, field):
    items = []
    for page in range(1, 101):
        result = json.loads(request(path + f"?per_page=100&page={page}"))
        items.extend(result[field])
        if len(items) == result["total_count"]:
            return items
        if len(result[field]) < 100:
            break
    raise ValueError("incomplete listing")


def group_seconds(artifact):
    if artifact["expired"] or artifact["size_in_bytes"] > MAX_BYTES:
        raise ValueError("unavailable group measurements")
    blob = request(f"artifacts/{int(artifact['id'])}/zip")
    if artifact["digest"] != "sha256:" + hashlib.sha256(blob).hexdigest():
        raise ValueError("group archive digest differs")
    with zipfile.ZipFile(io.BytesIO(blob)) as archive:
        members = archive.infolist()
        if (len(members) != 1 or members[0].filename != "spec-group-timings.json"
                or members[0].file_size > MAX_BYTES):
            raise ValueError("unexpected group archive")
        data = json.loads(archive.read(members[0]))
    if not isinstance(data, dict) or not all(type(v) in (float, int) and math.isfinite(v) and v >= 0
                                              for v in data.values()):
        raise ValueError("invalid group clocks")
    return data


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--run", required=True, type=int)
    ap.add_argument("--attempt", required=True, type=int)
    ap.add_argument("--out", required=True, type=Path)
    ap.add_argument("--limit", default=LIMIT, type=int)
    args = ap.parse_args()
    run = f"runs/{args.run}"
    jobs = pages(f"{run}/attempts/{args.attempt}/jobs", "jobs")
    if not jobs:
        raise ValueError("no jobs in the completed run attempt")
    artifacts = {}
    wanted = {f"spec-group-timings-{job['name']}-{args.attempt}" for job in jobs
              if job["name"] in ("spec-rows", "spec-lean-rows")}
    if wanted:
        for item in pages(run + "/artifacts", "artifacts"):
            if item["name"] not in wanted:
                continue
            if item["name"] in artifacts:
                raise ValueError("duplicate artifact name")
            artifacts[item["name"]] = item
    slow = []
    for job in jobs:
        item = artifacts.get(f"spec-group-timings-{job['name']}-{args.attempt}")
        groups = group_seconds(item) if item else None
        if item is None and job["name"] in ("spec-rows", "spec-lean-rows") and job["conclusion"] == "success":
            print(f"No group clocks recorded for {job['name']} on this attempt", file=sys.stderr)
        data = report(job, args.attempt, groups, limit=args.limit)
        write_report(args.out / str(int(job["id"])) / "ci-timing.json", data)
        if data["over_five_minutes"]:
            slow.append(job["name"])
    if slow:
        print("Jobs over five minutes:", ", ".join(slow), file=sys.stderr)
    return int(bool(slow))


if __name__ == "__main__":
    sys.exit(main())
