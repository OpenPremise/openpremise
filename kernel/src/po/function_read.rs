//! The function list, read once for the four makers of it (po.function_doc, po.function_item, po.function_acl_item,
//! po.function_path_item): the snapshot's `functions` section, as the served reader gates it, and each row's columns
//! as the definer lines read them. No maker of this folder but those four reads it.
//!
//! THE LIST'S WORD, the first that applies: `snapshot_not_read` where the snapshot is not handed or does not read as a
//! JSON object; `views_unknown` where its `collection` is absent or no object, or `collection.unreadable_views` is
//! absent or no list; `view_unreadable` where that list holds the text `pg_proc` (an item that is no text is passed
//! over, as the served gate writes each item as a text and none but a text writes `pg_proc`); `absent` where the
//! snapshot holds no `functions`; `not_list` where it is no list; then, row by row in the list's order, the first row
//! that is no object reads `row_not_object`, and the first of a row's eight columns (in the order `proname`, `schema`,
//! `arguments`, `prokind`, `prosecdef`, `proconfig`, `proacl`, `proowner`) that the row does not hold reads
//! `column_absent`, or, where it holds null in a column other than `proconfig` and `proacl`, `column_null`; then
//! `key_twice` where two rows hold one value at all three of `schema`, `proname` and `arguments` (values compared as
//! JSON values: texts letter for letter, numbers by their written text, an object's members in any order); then, the
//! snapshot read, the collector's word for the section where it is not whole, read from the side file's entries item
//! keyed `functions` against the list (listed.rs): `entries_unread`, `not_listed`, `twice`, `declared_absent`,
//! `unreadable`, `missing`, `unsupported`, `other`, `empty_beside_rows`, `observed_beside_none`, `rows_differ`; else
//! `complete`. Only a list read `complete` gives a row to the makers of rows.

use super::{Node, get};

/// The columns of a function row, in the served table's order; the last two of the nullable ones.
const COLUMNS: [&str; 8] = ["proname", "schema", "arguments", "prokind", "prosecdef", "proconfig", "proacl", "proowner"];

/// The columns of a function row that may hold null.
const NULLABLE: [&str; 2] = ["proconfig", "proacl"];

/// The columns PostgreSQL keeps unique together in a function list (the served reader's key of the section).
const KEY: [&str; 3] = ["schema", "proname", "arguments"];

/// The two schemas whose functions the definer lines leave out.
const SYSTEM: [&str; 2] = ["pg_catalog", "information_schema"];

/// How the snapshot's function list reads: its rows, each an object holding every column, where `complete`; else the
/// list's word.
pub(super) enum Functions<'a> {
    Complete(Vec<&'a [(String, Node)]>),
    Not(&'static str),
}

/// THE LIST'S WORD and, where it is `complete`, the rows (the module's head says how).
pub(super) fn functions<'a>(snapshot: Option<&'a [(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> Functions<'a> {
    let Some(snapshot) = snapshot else { return Functions::Not("snapshot_not_read") };
    let views = match get(snapshot, "collection") {
        Some(Node::Obj(c)) => match get(c, "unreadable_views") {
            Some(Node::Arr(a)) => a,
            _ => return Functions::Not("views_unknown"),
        },
        _ => return Functions::Not("views_unknown"),
    };
    if views.iter().any(|v| v.as_str() == Some("pg_proc")) {
        return Functions::Not("view_unreadable");
    }
    let rows = match get(snapshot, "functions") {
        None => return Functions::Not("absent"),
        Some(Node::Arr(a)) => a,
        Some(_) => return Functions::Not("not_list"),
    };
    let mut read: Vec<&[(String, Node)]> = Vec::new();
    for row in rows {
        let Node::Obj(m) = row else { return Functions::Not("row_not_object") };
        for column in COLUMNS {
            match get(m, column) {
                None => return Functions::Not("column_absent"),
                Some(Node::Null) if !NULLABLE.contains(&column) => return Functions::Not("column_null"),
                Some(_) => {}
            }
        }
        read.push(m);
    }
    for (at, one) in read.iter().enumerate() {
        if read[..at].iter().any(|other| KEY.iter().all(|c| same(get(one, c), get(other, c)))) {
            return Functions::Not("key_twice");
        }
    }
    match super::listed::word(sidecar, "functions", read.len()) {
        super::listed::WHOLE => Functions::Complete(read),
        word => Functions::Not(word),
    }
}

/// Whether two JSON values are one: of one type, texts and numbers' written texts equal, lists item by item, objects
/// of the same names each holding one value. Both none is one.
fn same(a: Option<&Node>, b: Option<&Node>) -> bool {
    match (a, b) {
        (None, None) => true,
        (Some(a), Some(b)) => node_same(a, b),
        _ => false,
    }
}

fn node_same(a: &Node, b: &Node) -> bool {
    match (a, b) {
        (Node::Null, Node::Null) => true,
        (Node::Bool(x), Node::Bool(y)) => x == y,
        (Node::Num(x), Node::Num(y)) | (Node::Str(x), Node::Str(y)) => x == y,
        (Node::Arr(x), Node::Arr(y)) => x.len() == y.len() && x.iter().zip(y).all(|(p, q)| node_same(p, q)),
        (Node::Obj(x), Node::Obj(y)) => {
            x.len() == y.len() && x.iter().all(|(k, v)| get(y, k).is_some_and(|w| node_same(v, w)))
        }
        _ => false,
    }
}

/// A column of a complete row as a text; none where it is no text.
pub(super) fn text<'a>(row: &'a [(String, Node)], column: &str) -> Option<&'a str> {
    get(row, column).and_then(Node::as_str)
}

