#!/usr/bin/env python3
"""Fetch the small certificate index from the last successful push to main for lean.yml.

The cache restore action can select a branch-local entry. Neither its contents nor its
key authenticate the module index. Use GitHub's artifact digest for a successful run of
this repository's workflow. A missing or unverifiable index means a clean compilation.
"""
import hashlib
import io
import json
import os
import re
import sys
import urllib.error
import urllib.request
import zipfile
from pathlib import Path


LIMIT = 4 * 1024 * 1024


class DownloadRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not newurl.startswith("https://"):
            raise ValueError("insecure artifact redirect")
        redirected = super().redirect_request(req, fp, code, msg, headers, newurl)
        if redirected is not None:
            redirected.remove_header("Authorization")
        return redirected


def open_download(url):
    request = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json",
                                                  "User-Agent": "openpremise-lean-gate"})
    request.add_unredirected_header("Authorization", "Bearer " + os.environ["GH_TOKEN"])
    return urllib.request.build_opener(DownloadRedirect()).open(request, timeout=12)


def fetch(url):
    with open_download(url) as response:
        raw = response.read(LIMIT + 1)
    if len(raw) > LIMIT:
        raise ValueError("artifact response exceeds the bound")
    return raw


def main_artifact(repo, workflow, name, limit, read=fetch):
    if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repo):
        raise ValueError("invalid repository")
    api = "https://api.github.com/repos/" + repo + "/actions"
    runs = json.loads(read(api + f"/workflows/{workflow}/runs?branch=main&event=push&status=success&per_page=1"))
    for run in runs["workflow_runs"]:
        if (run["path"] != f".github/workflows/{workflow}" or run["event"] != "push" or
                run["head_branch"] != "main" or run["conclusion"] != "success" or run["status"] != "completed" or
                run["head_repository"]["full_name"] != repo or run["repository"]["full_name"] != repo):
            continue
        response = json.loads(read(api + "/runs/%d/artifacts?name=%s" % (int(run["id"]), name)))
        artifacts = [a for a in response["artifacts"] if a["name"] == name and not a["expired"]]
        if len(artifacts) != 1:
            continue
        artifact = artifacts[0]
        if not 0 < artifact["size_in_bytes"] <= limit:
            continue
        return api + "/artifacts/%d/zip" % int(artifact["id"]), artifact["digest"]
    return None


def index_from_main(repo, read=fetch):
    result = main_artifact(repo, "lean.yml", "lean-module-index", LIMIT, read)
    if result is not None:
        url, expected = result
        blob = read(url)
        if expected != "sha256:" + hashlib.sha256(blob).hexdigest():
            raise ValueError("archive differs from GitHub's artifact digest")
        with zipfile.ZipFile(io.BytesIO(blob)) as archive:
            entries = archive.infolist()
            if len(entries) != 1 or entries[0].filename != "module-index.json" or entries[0].file_size > LIMIT:
                raise ValueError("unexpected contents in index archive")
            raw = archive.read(entries[0])
        index = json.loads(raw)
        if not isinstance(index, dict) or not all(isinstance(v, str) and re.fullmatch(r"[0-9a-f]{64}", k)
                                                 and re.fullmatch(r"[0-9a-f]{64}", v) for k, v in index.items()):
            raise ValueError("invalid module index")
        return raw
    return None


def main():
    path = Path(sys.argv[1])
    # Exclusive creation under the fresh runner temp. No old index is consumed on a miss.
    try:
        raw = index_from_main(os.environ["GITHUB_REPOSITORY"])
    except (OSError, ValueError, KeyError, TypeError, zipfile.BadZipFile, RuntimeError) as exc:
        print("Lean module cache unavailable (%s), compiling from source" % type(exc).__name__, file=sys.stderr)
        return
    if raw is not None:
        with path.open("xb") as stream:
            stream.write(raw)
        print(hashlib.sha256(raw).hexdigest())


if __name__ == "__main__":
    main()
