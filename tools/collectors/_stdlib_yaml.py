"""Small non-constructing YAML reader for literal declarations.

Only block maps, block lists, one-line flow collections and literal scalars
are supported. Ambiguities and unsupported syntax raise ValueError. Input
data never controls object construction or a filesystem lookup.
"""
from decimal import Decimal
import json
import re


def _check(ok):
    if not ok:
        raise ValueError("unsupported YAML")


_INTEGER = re.compile(r"-?(0|[1-9][0-9]*)")
_DECIMAL = re.compile(r"-?(0|[1-9][0-9]*)[.][0-9]+")
_NUMERIC = re.compile(r"[-+]?(?:[0-9][0-9_.:]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?")
_QUOTED = re.compile(r'''(?:'(?:[^']|'')*'|"(?:[^"\\]|\\.)*")''')
_MARKER = re.compile(r"(?:---|[.]{3})(?: |$)")
_SEPARATOR = re.compile(r":(?: |$)|(?:^| )#")
_CONTROL = re.compile(r"[^\n -~]")


def _scalar(value, mode):
    # Match the two enterprise schemas. In particular the Actions key
    # 'on' remains a string. Refuse ambiguous spellings rather than
    # applying implementation-specific coercions.
    if value in ("true", "false"):
        return value == "true"
    if value in ("", "null", "~"):
        return None
    if _INTEGER.fullmatch(value):
        _check(len(value) <= 256)
        return int(value)
    if mode != "context" and _DECIMAL.fullmatch(value):
        _check(len(value) <= 256)
        return Decimal(value)
    _check(value.lower() not in ("yes", "no", "off", "y", "n", "true", "false", "null", ".nan", ".inf"))
    _check(not _NUMERIC.fullmatch(value))
    if mode == "pqc":
        _check(value.lower() != "on")
    return value


def _quoted(text, start):
    m = _QUOTED.match(text, start)
    _check(m)
    raw = m[0]
    if raw.startswith("'"):
        value = raw[1:-1].replace("''", "'")
    else:
        # Only the JSON-compatible YAML escapes.
        value = json.loads(raw)
        _check(not _CONTROL.search(value))
    return value, m.end()


def _put(result, key, value):
    _check(type(key) is str and key and key != "<<" and key not in result)
    _check(not any(x in key for x in ("$", "{{", "%{", "<%")))
    result[key] = value


def _plain(text, mode):
    _check(text and text[0] not in """!&*#%|>'"@{}[],""" and text[0] != chr(96))
    _check(not (text[0] in "-?:" and (len(text) == 1 or text[1] == " ")))
    _check(not _SEPARATOR.search(text))
    return _scalar(text, mode)


def _space(text, pos):
    while pos < len(text) and text[pos] == " ":
        pos += 1
    return pos


def _tail(text, pos):
    _check(pos == len(text) or text[pos] == " " and text[_space(text, pos):].startswith("#"))


def _pair(text, mode):
    if text[:1] in ("'", '"'):
        key, pos = _quoted(text, 0)
        pos = _space(text, pos)
        if text[pos:pos+1] != ":":
            return None
    elif text[:1] not in ("[", "{", ">", "|"):
        m = _SEPARATOR.search(text)
        if not m or text[m.start()] != ":":
            return None
        pos = m.start()
        key = _plain(text[:pos].rstrip(), mode)
    else:
        return None
    _check(pos <= 1024 and (pos+1 == len(text) or text[pos+1] == " "))
    return key, text[pos+1:].lstrip()