/// The row's schema's word: `system` (pg_catalog or information_schema, letter for letter), `user`, `not_text`.
pub(super) fn schema_word(row: &[(String, Node)]) -> &'static str {
    match text(row, "schema") {
        Some(s) if SYSTEM.contains(&s) => "system",
        Some(_) => "user",
        None => "not_text",
    }
}

/// `prosecdef`'s word: `definer` (true), `invoker` (false), `not_boolean` (any other value: the served reader counts
/// such a row a definer, cautiously; the word tells it apart).
pub(super) fn definer_word(row: &[(String, Node)]) -> &'static str {
    match get(row, "prosecdef") {
        Some(Node::Bool(true)) => "definer",
        Some(Node::Bool(false)) => "invoker",
        _ => "not_boolean",
    }
}

/// THE OWN PATH, of `proconfig`: (word, names). `config_not_list` where `proconfig` is neither null nor a list;
/// `not_set` where it is null or no text item of the list begins `search_path=` (ASCII letters in any case); else the
/// text after the first `=` of the LAST such item is the path's text, and it reads `withheld` where, its leading
/// spaces taken off, it begins `<withheld` or `[collect_pg:` (the collector's markers) or a name the splitter reads
/// is the collector's withheld text (mod.rs, `name_withheld`), `unsplit` where the
/// identifier splitter does not read it (`split_path`), else `set` with the names. An item of the list that is no
/// text is passed over: it is no setting.
pub(super) fn own_path(row: &[(String, Node)]) -> (&'static str, Vec<String>) {
    let items = match get(row, "proconfig") {
        Some(Node::Null) => return ("not_set", Vec::new()),
        Some(Node::Arr(a)) => a,
        _ => return ("config_not_list", Vec::new()),
    };
    const KEY: &str = "search_path=";
    let text = items
        .iter()
        .filter_map(Node::as_str)
        .filter(|t| t.len() >= KEY.len() && t.is_char_boundary(KEY.len()) && t[..KEY.len()].eq_ignore_ascii_case(KEY))
        .last()
        .map(|t| &t[KEY.len()..]);
    let Some(text) = text else { return ("not_set", Vec::new()) };
    let lead = text.trim_start_matches(space);
    if lead.starts_with("<withheld") || lead.starts_with("[collect_pg:") {
        return ("withheld", Vec::new());
    }
    match split_path(text) {
        // a name of the path that is the collector's withheld text names no schema: the path is not read by name
        Some(names) if names.iter().any(|n| super::name_withheld(n)) => ("withheld", Vec::new()),
        Some(names) => ("set", names),
        None => ("unsplit", Vec::new()),
    }
}

