//! The source spans of one parsed file: the targets of oracle/projections/k1.py:124-135 span_targets over the
//! snapshot's node form, each hashed as the old core's readset.span hashes it
//! (assure/checkers/identity/readset.py:148-152: sha256 of lines [line, end_line] of the text, splitlines(keepends=True)).

use std::collections::VecDeque;

use super::Fail;
use crate::json::Value;
use crate::sha256;

struct Target {
    kind: &'static str,
    name: String,
    line: i64,
    end_line: i64,
}

fn type_of(n: &Value) -> &str {
    n.get("_type").and_then(Value::as_str).unwrap_or("")
}

fn int_field(n: &Value, key: &str) -> Result<i64, Fail> {
    match n.get(key) {
        Some(Value::Int(s)) => s.parse::<i64>().map_err(|_| Fail::setup("snapshot", "a line number out of range")),
        _ => Err(Fail::setup("snapshot", "a statement without its line numbers")),
    }
}

fn is_def(t: &str) -> bool {
    t == "FunctionDef" || t == "AsyncFunctionDef"
}

/// k1.py:124-135: every module-level statement that is not a def or class (kind stmt, named by its _type), then every
/// def and class at any depth in ast.walk's breadth-first order (kind def | class, named by `name`), sorted stably by
/// (line, end_line, kind, name).
fn targets(tree: &Value) -> Result<Vec<Target>, Fail> {
    let mut out = Vec::new();
    if let Some(Value::Arr(body)) = tree.get("body") {
        for stmt in body {
            let t = type_of(stmt);
            if !is_def(t) && t != "ClassDef" {
                out.push(Target { kind: "stmt", name: t.to_string(), line: int_field(stmt, "lineno")?, end_line: int_field(stmt, "end_lineno")? });
            }
        }
    }
    // ast.walk: a queue; each node's children are its fields' nodes in _fields order, a list's nodes in order
    let mut queue: VecDeque<&Value> = VecDeque::new();
    queue.push_back(tree);
    while let Some(n) = queue.pop_front() {
        if let Value::Obj(m) = n {
            for (k, v) in m {
                if k == "_type" {
                    continue;
                }
                match v {
                    Value::Obj(_) if v.is_node() => queue.push_back(v),
                    Value::Arr(items) => {
                        for x in items {
                            if x.is_node() {
                                queue.push_back(x);
                            }
                        }
                    }
                    _ => {}
                }
            }
        }
        let t = type_of(n);
        let kind = if is_def(t) {
            "def"
        } else if t == "ClassDef" {
            "class"
        } else {
            continue;
        };
        let name = match n.get("name") {
            Some(Value::Str(s)) => s.clone(),
            _ => return Err(Fail::setup("snapshot", "a definition without its name")),
        };
        out.push(Target { kind, name, line: int_field(n, "lineno")?, end_line: int_field(n, "end_lineno")? });
    }
    out.sort_by(|a, b| (a.line, a.end_line, a.kind, a.name.as_str()).cmp(&(b.line, b.end_line, b.kind, b.name.as_str())));
    Ok(out)
}

/// str.splitlines(keepends=True): a line ends at \n, \r, \r\n, \x0b, \x0c, \x1c, \x1d, \x1e, U+0085, U+2028 or U+2029.
fn split_lines(text: &str) -> Vec<&str> {
    let mut out = Vec::new();
    let mut start = 0;
    let mut it = text.char_indices().peekable();
    while let Some((i, c)) = it.next() {
        let end = match c {
            '\r' => {
                if let Some(&(_, '\n')) = it.peek() {
                    it.next();
                    i + 2
                } else {
                    i + 1
                }
            }
            '\n' | '\u{0b}' | '\u{0c}' | '\u{1c}' | '\u{1d}' | '\u{1e}' | '\u{85}' | '\u{2028}' | '\u{2029}' => i + c.len_utf8(),
            _ => continue,
        };
        out.push(&text[start..end]);
        start = end;
    }
    if start < text.len() {
        out.push(&text[start..]);
    }
    out
}

/// Python's lines[start:stop] bounds over a list of `len` items.
fn py_slice(len: usize, start: i64, stop: i64) -> (usize, usize) {
    let n = len as i64;
    let norm = |x: i64| if x < 0 { (x + n).max(0) } else { x.min(n) };
    let (s, e) = (norm(start), norm(stop));
    if e <= s { (0, 0) } else { (s as usize, e as usize) }
}

/// The spans of one file: [{kind, name, line, end_line, sha256}] in span_targets order.
pub fn spans(tree: &Value, data: &[u8]) -> Result<Value, Fail> {
    let text = std::str::from_utf8(data).map_err(|_| Fail::setup("snapshot", "a parsed file that is not UTF-8"))?;
    let lines = split_lines(text);
    let mut out = Vec::new();
    for t in targets(tree)? {
        let (s, e) = py_slice(lines.len(), t.line - 1, t.end_line);
        let joined: String = lines[s..e].concat();
        out.push(Value::Obj(vec![
            ("kind".to_string(), Value::Str(t.kind.to_string())),
            ("name".to_string(), Value::Str(t.name)),
            ("line".to_string(), Value::Int(t.line.to_string())),
            ("end_line".to_string(), Value::Int(t.end_line.to_string())),
            ("sha256".to_string(), Value::Str(sha256::hex(joined.as_bytes()))),
        ]));
    }
    Ok(Value::Arr(out))
}
