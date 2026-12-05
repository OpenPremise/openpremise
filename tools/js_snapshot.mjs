import crypto from "node:crypto";
import fs from "node:fs";

// The JavaScript and TypeScript snapshot program. One tar stream on standard
// input; the document on standard output; one argument, the compiler file's
// path. A total dump: every member, every node with its kind number, its
// flags, its positions and its members, the compiler's diagnostics and line
// starts. It chooses nothing and holds no bound of its own: no count of
// members, no total of bytes, no parse size; its caller bounds input, seconds
// and memory. It takes no option and reads nothing but the compiler file and
// standard input, and it writes nothing but standard output and one line on
// standard error where it ends without a document.
//
// The compiler file's bytes are read and held to the digest written below
// before the one line that loads it runs; another digest loads nothing.
//
// Exits, each with the page's word for it:
//   0  a document: head, one line an entry, the names line, the trailer.
//   1  the runtime's own exit for an error the program does not name (a
//      write to standard output that fails among them): no whole document.
//   2  usage, or the compiler file is unreadable or its sha256 is not the
//      pinned digest: nothing loaded, no document, one line on standard error.
//   3  frameUnreadable: the stop document (head with members 0,
//      content_bytes 0, computed_tree null; the stop line; the names line
//      with both tables empty; the trailer).
// No other exit is written by the program.

const DIGEST = "569177652966bd528c319171c7dd22860dbf72bde116cbc4f644f1d02bb12e39";

const EXIT_OK = 0;
const EXIT_USAGE = 2;
const EXIT_BADCOMPILER = 2;
const EXIT_FRAME = 3;

const NUL = Buffer.from([0]);
const SLASH = 0x2f;

function die(code, msg) {
  fs.writeSync(2, Buffer.from("js_snapshot: " + msg + "\n"));
  process.exit(code);
}

// -- the one argument and the compiler file's digest, checked before the load
const argv = process.argv;
if (argv.length !== 3) die(EXIT_USAGE, "one argument only: the compiler file's path");
const compPath = argv[2];
let compBytes;
try { compBytes = fs.readFileSync(compPath); }
catch (e) { die(EXIT_BADCOMPILER, "the compiler file could not be read"); }
const compDigest = crypto.createHash("sha256").update(compBytes).digest("hex");
if (compDigest !== DIGEST) die(EXIT_BADCOMPILER, "the compiler file's sha256 is not the pinned digest");
compBytes = null;

const compMod = await import(compPath);
const ts = compMod.default ?? compMod;

const RUNTIME = process.version;
const COMPILER = ts.version;

// -- the release's whole kind and flag tables, read at run time
function pairs(table) {
  const out = [];
  for (const k of Object.keys(table)) { const v = table[k]; if (typeof v === "number") out.push([v, k]); }
  return out;
}
const KINDS = pairs(ts.SyntaxKind);
const NODE_FLAGS = pairs(ts.NodeFlags);

// -- the closed goal table, the program's own written copy
const GOALS = [
  [".mjs", ["module"]], [".mts", ["module"]],
  [".cjs", ["script"]], [".cts", ["script"]],
  [".js", ["script", "module"]], [".jsx", ["script", "module"]],
  [".ts", ["script", "module"]], [".tsx", ["script", "module"]]
];
const GOAL_MAP = new Map(GOALS);

// -- the compiler's cache bits of a node's flags (T10): each named by its bit
// mask, read through the release's own table; the written flags are the
// compiler's number with these bits cleared
const CACHE_BITS = [
  { flags_mask: ts.NodeFlags.ThisNodeOrAnySubNodesHasError, reason: "the compiler's cache: set on a node only when the compiler's own aggregation over its children has run, so its presence follows which calls were made and not the syntax; the bit ThisNodeHasError on each node stands" },
  { flags_mask: ts.NodeFlags.HasAggregatedChildData, reason: "the compiler's cache: says only that the aggregation above has run on this node; not syntax" },
  { flags_mask: ts.NodeFlags.TypeCached, reason: "the compiler's cache: set by the checker when it keeps a node's type; not syntax" }
];
let CACHE_MASK = 0;
for (const c of CACHE_BITS) CACHE_MASK |= c.flags_mask;
const KEEP_MASK = ~CACHE_MASK;