/// A space as the served reader's splitter judges one (Python's `str.isspace`): a sign of Unicode's White_Space, or
/// one of the four separators U+001C to U+001F.
fn space(c: char) -> bool {
    c.is_whitespace() || ('\u{1c}'..='\u{1f}').contains(&c)
}

/// THE IDENTIFIER SPLITTER, the served reader's (PostgreSQL's SplitIdentifierString on a comma): names parted by a
/// comma, spaces around each passed over; a name in double quotes kept as written, `""` within it one quote, and
/// able to hold a comma or a space; any other name runs to a comma or a space and is folded to lower case, and is
/// not read where it is empty or holds a sign outside ASCII; a name of more than 63 bytes is not read; a text of
/// spaces alone is the empty list; a comma with no name after it is not read. A quoted empty name names no schema and
/// is dropped; where one was dropped and `pg_catalog` is not among the names, `pg_catalog` is placed first. None
/// where the text is not read.
pub(super) fn split_path(text: &str) -> Option<Vec<String>> {
    let t: Vec<char> = text.chars().collect();
    let n = t.len();
    let mut i = 0;
    let (mut out, mut dropped) = (Vec::new(), false);
    while i < n && space(t[i]) {
        i += 1;
    }
    if i == n {
        return Some(out);
    }
    loop {
        let name: String;
        if t[i] == '"' {
            i += 1;
            let mut s = String::new();
            loop {
                let j = (i..n).find(|&j| t[j] == '"')?;
                s.extend(&t[i..j]);
                if j + 1 < n && t[j + 1] == '"' {
                    s.push('"');
                    i = j + 2;
                    continue;
                }
                i = j + 1;
                break;
            }
            dropped = dropped || s.is_empty();
            name = s;
        } else {
            let j = (i..n).find(|&j| t[j] == ',' || space(t[j])).unwrap_or(n);
            let s: String = t[i..j].iter().collect();
            if s.is_empty() || !s.is_ascii() {
                return None;
            }
            name = s.to_ascii_lowercase();
            i = j;
        }
        if name.len() > 63 {
            return None;
        }
        if !name.is_empty() {
            out.push(name);
        }
        while i < n && space(t[i]) {
            i += 1;
        }
        if i == n {
            if dropped && !out.iter().any(|s| s == "pg_catalog") {
                out.insert(0, "pg_catalog".to_string());
            }
            return Some(out);
        }
        if t[i] != ',' {
            return None;
        }
        i += 1;
        while i < n && space(t[i]) {
            i += 1;
        }
        if i == n {
            return None;
        }
    }
}

/// THE ACCESS LIST, of `proacl`: (word, items). `null` where it is null (the default: PUBLIC executes); `not_list`
/// where it is neither null nor a list (the served reader splits a text's array form; this reader does not);
/// `empty` for an empty list; `item_unread` where an item is no text or one the access item's grammar does not read
/// (mod.rs, `access_item`: as for the schemas' lists, the unquoted word PUBLIC among them); else `listed` with each
/// item's (execute, to_all): whether its PRIVILEGES hold the letter `X`, whether its GRANTEE is the empty text.
pub(super) fn acl(row: &[(String, Node)]) -> (&'static str, Vec<(bool, bool)>) {
    let items = match get(row, "proacl") {
        Some(Node::Null) => return ("null", Vec::new()),
        Some(Node::Arr(a)) => a,
        _ => return ("not_list", Vec::new()),
    };
    if items.is_empty() {
        return ("empty", Vec::new());
    }
    let read: Option<Vec<(bool, bool)>> = items
        .iter()
        .map(|v| {
            let item = v.as_str()?;
            let (_, to_all) = super::access_item(item)?;
            // the grammar holds exactly one `=` and one `/`, the `=` first: PRIVILEGES lie between them
            let privileges = item.split_once('=')?.1.split_once('/')?.0;
            Some((privileges.contains('X'), to_all))
        })
        .collect();
    match read {
        Some(items) => ("listed", items),
        None => ("item_unread", Vec::new()),
    }
}
