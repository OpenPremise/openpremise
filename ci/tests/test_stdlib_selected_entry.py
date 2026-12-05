"""Exercise the stock HTTP/WSGI dispatch on in-memory request and response bytes."""
import ast
from copy import deepcopy
from io import BytesIO
import json
from pathlib import Path
import unittest
from types import SimpleNamespace
from unittest.mock import patch
from wsgiref.simple_server import ServerHandler, WSGIRequestHandler


def http_application():
    # Import the real source with only its listener replaced.
    with patch("http.server.HTTPServer"):
        from ci.fixtures.stdlib_selected_entry.http import Handler
    return Handler


def wsgi_application():
    with patch("wsgiref.simple_server.make_server"), patch.object(ServerHandler, "os_environ", {}):
        from ci.fixtures.stdlib_selected_entry.wsgi import application
    return application


def wire(handler, server, headers=(), method="GET", wsgi=False):
    request = handler.__new__(handler)
    request.rfile = BytesIO((method + " / HTTP/1.0\r\n" +
                             "".join(k + ": " + v + "\r\n" for k, v in headers) +
                             "\r\n").encode("ascii"))
    request.wfile = BytesIO()
    request.server = server
    request.client_address = ("localhost", 0)
    request.log_message = lambda *_: None
    if wsgi:
        request.handle()
    else:
        request.handle_one_request()
    return int(request.wfile.getvalue().split(b" ", 2)[1])


class SelectedStdlibEntry(unittest.TestCase):
    def test_http_absence_and_other_method(self):
        handler = http_application()
        self.assertEqual(401, wire(handler, None))
        self.assertEqual(401, wire(handler, None, [("Authorization", "")]))
        self.assertEqual(200, wire(handler, None, [("Authorization", "present")]))
        self.assertEqual(501, wire(handler, None, method="POST"))

    def test_wsgi_selected_guard_and_process_environment(self):
        app = wsgi_application()
        server = SimpleNamespace(base_environ={"SERVER_NAME": "localhost",
                                               "SERVER_PORT": "80", "SCRIPT_NAME": ""},
                                 get_app=lambda: app)
        with patch.object(ServerHandler, "os_environ", {}):
            self.assertEqual(401, wire(WSGIRequestHandler, server, wsgi=True))
            self.assertEqual(200, wire(WSGIRequestHandler, server,
                                       [("Authorization", "present")], wsgi=True))
        with patch.object(ServerHandler, "os_environ", {"HTTP_AUTHORIZATION": "inherited"}):
            self.assertEqual(200, wire(WSGIRequestHandler, server, wsgi=True))

    def test_wsgi_header_name_collision(self):
        seen = []

        def app(environ, respond):
            seen.append(environ["HTTP_X_API_KEY"])
            respond("200 OK", [])
            return []

        server = SimpleNamespace(base_environ={"SERVER_NAME": "localhost",
                                               "SERVER_PORT": "80", "SCRIPT_NAME": ""},
                                 get_app=lambda: app)
        with patch.object(ServerHandler, "os_environ", {}):
            for name in ("X-Api-Key", "X_Api_Key"):
                self.assertEqual(200, wire(WSGIRequestHandler, server,
                                           [(name, "value")], wsgi=True))
        self.assertEqual(["value", "value"], seen)


def rule_contract(row, answer, words):
    """Check the O14 output, stamp and copy interface in eval/admit.rs."""
    params = row["parameters"]
    keys = [k["field"]["name"] for k in params["keys"]]
    stamp = [(item["out"]["name"], item["literal"]) for item in params["stamp"]["entries"]]
    if any(item["from_field"] is not None for item in params["stamp"]["entries"]):
        return False
    declared = next((kind["stamp"] for kind in words["answer_kinds"]
                     if kind["kind"] == row["emit"]), None)
    if declared is None or [name for name, _ in stamp] != [s["field"] for s in declared]:
        return False
    if any(name in keys or literal not in d["literals"]
           for (name, literal), d in zip(stamp, declared)):
        return False
    supplied = {v["out"]["name"] for item in params["expects"]
                for v in item["stamp"]["entries"]}
    copied = [name for name in keys if name not in supplied]
    operands = answer["operands"]
    if [item["name"] for item in operands] != copied + [k for k, _ in stamp] + ["word", "missing"]:
        return False
    if any(item["sort"] != "identity" or not item["nullable"] for item in operands[:len(copied)]):
        return False
    for item, (_, literal) in zip(operands[len(copied):], stamp):
        if item["sort"] != "identity" or item["type"] != "string" or literal not in item.get("words", [literal]):
            return False
    word, missing = operands[-2:]
    return (word == {"name": "word", "type": "string", "nullable": True, "sort": "value",
                     "words": words["words"]} and
            missing == {"name": "missing", "type": "string", "nullable": True, "sort": "note"} and
            all(line["reason_ref"] in words["words"] for line in params["table"]["rows"]))


class SelectedEntryRuleContract(unittest.TestCase):
    def test_shared_o14_contract_and_its_mutations(self):
        profile = Path(__file__).resolve().parents[2] / "kernel/profiles/python/stdlib-http"

        def read(name):
            return json.loads((profile / name).read_bytes())

        root = profile.parents[3]

        def ast_value(value):
            if isinstance(value, ast.AST):
                form = {"_type": type(value).__name__}
                form.update((name, ast_value(child)) for name, child in ast.iter_fields(value))
                form.update((key, getattr(value, key)) for key in value._attributes if hasattr(value, key))
                return form
            if isinstance(value, list):
                return [ast_value(item) for item in value]
            if isinstance(value, bytes):
                return {"_bytes": value.hex()}
            return value

        for family in ("http", "wsgi"):
            source = root / "ci/fixtures/stdlib_selected_entry" / (family + ".py")
            tree = root / "kernel/src/stdhttp/fixtures" / (family + ".json")
            self.assertEqual(ast_value(ast.parse(source.read_text())), json.loads(tree.read_bytes()))

        words = read("WORDS.json")
        for group in ("identity", "selected-entry"):
            answers = {k["id"]: k for k in read(group + "/KINDS.answers.json")["kinds"]}
            for row in read(group + "/RULES.json"):
                answer = answers[row["emit"]]
                self.assertTrue(rule_contract(row, answer, words), row["rule_id"])
                if row["rule_id"] != "selected-entry.ident-1":
                    continue
                reordered = deepcopy(answer)
                reordered["operands"][-2]["words"].reverse()
                self.assertFalse(rule_contract(row, reordered, words))
                shorter = deepcopy(answer)
                shorter["operands"][-2]["words"] = ["holds"]
                self.assertFalse(rule_contract(row, shorter, words))
                overlap = deepcopy(row)
                overlap["parameters"]["keys"] = [{"field": {"name": "obligation"}, "key_type": "string"}]
                self.assertFalse(rule_contract(overlap, answer, words))
                bad_stamp = deepcopy(row)
                bad_stamp["parameters"]["stamp"]["entries"][0]["literal"] = "IDENT-2"
                self.assertFalse(rule_contract(bad_stamp, answer, words))


if __name__ == "__main__":
    unittest.main()