// -- the closed dropped-members list, the program's one written copy
const DROPPED_MEMBERS = [
  { member: "kind", reason: "carried as the node tuple's kind, a number read through the kinds table" },
  { member: "flags", reason: "carried as the node tuple's flags, a number read through the node_flags table, with the cache bits named below by mask cleared" },
  { member: "pos", reason: "carried as the node tuple's pos" },
  { member: "end", reason: "carried as the node tuple's end" },
  { member: "parent", reason: "the node's own back-reference to its parent, carried as parent_index over the node table's pre-order walk, never as a member" },
  { member: "id", reason: "the compiler's cache: a number that is not syntax, set by the compiler, deterministic per release" },
  { member: "transformFlags", reason: "the compiler's cache: a number that is not syntax, set by the compiler, deterministic per release" },
  { member: "modifierFlagsCache", reason: "the compiler's cache: a number that is not syntax, set by the compiler, deterministic per release" }
].concat(CACHE_BITS, [
  { rule: "no_taken_form", reason: "an own member whose value is not a node, a list of nodes, a text, a number, a truth value or nothing (a method, a map, an object that is not a node, a list whose members are not nodes) is not carried; its name and a count stand in the record's members_unread" },
  { rule: "root_repeats_entry", reason: "the source file node's text, fileName, path, resolvedPath and originalFileName repeat the entry (its bytes; its path read as Latin-1) and are not written; the entry's bytes and path are the one spelling; a text member of any other node is written" }
]);

function scriptKindOf(suffix) {
  if (suffix === ".jsx") return ts.ScriptKind.JSX;
  if (suffix === ".tsx") return ts.ScriptKind.TSX;
  if (suffix === ".ts" || suffix === ".mts" || suffix === ".cts") return ts.ScriptKind.TS;
  return ts.ScriptKind.JS;
}
// T21: the last segment's last dot and what follows it, where that dot is not
// the segment's first byte; the path is read as Latin-1, so the suffix is
// compared as bytes, never folded
function suffixOf(pathStr) {
  const slash = pathStr.lastIndexOf("/");
  const base = slash >= 0 ? pathStr.slice(slash + 1) : pathStr;
  const dot = base.lastIndexOf(".");
  if (dot <= 0) return "";
  return base.slice(dot);
}

const CATEGORY_ERROR = ts.DiagnosticCategory.Error;
const FMT_SCRIPT = ts.ModuleKind.CommonJS;
const FMT_MODULE = ts.ModuleKind.ESNext;
const TARGET = ts.ScriptTarget.Latest;
const FORMAT_MEMBER = "impliedNodeFormat";

// -- well-formed UTF-16 and the units spelling of a text that is not (D7)
function wellFormed(s) {
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    if (c >= 0xd800 && c <= 0xdbff) {
      const nx = s.charCodeAt(i + 1);
      if (!(nx >= 0xdc00 && nx <= 0xdfff)) return false;
      i++;
    } else if (c >= 0xdc00 && c <= 0xdfff) return false;
  }
  return true;
}
function unitsOf(s) {
  const u = [];
  for (let i = 0; i < s.length; i++) u.push(s.charCodeAt(i).toString(16).padStart(4, "0"));
  return { units: u };
}
function textValue(s) { return wellFormed(s) ? s : unitsOf(s); }

function isNode(v) { return v !== null && typeof v === "object" && typeof v.kind === "number"; }
function isNodeList(v) { return Array.isArray(v) && typeof v.pos === "number" && typeof v.end === "number"; }
const SKIP_KEYS = new Set();
for (const d of DROPPED_MEMBERS) if (d.member) SKIP_KEYS.add(d.member);
const ROOT_SKIP_KEYS = new Set(["text", "fileName", "path", "resolvedPath", "originalFileName"]);

// -- S1 and T2: interned names, in first-seen order as found at run time,
// written in the names line directly before the trailer
const MEMBER_NAMES = [];
const MEMBER_INDEX = new Map();
const EXTRA_KEYS = [];
const EXTRA_INDEX = new Map();
function intern(list, index, name) {
  let i = index.get(name);
  if (i === undefined) { i = list.length; list.push(name); index.set(name, i); }
  return i;
}