class _Parser:
    def __init__(self, source, mode):
        _check(type(source) is str and len(source) <= 524288)
        source = source.replace("\r\n", "\n")
        _check(not _CONTROL.search(source) and source.count("\n") < 32768)
        self.lines = source.split("\n")
        self.mode = mode
        self.events = 2
        self.pos = 0

    def count(self, depth, amount=1):
        self.events += amount
        _check(depth <= 40 and self.events <= 12000)

    def peek(self):
        while self.pos < len(self.lines):
            raw = self.lines[self.pos]
            text = raw.strip()
            if text and not text.startswith("#"):
                indent = len(raw) - len(raw.lstrip())
                return indent, text
            self.pos += 1
        return -1, ""

    def flow(self, text, pos, depth, key=False):
        self.count(depth)
        pos = _space(text, pos)
        _check(pos < len(text))
        ch = text[pos]
        if ch in "'\"":
            return _quoted(text, pos)
        if ch not in "[{":
            start = pos
            while pos < len(text) and text[pos] not in "[]{},":
                if text[pos] == ":" and (key or text[pos+1:pos+2] in (" ", "]", "}", ",", "[", "{")):
                    break
                pos += 1
            # Explicit flow keys and leading colons are outside the subset.
            _check(ch != ":" and "?" not in text[start:pos])
            return _plain(text[start:pos].rstrip(), self.mode), pos
        _check(not key)
        result = {} if ch == "{" else []
        close = "}" if ch == "{" else "]"
        pos = _space(text, pos+1)
        while pos < len(text) and text[pos] != close:
            if ch == "{":
                quoted = text[pos] in "'\""
                name, pos = self.flow(text, pos, depth+1, True)
                pos = _space(text, pos)
                _check(text[pos:pos+1] == ":" and (quoted or text[pos+1:pos+2] == " "))
                value, pos = self.flow(text, pos+1, depth+1)
                _put(result, name, value)
            else:
                value, pos = self.flow(text, pos, depth+1)
                result.append(value)
            pos = _space(text, pos)
            if text[pos:pos+1] != ",":
                break
            pos = _space(text, pos+1)
        _check(text[pos:pos+1] == close)
        self.count(depth)
        return result, pos+1

    def literal(self, indent, text):
        _check(re.fullmatch(r"[|>]-?(?: +#.*)?", text))
        lines = []
        column = None
        while self.pos < len(self.lines):
            raw = self.lines[self.pos]
            spaces = len(raw) - len(raw.lstrip())
            if raw.strip():
                if spaces <= indent:
                    break
                if column is None:
                    column = spaces
                _check(spaces >= column)
            else:
                _check(spaces <= (column or indent))
            lines.append(raw[column:] if column else "")
            self.pos += 1
        _check(column is not None)
        tail = "" if text[1:2] == "-" or self.pos == len(self.lines) and self.lines[-1] else "\n"
        if text.startswith(">"):
            # Fold only a single paragraph with uniform indentation.
            while lines and not lines[-1]:
                lines.pop()
            _check(all(line and not line.startswith(" ") for line in lines))
            return " ".join(lines) + tail
        return "\n".join(lines).rstrip("\n") + tail

    def value(self, indent, text, depth, sequence):
        _check(depth <= 40)
        if not text or text.startswith("#"):
            col, nxt = self.peek()
            if col > indent or (not sequence and col == indent and _dash(nxt)):
                return self.block(col, depth)
            self.count(depth)
            return None
        if text[0] in "[{":
            value, end = self.flow(text, 0, depth)
            _tail(text, end)
            return value
        self.count(depth)
        if text[0] in "|>":
            return self.literal(indent, text)
        if text[0] in "'\"":
            value, end = _quoted(text, 0)
            _tail(text, end)
            return value
        return _plain(text.partition(" #")[0].rstrip(), self.mode)

    def block(self, indent, depth, first=None):
        self.count(depth)
        seq = _dash(first or self.peek()[1])
        result = [] if seq else {}
        while True:
            if first is not None:
                text, first = first, None
            else:
                col, text = self.peek()
                if col != indent or _dash(text) != seq or col == 0 and _MARKER.match(text):
                    break
                self.pos += 1
            if seq:
                item = text[1:].lstrip()
                if item and not item.startswith("#") and (_dash(item) or _pair(item, self.mode)):
                    value = self.block(indent + len(text) - len(item), depth+1, item)
                else:
                    value = self.value(indent, item, depth+1, True)
                result.append(value)
            else:
                pair = _pair(text, self.mode)
                _check(pair)
                self.count(depth+1)
                key, item = pair
                _put(result, key, self.value(indent, item, depth+1, False))
        _check(result)
        self.count(depth)
        return result

    def parse(self):
        result = []
        while self.peek()[0] >= 0:
            _check(len(result) < 32)
            col, text = self.peek()
            if col == 0 and _MARKER.match(text) and text.startswith("---"):
                _tail(text, 3)
                self.pos += 1
                col, text = self.peek()
            else:
                _check(not result)
            _check(col >= 0 and not _MARKER.match(text))
            self.count(0, 2)
            if text.startswith("{"):
                self.pos += 1
                doc = self.value(col, text, 0, False)
            else:
                doc = self.block(col, 0)
            _check(type(doc) is dict)
            result.append(doc)
            col, text = self.peek()
            if col == 0 and _MARKER.match(text) and text.startswith("..."):
                _tail(text, 3)
                self.pos += 1
        _check(result)
        return result


def _dash(text):
    return text == "-" or text.startswith("- ")


def documents(source, mode="literal"):
    """Return fresh mappings. The consumer still applies its field grammar."""
    _check(mode in ("literal", "context", "pqc"))
    return _Parser(source, mode).parse()
