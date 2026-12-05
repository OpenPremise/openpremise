"""IP address literals in open text: the one rule both guards apply (boundary `ip_literal`, clean_history
`host`). Both load this file from the gate copy by path, so the sets below are fixed in code: no manifest can widen them.

    refusals(text) -> [(reason, literal)]     every literal the rule refuses in one line of text

Allowed, bare or as a CIDR:
  - the documentation ranges 192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24 and 2001:db8::/32, in any form;
  - loopback and unspecified as rule text: any address in the IPv4 loopback block (or a CIDR inside it), the IPv6
    loopback address and its /128, the IPv4 and IPv6 unspecified addresses, and IPv4-mapped loopback. These literals
    are assembled below, so this file's own bytes hold no loopback or unspecified spelling.
Refused:
  - loopback or unspecified in a connectable form: as a URL host, as a host with a port (a v4 address or a bracketed
    v6 address followed by a colon and digits), after `@`, and `localhost` with a port;
  - every other address, bare or not: the private, shared, unique-local and link-local ranges, and every public one;
  - in a connectable position, any non-canonical IPv4 spelling the resolver accepts (fewer than four parts, a single
    integer, hex or octal parts), even of a documentation address: open code has no reason to spell an address that
    way. After `@`, a plain two- or three-part decimal (a package version) reads as a version, not a host.
A dotted quad with an octet over 255 is not an address. A v6 candidate needs a digit (so `ab::cd` paths pass) and is
bounded by non-word characters (so `u32::MAX` passes). Stdlib only."""
from __future__ import annotations

import ipaddress
import re
import socket

DOCUMENTATION = tuple(ipaddress.ip_network(n) for n in ("192.0.2.0/24", "198.51.100.0/24", "203.0.113.0/24", "2001:db8::/32"))
_V4_LOOP, _V4_ANY = ".".join(("127", "0", "0", "0")), ".".join(("0",) * 4)
LOOPBACK_TEXT = tuple(ipaddress.ip_network(n) for n in (_V4_LOOP + "/8", ":" + ":1/128", ":" + ":ffff:" + _V4_LOOP + "/104"))
UNSPECIFIED = (ipaddress.ip_address(_V4_ANY), ipaddress.ip_address(":" + ":"))

V4 = re.compile(r"(?<![\w.])(\d{1,3}(?:\.\d{1,3}){3})(/\d{1,2})?(?![\w.]|\.\d)")
V6_BRACKET = re.compile(r"\[([0-9A-Fa-f:.]+)(?:%[\w.]+)?\]")
V6_BARE = re.compile(r"(?<![\w:.\[])([0-9A-Fa-f]{0,4}(?::[0-9A-Fa-f]{0,4}){2,8}(?:\.\d{1,3}){0,3})(/\d{1,3})?(?:%[\w.]+)?(?![\w:\]])")
CONNECT_HOSTS = (re.compile(r"(?i)\b[a-z][a-z0-9+.-]*://(?:[^/@\s]*@)?([^/:\s?#\[\]]+)"),    # a URL host
                 re.compile(r"@([^\s/:?#@\[\]]+)"),                                          # the host after @
                 re.compile(r"(?<![\w.:])([0-9A-Za-z.]+):\d{1,5}\b"))                         # a host:port host
NUMERIC_HOST = re.compile(r"(?i)[0-9a-fx.]+")
LOCALHOST_PORT = re.compile(r"(?i)(?<![\w.-])localhost:\d{1,5}\b")


def _in(ip, nets):
    return any(ip.version == n.version and ip in n for n in nets)


def _rule_text_ok(ip, prefix):
    """Loopback or unspecified, as an address or a CIDR wholly inside the allowed sets."""
    if prefix is not None:
        try:
            net = ipaddress.ip_network("%s%s" % (ip, prefix), strict=False)
        except ValueError:
            return False
        return any(net.version == n.version and net.subnet_of(n) for n in LOOPBACK_TEXT) or (
            net.prefixlen == 0 and net.network_address in UNSPECIFIED)
    return _in(ip, LOOPBACK_TEXT) or ip in UNSPECIFIED


def _connectable(text, start, end):
    """The literal spanning text[start:end] (brackets included) is a URL host, a host:port, or the host after `@`."""
    return bool(re.search(r"(?:://|@)$", text[:start])) or bool(re.match(r":\d{1,5}\b", text[end:]))


def _judge(text, ip, literal, prefix, start, end, port=False):
    if _in(ip, DOCUMENTATION):
        return []
    if _rule_text_ok(ip, prefix):
        if port or _connectable(text, start, end):
            return [("loopback or unspecified in a connectable form", literal)]
        return []
    return [("address outside the documentation ranges", literal)]


def refusals(text):
    """(reason, literal) for every IP literal the rule refuses in one line of text."""
    out = []
    for m in V4.finditer(text):
        octets = m.group(1).split(".")
        if any(int(o) > 255 for o in octets):
            continue
        ip = ipaddress.ip_address(".".join(str(int(o)) for o in octets))
        out += _judge(text, ip, m.group(1), m.group(2), m.start(), m.end())
    for rx, bracketed in ((V6_BRACKET, True), (V6_BARE, False)):
        for m in rx.finditer(text):
            cand = m.group(1)
            if not any(ch.isdigit() for ch in cand):
                continue
            prefix = None if bracketed else m.group(2)
            try:
                ip = ipaddress.ip_address(cand)
                port = False
            except ValueError:                              # bare `addr:port`: the last group is the port
                head, _, tail = cand.rpartition(":")
                try:
                    ip = ipaddress.ip_address(head)
                except ValueError:
                    continue
                port = not bracketed and tail.isdigit()
            if ip.version != 6:
                continue
            out += _judge(text, ip, cand, prefix, m.start(), m.end(), port)
    for m in LOCALHOST_PORT.finditer(text):
        out.append(("localhost with a port", m.group(0)))
    seen = set()
    for kind, rx in zip(("url", "at", "port"), CONNECT_HOSTS):
        for m in rx.finditer(text):
            h = m.group(1).rstrip(".")
            if h in seen or not NUMERIC_HOST.fullmatch(h) or not any(c.isdigit() for c in h):
                continue
            if kind == "port" and not ("." in h or h.lower().startswith("0x") or (h.isdigit() and len(h) >= 6)):
                continue                                    # `04:24:37` is a time, not host:port
            if kind == "at" and re.fullmatch(r"\d+(?:\.\d+){1,2}", h):
                continue                                    # `dep@1.0.0` is a version (residual: `user@127.1`)
            seen.add(h)
            try:
                canonical = socket.inet_ntoa(socket.inet_aton(h))
            except OSError:
                continue
            if h != canonical:
                out.append(("non-canonical address", h))
    return out