// -- the compiler's parse of a text under one goal; may throw (parse_threw)
function parseUnder(fileName, text, suffix, goal) {
  const sk = scriptKindOf(suffix);
  const fmt = goal === "module" ? FMT_MODULE : FMT_SCRIPT;
  const sf = ts.createSourceFile(fileName, text, { languageVersion: TARGET, [FORMAT_MEMBER]: fmt }, true, sk);
  const opts = { target: TARGET, module: fmt, allowJs: true, checkJs: false, noResolve: true, noLib: true, types: [], skipLibCheck: true };
  const host = {
    getSourceFile: (fn) => (fn === fileName ? sf : undefined),
    getDefaultLibFileName: () => "lib.d.ts",
    writeFile: () => {},
    getCurrentDirectory: () => "/",
    getCanonicalFileName: (f) => f,
    useCaseSensitiveFileNames: () => true,
    getNewLine: () => "\n",
    fileExists: (fn) => fn === fileName,
    readFile: (fn) => (fn === fileName ? text : undefined)
  };
  const prog = ts.createProgram([fileName], opts, host);
  const diags = prog.getSyntacticDiagnostics(sf).filter((d) => d.category === CATEGORY_ERROR).map((d) => [d.code, d.start, d.length]);
  return { sf, diags };
}

// -- the walk of one parse into its record; may throw (walk_threw)
function walkRecord(goal, sf, diags) {
  const nodes = [];
  const unread = {};
  let maxDepth = 0;
  const stack = [{ nd: sf, parentIndex: -1, member: null, idx: null, depth: 0 }];
  while (stack.length) {
    const item = stack.pop();
    const node = item.nd;
    const index = nodes.length;
    if (item.depth > maxDepth) maxDepth = item.depth;
    const start = node.getStart(sf);
    const keys = Object.keys(node);
    const valueMember = new Map();
    const nodeMembers = [];
    const extra = [];
    for (const key of keys) {
      if (SKIP_KEYS.has(key)) continue;
      if (index === 0 && ROOT_SKIP_KEYS.has(key)) continue;
      const v = node[key];
      if (v === null || v === undefined) continue;
      const t = typeof v;
      if (t === "string") { extra.push([intern(EXTRA_KEYS, EXTRA_INDEX, key), textValue(v)]); continue; }
      if (t === "number") { extra.push([intern(EXTRA_KEYS, EXTRA_INDEX, key), v]); continue; }
      if (t === "bigint") { extra.push([intern(EXTRA_KEYS, EXTRA_INDEX, key), v.toString()]); continue; }
      if (t === "boolean") { extra.push([intern(EXTRA_KEYS, EXTRA_INDEX, key), v]); continue; }
      // T26: the first own key that holds a node names it; a later key holding a named node is counted
      if (isNode(v)) {
        if (valueMember.has(v)) { unread[key] = (unread[key] || 0) + 1; continue; }
        valueMember.set(v, [key, null]); nodeMembers.push([key, [v]]); continue;
      }
      if (isNodeList(v)) {
        let allNodes = true;
        let named = false;
        for (let i = 0; i < v.length; i++) {
          if (!isNode(v[i])) { allNodes = false; break; }
          if (valueMember.has(v[i])) named = true; else valueMember.set(v[i], [key, i]);
        }
        if (named) { unread[key] = (unread[key] || 0) + 1; continue; }
        if (v.length === 0 || allNodes) { nodeMembers.push([key, v]); continue; }
      }
      unread[key] = (unread[key] || 0) + 1;
    }
    const memberAt = item.member === null ? null : intern(MEMBER_NAMES, MEMBER_INDEX, item.member);
    nodes.push([node.kind, node.flags & KEEP_MASK, node.pos, start, node.end, item.parentIndex, memberAt, item.idx, extra]);
    const children = [];
    node.forEachChild((c) => { children.push(c); });
    // T25: a node-valued own member the child walk does not visit is counted
    const visited = new Set(children);
    for (const nm of nodeMembers) {
      let all = true;
      for (const c of nm[1]) if (!visited.has(c)) { all = false; break; }
      if (!all) unread[nm[0]] = (unread[nm[0]] || 0) + 1;
    }
    for (let i = children.length - 1; i >= 0; i--) {
      const c = children[i];
      const mm = valueMember.get(c);
      stack.push({ nd: c, parentIndex: index, member: mm ? mm[0] : null, idx: mm ? mm[1] : null, depth: item.depth + 1 });
    }
  }
  const unreadPairs = Object.keys(unread).sort().map((k) => [k, unread[k]]);
  return { goal, diagnostics: diags, line_starts: sf.getLineStarts().slice(), depth: maxDepth, nodes, members_unread: unreadPairs };
}

