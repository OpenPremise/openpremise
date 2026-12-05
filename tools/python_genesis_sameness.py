"""Compare the exact library source slices used by a Python identity premise.

Run with FAMILY BASE_ARCHIVE CANDIDATE_ARCHIVE... . Each result records the byte
digests, locations and equality of the cited clauses. Exit one on a difference.
No package from an archive is installed or imported.
"""
import argparse
import ast
import hashlib
import json
import tarfile
from pathlib import Path

# A missing selector takes the entire definition, including its decorators.
# A string selector identifies a unique direct statement by its first source line.
SLICES = {
    "cpython": {
        "Lib/socketserver.py": {
            "BaseServer.__init__": None, "BaseServer.serve_forever": None,
            "BaseServer._handle_request_noblock": None, "BaseServer.verify_request": None,
            "BaseServer.process_request": None, "BaseServer.finish_request": None,
            "BaseRequestHandler.__init__": None,
        },
        "Lib/http/server.py": {
            "HTTPServer.server_bind": None, "BaseHTTPRequestHandler.handle": None,
            "BaseHTTPRequestHandler.handle_one_request": None,
        },
        "Lib/wsgiref/simple_server.py": {
            "make_server": None, "WSGIServer.set_app": None, "WSGIServer.get_app": None,
            "WSGIRequestHandler.handle": None, "WSGIServer.setup_environ": None,
            "WSGIRequestHandler.get_environ": ["env = self.server.base_environ.copy()", "for k, v in self.headers.items():"],
        },
        "Lib/wsgiref/handlers.py": {
            "BaseHandler.run": None, "BaseHandler.setup_environ": None,
            "SimpleHandler.add_cgi_vars": None,
            "BaseHandler": ["os_environ= read_environ()"],
            "BaseHandler.start_response": ["self.status = status", "self.headers = self.headers_class(headers)"],
        },
    },
    "fastapi": {
        "fastapi/params.py": {"Depends": None, "Security": None},
        "fastapi/dependencies/utils.py": {"get_parameterless_sub_dependant": None},
    },
    "starlette": {"starlette/routing.py": {"Route.handle": None, "Route.matches": None}},
}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def spans(data, names):
    lines = data.splitlines(keepends=True)
    module = ast.parse(data)
    result = {}
    for name, selectors in names.items():
        node = module
        for part in name.split("."):
            node, = [n for n in node.body if getattr(n, "name", None) == part]
        chunks = [(name, node)] if selectors is None else []
        for selector in selectors or []:
            stmt, = [n for n in node.body if lines[n.lineno - 1].strip().decode() == selector]
            chunks.append((name + "/" + selector, stmt))
        for label, chunk in chunks:
            start = min([chunk.lineno] + [d.lineno for d in getattr(chunk, "decorator_list", [])])
            end = chunk.end_lineno
            result[label] = {"lines": [start, end], "sha256": digest(b"".join(lines[start - 1:end]))}
    return result


def archive_record(family, archive):
    wanted = SLICES[family]
    prefix = archive.name
    for suffix in (".tar.gz", ".tar.xz"):
        if prefix.endswith(suffix):
            prefix = prefix[:-len(suffix)]
            break
    else:
        raise ValueError("expected a source archive")
    found = {}
    with tarfile.open(archive, "r|*") as stream:
        for item in stream:
            rel = item.name.removeprefix(prefix + "/")
            if rel not in wanted:
                continue
            if rel in found or not item.isfile() or item.size > 4 * 1024 * 1024:
                raise ValueError("duplicate, nonregular or oversized source member " + rel)
            data = stream.extractfile(item).read()
            found[rel] = {"member_sha256": digest(data), "spans": spans(data, wanted[rel])}
    if set(found) != set(wanted):
        raise ValueError("source archive lacks a required module")
    with archive.open("rb") as stream:
        full = hashlib.file_digest(stream, "sha256").hexdigest()
    return {"archive": archive.name, "sha256": full, "members": found}


def compare(left, right):
    return [path + " " + name for path, member in left["members"].items()
            for name, span in member["spans"].items()
            if span["sha256"] != right["members"][path]["spans"][name]["sha256"]]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("family", choices=SLICES)
    parser.add_argument("archives", type=Path, nargs="+")
    args = parser.parse_args()
    base, *others = [archive_record(args.family, path) for path in args.archives]
    rows = [{"source": item, "different": compare(base, item)} for item in others]
    print(json.dumps({"base": base, "comparisons": rows}, sort_keys=True, indent=1))
    return int(any(row["different"] for row in rows))


if __name__ == "__main__":
    raise SystemExit(main())
