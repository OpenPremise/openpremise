#!/usr/bin/env python3
"""Run the public wording inventory and diff test rows from ROWS.json.

Also implements an independent six-class tripwire over a pinned repository commit
(row_21_tripwire_pinned_tree). The tripwire imports nothing from public_wording.py
and copies none of its functions. It classifies tracked paths from its own stated
exclusion rule, flags any exclusion or class disagreement as a finding, and counts
public strings per file across all six classes by independent methods:

  1. Documents: non-blank line count for Markdown, plain text, LICENSE/NOTICE, and
     direct suite README files (ci/spec/<suite>/README.md,
     ci/spec-*/<suite>/README.md), and count of non-blank top-level entry "why"
     strings in direct suite REPLACED.json tables (ci/spec/<suite>/REPLACED.json,
     ci/spec-*/<suite>/REPLACED.json); planted nested REPLACED.json fixtures stay
     excluded and any blank why in a direct suite table is a finding. Exact
     equality required.
  2. Expected outputs: recursive count of non-empty JSON string values for expected
     JSON files (0 strings = 0 lines), or non-blank line count for non-JSON expected
     files. Exact equality required.
  3. Served data: recursive count of non-empty JSON string values in served JSON
     tables. Exact equality required.
  4. Python: stdlib `tokenize.generate_tokens` count of non-empty non-byte string
     and f-string literal tokens, bounded below by raw minus stated allowances for
     adjacent implied string joins and module/class/function docstring statements;
     every file where an allowance is used is printed, and any file whose lower
     bound falls below the tool's count (min < tool) is printed as SLACK with its
     reason.
  5. Rust: regex scan over comment-stripped source counting non-empty normal and
     raw string literals, bounded below by raw minus stated allowance for literals
     inside #[cfg(test)] / #![cfg(test)] spans; every file where an allowance is
     used is printed, and any file with min < tool is printed as SLACK.
  6. Workflows: line-and-flow scalar counter over .github/workflows/*.yml/*.yaml
     files (block scalars, mapping values, sequence items, flow collections).
     Exact equality required.
"""
from __future__ import annotations

import argparse
import ast
from collections import Counter
import hashlib
import io
import json
import os
import posixpath
import re
import stat
import subprocess
import sys
import tempfile
import tokenize
from pathlib import Path


HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parent.parent.parent
TOOL_PATH = REPO_ROOT / "ci" / "tools" / "public_wording.py"
ROWS_PATH = HERE / "ROWS.json"


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def escape_field(text: str) -> str:
    out: list[str] = []
    for ch in text:
        if ch == "\\":
            out.append("\\\\")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif ord(ch) < 0x20 or ord(ch) == 0x7F:
            out.append(f"\\x{ord(ch):02x}")
        elif 0xD800 <= ord(ch) <= 0xDFFF:
            out.append(f"\\u{ord(ch):04x}")
        else:
            out.append(ch)
    return "".join(out)


def git_run(repo: Path, args: list[str], env: dict[str, str] | None = None) -> str:
    proc = subprocess.run(
        ["git", "--no-replace-objects", "-C", str(repo), *args],
        capture_output=True,
        text=True,
        env=env,
        check=True,
    )
    return proc.stdout.strip()


def git_ls_tree_entries(repo: Path, commit: str) -> list[tuple[str, str, str]]:
    raw = subprocess.check_output(
        ["git", "--no-replace-objects", "-C", str(repo), "ls-tree", "-r", "-z", commit]
    )
    out: list[tuple[str, str, str]] = []
    for chunk in raw.split(b"\x00"):
        if not chunk:
            continue
        meta, path_b = chunk.split(b"\t", 1)
        parts = meta.decode("ascii").split(" ")
        out.append((path_b.decode("utf-8", errors="surrogateescape"), parts[0], parts[2]))
    out.sort(key=lambda item: item[0])
    return out