// -- git object ids over the crypto module (SHA-1 for git ids, R0.1)
function gitBlobId(buf) {
  const h = crypto.createHash("sha1");
  h.update(Buffer.concat([Buffer.from("blob " + buf.length), NUL, buf]));
  return h.digest("hex");
}
function gitTreeId(entries) {
  const names = Array.from(entries.keys()).sort((a, b) => {
    const ea = entries.get(a), eb = entries.get(b);
    const ka = Buffer.from(a + (ea.dir ? "/" : ""), "latin1");
    const kb = Buffer.from(b + (eb.dir ? "/" : ""), "latin1");
    return Buffer.compare(ka, kb);
  });
  const parts = [];
  for (const name of names) {
    const e = entries.get(name);
    const mode = e.dir ? "40000" : e.mode;
    const id = e.dir ? gitTreeId(e.children) : e.blob;
    parts.push(Buffer.concat([Buffer.from(mode + " " + name, "latin1"), NUL, Buffer.from(id, "hex")]));
  }
  const body = Buffer.concat(parts);
  const h = crypto.createHash("sha1");
  h.update(Buffer.concat([Buffer.from("tree " + body.length), NUL, body]));
  return h.digest("hex");
}
// returns 40-hex tree id, or null for "none"
function computedTree(treeEntries, anyNone) {
  if (anyNone) return null;
  const root = new Map();
  for (const te of treeEntries) {
    const segs = te.pathStr.split("/");
    for (const s of segs) { if (s === "" || s === "." || s === "..") return null; }
    if (te.pathStr.indexOf("\x00") >= 0) return null;
    let cur = root;
    for (let i = 0; i < segs.length - 1; i++) {
      const s = segs[i];
      if (!cur.has(s)) cur.set(s, { dir: true, children: new Map() });
      else if (!cur.get(s).dir) return null;
      cur = cur.get(s).children;
    }
    const leaf = segs[segs.length - 1];
    if (cur.has(leaf)) return null;
    cur.set(leaf, { dir: false, mode: te.mode, blob: te.blob });
  }
  return gitTreeId(root);
}

// -- the tar reader (R1): plain ustar, 512 blocks, by the raw type letter
function parseOctal(buf, off, len) {
  let s = "";
  for (let i = off; i < off + len; i++) { const b = buf[i]; if (b === 0 || b === 0x20) continue; s += String.fromCharCode(b); }
  if (s === "") return 0;
  const n = parseInt(s, 8);
  if (!Number.isFinite(n)) return null;
  return n;
}
function fieldBytes(buf, off, len) {
  let end = off;
  while (end < off + len && buf[end] !== 0) end++;
  return Buffer.from(buf.subarray(off, end));
}
function isZeroBlock(buf, off) { for (let i = off; i < off + 512; i++) if (buf[i] !== 0) return false; return true; }
function checksumOk(buf, off) {
  let unsigned = 0, signed = 0;
  for (let i = off; i < off + 512; i++) { let b = buf[i]; if (i >= off + 148 && i < off + 156) b = 0x20; unsigned += b; signed += (b << 24 >> 24); }
  const stored = parseOctal(buf, off + 148, 8);
  return stored === unsigned || stored === signed;
}
function parsePax(data) {
  const rec = new Map();
  let i = 0;
  const n = data.length;
  while (i < n) {
    let j = i;
    while (j < n && data[j] !== 0x20) j++;
    if (j >= n) return null;
    const lenStr = data.subarray(i, j).toString("latin1");
    const reclen = parseInt(lenStr, 10);
    if (!Number.isFinite(reclen) || reclen <= 0 || i + reclen > n) return null;
    if (data[i + reclen - 1] !== 0x0a) return null;
    const kv = data.subarray(j + 1, i + reclen - 1);
    let eq = 0;
    while (eq < kv.length && kv[eq] !== 0x3d) eq++;
    if (eq >= kv.length) return null;
    const key = kv.subarray(0, eq).toString("latin1");
    const val = Buffer.from(kv.subarray(eq + 1));
    rec.set(key, val);
    i += reclen;
  }
  return rec;
}

function parseTar(buf) {
  const members = [];
  const seen = new Set();
  let paxPath = null, paxLink = null;
  let off = 0;
  let sawEnd = false;
  const n = buf.length;
  while (off + 512 <= n) {
    if (isZeroBlock(buf, off)) {
      // T22: two consecutive zero blocks, and after them only zero bytes
      if (off + 1024 > n || !isZeroBlock(buf, off + 512)) return { fault: "one zero block that is not followed by a second" };
      for (let i = off + 1024; i < n; i++) if (buf[i] !== 0) return { fault: "a non-zero byte after the end of the archive" };
      sawEnd = true; break;
    }
    if (!checksumOk(buf, off)) return { fault: "a bad header checksum" };
    const sz = parseOctal(buf.subarray(off), 124, 12);
    if (sz === null) return { fault: "a header size that does not parse" };
    const dataStart = off + 512;
    const dataEnd = dataStart + sz;
    if (dataEnd > n) return { fault: "a member cut short or a size past the stream's end" };
    const typeByte = buf[off + 156];
    const typeChar = typeByte === 0 ? "0" : String.fromCharCode(typeByte);
    const content = Buffer.from(buf.subarray(dataStart, dataEnd));
    const adv = 512 + Math.ceil(sz / 512) * 512;

    if (typeChar === "x") {
      const rec = parsePax(content);
      if (rec === null) return { fault: "a pax record that does not parse" };
      for (const k of rec.keys()) if (k !== "path" && k !== "linkpath" && k !== "comment") return { fault: "a per-member pax key other than path, linkpath or comment" };
      if (rec.has("path")) paxPath = rec.get("path");
      if (rec.has("linkpath")) paxLink = rec.get("linkpath");
      off += adv; continue;
    }
    if (typeChar === "g") {
      const rec = parsePax(content);
      if (rec === null) return { fault: "a pax record that does not parse" };
      for (const k of rec.keys()) if (k !== "comment") return { fault: "a global pax key other than comment" };
      off += adv; continue;
    }

    // T9: a linkpath stands only before a link member (type 1 or 2)
    if (paxLink !== null && typeChar !== "1" && typeChar !== "2") return { fault: "a pax linkpath before a member that is not a link" };

    const nameRaw = fieldBytes(buf, off + 0, 100);
    const prefixRaw = fieldBytes(buf, off + 345, 155);
    const mode = parseOctal(buf.subarray(off), 100, 8) || 0;
    const linkRaw = fieldBytes(buf, off + 157, 100);
    let pathBytes;
    if (paxPath !== null) pathBytes = paxPath;
    else if (prefixRaw.length) pathBytes = Buffer.concat([prefixRaw, Buffer.from([SLASH]), nameRaw]);
    else pathBytes = nameRaw;
    const linkText = paxLink !== null ? paxLink : linkRaw;
    paxLink = null; paxPath = null;

    if (typeChar === "5") { off += adv; continue; }
    const KNOWN = typeChar === "0" || typeChar === "1" || typeChar === "2" || typeChar === "3" || typeChar === "4" || typeChar === "6";
    if (!KNOWN) return { fault: "a type letter the reader does not name" };
    if ((typeChar === "1" || typeChar === "2") && sz !== 0) return { fault: "a link member of non-zero size" };

    const pathStr = pathBytes.toString("latin1");
    if (seen.has(pathStr)) return { fault: "the same path twice" };
    seen.add(pathStr);
    members.push({ typeChar, mode, pathBytes, pathStr, content, size: sz, linkText });
    off += adv;
  }
  if (!sawEnd) return { fault: "no end-of-archive" };
  return { members };
}

// -- build entries and head numbers out of the parsed members
function makeEntries(members) {
  const entries = [];
  let total = 0;
  let anyNone = false;
  const treeEntries = [];
  for (const m of members) {
    const tc = m.typeChar;
    if (tc === "0") {
      const exe = (m.mode & 0o111) !== 0;
      const blob = gitBlobId(m.content);
      total += m.content.length;
      entries.push({ pathBytes: m.pathBytes, pathStr: m.pathStr, type: exe ? "executable" : "regular", size: m.content.length, blob, content: m.content });
      treeEntries.push({ pathStr: m.pathStr, mode: exe ? "100755" : "100644", blob });
    } else if (tc === "2") {
      const blob = gitBlobId(m.linkText);
      entries.push({ pathBytes: m.pathBytes, pathStr: m.pathStr, type: "other", size: 0, blob, content: null });
      treeEntries.push({ pathStr: m.pathStr, mode: "120000", blob });
    } else {
      anyNone = true;
      entries.push({ pathBytes: m.pathBytes, pathStr: m.pathStr, type: "other", size: 0, blob: null, content: null });
    }
  }
  entries.sort((a, b) => Buffer.compare(a.pathBytes, b.pathBytes));
  return { entries, total, anyNone, treeEntries };
}