def git_read_blobs(repo: Path, blob_ids: list[str]) -> dict[str, bytes]:
    uniq = sorted(set(blob_ids))
    if not uniq:
        return {}
    proc = subprocess.Popen(
        ["git", "--no-replace-objects", "-C", str(repo), "cat-file", "--batch"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
    )
    data, _ = proc.communicate(("\n".join(uniq) + "\n").encode("ascii"))
    if proc.returncode != 0:
        raise RuntimeError("git cat-file --batch failed")
    res: dict[str, bytes] = {}
    pos = 0
    for _ in uniq:
        nl = data.index(b"\n", pos)
        parts = data[pos:nl].decode("ascii").split()
        sha, size = parts[0], int(parts[2])
        pos = nl + 1
        res[sha] = data[pos : pos + size]
        pos += size + 1
    return res


def build_planted_repo(tmp: Path, commits: list[dict]) -> list[str]:
    repo = tmp / "store"
    repo.mkdir(parents=True, exist_ok=True)
    base_env = {
        "PATH": os.environ.get("PATH", "/usr/bin:/bin"),
        "GIT_CONFIG_NOSYSTEM": "1",
        "GIT_CONFIG_GLOBAL": "/dev/null",
        "GIT_AUTHOR_NAME": "Example Author",
        "GIT_AUTHOR_EMAIL": "author@example.com",
        "GIT_COMMITTER_NAME": "Example Author",
        "GIT_COMMITTER_EMAIL": "author@example.com",
        "GIT_AUTHOR_DATE": "2026-01-01T00:00:00Z",
        "GIT_COMMITTER_DATE": "2026-01-01T00:00:00Z",
    }
    git_run(repo, ["init", "-q"], env=base_env)
    shas = []
    for idx, cspec in enumerate(commits):
        for child in list(repo.iterdir()):
            if child.name == ".git":
                continue
            if child.is_symlink() or not child.is_dir():
                child.unlink()
            else:
                for root_dir, dirs, files in os.walk(child, topdown=False):
                    for fn in files:
                        os.unlink(os.path.join(root_dir, fn))
                    for dn in dirs:
                        p = os.path.join(root_dir, dn)
                        if os.path.islink(p):
                            os.unlink(p)
                        else:
                            os.rmdir(p)
                child.rmdir()
        for rel_path, content in sorted(cspec["files"].items()):
            dest = repo / rel_path
            dest.parent.mkdir(parents=True, exist_ok=True)
            if isinstance(content, dict) and "hex" in content:
                dest.write_bytes(bytes.fromhex(content["hex"]))
            elif isinstance(content, dict) and "symlink" in content:
                os.symlink(content["symlink"], dest)
            else:
                dest.write_bytes(content.encode("utf-8"))
        env = dict(base_env)
        ts = f"2026-01-01T00:0{idx}:00Z"
        env["GIT_AUTHOR_DATE"] = ts
        env["GIT_COMMITTER_DATE"] = ts
        git_run(repo, ["add", "-A"], env=env)
        git_run(repo, ["commit", "-q", "-m", cspec["message"]], env=env)
        shas.append(git_run(repo, ["rev-parse", "HEAD"], env=env))
    return shas


def run_tool(args: list[str], tool_path: Path | None = None) -> subprocess.CompletedProcess[bytes]:
    target = tool_path or TOOL_PATH
    return subprocess.run(
        [sys.executable, "-I", "-B", str(target), *args],
        capture_output=True,
    )


def collect_py_ast_literals(src_text: str) -> Counter[tuple[int, str]]:
    """Every non-empty str constant in the Python AST outside docstrings."""
    tree = ast.parse(src_text)
    doc_ids: set[int] = set()
    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
            if (
                node.body
                and isinstance(node.body[0], ast.Expr)
                and isinstance(node.body[0].value, ast.Constant)
                and isinstance(node.body[0].value.value, str)
            ):
                doc_ids.add(id(node.body[0].value))
    out: Counter[tuple[int, str]] = Counter()
    for node in ast.walk(tree):
        if isinstance(node, ast.Constant) and isinstance(node.value, str):
            if id(node) in doc_ids or node.value == "":
                continue
            out[(node.lineno, escape_field(node.value))] += 1
    return out


# ---------------------------------------------------------------------------
# Independent six-class tripwire (no imports or functions shared with tool)
# ---------------------------------------------------------------------------
_TW_BINARY_EXTS = frozenset({
    ".a", ".bin", ".bz2", ".class", ".dll", ".dylib", ".exe", ".gif", ".gz",
    ".ico", ".jar", ".jpeg", ".jpg", ".o", ".otf", ".pdf", ".png", ".pyc",
    ".pyo", ".so", ".tar", ".ttf", ".wasm", ".webp", ".whl", ".woff", ".woff2",
    ".xz", ".zip",
})
_TW_SERVED_VOCAB = frozenset({
    "K1-REFUSALS.json", "REASONS.json", "STATUS.json", "WORDS.json",
})
_TW_RESTRICTED_SUBSTRS = (
    "heldout",
    ".env",
    "operator-" + "inbox",
    "private/" + "dossier",
    "/etc/" + "assure",
)
_TW_RESTRICTED_ETC_REL = "etc/" + "assure"
_TW_RESTRICTED_STEMS = frozenset({"auth", "credentials"})

_TW_CFG_TEST_MOD_RE = re.compile(
    r"#\[cfg\(test\)\]\s*(?:#\[[^\]]*\]\s*)*mod\s+([A-Za-z_][A-Za-z0-9_]*)\s*;"
)
_TW_RUST_SCAN_RE = re.compile(
    r"//[^\n]*"
    r"|/\*"
    r"|(?P<raw>(?:b|c)?r(?P<h>#*)\"(?P<rbody>[\s\S]*?)\"(?P=h))"
    r"|(?P<norm>(?:b|c)?\"(?P<nbody>(?:\\[\s\S]|[^\"\\])*)\")"
    r"|b?'(?:\\(?:x[0-9A-Fa-f]{2}|u\{[0-9A-Fa-f_]+\}|.)|[^'\\\n])'"
    r"|#!?\[cfg\(test\)\]"
    r"|[{}()\[\];]"
)
_TW_YAML_BLOCK_RE = re.compile(r"^[|>](?:[+-]?[1-9]?|[1-9]?[+-]?)(?:\s+#.*)?$")
_TW_YAML_ANCHOR_ONLY_RE = re.compile(r"^&[A-Za-z0-9_-]+(?:\s+#.*)?$")
_TW_YAML_ANCHOR_LEAD_RE = re.compile(r"^&[A-Za-z0-9_-]+\s+")
_TW_YAML_MAP_RE = re.compile(
    r"^(?:[A-Za-z0-9_.-]+|\"(?:\\.|[^\"\\])*\"|'(?:''|[^'])*')\s*:(?:\s+(.*)|\s*)$"
)


def _tw_is_never_read(path: str) -> bool:
    low = path.lower()
    if any(tok in low for tok in _TW_RESTRICTED_SUBSTRS) or low.startswith(_TW_RESTRICTED_ETC_REL):
        return True
    segs = low.split("/")
    if any(seg in _TW_RESTRICTED_STEMS for seg in segs):
        return True
    bn = segs[-1]
    return bn.split(".", 1)[0] in _TW_RESTRICTED_STEMS or posixpath.splitext(bn)[0] in _TW_RESTRICTED_STEMS


def _tw_classify_path(path: str, mode: str) -> str:
    """Independent path classification rule for the tripwire."""
    if _tw_is_never_read(path):
        return "NEVER_READ"
    if stat.S_ISLNK(int(mode, 8)):
        return "SYMLINK"
    if mode == "160000":
        return "GITLINK"

    bn = posixpath.basename(path)
    bn_low = bn.lower()
    _, ext = posixpath.splitext(bn_low)
    if ext in _TW_BINARY_EXTS:
        return "EXCLUDED"

    segs = path.split("/")
    segs_low = [s.lower() for s in segs]

    # Expected outputs take priority before input exclusions and served names
    # (for non-program extensions matching the tool's expected classification).
    if ext not in (".py", ".rs", ".yml", ".yaml") and (bn_low.startswith("expected") or "expected" in segs_low):
        return "EXPECTED"

    # Fixture input exclusions.
    if "inputs" in segs_low or "input" in segs_low or "fixtures" in segs_low:
        return "EXCLUDED"
    if path.startswith("ci/tools/public_wording/fixtures/"):
        return "EXCLUDED"

    # Under ci/spec/ and ci/spec-*/, take only direct suite READMEs and direct suite REPLACED.json tables.
    if path.startswith("ci/spec/") or path.startswith("ci/spec-"):
        if len(segs) == 4 and segs[3] in ("README.md", "REPLACED.json"):
            return "DOCUMENT"
        return "EXCLUDED"

    # Under kernel/cases/, take only Markdown docs and non-app Python generators.
    if path.startswith("kernel/cases/"):
        if ext == ".md":
            return "DOCUMENT"
        if ext == ".py" and "apps" not in segs_low:
            return "PYTHON"
        return "EXCLUDED"

    if path.startswith(".github/workflows/") and ext in (".yml", ".yaml"):
        return "WORKFLOW"
    if ext == ".py":
        return "PYTHON"
    if ext == ".rs":
        return "RUST"
    if ext in (".md", ".txt") or bn in ("LICENSE", "NOTICE") or bn.startswith(("LICENSE.", "NOTICE.")):
        return "DOCUMENT"
    if ext == ".json":
        if (
            bn == "CLAIMS-TABLE.json"
            or path == "premises/PREMISES.json"
            or path == "premises/SHARED-LIMITS.json"
            or path.startswith("premises/footings/")
            or path.startswith("kernel/lists/")
            or "KINDS" in bn.upper()
            or bn in _TW_SERVED_VOCAB
        ):
            return "SERVED"
    return "EXCLUDED"


def _tw_count_json_strings(obj: object) -> int:
    if isinstance(obj, str):
        return 1 if obj != "" else 0
    if isinstance(obj, dict):
        return sum(_tw_count_json_strings(v) for v in obj.values())
    if isinstance(obj, list):
        return sum(_tw_count_json_strings(v) for v in obj)
    return 0


def _tw_count_python(text: str) -> tuple[int, int, int]:
    """Count non-empty non-byte Python string tokens via tokenize, returning (raw, joins, docstrings)."""
    raw_strings = 0
    join_allowance = 0
    doc_allowance = 0
    toks = list(tokenize.generate_tokens(io.StringIO(text).readline))
    at_doc_pos = True
    saw_def_or_class = False
    after_def_colon = False
    await_body_indent = False
    paren_depth = 0
    prev_was_str = False
    prev_str_is_bytes = False
    prev_was_fmid = False
    prev_ended_fstr = False

    for idx, tok in enumerate(toks):
        tt, ts = tok.type, tok.string
        if tt in (tokenize.NL, tokenize.COMMENT, tokenize.ENCODING):
            continue
        if tt == tokenize.FSTRING_START:
            if prev_was_str and not prev_str_is_bytes:
                prev_ended_fstr = True
            prev_was_fmid = False
            at_doc_pos = False
            after_def_colon = False
            continue
        if tt == tokenize.FSTRING_MIDDLE:
            if ts != "":
                raw_strings += 1
                if prev_was_fmid or prev_ended_fstr:
                    join_allowance += 1
            prev_was_fmid = ts != ""
            prev_ended_fstr = False
            prev_was_str = False
            at_doc_pos = False
            after_def_colon = False
            continue
        if tt == tokenize.FSTRING_END:
            prev_was_str = prev_was_fmid
            prev_str_is_bytes = False
            prev_ended_fstr = prev_was_fmid
            prev_was_fmid = False
            at_doc_pos = False
            after_def_colon = False
            continue
        prev_was_fmid = False
        if tt == tokenize.STRING:
            m = re.match(r'^([a-zA-Z]*)("""|\'\'\'|"|\')', ts)
            prefix = m.group(1).lower() if m else ""
            q = m.group(2) if m else '"'
            is_bytes = "b" in prefix
            body = ts[len(prefix) + len(q) : -len(q)]
            is_empty = body == ""
            if is_bytes:
                prev_was_str = True
                prev_str_is_bytes = True
                prev_ended_fstr = False
                at_doc_pos = False
                after_def_colon = False
                continue
            if prev_was_str and not prev_str_is_bytes:
                if not is_empty:
                    raw_strings += 1
                    join_allowance += 1
                prev_ended_fstr = False
                continue
            if not is_empty:
                raw_strings += 1
                if at_doc_pos or after_def_colon:
                    k = idx + 1
                    while k < len(toks) and toks[k].type in (tokenize.STRING, tokenize.NL, tokenize.COMMENT):
                        k += 1
                    if k < len(toks) and toks[k].type in (tokenize.NEWLINE, tokenize.ENDMARKER, tokenize.DEDENT):
                        doc_allowance += 1
            prev_was_str = not is_empty
            prev_str_is_bytes = False
            prev_ended_fstr = False
            at_doc_pos = False
            after_def_colon = False
            continue
        prev_was_str = False
        prev_str_is_bytes = False
        prev_ended_fstr = False
        if tt == tokenize.NEWLINE:
            await_body_indent = after_def_colon
            after_def_colon = False
            saw_def_or_class = False
            at_doc_pos = False
        elif tt == tokenize.INDENT:
            at_doc_pos = await_body_indent
            await_body_indent = False
            after_def_colon = False
        elif tt == tokenize.DEDENT:
            at_doc_pos = False
            await_body_indent = False
            after_def_colon = False
        else:
            at_doc_pos = False
            if tt == tokenize.OP:
                if ts in "([{":
                    paren_depth += 1
                    after_def_colon = False
                elif ts in ")]}":
                    paren_depth = max(0, paren_depth - 1)
                    after_def_colon = False
                elif ts == ":" and paren_depth == 0 and saw_def_or_class:
                    after_def_colon = True
                    saw_def_or_class = False
                else:
                    after_def_colon = False
            elif tt == tokenize.NAME and ts in ("def", "class") and paren_depth == 0:
                saw_def_or_class = True
                after_def_colon = False
            else:
                after_def_colon = False
    return raw_strings, join_allowance, doc_allowance


def _tw_strip_rust_comments_and_strings(text: str) -> str:
    """Replace Rust comments and string literals with spaces before scanning external test mod declarations."""
    out: list[str] = []
    n = len(text)
    pos = 0
    while pos < n:
        m = _TW_RUST_SCAN_RE.search(text, pos)
        if not m:
            out.append(text[pos:])
            break
        out.append(text[pos : m.start()])
        tok = m.group(0)
        pos = m.end()
        if tok.startswith("//"):
            out.append(" ")
        elif tok == "/*":
            depth = 1
            while pos < n and depth > 0:
                if text[pos : pos + 2] == "/*":
                    depth += 1
                    pos += 2
                elif text[pos : pos + 2] == "*/":
                    depth -= 1
                    pos += 2
                else:
                    pos += 1
            out.append(" ")
        elif m.group("raw") is not None or m.group("norm") is not None:
            out.append(" ")
        else:
            out.append(tok)
    return "".join(out)


def _tw_count_rust(text: str) -> tuple[int, int]:
    """Scan Rust source independently for non-empty string literals and #[cfg(test)] span allowance."""
    raw_count = 0
    test_span_allowance = 0
    n = len(text)
    pos = 0
    pending_cfg = False
    pending_nesting = 0
    skip_depth = 0
    brace_counts: list[int] = []
    file_total = 0

    while pos < n:
        m = _TW_RUST_SCAN_RE.search(text, pos)
        if not m:
            break
        tok = m.group(0)
        pos = m.end()
        if tok.startswith("//"):
            continue
        if tok == "/*":
            depth = 1
            while pos < n and depth > 0:
                if text[pos : pos + 2] == "/*":
                    depth += 1
                    pos += 2
                elif text[pos : pos + 2] == "*/":
                    depth -= 1
                    pos += 2
                else:
                    pos += 1
            continue
        if tok == "#[cfg(test)]":
            if skip_depth == 0:
                pending_cfg = True
                pending_nesting = 0
            continue
        if tok == "#![cfg(test)]":
            if skip_depth == 0:
                if not brace_counts:
                    test_span_allowance += file_total
                    skip_depth = 1_000_000
                else:
                    test_span_allowance += brace_counts.pop()
                    skip_depth = 1
            continue
        if tok in "([":
            if pending_cfg and skip_depth == 0:
                pending_nesting += 1
            continue
        if tok in ")]":
            if pending_cfg and skip_depth == 0 and pending_nesting > 0:
                pending_nesting -= 1
            continue
        if tok == "{":
            if skip_depth > 0:
                skip_depth += 1
            elif pending_cfg and pending_nesting == 0:
                pending_cfg = False
                skip_depth = 1
            elif pending_cfg:
                pending_nesting += 1
            else:
                brace_counts.append(0)
            continue
        if tok == "}":
            if skip_depth > 0:
                skip_depth -= 1
            elif pending_cfg and pending_nesting > 0:
                pending_nesting -= 1
            elif brace_counts:
                cnt = brace_counts.pop()
                if brace_counts:
                    brace_counts[-1] += cnt
            continue
        if tok == ";":
            if pending_cfg and skip_depth == 0 and pending_nesting == 0:
                pending_cfg = False
            continue
        if m.group("raw") is not None:
            if m.group("rbody") != "":
                raw_count += 1
                if skip_depth > 0 or pending_cfg:
                    test_span_allowance += 1
                else:
                    file_total += 1
                    if brace_counts:
                        brace_counts[-1] += 1
        elif m.group("norm") is not None:
            if m.group("nbody") != "":
                raw_count += 1
                if skip_depth > 0 or pending_cfg:
                    test_span_allowance += 1
                else:
                    file_total += 1
                    if brace_counts:
                        brace_counts[-1] += 1
    return raw_count, test_span_allowance


def _tw_flow_depth_delta(fragment: str) -> int:
    delta = 0
    in_q: str | None = None
    i = 0
    n = len(fragment)
    while i < n:
        ch = fragment[i]
        if in_q is not None:
            if in_q == '"' and ch == "\\":
                i += 2
                continue
            if ch == in_q:
                in_q = None
        else:
            if ch in ("'", '"') and (i == 0 or fragment[i - 1] in " \t,:[{"):
                in_q = ch
            elif ch == "#" and (i == 0 or fragment[i - 1] in " \t"):
                break
            elif ch in "[{":
                delta += 1
            elif ch in "]}":
                delta -= 1
        i += 1
    return delta


def _tw_count_flow_values(expr: str) -> int:
    toks: list[tuple[str, str]] = []
    i = 0
    n = len(expr)
    while i < n:
        ch = expr[i]
        if ch in " \t\n":
            i += 1
        elif ch in "[]{},:":
            toks.append((ch, ch))
            i += 1
        elif ch == "#" and (i == 0 or expr[i - 1] in " \t"):
            break
        elif ch == '"':
            j = i + 1
            while j < n and expr[j] != '"':
                j += 2 if expr[j] == "\\" else 1
            toks.append(("S", expr[i + 1 : j]))
            i = j + 1
        elif ch == "'":
            j = i + 1
            while j < n:
                if expr[j] == "'":
                    if j + 1 < n and expr[j + 1] == "'":
                        j += 2
                        continue
                    break
                j += 1
            toks.append(("S", expr[i + 1 : j]))
            i = j + 1
        else:
            j = i
            while j < n and expr[j] not in ",[]{}":
                if expr[j] == ":" and (j + 1 >= n or expr[j + 1] in " \t,[]{}"):
                    break
                if expr[j] == "#" and j > i and expr[j - 1] in " \t":
                    break
                j += 1
            val = expr[i:j].strip()
            if val:
                toks.append(("S", val))
            i = j
    cnt = 0
    for idx, (tk, tv) in enumerate(toks):
        if tk == "S" and tv != "":
            if idx + 1 < len(toks) and toks[idx + 1][0] == ":":
                continue
            cnt += 1
    return cnt


def _tw_yaml_block_indent(hdr: str) -> int | None:
    core = hdr.split("#", 1)[0].strip()
    for ch in core[1:]:
        if ch.isdigit() and ch != "0":
            return int(ch)
    return None


def _tw_is_empty_quoted_yaml(val: str) -> bool:
    for q in ('"', "'"):
        if val.startswith(q + q):
            rest = val[2:].lstrip(" \t")
            if not rest or rest.startswith("#"):
                return True
    return False


def _tw_count_workflow(text: str) -> int:
    """Line-and-flow YAML scalar counter independent of public_wording.py."""
    count = 0
    in_block = False
    block_parent_indent = -1
    block_content_indent: int | None = None
    flow_buf = ""
    flow_depth = 0

    for line in text.splitlines():
        if in_block:
            if not line.strip():
                continue
            ind = len(line) - len(line.lstrip(" "))
            if block_content_indent is None:
                if ind <= block_parent_indent:
                    in_block = False
                else:
                    block_content_indent = ind
                    count += 1
                    continue
            else:
                if ind < block_content_indent:
                    in_block = False
                    block_content_indent = None
                else:
                    count += 1
                    continue

        st = line.strip()
        if not st or st.startswith("#") or st in ("---", "..."):
            continue
        ind = len(line) - len(line.lstrip(" "))

        if flow_depth > 0:
            flow_buf += " " + st
            flow_depth += _tw_flow_depth_delta(st)
            if flow_depth <= 0:
                count += _tw_count_flow_values(flow_buf)
                flow_buf = ""
                flow_depth = 0
            continue

        body = st
        if body == "-":
            continue
        if body.startswith("- "):
            body = body[2:].lstrip(" ")
            if not body or body.startswith("#"):
                continue

        if _TW_YAML_BLOCK_RE.match(body):
            in_block = True
            block_parent_indent = ind
            exp_i = _tw_yaml_block_indent(body)
            block_content_indent = (block_parent_indent + exp_i) if exp_i is not None else None
            continue

        km = _TW_YAML_MAP_RE.match(body)
        val = (km.group(1) or "").strip() if km else body
        if not val or val.startswith("#") or _TW_YAML_ANCHOR_ONLY_RE.match(val):
            continue
        val = _TW_YAML_ANCHOR_LEAD_RE.sub("", val).strip()
        if _TW_YAML_BLOCK_RE.match(val):
            in_block = True
            block_parent_indent = ind
            exp_i = _tw_yaml_block_indent(val)
            block_content_indent = (block_parent_indent + exp_i) if exp_i is not None else None
            continue
        if val[0] in "[{":
            flow_buf = val
            flow_depth = _tw_flow_depth_delta(val)
            if flow_depth <= 0:
                count += _tw_count_flow_values(flow_buf)
                flow_buf = ""
                flow_depth = 0
            continue
        if _tw_is_empty_quoted_yaml(val):
            continue
        count += 1
    return count


def run_independent_tripwire(
    commit: str,
    tool_path: Path | None = None,
    drop_files: set[str] | None = None,
) -> tuple[bool, str, bytes]:
    """Run the six-class independent tripwire on commit.

    Returns (ok, summary_or_error, full_report_bytes).
    """
    proc = run_tool(["list", "--repo", str(REPO_ROOT), "--commit", commit], tool_path=tool_path)
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        return False, f"tool exit {proc.returncode}: {err}", b""

    drop = drop_files or set()
    tool_counts: Counter[str] = Counter()
    tool_classes: dict[str, set[str]] = {}
    tool_not_read: dict[str, str] = {}
    tool_never_read: set[str] = set()
    tool_symlinks: set[str] = set()

    for line in proc.stdout.decode("utf-8").splitlines():
        parts = line.split("\t")
        if not parts or parts[0] == "COUNTS":
            continue
        tag = parts[0]
        if tag in ("DOCUMENT", "PROGRAM:SHOWN", "PROGRAM:LITERAL", "SERVED") and len(parts) == 5:
            fpath = parts[1]
            if fpath in drop:
                continue
            tool_counts[fpath] += 1
            tool_classes.setdefault(fpath, set()).add(tag)
        elif tag == "NOT_READ" and len(parts) >= 2:
            if parts[1] not in drop:
                tool_not_read[parts[1]] = parts[4] if len(parts) >= 5 else ""
        elif tag == "NEVER_READ" and len(parts) >= 2:
            tool_never_read.add(parts[1])
        elif tag == "SYMLINK" and len(parts) >= 2:
            tool_symlinks.add(parts[1])

    entries = git_ls_tree_entries(REPO_ROOT, commit)
    tw_role: dict[str, str] = {}
    tw_blob: dict[str, str] = {}
    blobs_needed: list[str] = []

    for path, mode, blob_id in entries:
        role = _tw_classify_path(path, mode)
        tw_role[path] = role
        tw_blob[path] = blob_id
        if role in ("DOCUMENT", "EXPECTED", "SERVED", "PYTHON", "RUST", "WORKFLOW"):
            blobs_needed.append(blob_id)

    blobs = git_read_blobs(REPO_ROOT, blobs_needed)

    # Independently identify external #[cfg(test)] mod <name>; Rust test submodules.
    rust_test_submods: set[str] = set()
    for path, role in tw_role.items():
        if role != "RUST":
            continue
        try:
            src = blobs[tw_blob[path]].decode("utf-8")
        except UnicodeDecodeError:
            continue
        pdir = posixpath.dirname(path)
        base = posixpath.basename(path)
        stem, _ = posixpath.splitext(base)
        sdirs = [pdir]
        if base not in ("mod.rs", "lib.rs", "main.rs"):
            sdirs.append(posixpath.join(pdir, stem) if pdir else stem)
        cleaned_src = _tw_strip_rust_comments_and_strings(src)
        for cm in _TW_CFG_TEST_MOD_RE.finditer(cleaned_src):
            mn = cm.group(1)
            for d in sdirs:
                rust_test_submods.add(posixpath.join(d, f"{mn}.rs") if d else f"{mn}.rs")
                rust_test_submods.add(posixpath.join(d, mn, "mod.rs") if d else f"{mn}/mod.rs")

    for sp in rust_test_submods:
        if tw_role.get(sp) == "RUST":
            tw_role[sp] = "EXCLUDED"

    findings: list[str] = []
    excl_disagreements = 0

    # Check NEVER_READ, SYMLINK, and excluded-path agreement.
    tw_never = {p for p, r in tw_role.items() if r == "NEVER_READ"}
    tw_syms = {p for p, r in tw_role.items() if r == "SYMLINK"}
    for p in sorted(tw_never ^ tool_never_read):
        excl_disagreements += 1
        findings.append(f"EXCL_DISAGREE\tNEVER_READ\t{p}")
    for p in sorted(tw_syms ^ tool_symlinks):
        excl_disagreements += 1
        findings.append(f"EXCL_DISAGREE\tSYMLINK\t{p}")

    tw_excluded = {p for p, r in tw_role.items() if r in ("EXCLUDED", "NEVER_READ", "SYMLINK")}
    for p in sorted(set(tool_counts) | set(tool_not_read)):
        if p in tw_excluded or p not in tw_role:
            excl_disagreements += 1
            findings.append(f"EXCL_DISAGREE\tTOOL_LISTED_EXCLUDED\t{p}")

    expected_tag_prefix = {
        "DOCUMENT": ("DOCUMENT",),
        "EXPECTED": ("DOCUMENT",),
        "SERVED": ("SERVED",),
        "PYTHON": ("PROGRAM:SHOWN", "PROGRAM:LITERAL"),
        "RUST": ("PROGRAM:SHOWN", "PROGRAM:LITERAL"),
        "WORKFLOW": ("PROGRAM:SHOWN", "PROGRAM:LITERAL"),
    }

    class_file_counts: Counter[str] = Counter()
    class_str_counts: Counter[str] = Counter()
    allowance_lines: list[str] = []
    slack_lines: list[str] = []

    for path in sorted(tw_role):
        role = tw_role[path]
        if role not in expected_tag_prefix:
            continue
        class_file_counts[role] += 1
        tc = tool_counts[path]
        class_str_counts[role] += tc

        if path in tool_not_read:
            findings.append(f"NOT_READ\t{role}\t{path}\t{tool_not_read[path]}")
            continue

        allowed_tags = expected_tag_prefix[role]
        bad_tags = sorted(tool_classes.get(path, set()) - set(allowed_tags))
        if bad_tags:
            excl_disagreements += 1
            findings.append(f"CLASS_DISAGREE\t{role}\t{path}\tgot={','.join(bad_tags)}")

        raw_bytes = blobs[tw_blob[path]]
        try:
            text = raw_bytes.decode("utf-8")
        except UnicodeDecodeError:
            findings.append(f"DECODE_ERROR\t{role}\t{path}")
            continue

        if role == "DOCUMENT":
            if posixpath.basename(path) == "REPLACED.json":
                doc = json.loads(text)
                blank_ptrs = [
                    f"/{i}/why"
                    for i, entry in enumerate(doc)
                    if isinstance(entry, dict) and isinstance(entry.get("why"), str) and not entry["why"].strip()
                ]
                if blank_ptrs:
                    findings.append(f"BLANK_WHY\tDOCUMENT\t{path}\tptrs={','.join(blank_ptrs)}")
                    continue
                simple = sum(
                    1
                    for entry in doc
                    if isinstance(entry, dict) and isinstance(entry.get("why"), str) and entry["why"].strip()
                )
            else:
                simple = sum(1 for ln in text.splitlines() if ln.strip())
            if tc != simple:
                findings.append(f"COUNT_MISMATCH\tDOCUMENT\t{path}\tsimple={simple}\ttool={tc}")

        elif role == "EXPECTED":
            if path.lower().endswith(".json"):
                simple = _tw_count_json_strings(json.loads(text))
            else:
                simple = sum(1 for ln in text.splitlines() if ln.strip())
            if tc != simple:
                findings.append(f"COUNT_MISMATCH\tEXPECTED\t{path}\tsimple={simple}\ttool={tc}")

        elif role == "SERVED":
            simple = _tw_count_json_strings(json.loads(text))
            if tc != simple:
                findings.append(f"COUNT_MISMATCH\tSERVED\t{path}\tsimple={simple}\ttool={tc}")

        elif role == "PYTHON":
            raw_c, joins, docs = _tw_count_python(text)
            lo = raw_c - joins - docs
            if joins > 0 or docs > 0:
                allowance_lines.append(
                    f"ALLOWANCE\tPYTHON\t{path}\traw={raw_c}\tjoins={joins}\tdocstrings={docs}\tmin={lo}\ttool={tc}"
                )
            if tc < lo or tc > raw_c:
                findings.append(
                    f"BOUND_MISMATCH\tPYTHON\t{path}\traw={raw_c}\tjoins={joins}\tdocstrings={docs}\tmin={lo}\ttool={tc}"
                )
            elif lo < tc:
                slack_lines.append(
                    f"SLACK\tPYTHON\t{path}\traw={raw_c}\tjoins={joins}\tdocstrings={docs}\tmin={lo}\ttool={tc}\tslack={tc - lo}\treason=python_allowance_exceeds_dropped"
                )

        elif role == "RUST":
            raw_c, test_span = _tw_count_rust(text)
            lo = raw_c - test_span
            if test_span > 0:
                allowance_lines.append(
                    f"ALLOWANCE\tRUST\t{path}\traw={raw_c}\ttest_span={test_span}\tmin={lo}\ttool={tc}"
                )
            if tc < lo or tc > raw_c:
                findings.append(
                    f"BOUND_MISMATCH\tRUST\t{path}\traw={raw_c}\ttest_span={test_span}\tmin={lo}\ttool={tc}"
                )
            elif lo < tc:
                slack_lines.append(
                    f"SLACK\tRUST\t{path}\traw={raw_c}\ttest_span={test_span}\tmin={lo}\ttool={tc}\tslack={tc - lo}\treason=rust_test_span_allowance_exceeds_dropped"
                )

        elif role == "WORKFLOW":
            simple = _tw_count_workflow(text)
            if tc != simple:
                findings.append(f"COUNT_MISMATCH\tWORKFLOW\t{path}\tsimple={simple}\ttool={tc}")

    summary = (
        f"TRIPWIRE_{'OK' if not findings else 'FAIL'} commit={commit}"
        f" documents={class_file_counts['DOCUMENT']}:{class_str_counts['DOCUMENT']}"
        f" expected={class_file_counts['EXPECTED']}:{class_str_counts['EXPECTED']}"
        f" served={class_file_counts['SERVED']}:{class_str_counts['SERVED']}"
        f" python={class_file_counts['PYTHON']}:{class_str_counts['PYTHON']}"
        f" rust={class_file_counts['RUST']}:{class_str_counts['RUST']}"
        f" workflows={class_file_counts['WORKFLOW']}:{class_str_counts['WORKFLOW']}"
        f" excluded_disagreements={excl_disagreements}"
        f" allowance_files={len(allowance_lines)}"
        f" slack_files={len(slack_lines)}"
        f" findings={len(findings)}"
    )
    report_lines = [summary, *allowance_lines, *slack_lines, *findings]
    report_bytes = ("\n".join(report_lines) + "\n").encode("utf-8")
    if findings:
        sample = "; ".join(findings[:6])
        return False, f"{summary} | sample: {sample}", report_bytes
    return True, summary, report_bytes


def verify_row(row: dict) -> tuple[bool, str]:
    exp_path = HERE / row["expected_file"]
    if not exp_path.is_file():
        return False, f"missing expected file {row['expected_file']}"
    exp_bytes = exp_path.read_bytes()
    actual_exp_sha = sha256_bytes(exp_bytes)
    if actual_exp_sha != row["expected_sha256"]:
        return False, f"expected file sha256 mismatch: got {actual_exp_sha}, want {row['expected_sha256']}"

    if not TOOL_PATH.is_file():
        return False, f"tool absent: {TOOL_PATH.relative_to(REPO_ROOT)}"

    if row["store_kind"] == "planted":
        with tempfile.TemporaryDirectory(prefix="public-wording-") as td:
            shas = build_planted_repo(Path(td), row["commits"])
            repo_dir = str(Path(td) / "store")
            if row["command"] == "list":
                cmd = ["list", "--repo", repo_dir, "--commit", shas[-1]]
            elif row["command"] == "diff":
                cmd = ["diff", "--repo", repo_dir, "--base", shas[0], "--head", shas[-1]]
            else:
                return False, f"unknown command {row['command']}"
            proc = run_tool(cmd)
            if proc.returncode != 0:
                return False, f"exit {proc.returncode}: {proc.stderr.decode('utf-8', errors='replace').strip()}"
            proc2 = run_tool(cmd)
            if proc2.returncode != 0 or proc2.stdout != proc.stdout:
                return False, "non-deterministic output between identical runs"
            for bad in row.get("forbidden_substrings", []):
                if bad.encode("utf-8") in proc.stdout or bad.encode("utf-8") in proc.stderr:
                    return False, f"forbidden content appeared in output: {bad}"
            if proc.stdout != exp_bytes:
                got_text = proc.stdout.decode("utf-8", errors="replace")
                exp_text = exp_bytes.decode("utf-8", errors="replace")
                return False, f"output mismatch\n--- EXPECTED ---\n{exp_text}--- GOT ---\n{got_text}"
            return True, "ok"

    if row["store_kind"] == "repo_commit":
        cmd = ["list", "--repo", str(REPO_ROOT), "--commit", row["commit"]]
        proc = run_tool(cmd)
        if proc.returncode != 0:
            return False, f"exit {proc.returncode}: {proc.stderr.decode('utf-8', errors='replace').strip()}"
        proc2 = run_tool(cmd)
        if proc2.returncode != 0 or proc2.stdout != proc.stdout:
            return False, "non-deterministic output between identical repo_commit runs"
        lines = proc.stdout.decode("utf-8").splitlines()
        if not lines:
            return False, "empty output"
        exp_lines = exp_bytes.decode("utf-8").splitlines()
        got_tail = lines[-1]
        if [got_tail] != exp_lines:
            return False, f"pinned count line mismatch: got {got_tail!r}, want {exp_lines!r}"
        return True, f"ok ({got_tail})"

    if row["store_kind"] == "self_list":
        targets = list(row["targets"])
        with tempfile.TemporaryDirectory(prefix="public-wording-self-") as td:
            files_map: dict[str, str] = {}
            for rel in targets:
                p = REPO_ROOT / rel
                if not p.is_file():
                    return False, f"missing self_list target {rel}"
                files_map[rel] = p.read_text(encoding="utf-8")
            shas = build_planted_repo(
                Path(td), [{"message": "Plant tool files", "files": files_map}]
            )
            cmd = ["list", "--repo", str(Path(td) / "store"), "--commit", shas[-1]]
            proc = run_tool(cmd)
            if proc.returncode != 0:
                return False, f"exit {proc.returncode}: {proc.stderr.decode('utf-8', errors='replace').strip()}"
            proc2 = run_tool(cmd)
            if proc2.returncode != 0 or proc2.stdout != proc.stdout:
                return False, "non-deterministic output between identical self_list runs"
            got_by_file: dict[str, Counter[tuple[int, str]]] = {t: Counter() for t in targets}
            for line in proc.stdout.decode("utf-8").splitlines():
                parts = line.split("\t")
                if parts[0] == "NOT_READ":
                    return False, f"unexpected NOT_READ on tool file: {line}"
                if parts[0] in ("PROGRAM:SHOWN", "PROGRAM:LITERAL") and len(parts) == 5:
                    fpath, place, text = parts[1], parts[2], parts[4]
                    if fpath in got_by_file and place.startswith("L"):
                        lno = int(place[1:].split("#", 1)[0])
                        got_by_file[fpath][(lno, text)] += 1
            missing: list[str] = []
            for rel in targets:
                expected_lits = collect_py_ast_literals(files_map[rel])
                got_lits = got_by_file[rel]
                for key, need_cnt in sorted(expected_lits.items()):
                    if got_lits[key] < need_cnt:
                        missing.append(f"{rel}:L{key[0]}:{key[1]}")
            if missing:
                sample = "; ".join(missing[:5])
                return False, f"missing {len(missing)} string literal(s) from self list: {sample}"
            got_summary = f"SELF_LIST_OK files={len(targets)} missing=0\n".encode("utf-8")
            if got_summary != exp_bytes:
                return False, f"summary mismatch: got {got_summary!r}, want {exp_bytes!r}"
            return True, f"ok (files={len(targets)} missing=0)"

    if row["store_kind"] == "tripwire_commit":
        ok, msg, report_bytes = run_independent_tripwire(row["commit"])
        if not ok:
            return False, msg
        if report_bytes != exp_bytes:
            got_head = report_bytes.decode("utf-8", errors="replace").splitlines()[:5]
            exp_head = exp_bytes.decode("utf-8", errors="replace").splitlines()[:5]
            return False, f"tripwire report mismatch: got head={got_head!r}, want head={exp_head!r}"
        return True, f"ok ({msg})"

    return False, f"unknown store_kind {row['store_kind']}"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Run public wording test rows or the independent tripwire.")
    ap.add_argument("--tripwire-only", action="store_true", help="Run the independent six-class tripwire alone.")
    ap.add_argument("--commit", default=None, help="Commit reference for --tripwire-only.")
    ap.add_argument("--tool-path", default=None, help="Alternate tool path for --tripwire-only.")
    ap.add_argument(
        "--drop-file",
        action="append",
        default=[],
        help="Drop listed lines for this relative path before comparing (for tripwire bite checks).",
    )
    args = ap.parse_args(argv)

    if args.tripwire_only:
        if not args.commit:
            sys.stderr.write("run_rows: --commit is required with --tripwire-only\n")
            return 2
        tpath = Path(args.tool_path) if args.tool_path else None
        ok, _msg, report_bytes = run_independent_tripwire(
            args.commit, tool_path=tpath, drop_files=set(args.drop_file)
        )
        sys.stdout.write(report_bytes.decode("utf-8", errors="replace"))
        return 0 if ok else 1

    doc = json.loads(ROWS_PATH.read_text(encoding="utf-8"))
    passed = 0
    failed = 0
    for row in doc["rows"]:
        ok, msg = verify_row(row)
        if ok:
            print(f"PASS {row['id']}: {msg}")
            passed += 1
        else:
            print(f"FAIL {row['id']}: {msg}")
            failed += 1
    print(f"ROWS: passed={passed} failed={failed} total={passed + failed}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