// -- D4 cut (S3, T6): a later record equal in bytes with goal and the source
// file node's own format marker left out; the cut record says its own marker
function formatOf(r) {
  const fmtAt = EXTRA_INDEX.get(FORMAT_MEMBER);
  if (!r.nodes.length || fmtAt === undefined) return null;
  for (const kv of r.nodes[0][8]) if (kv[0] === fmtAt) return kv[1];
  return null;
}
function recordKey(r) {
  const fmtAt = EXTRA_INDEX.get(FORMAT_MEMBER);
  let nodes = r.nodes;
  if (nodes.length && fmtAt !== undefined) {
    const root = nodes[0].slice();
    root[8] = root[8].filter((kv) => kv[0] !== fmtAt);
    nodes = [root].concat(nodes.slice(1));
  }
  return JSON.stringify([r.diagnostics, r.line_starts, r.depth, nodes, r.members_unread]);
}

function buildEntryLine(e) {
  let mark = null;
  let threwClass = null;
  const records = [];
  const suffix = suffixOf(e.pathStr);
  const goals = (e.type === "regular" || e.type === "executable") ? GOAL_MAP.get(suffix) : undefined;
  if (goals) {
    let text = null;
    try { text = new TextDecoder("utf-8", { fatal: true, ignoreBOM: true }).decode(e.content); }
    catch (err) { mark = "not_utf8"; }
    if (text !== null) {
      const built = [];
      for (const g of goals) {
        let parsed;
        try { parsed = parseUnder(e.pathStr, text, suffix, g); }
        catch (err) { mark = "parse_threw"; threwClass = (err && err.name) ? String(err.name) : "Error"; break; }
        try { built.push(walkRecord(g, parsed.sf, parsed.diags)); }
        catch (err) { mark = "walk_threw"; threwClass = (err && err.name) ? String(err.name) : "Error"; break; }
      }
      if (mark === null) {
        const keys = [];
        for (let i = 0; i < built.length; i++) {
          const k = recordKey(built[i]);
          let same = -1;
          for (let j = 0; j < i; j++) if (keys[j] === k) { same = j; break; }
          keys.push(k);
          if (same >= 0) records.push({ goal: built[i].goal, same_as: same, format: formatOf(built[i]) });
          else records.push(built[i]);
        }
      }
    }
  }
  const out = { path: Buffer.from(e.pathBytes).toString("base64"), type: e.type, size: e.size, blob: e.blob, bytes: e.content ? e.content.toString("base64") : null, mark };
  if (threwClass !== null) out.threw_class = threwClass;
  out.records = records;
  return JSON.stringify(out);
}

// -- the output: a running sha256, each line hashed, the trailer last
const hash = crypto.createHash("sha256");
function emit(str) { const b = Buffer.from(str, "utf8"); fs.writeSync(1, b); hash.update(b); }
function emitNames() { emit(JSON.stringify({ names: { member_names: MEMBER_NAMES, extra_keys: EXTRA_KEYS } }) + "\n"); }
function emitTrailer() { fs.writeSync(1, Buffer.from(JSON.stringify({ sha256: hash.digest("hex") }) + "\n", "utf8")); }

function headObject(members, contentBytes, tree) {
  return {
    schema: "openpremise.js-snapshot/v1",
    runtime: RUNTIME,
    compiler: COMPILER,
    compiler_sha256: DIGEST,
    kinds: KINDS,
    node_flags: NODE_FLAGS,
    goals: GOALS,
    dropped_members: DROPPED_MEMBERS,
    members,
    content_bytes: contentBytes,
    computed_tree: tree
  };
}

// -- main
const input = fs.readFileSync(0);
const parsed = parseTar(input);
if (parsed.fault) {
  emit(JSON.stringify(headObject(0, 0, null)) + "\n");
  emit(JSON.stringify({ stop: "frameUnreadable", detail: parsed.fault }) + "\n");
  emitNames();
  emitTrailer();
  process.exit(EXIT_FRAME);
}
const built = makeEntries(parsed.members);
const tree = computedTree(built.treeEntries, built.anyNone);
emit(JSON.stringify(headObject(built.entries.length, built.total, tree)) + "\n");
for (const e of built.entries) emit(buildEntryLine(e) + "\n");
emitNames();
emitTrailer();
process.exit(EXIT_OK);
