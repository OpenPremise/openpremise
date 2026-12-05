//! The observed PostgreSQL profile's fact-makers, the folder named by its kinds file's prefix `po`: the list of steps
//! (`STEPS`), in the order of making, and one module a maker. Each maker reads the profile's input as the driver hands
//! it (trunk/step.rs, `Input::Po`) and the checked vocabulary list, and nothing else: no table, no rule set, no facts
//! document, no file and no clock; it calls no function of the evaluator, holds no state between calls, gives no fact
//! an id and no gap an index, and changes no fact an earlier step made. Nothing the customer wrote stops a maker: for
//! that it writes the closed word the kind's paper gives. A maker stops only on a fault of ours: the checked list holds
//! its kind with operands its code does not know, the driver hands it another stage's input, or, for the two makers
//! of the major (po.major_doc and po.major), the roster file the entry hands is not of its form or its rosters do not
//! name one major each (`rosters`).
//!
//! A JSON file of the bundle is read by the reader of this folder (`read`), from its bytes as sent: no byte is changed
//! before or during the read. It reads by the JSON grammar: a number is kept as its written text and judged only as
//! well formed or not and, where it is an integer as written (no fraction, no exponent), by the count of its digits,
//! the sign aside: more than `MAX_INT_DIGITS` is not JSON to this reader, at any depth. Nothing of a number's value
//! is read. A name written twice in one object, at any depth, is not JSON to this reader (two names are one where
//! they spell the same text, escapes read); a byte-order mark, a lone surrogate escape and bytes that are no UTF-8
//! are not JSON. A file whose lists and objects stand nested more than `MAX_NESTING` deep is not JSON to this reader,
//! which holds its open lists and objects in a list of its own, so that no file the customer hands reaches the stack
//! by its nesting.

use std::collections::BTreeSet;

use crate::eval::kinds::KindList;
use crate::trunk::step::{Entry, Input, Optional, PoInput, Stop};

mod extension;
mod major;
mod major_doc;
mod member_doc;
mod member_named;
mod collector;
mod collection_privilege;
mod cve_precondition;
mod membership_row;
#[cfg(test)]
mod planted_ef;
#[cfg(test)]
mod planted_withheld;
#[cfg(test)]
mod stack_terms_tests;
mod policy_doc;
mod policy_item;
mod policy_role;
mod raw_file;
mod release;
mod release_num;
mod role_row;
mod schema_acl_item;
mod sd4_doc;
mod setting;
mod su4_doc;
mod relation;
mod relation_acl_item;
mod relation_base;
#[cfg(test)]
mod relation_tests;
// the schema and database access lists' makers and the reading they share
mod access_lists;
mod database_doc;
mod database_grant;
mod database_row;
mod schema_doc;
mod schema_grant;
mod schema_row;
mod tls_doc;
mod function_read;
mod function_doc;
mod function_item;
mod function_acl_item;
mod function_path_item;
#[cfg(test)]
mod function_tests;
mod section_read;
mod repl_doc;
mod repl_item;
mod listed;
#[cfg(test)]
mod whole_list_tests;
#[cfg(test)]
mod priv_tests;
#[cfg(test)]
mod mend_tests;
#[cfg(test)]
mod withheld_rest_tests;
#[cfg(test)]
mod member_withheld_tests;
mod priv_read;
mod priv_query;
mod priv_answer;
mod priv_doc;

/// The steps' names: a closed list in code, never taken from an input. A later step's name is a later member.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    RawFile,
    Sd4Doc,
    SchemaAclItem,
    Release,
    ReleaseNum,
    MajorDoc,
    Su4Doc,
    MembershipRow,
    Major,
    Relation,
    RelationAclItem,
    RelationBase,
    SchemaDoc,
    SchemaRow,
    SchemaGrant,
    DatabaseDoc,
    DatabaseRow,
    DatabaseGrant,
    Setting,
    TlsDoc,
    Extension,
    FunctionDoc,
    FunctionItem,
    FunctionAclItem,
    FunctionPathItem,
    SectionRead,
    ReplDoc,
    ReplItem,
    MemberNamed,
    MemberDoc,
    PolicyItem,
    PolicyRole,
    PolicyDoc,
    RoleRow,
    CvePrecondition,
    Collector,
    CollectionPrivilege,
    PrivQuery,
    PrivAnswer,
    PrivDoc,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::RawFile => "raw_file",
            Name::Sd4Doc => "sd4_doc",
            Name::SchemaAclItem => "schema_acl_item",
            Name::Release => "release",
            Name::ReleaseNum => "release_num",
            Name::MajorDoc => "major_doc",
            Name::Su4Doc => "su4_doc",
            Name::MembershipRow => "membership_row",
            Name::Major => "major",
            Name::Relation => "relation",
            Name::RelationAclItem => "relation_acl_item",
            Name::RelationBase => "relation_base",
            Name::SchemaDoc => "schema_doc",
            Name::SchemaRow => "schema_row",
            Name::SchemaGrant => "schema_grant",
            Name::DatabaseDoc => "database_doc",
            Name::DatabaseRow => "database_row",
            Name::DatabaseGrant => "database_grant",
            Name::Setting => "setting",
            Name::TlsDoc => "tls_doc",
            Name::Extension => "extension",
            Name::FunctionDoc => "function_doc",
            Name::FunctionItem => "function_item",
            Name::FunctionAclItem => "function_acl_item",
            Name::FunctionPathItem => "function_path_item",
            Name::SectionRead => "section_read",
            Name::ReplDoc => "repl_doc",
            Name::ReplItem => "repl_item",
            Name::MemberNamed => "member_named",
            Name::MemberDoc => "member_doc",
            Name::PolicyItem => "policy_item",
            Name::PolicyRole => "policy_role",
            Name::PolicyDoc => "policy_doc",
            Name::RoleRow => "role_row",
            Name::CvePrecondition => "cve_precondition",
            Name::Collector => "collector",
            Name::CollectionPrivilege => "collection_privilege",
            Name::PrivQuery => "priv_query",
            Name::PrivAnswer => "priv_answer",
            Name::PrivDoc => "priv_doc",
        }
    }
}

/// The list of steps, in the order of making: one entry a step, its name, its maker's module, its function and the
/// earlier steps whose facts it reads.
pub const STEPS: &[Entry] = &[
    Entry { name: Name::RawFile.word(), module: "po/raw_file.rs", step: raw_file::make, reads: &[] },
    Entry { name: Name::Sd4Doc.word(), module: "po/sd4_doc.rs", step: sd4_doc::make, reads: &[] },
    Entry {
        name: Name::SchemaAclItem.word(),
        module: "po/schema_acl_item.rs",
        step: schema_acl_item::make,
        reads: &[],
    },
    Entry { name: Name::Release.word(), module: "po/release.rs", step: release::make, reads: &[] },
    Entry { name: Name::ReleaseNum.word(), module: "po/release_num.rs", step: release_num::make, reads: &[] },
    Entry { name: Name::MajorDoc.word(), module: "po/major_doc.rs", step: major_doc::make, reads: &[] },
    Entry { name: Name::Su4Doc.word(), module: "po/su4_doc.rs", step: su4_doc::make, reads: &[] },
    Entry {
        name: Name::MembershipRow.word(),
        module: "po/membership_row.rs",
        step: membership_row::make,
        reads: &[],
    },
    Entry { name: Name::Major.word(), module: "po/major.rs", step: major::make, reads: &[] },
    Entry { name: Name::Relation.word(), module: "po/relation.rs", step: relation::make, reads: &[] },
    Entry {
        name: Name::RelationAclItem.word(),
        module: "po/relation_acl_item.rs",
        step: relation_acl_item::make,
        reads: &[],
    },
    Entry { name: Name::RelationBase.word(), module: "po/relation_base.rs", step: relation_base::make, reads: &[] },
    Entry { name: Name::SchemaDoc.word(), module: "po/schema_doc.rs", step: schema_doc::make, reads: &[] },
    Entry { name: Name::SchemaRow.word(), module: "po/schema_row.rs", step: schema_row::make, reads: &[] },
    Entry { name: Name::SchemaGrant.word(), module: "po/schema_grant.rs", step: schema_grant::make, reads: &[] },
    Entry { name: Name::DatabaseDoc.word(), module: "po/database_doc.rs", step: database_doc::make, reads: &[] },
    Entry { name: Name::DatabaseRow.word(), module: "po/database_row.rs", step: database_row::make, reads: &[] },
    Entry {
        name: Name::DatabaseGrant.word(),
        module: "po/database_grant.rs",
        step: database_grant::make,
        reads: &[],
    },
    Entry { name: Name::Setting.word(), module: "po/setting.rs", step: setting::make, reads: &[] },
    Entry { name: Name::TlsDoc.word(), module: "po/tls_doc.rs", step: tls_doc::make, reads: &[] },
    Entry { name: Name::Extension.word(), module: "po/extension.rs", step: extension::make, reads: &[] },
    Entry { name: Name::FunctionDoc.word(), module: "po/function_doc.rs", step: function_doc::make, reads: &[] },
    Entry { name: Name::FunctionItem.word(), module: "po/function_item.rs", step: function_item::make, reads: &[] },
    Entry {
        name: Name::FunctionAclItem.word(),
        module: "po/function_acl_item.rs",
        step: function_acl_item::make,
        reads: &[],
    },
    Entry {
        name: Name::FunctionPathItem.word(),
        module: "po/function_path_item.rs",
        step: function_path_item::make,
        reads: &[],
    },
    Entry { name: Name::SectionRead.word(), module: "po/section_read.rs", step: section_read::make, reads: &[] },
    Entry { name: Name::ReplDoc.word(), module: "po/repl_doc.rs", step: repl_doc::make, reads: &[] },
    Entry { name: Name::ReplItem.word(), module: "po/repl_item.rs", step: repl_item::make, reads: &[] },
    Entry { name: Name::MemberNamed.word(), module: "po/member_named.rs", step: member_named::make, reads: &[] },
    Entry { name: Name::MemberDoc.word(), module: "po/member_doc.rs", step: member_doc::make, reads: &[] },
    Entry { name: Name::PolicyItem.word(), module: "po/policy_item.rs", step: policy_item::make, reads: &[] },
    Entry { name: Name::PolicyRole.word(), module: "po/policy_role.rs", step: policy_role::make, reads: &[] },
    Entry { name: Name::PolicyDoc.word(), module: "po/policy_doc.rs", step: policy_doc::make, reads: &[] },
    Entry { name: Name::RoleRow.word(), module: "po/role_row.rs", step: role_row::make, reads: &[] },
    Entry {
        name: Name::CvePrecondition.word(),
        module: "po/cve_precondition.rs",
        step: cve_precondition::make,
        reads: &[],
    },
    Entry { name: Name::Collector.word(), module: "po/collector.rs", step: collector::make, reads: &[] },
    Entry {
        name: Name::CollectionPrivilege.word(),
        module: "po/collection_privilege.rs",
        step: collection_privilege::make,
        reads: &[],
    },
    Entry { name: Name::PrivQuery.word(), module: "po/priv_query.rs", step: priv_query::make, reads: &[] },
    Entry { name: Name::PrivAnswer.word(), module: "po/priv_answer.rs", step: priv_answer::make, reads: &[] },
    Entry { name: Name::PrivDoc.word(), module: "po/priv_doc.rs", step: priv_doc::make, reads: &[] },
];

/// The profile's input, or a stop where the driver hands another stage's.
fn input(given: &Input) -> Result<&PoInput, Stop> {
    match given {
        Input::Po(p) => Ok(p),
        Input::Pd(_) => Err(Stop),
        Input::My(_) => Err(Stop),
        Input::Ho(_) => Err(Stop),
        Input::Py(_) => Err(Stop),
        Input::Js(_) | Input::Express { .. } => Err(Stop),
    }
}

/// A stop where the checked list does not hold the kind with exactly these operands in this order: the step's code
/// knows no other form of its kind.
fn known(kinds: &KindList, kind: &str, operands: &[&str]) -> Result<(), Stop> {
    let decl = kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let names: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).collect();
    if names == operands { Ok(()) } else { Err(Stop) }
}

/// A file of the input: its bytes where handed.
fn handed(o: &Optional) -> Option<&[u8]> {
    match o {
        Optional::Handed(b) => Some(b),
        Optional::NotHanded => None,
    }
}

/// How a JSON file of the bundle reads: none where it is not handed; else its read by this folder's reader, none
/// within where its bytes are not one JSON value by the JSON grammar, write a name twice in one object or write an
/// integer of more than `MAX_INT_DIGITS` digits (`read`).
fn read_json(o: &Optional) -> Option<Option<Node>> {
    handed(o).map(read)
}

/// The greatest depth of lists and objects a JSON file of the bundle is read at (the file's top value at depth 1): a
/// file nested deeper is not read (`unreadable`). It is a bound of this folder's reader alone.
const MAX_NESTING: usize = 256;

/// The most digits, the sign aside, of an integer as written (no fraction, no exponent) that this folder's reader
/// reads; a file holding an integer of more is not read (`unreadable`). It is the figure and the count of the tree's
/// own JSON reader (kernel/src/json.rs, `MAX_INT_DIGITS`, line 94, counted at line 245: the integer's written length
/// less its sign), held here as this folder's own constant: CPython's default int_max_str_digits. Only the written
/// length is counted; nothing of the number's value is read.
const MAX_INT_DIGITS: usize = 4300;

/// A JSON file's members where it reads as a JSON object; none otherwise.
fn object(o: &Optional) -> Option<Vec<(String, Node)>> {
    match read_json(o) {
        Some(Some(Node::Obj(m))) => Some(m),
        _ => None,
    }
}

// ---- a JSON file as read by this folder's reader

/// One value of a JSON file as sent. A number keeps its written text. A number, like `true` and `false`, is read by
/// its JSON type (`sent`) and as no text, no list and no object (the reader has judged its form and, for an integer,
/// the count of its digits); `major_number` reads `server.server_version_num` only as a JSON text of ASCII digits,
/// never as a JSON number; and one place alone reads which of `true` and `false` a boolean is: a roles row's
/// `rolcanlogin` and `rolsuper` (`roles`).
#[derive(Debug)]
enum Node {
    Null,
    Bool(bool),
    Num(String),
    Str(String),
    Arr(Vec<Node>),
    Obj(Vec<(String, Node)>),
}

impl Node {
    /// The value at `key` of an object; none for a missing key or a value that is no object.
    fn get(&self, key: &str) -> Option<&Node> {
        match self {
            Node::Obj(m) => get(m, key),
            _ => None,
        }
    }

    /// The value's JSON type as the kinds' closed words name it: `object`, `list`, `string`, `number` (a whole number
    /// among them), `boolean` or `null`.
    fn sent(&self) -> &'static str {
        match self {
            Node::Null => "null",
            Node::Bool(_) => "boolean",
            Node::Num(_) => "number",
            Node::Str(_) => "string",
            Node::Arr(_) => "list",
            Node::Obj(_) => "object",
        }
    }

    /// The text of a text value; none for any other value.
    fn as_str(&self) -> Option<&str> {
        match self {
            Node::Str(t) => Some(t),
            _ => None,
        }
    }
}

/// The value at `key` among an object's members: the one place of that name (the reader reads no object that writes
/// a name twice).
fn get<'a>(m: &'a [(String, Node)], key: &str) -> Option<&'a Node> {
    m.iter().find(|(k, _)| k == key).map(|(_, v)| v)
}

/// A list or an object still open while the reader reads its members; an object's names read so far, in an ordered
/// set beside its members, so that a name already seen is found without walking the members; its name awaiting its
/// value.
enum Open {
    Arr(Vec<Node>),
    Obj(Vec<(String, Node)>, BTreeSet<String>, String),
}

/// The reader: the bytes as sent as one JSON value by the JSON grammar (RFC 8259), white space around it, or none.
/// None for bytes that are no UTF-8 (a byte-order mark included, which is no JSON), anything of no JSON form, a number
/// not well formed (a leading zero, a plus sign, no integer part, no digit after the point or after the exponent), a
/// integer as written (no fraction, no exponent) of more than `MAX_INT_DIGITS` digits, the sign aside, a constant that
/// is no JSON (NaN, Infinity), a raw control character or a lone surrogate escape in a text, and lists and objects
/// nested more than `MAX_NESTING` deep, and a name written twice in one object at any depth (the names compared as the
/// texts they spell). Nothing is written to the bytes and no copy of them is made; open lists and objects stand in the
/// list `stack`, so the reader does not recurse.
fn read(bytes: &[u8]) -> Option<Node> {
    let s = std::str::from_utf8(bytes).ok()?;
    let mut r = Reader { s, b: s.as_bytes(), i: 0 };
    let mut stack: Vec<Open> = Vec::new();
    'value: loop {
        // a value starts here; a list or an object here stands at depth stack.len() + 1
        r.ws();
        let mut done = match r.peek()? {
            c @ (b'{' | b'[') => {
                if stack.len() + 1 > MAX_NESTING {
                    return None;
                }
                r.i += 1;
                r.ws();
                if c == b'{' {
                    if r.peek()? == b'}' {
                        r.i += 1;
                        Node::Obj(Vec::new())
                    } else {
                        let key = r.key()?;
                        stack.push(Open::Obj(Vec::new(), BTreeSet::new(), key));
                        continue 'value;
                    }
                } else if r.peek()? == b']' {
                    r.i += 1;
                    Node::Arr(Vec::new())
                } else {
                    stack.push(Open::Arr(Vec::new()));
                    continue 'value;
                }
            }
            _ => r.scalar()?,
        };
        // the value `done` is whole: hand it to the list or object it stands in, closing each that ends here
        loop {
            r.ws();
            let Some(top) = stack.last_mut() else {
                return if r.i == r.b.len() { Some(done) } else { None };
            };
            match top {
                Open::Arr(items) => {
                    items.push(done);
                    match r.peek()? {
                        b',' => {
                            r.i += 1;
                            continue 'value;
                        }
                        b']' => r.i += 1,
                        _ => return None,
                    }
                }
                Open::Obj(members, seen, key) => {
                    let k = std::mem::take(key);
                    // a name written twice in one object: the file is no JSON to this reader
                    if !seen.insert(k.clone()) {
                        return None;
                    }
                    members.push((k, done));
                    match r.peek()? {
                        b',' => {
                            r.i += 1;
                            r.ws();
                            *key = r.key()?;
                            continue 'value;
                        }
                        b'}' => r.i += 1,
                        _ => return None,
                    }
                }
            }
            done = match stack.pop()? {
                Open::Arr(items) => Node::Arr(items),
                Open::Obj(members, _, _) => Node::Obj(members),
            };
        }
    }
}

/// The reader's place in the bytes; it reads them and writes nothing.
struct Reader<'a> {
    s: &'a str,
    b: &'a [u8],
    i: usize,
}

impl Reader<'_> {
    fn ws(&mut self) {
        while self.i < self.b.len() && matches!(self.b[self.i], b' ' | b'\t' | b'\n' | b'\r') {
            self.i += 1;
        }
    }

    fn peek(&self) -> Option<u8> {
        self.b.get(self.i).copied()
    }

    /// A name, then its colon.
    fn key(&mut self) -> Option<String> {
        if self.peek()? != b'"' {
            return None;
        }
        let k = self.text()?;
        self.ws();
        if self.peek()? != b':' {
            return None;
        }
        self.i += 1;
        Some(k)
    }

    fn scalar(&mut self) -> Option<Node> {
        match self.peek()? {
            b'"' => Some(Node::Str(self.text()?)),
            b't' => self.literal("true", Node::Bool(true)),
            b'f' => self.literal("false", Node::Bool(false)),
            b'n' => self.literal("null", Node::Null),
            b'-' | b'0'..=b'9' => self.number(),
            // NaN, Infinity, a plus sign, a point and anything else: no JSON
            _ => None,
        }
    }

    fn literal(&mut self, word: &str, n: Node) -> Option<Node> {
        if self.s[self.i..].starts_with(word) {
            self.i += word.len();
            Some(n)
        } else {
            None
        }
    }

    fn digits(&mut self) -> usize {
        let start = self.i;
        while matches!(self.peek(), Some(b'0'..=b'9')) {
            self.i += 1;
        }
        self.i - start
    }

    /// A number as JSON writes it, kept as its written text: `-`, then `0` or a digit not 0 and digits, then a point
    /// and one or more digits, then `e` or `E`, a sign, and one or more digits. A digit after a leading `0` is left
    /// for the caller, which finds no JSON there. An integer as written, with no point and no exponent after its
    /// digits, of more than `MAX_INT_DIGITS` digits, the sign aside, is none: its length is counted as the digits are
    /// read, and nothing of its value is read.
    fn number(&mut self) -> Option<Node> {
        let start = self.i;
        if self.peek() == Some(b'-') {
            self.i += 1;
        }
        let int_digits = match self.peek()? {
            b'0' => {
                self.i += 1;
                1
            }
            b'1'..=b'9' => self.digits(),
            _ => return None,
        };
        // an integer as written of more digits than the tree's own reader reads: the file is no JSON to this reader
        if int_digits > MAX_INT_DIGITS && !matches!(self.peek(), Some(b'.' | b'e' | b'E')) {
            return None;
        }
        if self.peek() == Some(b'.') {
            self.i += 1;
            if self.digits() == 0 {
                return None;
            }
        }
        if matches!(self.peek(), Some(b'e' | b'E')) {
            self.i += 1;
            if matches!(self.peek(), Some(b'+' | b'-')) {
                self.i += 1;
            }
            if self.digits() == 0 {
                return None;
            }
        }
        Some(Node::Num(self.s[start..self.i].to_string()))
    }

    fn hex4(&mut self) -> Option<u32> {
        let h = self.s.get(self.i..self.i + 4)?;
        if !h.bytes().all(|c| c.is_ascii_hexdigit()) {
            return None;
        }
        self.i += 4;
        u32::from_str_radix(h, 16).ok()
    }

    /// A text, its quotes included: a raw control character is no JSON; an escape `\uXXXX` is its character, a pair
    /// of escapes one character of two halves, and a half with no partner no JSON.
    fn text(&mut self) -> Option<String> {
        self.i += 1;
        let mut out = String::new();
        loop {
            let run = self.i;
            while self.i < self.b.len() && !matches!(self.b[self.i], b'"' | b'\\' | 0x00..=0x1f) {
                self.i += 1;
            }
            out.push_str(&self.s[run..self.i]);
            match self.peek()? {
                b'"' => {
                    self.i += 1;
                    return Some(out);
                }
                b'\\' => {
                    self.i += 1;
                    let c = self.peek()?;
                    self.i += 1;
                    let ch = match c {
                        b'"' => '"',
                        b'\\' => '\\',
                        b'/' => '/',
                        b'b' => '\u{08}',
                        b'f' => '\u{0c}',
                        b'n' => '\n',
                        b'r' => '\r',
                        b't' => '\t',
                        b'u' => {
                            let hi = self.hex4()?;
                            let cp = if (0xD800..0xDC00).contains(&hi) {
                                if self.b.get(self.i) != Some(&b'\\') || self.b.get(self.i + 1) != Some(&b'u') {
                                    return None;
                                }
                                self.i += 2;
                                let lo = self.hex4()?;
                                if !(0xDC00..0xE000).contains(&lo) {
                                    return None;
                                }
                                0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00)
                            } else {
                                hi
                            };
                            // a lone second half (0xDC00 to 0xDFFF) is no character
                            char::from_u32(cp)?
                        }
                        _ => return None,
                    };
                    out.push(ch);
                }
                _ => return None,
            }
        }
    }
}


/// The bundle's own word that the snapshot's `schemas` section was read whole: the section's list word
/// (`list_word`) of the key `schemas` and the view `pg_namespace`.
fn schemas_word(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> &'static str {
    list_word(snapshot, sidecar, "schemas", "pg_namespace")
}

/// THE LIST WORD, the bundle's own word that the snapshot's section `key`, read from the server's view `view`, was
/// read whole, the first that applies: `views_unknown` where the snapshot does not read as a JSON object, or its
/// `collection` is absent or no object, or `collection.unreadable_views` is absent, no list, or a list holding an
/// item that is no text (only a list of texts gives the names of the views not read); `view_unreadable` where that
/// list of texts holds the text `view`; `entries_unread` where the side file is not handed, does not read as a JSON
/// object, or its `entries` is absent or no list; `not_listed` where no item of `entries` is an object whose `key` is
/// the text `key`; `twice` where two or more are; that item's `status` where it is one of the four words not whole,
/// and `other` for any other value, absent, null or no text among them; then the pair and the rows, against the
/// snapshot's list at `key` (no list counts none): `empty_beside_rows`, `observed_beside_none`, `rows_absent`,
/// `rows_differ`; else the status, `observed` or `observed_empty`, the only words read whole (`whole`). The decision
/// after the view words is the one function's (listed.rs, `decide`): silence is never whole.
fn list_word(
    snapshot: Option<&[(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
    key: &str,
    view: &str,
) -> &'static str {
    if let Some(word) = views_word(snapshot, view) {
        return word;
    }
    use listed::Decision as D;
    let count = section(snapshot, key).map_or(0, <[Node]>::len);
    match listed::decide(sidecar, key, count) {
        D::EntriesUnread => "entries_unread",
        D::NotListed => "not_listed",
        D::Twice => "twice",
        D::Status(w) => w,
        D::Other => "other",
        D::EmptyBesideRows => "empty_beside_rows",
        D::ObservedBesideNone => "observed_beside_none",
        D::RowsAbsent => "rows_absent",
        D::RowsNull | D::RowsNotCount | D::RowsDiffer => "rows_differ",
        D::Whole(status) => status,
    }
}

/// The snapshot's word that its view `view` was read, the first two words of `list_word`: `views_unknown` where the
/// snapshot does not read as a JSON object, or its `collection` is absent or no object, or its
/// `collection.unreadable_views` is absent, no list, or a list holding an item that is no text; `view_unreadable`
/// where that list holds the text `view`; none where the view was read.
fn views_word(snapshot: Option<&[(String, Node)]>, view: &str) -> Option<&'static str> {
    let views = match snapshot.and_then(|s| get(s, "collection")) {
        Some(Node::Obj(c)) => match get(c, "unreadable_views") {
            Some(Node::Arr(a)) if a.iter().all(|v| v.as_str().is_some()) => a,
            _ => return Some("views_unknown"),
        },
        _ => return Some("views_unknown"),
    };
    if views.iter().any(|v| v.as_str() == Some(view)) {
        return Some("view_unreadable");
    }
    None
}

/// THE PAIR LIST WORD of the memberships by name and the policies (COMMON-3 rule 8): the snapshot's view word
/// (`views_word`) where the view was not read; else THE WHOLE-LIST READING shared with the other families
/// (listed.rs, `word`) of the side file's item keyed `key` AGAINST the snapshot's list at `key` (no list counts
/// none), where that reading is not `whole`: `entries_unread`, `not_listed`, `twice`, the status words
/// `declared_absent`, `unreadable`, `missing`, `unsupported`, `other`, and the pair's and rows' words
/// `empty_beside_rows`, `observed_beside_none` and `rows_differ`; and where it is whole, the collector's status that
/// made it so: `observed` beside rows, `observed_empty` beside none. Only those two read whole (`whole`).
fn pair_list_word(
    snapshot: Option<&[(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
    key: &str,
    view: &str,
) -> &'static str {
    if let Some(word) = views_word(snapshot, view) {
        return word;
    }
    let count = section(snapshot, key).map_or(0, <[Node]>::len);
    match listed::word(sidecar, key, count) {
        listed::WHOLE if count == 0 => "observed_empty",
        listed::WHOLE => "observed",
        word => word,
    }
}

/// Whether a list word (`list_word`, `pair_list_word`) is the collector's word that the list was read whole.
fn whole(word: &str) -> bool {
    matches!(word, "observed" | "observed_empty")
}

/// The snapshot's section `key` as read, for the makers of the memberships by name and the policies: `Unread` where
/// the snapshot does not read as a JSON object or holds no list at `key`; `RowUnreadable` where an item is no object
/// or lacks a text at one of `texts`; else `Complete`, each row's members in the list's order (an empty list is
/// complete). The list itself, where there is one, is beside the word (`section`).
enum Rows<'a> {
    Unread,
    RowUnreadable,
    Complete(Vec<&'a [(String, Node)]>),
}

/// The snapshot's list at `key`, where the snapshot reads as a JSON object and holds a list there.
fn section<'a>(snapshot: Option<&'a [(String, Node)]>, key: &str) -> Option<&'a [Node]> {
    match snapshot.and_then(|s| get(s, key)) {
        Some(Node::Arr(a)) => Some(a),
        _ => None,
    }
}

fn rows<'a>(snapshot: Option<&'a [(String, Node)]>, key: &str, texts: &[&str]) -> Rows<'a> {
    let Some(items) = section(snapshot, key) else { return Rows::Unread };
    let read: Option<Vec<&[(String, Node)]>> = items
        .iter()
        .map(|r| match r {
            Node::Obj(m) if texts.iter().all(|t| get(m, t).and_then(Node::as_str).is_some()) => Some(m.as_slice()),
            _ => None,
        })
        .collect();
    match read {
        Some(r) => Rows::Complete(r),
        None => Rows::RowUnreadable,
    }
}

/// The word of a value that is a boolean as sent: `true`, `false`, `null`, `absent` (no key) or `not_boolean`.
fn bool_word(at: Option<&Node>) -> &'static str {
    match at {
        None => "absent",
        Some(Node::Null) => "null",
        Some(Node::Bool(true)) => "true",
        Some(Node::Bool(false)) => "false",
        Some(_) => "not_boolean",
    }
}

/// The snapshot's `schemas` list where the snapshot reads as a JSON object and holds it as a list; none otherwise.
fn schemas(snapshot: Option<&[(String, Node)]>) -> Option<&[Node]> {
    match snapshot.and_then(|s| get(s, "schemas")) {
        Some(Node::Arr(a)) => Some(a),
        _ => None,
    }
}

/// A row's `nspname` where the row is an object and its `nspname` a text; none otherwise.
fn nspname(row: &Node) -> Option<&str> {
    match row {
        Node::Obj(m) => get(m, "nspname").and_then(Node::as_str),
        _ => None,
    }
}

/// An access list read whole: where `nspacl` is a list of texts every one of which THE ACCESS ITEM's GRAMMAR reads,
/// each item's (create, to_all) in the list's order; none otherwise (an empty list is read whole, with no item).
fn acl_read(nspacl: &Node) -> Option<Vec<(bool, bool)>> {
    match nspacl {
        Node::Arr(a) => a.iter().map(|v| v.as_str().and_then(access_item)).collect(),
        _ => None,
    }
}

/// THE ACCESS ITEM's GRAMMAR: `GRANTEE=PRIVILEGES/GRANTOR`, exactly one `=` and exactly one `/`, the `=` before the
/// `/`. GRANTEE is the empty text, a text in double quotes at least three signs long, or a text holding no double
/// quote that is not the word `PUBLIC` in any letter case (ASCII letters: an item whose GRANTEE is that word names a
/// role of that name, as the vendor's `putid` writes it, and is not read, the role lists refusing such a role;
/// `"PUBLIC"` in double quotes is a role's name and is read); PRIVILEGES one or more ASCII letters, each perhaps
/// followed by one `*`; GRANTOR a text in double quotes at least three signs long, or a non-empty text holding no
/// double quote. Where it reads the item: (whether PRIVILEGES holds the letter `C`, whether GRANTEE is empty).
/// Nothing is unescaped and no name is kept.
fn access_item(item: &str) -> Option<(bool, bool)> {
    if item.matches('=').count() != 1 || item.matches('/').count() != 1 {
        return None;
    }
    let (grantee, rest) = item.split_once('=')?;
    let (privileges, grantor) = rest.split_once('/')?;
    let quoted = |s: &str| s.chars().count() >= 3 && s.starts_with('"') && s.ends_with('"');
    let plain = |s: &str| !s.contains('"');
    if !(grantee.is_empty() || quoted(grantee) || plain(grantee)) {
        return None;
    }
    // the word PUBLIC, not in double quotes, in any letter case: the vendor's source (acl.c `putid` at REL_14_0,
    // REL_17_0 and REL_18_0) writes a role's name without quotes where every sign is safe, so such an item names a
    // ROLE called PUBLIC, and all roles are the empty grantee. The role lists refuse a role of that name, so the
    // item is not read here either
    if !quoted(grantee) && grantee.eq_ignore_ascii_case("PUBLIC") {
        return None;
    }
    if grantor.is_empty() || !(quoted(grantor) || plain(grantor)) {
        return None;
    }
    let p = privileges.as_bytes();
    let mut i = 0;
    while i < p.len() {
        if !p[i].is_ascii_alphabetic() {
            return None;
        }
        i += 1;
        if p.get(i) == Some(&b'*') {
            i += 1;
        }
    }
    if p.is_empty() {
        return None;
    }
    Some((privileges.contains('C'), grantee.is_empty()))
}

// ---- the release number, the major's word and the memberships, each read by more than one maker

/// The value at the side file's `server.server_version_num` where the side file reads as a JSON object, its `server`
/// is an object and holds the key; none otherwise. The one key po.release, po.release_num and the major's word read.
fn version_num(sidecar: Option<&[(String, Node)]>) -> Option<&Node> {
    sidecar.and_then(|m| get(m, "server")).and_then(|s| s.get("server_version_num"))
}

/// A text of ASCII digits, not empty, with its leading zeros taken off (`0` where every digit is a zero): the number
/// it writes, in base ten, as a text. Digits are compared as numbers by comparing these texts.
fn canonical(digits: &str) -> String {
    let t = digits.trim_start_matches('0');
    if t.is_empty() { "0".to_string() } else { t.to_string() }
}

/// V, THE MAJOR's NUMBER, of the release number at the key: where the key holds a text of ASCII digits alone and not
/// empty, that number divided by 10000 and its remainder dropped, as a decimal text with no leading zero; none (V is
/// unread) otherwise. A JSON number at the key is not read, whatever its form: the served collector writes the key as
/// a text, and po.release_num calls a number there `not_text`, so no major is made of it and the major's word is
/// `not_observed`. The number is read by its digits as a text, of any count the reader reads, and never as a machine
/// number.
fn major_number(at: Option<&Node>) -> Option<String> {
    let digits = match at? {
        Node::Str(t) if !t.is_empty() && t.bytes().all(|c| c.is_ascii_digit()) => t.as_str(),
        _ => return None,
    };
    let kept = digits.len().saturating_sub(4);
    Some(canonical(&digits[..kept]))
}

/// The form text of the pinned folder's roster file, kernel/profiles/pg-observed/ROSTER.json, its member `form`.
const ROSTER_FORM: &str = "pg-observed pinned roster of built-in role names by major";

/// THE PINNED ROSTERS of the predefined roles, by major, read from the roster file the entry hands (`PoInput`'s
/// `roster`, the pinned folder's ROSTER.json, held by the entry to its sha256 before it is read here) by this folder's
/// own reader, which refuses a name written twice in one object, so a major written twice is no roster file. The
/// file's form: one JSON object of exactly the members `form`, the text `ROSTER_FORM`, and `majors`, an object
/// whose each member is a major's list of distinct texts, the roster of that major. Nothing else of the file is read
/// and it is opened by no maker. A stop of ours where the bytes are not of that form, where one major stands twice
/// (the reader's refusal) or where two majors hold one set of names: then no roster names one major.
fn rosters(p: &PoInput) -> Result<Vec<(String, BTreeSet<String>)>, Stop> {
    let Some(Node::Obj(doc)) = read(&p.roster) else { return Err(Stop) };
    if doc.len() != 2 || get(&doc, "form").and_then(Node::as_str) != Some(ROSTER_FORM) {
        return Err(Stop);
    }
    let Some(Node::Obj(majors)) = get(&doc, "majors") else { return Err(Stop) };
    let mut sets: Vec<(String, BTreeSet<String>)> = Vec::new();
    for (major, names) in majors {
        let Node::Arr(names) = names else { return Err(Stop) };
        let mut set: BTreeSet<String> = BTreeSet::new();
        for n in names {
            // a name that is no text, or one written twice in a major's list, is not of the form
            if !set.insert(n.as_str().ok_or(Stop)?.to_string()) {
                return Err(Stop);
            }
        }
        if sets.iter().any(|(m, other)| m == major || *other == set) {
            return Err(Stop);
        }
        sets.push((major.clone(), set));
    }
    Ok(sets)
}

/// P1, THE PATH PROXY: the digits of the first place in the first item of raw/command_line.json's
/// `postmaster_opts.argv` where the whole form `/postgresql/<digits>/bin/` stands (one or more ASCII digits), as a
/// number's text (`canonical`); none where the file does not read as a JSON object, `postmaster_opts` is no object,
/// `argv` is no list or has no item, the first item is no text, or the form stands nowhere in it.
fn path_proxy(command_line: Option<&[(String, Node)]>) -> Option<String> {
    let argv = command_line.and_then(|m| get(m, "postmaster_opts")).and_then(|o| o.get("argv"))?;
    let first = match argv {
        Node::Arr(items) => items.first()?.as_str()?,
        _ => return None,
    };
    const HEAD: &str = "/postgresql/";
    const TAIL: &str = "/bin/";
    let b = first.as_bytes();
    let mut from = 0;
    while let Some(at) = first[from..].find(HEAD) {
        let start = from + at + HEAD.len();
        let mut end = start;
        while end < b.len() && b[end].is_ascii_digit() {
            end += 1;
        }
        if end > start && first[end..].starts_with(TAIL) {
            return Some(canonical(&first[start..end]));
        }
        // the next place the head can stand begins one byte on: `/` is ASCII, so this is a character's start
        from = from + at + 1;
    }
    None
}

/// P2, THE ROSTER PROXY: the one major whose pinned roster equals the set of the snapshot's `roles` names that begin
/// `pg_`; none where the snapshot does not read as a JSON object, `roles` is no list, a member of it is no object or
/// has no text `rolname`, or no roster equals the set.
fn roster_proxy(snapshot: Option<&[(String, Node)]>, rosters: &[(String, BTreeSet<String>)]) -> Option<String> {
    let roles = match snapshot.and_then(|s| get(s, "roles"))? {
        Node::Arr(a) => a,
        _ => return None,
    };
    let mut names: BTreeSet<&str> = BTreeSet::new();
    for r in roles {
        let n = r.get("rolname").and_then(Node::as_str)?;
        if n.starts_with("pg_") {
            names.insert(n);
        }
    }
    rosters.iter().find(|(_, set)| set.iter().map(String::as_str).eq(names.iter().copied())).map(|(m, _)| canonical(m))
}

/// THE MAJOR's WORD and THE MAJOR's TEXT, from ONE reading of the release number: `not_observed` where V is unread;
/// `disagreeing` where a proxy that reads names another major than V; `out_of_range` where V is not 14 to 18; else
/// `observed`. The text is V where the word is `observed` or `out_of_range`, and none where it is `not_observed` or
/// `disagreeing`. A proxy never makes a major by itself. A stop of ours where the pinned rosters do not name one
/// major each, or the roster file handed is not of its form (`rosters`).
fn major_read(p: &PoInput) -> Result<(&'static str, Option<String>), Stop> {
    let rosters = rosters(p)?;
    let sidecar = object(&p.sidecar);
    let Some(v) = major_number(version_num(sidecar.as_deref())) else { return Ok(("not_observed", None)) };
    let snapshot = object(&p.snapshot);
    let command_line = object(&p.command_line);
    let proxies = [path_proxy(command_line.as_deref()), roster_proxy(snapshot.as_deref(), &rosters)];
    if proxies.iter().flatten().any(|m| *m != v) {
        return Ok(("disagreeing", None));
    }
    let in_range = ["14", "15", "16", "17", "18"].contains(&v.as_str());
    Ok((if in_range { "observed" } else { "out_of_range" }, Some(v)))
}

/// The snapshot's `memberships` as read: `unread` where the snapshot does not read as a JSON object, has no key
/// `memberships` or holds no list there; `row_unreadable` where an item is no object or its `member` or its `roleid`
/// is no text; else `complete`, with each row's (`member`, `roleid`) in the list's order (an empty list is complete).
enum Memberships<'a> {
    Unread,
    RowUnreadable,
    Complete(Vec<(&'a str, &'a str)>),
}

fn memberships(snapshot: Option<&[(String, Node)]>) -> Memberships<'_> {
    let Some(Node::Arr(items)) = snapshot.and_then(|s| get(s, "memberships")) else { return Memberships::Unread };
    let rows: Option<Vec<(&str, &str)>> = items
        .iter()
        .map(|r| match r {
            Node::Obj(m) => Some((
                get(m, "member")?.as_str().filter(|s| !s.is_empty())?,
                get(m, "roleid")?.as_str().filter(|s| !s.is_empty())?,
            )),
            _ => None,
        })
        .collect();
    match rows {
        Some(r) => Memberships::Complete(r),
        None => Memberships::RowUnreadable,
    }
}

/// Whether either the side file (`role` + `privileges_observed`) or the snapshot's own `collection.privileges`
/// (paired with the non-withheld collection role) proves the snapshot's `memberships` list is incomplete: at least one
/// non-empty, non-withheld role name listed there has no matching `(role, priv)` row (and no withheld-name row that
/// could stand for it) in `rows`.
pub(super) fn memberships_missing_observed_privilege(
    rows: &[(&str, &str)],
    snapshot: Option<&[(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
) -> bool {
    let missing_for = |role: &str, privs: &[Node]| -> bool {
        if role.is_empty() || name_withheld(role) {
            return false;
        }
        privs.iter().any(|p| {
            let Some(priv_name) = p.as_str().filter(|s| !s.is_empty() && !name_withheld(s)) else {
                return false;
            };
            let present_or_masked = rows.iter().any(|(m, r)| {
                (*m == role || name_withheld(m)) && (*r == priv_name || name_withheld(r))
            });
            !present_or_masked
        })
    };
    if let Some(sc) = sidecar {
        if let (Some(role), Some(Node::Arr(privs))) =
            (get(sc, "role").and_then(Node::as_str), get(sc, "privileges_observed"))
        {
            if missing_for(role, privs) {
                return true;
            }
        }
    }
    if let Some(sn) = snapshot {
        if let Some(Node::Obj(coll)) = get(sn, "collection") {
            if let (Some(role), Some(Node::Arr(privs))) =
                (collection_role(Some(sn), sidecar), get(coll, "privileges"))
            {
                if missing_for(role, privs) {
                    return true;
                }
            }
        }
    }
    false
}

/// THE COLLECTION ROLE's NAME: the snapshot's `collection.role` where `collection` is an object and `role` a text that
/// is not empty; none (not named) where it is not, or where the side file reads as a JSON object whose `role` is a
/// text other than it, the empty text among them. A side file not read, or with no text `role`, names nothing against
/// it: the row facts say which of the two it was (`role_read`).
fn collection_role<'a>(snapshot: Option<&'a [(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> Option<&'a str> {
    let role = snapshot.and_then(|s| get(s, "collection")).and_then(|c| c.get("role")).and_then(Node::as_str)?;
    if role.is_empty() {
        return None;
    }
    match sidecar.and_then(|s| get(s, "role")).and_then(Node::as_str) {
        Some(other) if other != role => None,
        _ => Some(role),
    }
}

/// The word of a row's `roleid`, the first that applies: `withheld` where it is the collector's withheld text
/// (`name_withheld`), which names no role and so may stand for any; else by name, compared as written.
fn role_word(roleid: &str) -> &'static str {
    match roleid {
        r if name_withheld(r) => "withheld",
        "pg_database_owner" => "database_owner",
        "pg_read_server_files" | "pg_write_server_files" | "pg_execute_server_program" => "danger",
        "pg_read_all_data" | "pg_write_all_data" => "data",
        "pg_read_all_settings" | "pg_read_all_stats" | "pg_stat_scan_tables" => "monitor_three",
        r if r.starts_with("pg_") => "builtin_other",
        _ => "other",
    }
}

/// THE COLLECTION ROLE as the row facts read it: named, not named, or named by the snapshot alone where the side file
/// was not read, so that nothing was read that could unname it (`collection_role`, the side file's `role`).
#[derive(Clone, Copy)]
enum Role<'a> {
    Named(&'a str),
    NotNamed,
    SideFileNotRead(&'a str),
}

/// The collection role of the row facts: `SideFileNotRead` where the snapshot names a role (`collection.role`, a text
/// that is not empty) and the side file did not read as a JSON object; else `collection_role`'s word.
fn role_read<'a>(snapshot: Option<&'a [(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> Role<'a> {
    match (collection_role(snapshot, sidecar), sidecar) {
        (Some(r), Some(_)) => Role::Named(r),
        (Some(r), None) => Role::SideFileNotRead(r),
        (None, _) => Role::NotNamed,
    }
}

/// A NAME THE COLLECTOR WITHHELD: the collector may write a role's name as its fixed text `<withheld: structured
/// value>` (the premise P-PG-COLLECTOR-ROLE-LIST, its clause C6). The one reading of that text is the tree's
/// (repl_doc.rs, `withheld`). A withheld text is no name: it names no role, matches no role by name, and is never a
/// witness a customer reads.
fn name_withheld(t: &str) -> bool {
    repl_doc::withheld(t)
}

/// The collection role as the login and memberships makers read it (po.role_row, po.cve_precondition,
/// po.member_named, po.member_doc): `role_read`'s, but a role the files name by the withheld text is NOT named.
/// po.membership_row and po.su4_doc read `member_role_read`, and read the withheld text by their own words
/// (`role_word`, `member_word`, `collection_word`: each says `withheld` of it).
fn login_role_read<'a>(snapshot: Option<&'a [(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> Role<'a> {
    match role_read(snapshot, sidecar) {
        Role::Named(r) | Role::SideFileNotRead(r) if name_withheld(r) => Role::NotNamed,
        r => r,
    }
}

/// The collection role as the memberships makers read it (po.membership_row, po.su4_doc): `role_read`'s, but where the
/// snapshot names the collection role and the side file reads as a JSON object whose `role` is a text, and either of
/// the two is the collector's withheld text (`name_withheld`), the role is that withheld text. A withheld text is no
/// name: it neither agrees nor disagrees with the other file's, so the role reads as withheld whichever file withheld
/// it, as where both did.
fn member_role_read<'a>(snapshot: Option<&'a [(String, Node)]>, sidecar: Option<&'a [(String, Node)]>) -> Role<'a> {
    let named = snapshot
        .and_then(|s| get(s, "collection"))
        .and_then(|c| c.get("role"))
        .and_then(Node::as_str)
        .filter(|r| !r.is_empty());
    let side = sidecar.and_then(|s| get(s, "role")).and_then(Node::as_str);
    match (named, side) {
        (Some(r), Some(_)) if name_withheld(r) => Role::Named(r),
        (Some(_), Some(o)) if name_withheld(o) => Role::Named(o),
        _ => role_read(snapshot, sidecar),
    }
}

/// The word of a row's `member`, the first that applies: `withheld` where it is the collector's withheld text
/// (`name_withheld`), which equals no name, the collection role's included, even where that is the same text;
/// `side_file_not_read` where the member is the role the snapshot names and the side file was not read.
fn member_word(member: &str, role: Role) -> &'static str {
    match (member, role) {
        (m, _) if name_withheld(m) => "withheld",
        ("pg_database_owner", _) => "database_owner",
        (m, Role::Named(r)) if m == r => "collection",
        (m, Role::SideFileNotRead(r)) if m == r => "side_file_not_read",
        ("pg_monitor", _) => "monitor",
        _ => "other",
    }
}

/// The word of the collection role on every row of one bundle: `not_named`; `side_file_not_read` where the snapshot
/// names it and the side file was not read; `withheld` where the files name it by the collector's withheld text
/// (`name_withheld`), its own name being no name; `named_has_members` where some row's `roleid` is the role's name;
/// `members_unknown` where no row's is but some row's `roleid` is the withheld text, which may stand for the role, so
/// that whether it has members cannot be told; else `named_no_members`.
fn collection_word(rows: &[(&str, &str)], role: Role) -> &'static str {
    match role {
        Role::NotNamed => "not_named",
        Role::SideFileNotRead(_) => "side_file_not_read",
        Role::Named(r) if name_withheld(r) => "withheld",
        Role::Named(r) if rows.iter().any(|(_, roleid)| *roleid == r) => "named_has_members",
        Role::Named(_) if rows.iter().any(|(_, roleid)| name_withheld(roleid)) => "members_unknown",
        Role::Named(_) => "named_no_members",
    }
}

// ---- the roles, read by po.role_row and po.cve_precondition

/// One row of the snapshot's `roles` as read: its `rolname` where that is a text that is not empty and not the
/// collector's withheld text (`withheld` says it was that text, and the name is then none), and its `rolcanlogin`
/// and `rolsuper` where each is a JSON boolean; none for each that is not.
struct RoleRead<'a> {
    name: Option<&'a str>,
    withheld: bool,
    login: Option<bool>,
    superuser: Option<bool>,
}

/// The snapshot's `roles` where the snapshot reads as a JSON object and holds it as a list, each row as read (a row
/// that is no object reads as none of the three); none where it does not.
fn roles(snapshot: Option<&[(String, Node)]>) -> Option<Vec<RoleRead<'_>>> {
    let Some(Node::Arr(items)) = snapshot.and_then(|s| get(s, "roles")) else { return None };
    let flag = |r: &Node, key: &str| match r.get(key) {
        Some(Node::Bool(b)) => Some(*b),
        _ => None,
    };
    Some(
        items
            .iter()
            .map(|r| RoleRead {
                name: r.get("rolname").and_then(Node::as_str).filter(|n| !n.is_empty() && !name_withheld(n)),
                withheld: r.get("rolname").and_then(Node::as_str).is_some_and(name_withheld),
                login: flag(r, "rolcanlogin"),
                superuser: flag(r, "rolsuper"),
            })
            .collect(),
    )
}

/// THE PROGRAM SUM of the collector the premise P-PG-COLLECTOR-ROLES-UNFILTERED names: the sha256 of collect_pg.py,
/// byte-identical at the collector's tags v0.1.9, v0.1.10 and v0.1.11. Its statement: at this collector the role list
/// is read by one statement over pg_catalog.pg_roles with no condition and no limit, the entry keyed `roles` reads
/// `observed` only where that statement returned, where it fails the snapshot holds no member `roles`, and nothing
/// trims the list after. The claims table's `under` asks po.collector's `tool_sha256` of that premise; this text and
/// the premise's footing move together.
pub const ROLES_UNFILTERED_COLLECTOR: &str = "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a";

/// Whether a text is 64 lower-case hex digits, the form of a sha256 as the collector writes one.
fn is_hex64(t: &str) -> bool {
    t.len() == 64 && t.bytes().all(|b| matches!(b, b'0'..=b'9' | b'a'..=b'f'))
}

/// One member of the side file's `collector` as read, its text and the word of its read, the first that applies:
/// `side_file_not_read` where the side file is not handed or does not read as a JSON object; `collector_absent`
/// where it has no member `collector`; `collector_not_object` where that member is no object; `member_absent` where
/// the object has no member `key`; `not_a_text` where its value is no text; for a sum (`hex`), `not_hex64` where the
/// text is not 64 lower-case hex digits; for another member, `empty_text` where the text is empty; else `read` with
/// the text. The text is given only where the word is `read`.
fn collector_member<'a>(sidecar: Option<&'a [(String, Node)]>, key: &str, hex: bool) -> (Option<&'a str>, &'static str) {
    let Some(side) = sidecar else { return (None, "side_file_not_read") };
    let c = match get(side, "collector") {
        None => return (None, "collector_absent"),
        Some(Node::Obj(c)) => c,
        Some(_) => return (None, "collector_not_object"),
    };
    let t = match get(c, key) {
        None => return (None, "member_absent"),
        Some(Node::Str(t)) => t.as_str(),
        Some(_) => return (None, "not_a_text"),
    };
    if hex && !is_hex64(t) {
        return (None, "not_hex64");
    }
    if !hex && t.is_empty() {
        return (None, "empty_text");
    }
    (Some(t), "read")
}

/// Whether the snapshot's `roles` reads WHOLE, the scope reader's test of the role list: none where it does, else
/// the word of the first test that fails. `roles_views_unknown` where `collection.unreadable_views` is absent, no
/// list, or holds an item that is no text; `roles_view_unreadable` where that list names `pg_roles` or `pg_authid`;
/// `roles_entries_unread` where the side file is not read or its `entries` is no list; `roles_not_listed` where no
/// item of `entries` is an object keyed `roles`; `roles_listed_twice` where two or more are; `roles_status_not_observed`
/// where that one item's `status` is not the text `observed` (`observed_empty` among them: a server has a role, so an
/// empty list read as observed is not the case the premise speaks of); `roles_observed_beside_none` where it is
/// `observed` and the snapshot's `roles` holds no row (`count`; COMMON-3 rule 8's crossed pair); `roles_rows_absent`
/// where the item carries no `rows` (the collector at the named sum always writes it, so a side file without it is of
/// another form; rule 10 asks `rows` equal to the count); `roles_rows_differ` where the item's `rows` is null or not a
/// whole number written as the decimal count of the snapshot's `roles`; and, the list
/// read whole by its entry, `collector_sum_not_stated` where the side file states no collector program sum this reader
/// reads (`collector_member`), `collector_sum_not_named` where the sum stated is not `ROLES_UNFILTERED_COLLECTOR`.
/// Silence is never read as whole.
fn roles_whole(snapshot: Option<&[(String, Node)]>, sidecar: Option<&[(String, Node)]>, count: usize) -> Option<&'static str> {
    let views = match snapshot.and_then(|s| get(s, "collection")).and_then(|c| c.get("unreadable_views")) {
        Some(Node::Arr(a)) if a.iter().all(|v| v.as_str().is_some()) => a,
        _ => return Some("roles_views_unknown"),
    };
    if views.iter().any(|v| matches!(v.as_str(), Some("pg_roles") | Some("pg_authid"))) {
        return Some("roles_view_unreadable");
    }
    use listed::Decision as D;
    match listed::decide(sidecar, "roles", count) {
        D::Whole("observed") => {}
        D::EntriesUnread => return Some("roles_entries_unread"),
        D::NotListed => return Some("roles_not_listed"),
        D::Twice => return Some("roles_listed_twice"),
        // the role list is whole on `observed` alone (rule 10)
        D::Status(_) | D::Other | D::EmptyBesideRows | D::Whole(_) => return Some("roles_status_not_observed"),
        D::ObservedBesideNone => return Some("roles_observed_beside_none"),
        D::RowsAbsent => return Some("roles_rows_absent"),
        D::RowsNull | D::RowsNotCount | D::RowsDiffer => return Some("roles_rows_differ"),
    }
    match collector_member(sidecar, "tool_sha256", true) {
        (Some(sum), _) if sum == ROLES_UNFILTERED_COLLECTOR => None,
        (Some(_), _) => Some("collector_sum_not_named"),
        (None, _) => Some("collector_sum_not_stated"),
    }
}

/// THE LOGIN PRECONDITION of a CVE line, as the served reader reads it (its `non_superuser_logins` and
/// `login_precondition`), with no result of the collection role's least-privilege test, which is not among the
/// bundle's files: the word (`present`, `absent` or `not_read`), the first witness (the first by name of the roles that
/// can log in without `rolsuper`, the collection role set aside; none where none) and the word of what was not read
/// (`none` where the word is not `not_read`). The first that applies:
/// `not_read` `roles_not_collected` where `roles` is not a list; `not_read` `collection_role_unnamed` where the
/// collection role is unnamed and exactly one other role can log in without `rolsuper` (that one may be it);
/// `present` where one or more such roles stand, whatever else is unread (one observed login decides presence);
/// `not_read` `role_row_unreadable` where a row has no name or no boolean `rolcanlogin` or `rolsuper` (a row skipped
/// is never a whole list); `not_read` `role_name_withheld` where a row's name is the collector's withheld text (no
/// name: it is no witness and no collection role) and that row may be the login looked for: it can log in and is no
/// superuser, or either of `rolcanlogin` and `rolsuper` is not a boolean (a withheld row that cannot log in or is a
/// superuser cannot be the witness, whoever it is, and is passed over; `name_withheld`); `not_read` with the word of `roles_whole` where the list does not read whole by the scope
/// reader's test at the named collector, so that no absence is read of a list cut, crossed, miscounted or of another
/// collector; `absent` where the collection role is unnamed; `not_read`
/// `collection_role_row_absent` where it is named and has no row; `absent` where its row cannot log in or is a
/// superuser; else `not_read` `least_privilege_not_read`: the role that collected can log in without `rolsuper`, and
/// the served rule sets it aside only on its least-privilege test's result, which the bundle does not carry. The
/// collection role is the row facts' (`role_read`); a role the snapshot names while the side file was not read is set
/// aside as named, which can only take a login from the list, never add one; a collection role named by the
/// withheld text is not named (`login_role_read`). The witness is always a role's own name.
fn login_precondition<'a>(
    snapshot: Option<&'a [(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
) -> (&'static str, Option<&'a str>, &'static str) {
    let Some(rows) = roles(snapshot) else { return ("not_read", None, "roles_not_collected") };
    let collector = match login_role_read(snapshot, sidecar) {
        Role::Named(r) | Role::SideFileNotRead(r) => Some(r),
        Role::NotNamed => None,
    };
    let mut names: Vec<&str> = Vec::new();
    let mut unreadable = false;
    let mut withheld = false;
    let mut own: Option<&RoleRead> = None;
    for r in &rows {
        if r.withheld {
            // a withheld row blocks an absence only where it may be the login looked for: it can log in and is no
            // superuser, or either flag is unread; else it is passed over
            if r.login.is_none() || r.superuser.is_none() || (r.login == Some(true) && r.superuser == Some(false)) {
                withheld = true;
            }
            continue;
        }
        let (Some(name), Some(login), Some(superuser)) = (r.name, r.login, r.superuser) else {
            unreadable = true;
            continue;
        };
        if collector == Some(name) {
            own = Some(r);
        } else if login && !superuser {
            names.push(name);
        }
    }
    names.sort_unstable();
    if collector.is_none() && names.len() == 1 {
        return ("not_read", None, "collection_role_unnamed");
    }
    if let Some(first) = names.first() {
        return ("present", Some(first), "none");
    }
    if unreadable {
        return ("not_read", None, "role_row_unreadable");
    }
    if withheld {
        return ("not_read", None, "role_name_withheld");
    }
    if let Some(why) = roles_whole(snapshot, sidecar, rows.len()) {
        return ("not_read", None, why);
    }
    if collector.is_none() {
        return ("absent", None, "none");
    }
    match own {
        None => ("not_read", None, "collection_role_row_absent"),
        Some(r) if r.login != Some(true) || r.superuser == Some(true) => ("absent", None, "none"),
        Some(_) => ("not_read", None, "least_privilege_not_read"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The pinned folder's roster file, kernel/profiles/pg-observed/ROSTER.json, read at run time from the crate's
    /// folder (the folder cargo runs a test in).
    fn roster_file() -> Vec<u8> {
        let path = std::path::Path::new("profiles/pg-observed/ROSTER.json");
        std::fs::read(path).unwrap_or_else(|e| panic!("{}: {e}", path.display()))
    }

    /// An input of no bundle file, handed the roster bytes `roster`.
    fn with_roster(roster: &[u8]) -> PoInput {
        PoInput {
            roster: roster.to_vec(),
            snapshot: Optional::NotHanded,
            sidecar: Optional::NotHanded,
            timing: Optional::NotHanded,
            command_line: Optional::NotHanded,
            declaration: Optional::NotHanded,
            clients: Optional::NotHanded,
            pg_hba_conf: Optional::NotHanded,
            postgresql_conf: Optional::NotHanded,
            postgresql_auto_conf: Optional::NotHanded,
        }
    }

    /// The reader of the roster file reads the pinned folder's file: five majors, 14 to 18, in the file's order, each
    /// its list of names as a set.
    #[test]
    fn the_roster_reader_reads_the_pinned_folders_file() {
        let read = rosters(&with_roster(&roster_file())).expect("the pinned folder's roster file reads");
        let majors: Vec<&str> = read.iter().map(|(m, _)| m.as_str()).collect();
        assert_eq!(majors, ["14", "15", "16", "17", "18"]);
        assert!(read.iter().all(|(_, set)| set.contains("pg_monitor")));
        assert!(read[0].1.len() == 11 && read[4].1.len() == 16);
    }

    /// The roster stop: a file not of the form, a major written twice, a name twice in a major's list, a name that is
    /// no text, and two majors of one set of names are each a stop of ours.
    #[test]
    fn the_roster_reader_refuses_a_file_not_of_its_form() {
        let form = ROSTER_FORM;
        for bad in [
            String::new(),
            "[]".to_string(),
            format!(r#"{{"majors":{{"14":["pg_monitor"]}}}}"#),
            format!(r#"{{"form":"another","majors":{{"14":["pg_monitor"]}}}}"#),
            format!(r#"{{"form":"{form}","majors":{{"14":["pg_monitor"]}},"more":1}}"#),
            format!(r#"{{"form":"{form}","majors":[]}}"#),
            format!(r#"{{"form":"{form}","majors":{{"14":["pg_monitor"],"14":["pg_checkpoint"]}}}}"#),
            format!(r#"{{"form":"{form}","majors":{{"14":["pg_monitor","pg_monitor"]}}}}"#),
            format!(r#"{{"form":"{form}","majors":{{"14":["pg_monitor",1]}}}}"#),
            format!(r#"{{"form":"{form}","majors":{{"14":"pg_monitor"}}}}"#),
            format!(r#"{{"form":"{form}","majors":{{"14":["pg_monitor"],"15":["pg_monitor"]}}}}"#),
        ] {
            assert!(rosters(&with_roster(bad.as_bytes())).is_err(), "{bad}");
        }
        let good = format!(r#"{{"form":"{form}","majors":{{"14":["pg_monitor"],"15":["pg_checkpoint","pg_monitor"]}}}}"#);
        assert_eq!(rosters(&with_roster(good.as_bytes())).map(|r| r.len()), Ok(2));
    }

    /// The makers of the major read the rosters from the handed file alone: the same snapshot names major 16 by the
    /// pinned folder's file and none by a file whose 16 is another set; a file not of the form is the stop of both.
    #[test]
    fn the_makers_of_the_major_read_the_handed_roster() {
        let roles = r#"{"roles":[{"rolname":"pg_checkpoint"},{"rolname":"pg_create_subscription"},{"rolname":"pg_database_owner"},{"rolname":"pg_execute_server_program"},{"rolname":"pg_monitor"},{"rolname":"pg_read_all_data"},{"rolname":"pg_read_all_settings"},{"rolname":"pg_read_all_stats"},{"rolname":"pg_read_server_files"},{"rolname":"pg_signal_backend"},{"rolname":"pg_stat_scan_tables"},{"rolname":"pg_use_reserved_connections"},{"rolname":"pg_write_all_data"},{"rolname":"pg_write_server_files"},{"rolname":"app"}]}"#;
        let side = |num: &str| handed(&format!(r#"{{"server":{{"server_version_num":"{num}"}}}}"#));
        let mut p = with_roster(&roster_file());
        p.snapshot = handed(roles);
        p.sidecar = side("160004");
        assert_eq!(major_read(&p), Ok(("observed", Some("16".to_string()))));
        p.sidecar = side("170002");
        assert_eq!(major_read(&p), Ok(("disagreeing", None)));
        let other = format!(r#"{{"form":"{ROSTER_FORM}","majors":{{"16":["pg_monitor"],"17":["pg_checkpoint"]}}}}"#);
        p.roster = other.into_bytes();
        assert_eq!(major_read(&p), Ok(("observed", Some("17".to_string()))));
        p.roster = b"{}".to_vec();
        assert!(major_read(&p).is_err());
    }

    fn handed(t: &str) -> Optional {
        Optional::Handed(t.as_bytes().to_vec())
    }

    #[test]
    fn the_folder_reader_refuses_a_major_written_twice() {
        assert!(read(br#"{"majors":{"14":[],"14":[]}}"#).is_none());
    }

    /// The checked list of the five kinds this test makes, with their operands' names alone: `known` reads no more.
    fn five_kinds() -> KindList {
        use crate::eval::kinds::{KindDecl, KindFile, Operand, OperandType, Sort, Writer};
        let operand = |name: &str| Operand {
            name: name.to_string(),
            ty: OperandType::String,
            nullable: true,
            words: None,
            sort: Sort::Value,
            copy_of: None,
            names: None,
            kind_operand: None,
            construct_kind_operand: None,
            construct_extent_operand: None,
            construct_ground_operand: None,
            work: Vec::new(),
        };
        let kinds: [(&str, &[&str]); 5] = [
            ("po.release_num", &["doc", "num", "num_form"]),
            ("po.major_doc", &["doc", "major_word"]),
            ("po.su4_doc", &["doc", "memberships_read", "domain"]),
            ("po.membership_row", &["index", "role_word", "member_word", "collection_word"]),
            ("po.major", &["doc", "text"]),
        ];
        let decl = |(id, names): &(&str, &[&str])| KindDecl {
            id: id.to_string(),
            lean: String::new(),
            writer: Writer::FactMaker,
            operands: names.iter().map(|n| operand(n)).collect(),
            listing: crate::eval::lookup::Listing::Source,
            lookups: Vec::new(),
            empty: None,
        };
        KindList {
            files: vec![KindFile {
                name: "po".to_string(),
                prefixes: vec!["po".to_string()],
                lean: None,
                max_id_length: None,
                kinds: kinds.iter().map(decl).collect(),
                constructs: Vec::new(),
                sha256: String::new(),
                migration_only: false,
            }],
        }
    }

    /// Each fact the named step makes of a planted input, its values as texts (`null` for null), one line a fact.
    fn made_by(step: Name, sidecar: Optional) -> Vec<String> {
        use crate::json::Value;
        let input = Input::Po(PoInput {
            roster: roster_file(),
            snapshot: handed(planted_snapshot()),
            sidecar,
            timing: Optional::NotHanded,
            command_line: handed(r#"{"postmaster_opts":{"argv":["/usr/lib/postgresql/16/bin/postgres"]}}"#),
            declaration: Optional::NotHanded,
            clients: Optional::NotHanded,
            pg_hba_conf: Optional::NotHanded,
            postgresql_conf: Optional::NotHanded,
            postgresql_auto_conf: Optional::NotHanded,
        });
        let kinds = five_kinds();
        let caps = std::collections::BTreeMap::new();
        let given = crate::trunk::step::Handed { input: &input, kinds: &kinds, caps: &caps, made: &[], prepared: &[] };
        let entry = STEPS.iter().find(|e| e.name == step.word()).expect("a step of the list");
        let made = (entry.step)(&given).ok().expect("the maker does not stop");
        made.iter()
            .map(|m| {
                let v: Vec<String> = m
                    .values
                    .iter()
                    .map(|v| match v {
                        Value::Str(t) | Value::Int(t) => t.clone(),
                        Value::Null => "null".to_string(),
                        _ => panic!("a value of another type"),
                    })
                    .collect();
                format!("{} {}", m.kind, v.join(" "))
            })
            .collect()
    }

    /// The planted snapshot: the collection role `assure`, a member of one role of the three, and `pg_monitor` a
    /// member of another; one `pg_` role name, which equals no pinned roster.
    fn planted_snapshot() -> &'static str {
        "{\"collection\":{\"role\":\"assure\"},\"roles\":[{\"rolname\":\"pg_monitor\"}],
            \"memberships\":[{\"member\":\"assure\",\"roleid\":\"pg_read_all_stats\"},
                {\"member\":\"pg_monitor\",\"roleid\":\"pg_read_all_settings\"}]}"
    }

    #[test]
    fn each_of_the_five_makers_makes_its_facts_of_a_planted_input() {
        let side = || handed(r#"{"server":{"server_version_num":"160015"},"role":"assure"}"#);
        assert_eq!(made_by(Name::ReleaseNum, side()), ["po.release_num sidecar 160015 digits"]);
        assert_eq!(made_by(Name::MajorDoc, side()), ["po.major_doc snapshot observed"]);
        assert_eq!(made_by(Name::Major, side()), ["po.major snapshot 16"]);
        assert_eq!(made_by(Name::Su4Doc, side()), ["po.su4_doc snapshot complete some"]);
        assert_eq!(
            made_by(Name::MembershipRow, side()),
            [
                "po.membership_row 0 monitor_three collection named_no_members",
                "po.membership_row 1 monitor_three monitor named_no_members",
            ]
        );
        // the side file not handed: nothing of it was read
        let none = || Optional::NotHanded;
        assert_eq!(made_by(Name::ReleaseNum, none()), ["po.release_num sidecar null side_file_not_read"]);
        assert_eq!(made_by(Name::MajorDoc, none()), ["po.major_doc snapshot not_observed"]);
        assert_eq!(made_by(Name::Major, none()), ["po.major snapshot null"]);
        assert_eq!(made_by(Name::Su4Doc, none()), ["po.su4_doc snapshot complete side_file_not_read"]);
        assert_eq!(
            made_by(Name::MembershipRow, none()),
            [
                "po.membership_row 0 monitor_three side_file_not_read side_file_not_read",
                "po.membership_row 1 monitor_three monitor side_file_not_read",
            ]
        );
    }

    #[test]
    fn sidecar_observed_privilege_absent_from_memberships_withholds_su4() {
        let complete = || {
            handed(
                r#"{"server":{"server_version_num":"160015"},"role":"assure","privileges_observed":["pg_read_all_stats"]}"#,
            )
        };
        assert_eq!(made_by(Name::Su4Doc, complete()), ["po.su4_doc snapshot complete some"]);
        assert_eq!(made_by(Name::MembershipRow, complete()).len(), 2);

        let missing = || {
            handed(
                r#"{"server":{"server_version_num":"160015"},"role":"assure","privileges_observed":["pg_read_all_stats","pg_read_all_settings"]}"#,
            )
        };
        assert_eq!(made_by(Name::Su4Doc, missing()), ["po.su4_doc snapshot unread unread"]);
        assert!(made_by(Name::MembershipRow, missing()).is_empty());
    }

    #[test]
    fn only_a_list_of_texts_names_the_views_not_read() {
        let side = object(&handed(r#"{"entries":[{"key":"schemas","status":"observed","rows":1}]}"#));
        let word = |views: &str| {
            let s = object(&handed(&format!(r#"{{"collection":{{"unreadable_views":{views}}},"schemas":[{{}}]}}"#)));
            schemas_word(s.as_deref(), side.as_deref())
        };
        assert_eq!(word(r#"["pg_namespace"]"#), "view_unreadable");
        assert_eq!(word(r#"["pg_class"]"#), "observed");
        assert_eq!(word("[]"), "observed");
        // a list with an item that is no text, before or after the name, names no view
        assert_eq!(word(r#"[7, "pg_namespace"]"#), "views_unknown");
        assert_eq!(word(r#"["pg_namespace", null]"#), "views_unknown");
        assert_eq!(word(r#"["pg_class", ["pg_namespace"]]"#), "views_unknown");
        assert_eq!(word(r#"{"pg_namespace": 1}"#), "views_unknown");
        assert_eq!(word(r#""pg_namespace""#), "views_unknown");
        assert_eq!(word("null"), "views_unknown");
    }

    fn v(side: &str) -> Option<String> {
        let s = object(&handed(side));
        major_number(version_num(s.as_deref()))
    }

    #[test]
    fn the_major_number_reads_a_digit_text_alone() {
        assert_eq!(v(r#"{"server":{"server_version_num":"160015"}}"#).as_deref(), Some("16"));
        assert_eq!(v(r#"{"server":{"server_version_num":"0160015"}}"#).as_deref(), Some("16"));
        assert_eq!(v(r#"{"server":{"server_version_num":"9999"}}"#).as_deref(), Some("0"));
        assert_eq!(v(r#"{"server":{"server_version_num":"0"}}"#).as_deref(), Some("0"));
        assert_eq!(v(r#"{"server":{"server_version_num":"1990000000000"}}"#).as_deref(), Some("199000000"));
        // not read: a JSON number of any form, a whole one among them, an empty text, a sign or a space in a text
        for side in [
            r#"{"server":{"server_version_num":160015}}"#,
            r#"{"server":{"server_version_num":9999}}"#,
            r#"{"server":{"server_version_num":0}}"#,
            r#"{"server":{"server_version_num":-160015}}"#,
            r#"{"server":{"server_version_num":-0}}"#,
            r#"{"server":{"server_version_num":160015.0}}"#,
            r#"{"server":{"server_version_num":1.6e5}}"#,
            r#"{"server":{"server_version_num":""}}"#,
            r#"{"server":{"server_version_num":"+160015"}}"#,
            r#"{"server":{"server_version_num":" 160015"}}"#,
            r#"{"server":{"server_version_num":null}}"#,
            r#"{"server":"160015"}"#,
            r#"{}"#,
            "[1]",
        ] {
            assert_eq!(v(side), None, "{side}");
        }
    }

    /// The planted number: a side file whose release number is the JSON number 160015, a path proxy and a roster that
    /// would both name 16. The release's maker calls it `not_text`; the major's word is `not_observed` and no major's
    /// text is made, whatever the proxies read.
    #[test]
    fn a_release_written_as_a_number_gives_no_major() {
        let side = || handed(r#"{"server":{"server_version_num":160015},"role":"assure"}"#);
        assert_eq!(made_by(Name::ReleaseNum, side()), ["po.release_num sidecar null not_text"]);
        assert_eq!(made_by(Name::MajorDoc, side()), ["po.major_doc snapshot not_observed"]);
        assert_eq!(made_by(Name::Major, side()), ["po.major snapshot null"]);
    }

    #[test]
    fn the_path_proxy_reads_the_first_whole_form() {
        let p = |argv: &str| {
            let c = object(&handed(&format!(r#"{{"postmaster_opts":{{"argv":{argv}}}}}"#)));
            path_proxy(c.as_deref())
        };
        assert_eq!(p(r#"["/usr/lib/postgresql/16/bin/postgres"]"#).as_deref(), Some("16"));
        assert_eq!(p(r#"["/usr/lib/postgresql/016/bin/postgres"]"#).as_deref(), Some("16"));
        // the first place the whole form stands, not the first place its head does
        assert_eq!(p(r#"["/postgresql/x/postgresql/15/bin/postgresql/16/bin/"]"#).as_deref(), Some("15"));
        assert_eq!(p(r#"["/usr/lib/postgresql/16/sbin/postgres"]"#), None);
        assert_eq!(p(r#"["/usr/lib/postgresql//bin/postgres"]"#), None);
        assert_eq!(p(r#"[7, "/usr/lib/postgresql/16/bin/postgres"]"#), None);
        assert_eq!(p("[]"), None);
        assert_eq!(p(r#""/usr/lib/postgresql/16/bin/postgres""#), None);
    }

    #[test]
    fn the_collection_role_is_named_by_the_snapshot_and_unnamed_by_another_text() {
        let s = object(&handed(r#"{"collection":{"role":"assure"}}"#));
        let named = |side: &str| collection_role(s.as_deref(), object(&handed(side)).as_deref()).map(str::to_string);
        assert_eq!(named("{}").as_deref(), Some("assure"));
        assert_eq!(named(r#"{"role":"assure"}"#).as_deref(), Some("assure"));
        assert_eq!(named(r#"{"role":7}"#).as_deref(), Some("assure"));
        assert_eq!(named(r#"{"role":"other"}"#), None);
        assert_eq!(named(r#"{"role":""}"#), None);
        let empty = object(&handed(r#"{"collection":{"role":""}}"#));
        assert_eq!(collection_role(empty.as_deref(), None), None);
    }

    #[test]
    fn an_unread_side_file_leaves_the_collection_role_unfooted() {
        let s = object(&handed(r#"{"collection":{"role":"assure"}}"#));
        let rows = [("assure", "pg_read_all_stats"), ("pg_monitor", "pg_read_all_stats")];
        let words = |side: Optional| {
            let role = role_read(s.as_deref(), object(&side).as_deref());
            let members: Vec<&str> = rows.iter().map(|(m, _)| member_word(m, role)).collect();
            (members, collection_word(&rows, role))
        };
        for side in [Optional::NotHanded, handed("[1]"), handed(r#"{"role":"a","role":"a"}"#), handed("")] {
            assert_eq!(words(side), (vec!["side_file_not_read", "monitor"], "side_file_not_read"));
        }
        // a read side file keeps its words, and one that names another role unnames it
        assert_eq!(words(handed("{}")), (vec!["collection", "monitor"], "named_no_members"));
        assert_eq!(words(handed(r#"{"role":"assure"}"#)), (vec!["collection", "monitor"], "named_no_members"));
        assert_eq!(words(handed(r#"{"role":"other"}"#)), (vec!["other", "monitor"], "not_named"));
        // a snapshot that names no role is not named, whatever the side file
        let none = object(&handed(r#"{"collection":{}}"#));
        assert!(matches!(role_read(none.as_deref(), None), Role::NotNamed));
        // the database owner's word comes first
        assert_eq!(member_word("pg_database_owner", Role::SideFileNotRead("pg_database_owner")), "database_owner");
    }

    /// The login precondition of the four lines, as the served reader reads it with no least-privilege result: one
    /// observed non-superuser login decides presence; absence is read only of a list read whole; what was not read
    /// is named.
    #[test]
    fn the_login_precondition_reads_present_absent_and_what_was_not_read() {
        let pre = |snap: &str, side: &str| {
            let s = object(&handed(snap));
            let d = object(&handed(side));
            let (w, n, u) = login_precondition(s.as_deref(), d.as_deref());
            (w, n.map(str::to_string), u)
        };
        let col = r#""collector":{"tool":"collect_pg.py","tool_sha256":"2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a"}"#;
        let whole = |n: usize| format!(r#"{{"entries":[{{"key":"roles","status":"observed","rows":{n}}}],"role":"assure",{col}}}"#);
        let roles = |rows: &str| format!(r#"{{"collection":{{"role":"assure","unreadable_views":[]}},"roles":[{rows}]}}"#);
        let su = r#"{"rolname":"postgres","rolcanlogin":true,"rolsuper":true}"#;
        let me = r#"{"rolname":"assure","rolcanlogin":true,"rolsuper":false}"#;
        let app = r#"{"rolname":"app","rolcanlogin":true,"rolsuper":false}"#;
        let bob = r#"{"rolname":"bob","rolcanlogin":true,"rolsuper":false}"#;
        // present, the first by name the witness, the collection role set aside
        assert_eq!(pre(&roles(&format!("{su},{me},{bob},{app}")), &whole(4)), ("present", Some("app".to_string()), "none"));
        // present whatever else is unread: a cut list and a row unread do not unmake an observed login
        let cut = r#"{"entries":[{"key":"roles","status":"truncated"}],"role":"assure"}"#;
        assert_eq!(pre(&roles(&format!("{app},{{\"rolname\":7}}")), cut).0, "present");
        // a superuser login alone, the collection role a superuser: absent
        let su_me = r#"{"rolname":"assure","rolcanlogin":true,"rolsuper":true}"#;
        assert_eq!(pre(&roles(&format!("{su},{su_me}")), &whole(2)), ("absent", None, "none"));
        // the collection role a login and no superuser, no least-privilege result: not read
        assert_eq!(pre(&roles(&format!("{su},{me}")), &whole(2)), ("not_read", None, "least_privilege_not_read"));
        // the collection role named and no row of it
        assert_eq!(pre(&roles(su), &whole(1)), ("not_read", None, "collection_role_row_absent"));
        // the list cut by the collector, or a view of roles not read: no absence
        assert_eq!(pre(&roles(su), cut), ("not_read", None, "roles_status_not_observed"));
        let view = r#"{"collection":{"role":"assure","unreadable_views":["pg_roles"]},"roles":[]}"#;
        assert_eq!(pre(view, &whole(0)), ("not_read", None, "roles_view_unreadable"));
        assert_eq!(pre(&roles(su), r#"{"role":"assure"}"#), ("not_read", None, "roles_entries_unread"));
        let unknown = r#"{"collection":{"role":"assure","unreadable_views":[7]},"roles":[]}"#;
        assert_eq!(pre(unknown, &whole(0)), ("not_read", None, "roles_views_unknown"));
        // a row unread, and no login observed
        assert_eq!(pre(&roles(&format!("{su},{{\"rolname\":\"x\"}}")), &whole(2)), ("not_read", None, "role_row_unreadable"));
        // roles not collected
        assert_eq!(pre(r#"{"collection":{"role":"assure"}}"#, &whole(0)), ("not_read", None, "roles_not_collected"));
        // the collection role unnamed beside one non-superuser login, which may be it; two are present
        let unnamed = |rows: &str| format!(r#"{{"collection":{{"unreadable_views":[]}},"roles":[{rows}]}}"#);
        let side = r#"{"entries":[]}"#;
        assert_eq!(pre(&unnamed(&format!("{su},{app}")), side), ("not_read", None, "collection_role_unnamed"));
        assert_eq!(pre(&unnamed(&format!("{su},{app},{bob}")), side).0, "present");
        // no item keyed roles: silence, not the collector's word, so no absence is read
        assert_eq!(pre(&unnamed(su), side), ("not_read", None, "roles_not_listed"));
        let other = r#"{"entries":[{"key":"schemas","status":"observed"}]}"#;
        assert_eq!(pre(&unnamed(su), other), ("not_read", None, "roles_not_listed"));
        // two items keyed roles, each observed: not one word, so not whole
        let twice = format!(r#"{{"entries":[{{"key":"roles","status":"observed"}},{{"key":"roles","status":"observed"}}],{col}}}"#);
        assert_eq!(pre(&unnamed(su), &twice), ("not_read", None, "roles_listed_twice"));
        // THE RULING's TEST: exactly one item, `observed`, its `rows` the list's count where it carries one, at the
        // collector the premise names: whole, so an absence is read
        let side_of = |entry: &str, collector: &str| format!(r#"{{"entries":[{entry}]{collector}}}"#);
        let named = format!(",{col}");
        let counted = side_of(r#"{"key":"roles","status":"observed","rows":1}"#, &named);
        assert_eq!(pre(&unnamed(su), &counted), ("absent", None, "none"));
        // THE MEND (rule 10): `rows` absent at the named collector, which always writes it, is a side file of
        // another form: not whole
        let one = side_of(r#"{"key":"roles","status":"observed"}"#, &named);
        assert_eq!(pre(&unnamed(su), &one), ("not_read", None, "roles_rows_absent"));
        // THE MEND (rule 8): `observed` beside an empty roles list, whatever its `rows`: not whole
        assert_eq!(pre(&unnamed(""), &one), ("not_read", None, "roles_observed_beside_none"));
        let zero = side_of(r#"{"key":"roles","status":"observed","rows":0}"#, &named);
        assert_eq!(pre(&unnamed(""), &zero), ("not_read", None, "roles_observed_beside_none"));
        assert_eq!(pre(&unnamed(""), &counted), ("not_read", None, "roles_observed_beside_none"));
        // `rows` other than the count, or not a whole number as written: not whole
        let more = side_of(r#"{"key":"roles","status":"observed","rows":2}"#, &named);
        assert_eq!(pre(&unnamed(su), &more), ("not_read", None, "roles_rows_differ"));
        let null_rows = side_of(r#"{"key":"roles","status":"observed","rows":null}"#, &named);
        assert_eq!(pre(&unnamed(su), &null_rows), ("not_read", None, "roles_rows_differ"));
        let text_rows = side_of(r#"{"key":"roles","status":"observed","rows":"1"}"#, &named);
        assert_eq!(pre(&unnamed(su), &text_rows), ("not_read", None, "roles_rows_differ"));
        // observed_empty is not this case, beside rows or beside an empty list
        let empty = side_of(r#"{"key":"roles","status":"observed_empty","rows":0}"#, &named);
        assert_eq!(pre(&unnamed(su), &empty), ("not_read", None, "roles_status_not_observed"));
        assert_eq!(pre(&unnamed(""), &empty), ("not_read", None, "roles_status_not_observed"));
        // the collector's sum: none stated, of another form, or another collector's
        let item = r#"{"key":"roles","status":"observed","rows":1}"#;
        assert_eq!(pre(&unnamed(su), &side_of(item, "")), ("not_read", None, "collector_sum_not_stated"));
        let short = r#","collector":{"tool_sha256":"2831FD0C6163A954DC05BAE2D4B29D54617C912C091774779D19BCB344C80B7A"}"#;
        assert_eq!(pre(&unnamed(su), &side_of(item, short)), ("not_read", None, "collector_sum_not_stated"));
        let other_sum = r#","collector":{"tool_sha256":"0d181c324fc4638558a1c44f91dde82683d804559642650113eb9d556e310e75"}"#;
        assert_eq!(pre(&unnamed(su), &side_of(item, other_sum)), ("not_read", None, "collector_sum_not_named"));
        // a login observed decides presence at any collector
        assert_eq!(pre(&unnamed(&format!("{su},{app},{bob}")), &side_of(item, other_sum)).0, "present");
    }

    /// po.collector of planted side files: each member's text where it reads, else null and the word of why.
    #[test]
    fn the_collector_is_read_member_by_member() {
        let none = |w: &'static str| vec![(None, w), (None, w), (None, w)];
        let c = |side: &str| -> Vec<(Option<String>, &'static str)> {
            let d = object(&handed(side));
            ["tool", "tool_sha256", "queries_sha256"]
                .iter()
                .map(|k| {
                    let (t, w) = collector_member(d.as_deref(), k, *k != "tool");
                    (t.map(str::to_string), w)
                })
                .collect()
        };
        let sum = "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a";
        let q = "719f131089e28b6722b6bd86b1f7f145c97b2d676452b1004dc999002d43e2f0";
        let full = format!(r#"{{"collector":{{"tool":"collect_pg.py","tool_sha256":"{sum}","queries_sha256":"{q}"}}}}"#);
        assert_eq!(
            c(&full),
            [(Some("collect_pg.py".to_string()), "read"), (Some(sum.to_string()), "read"), (Some(q.to_string()), "read")]
        );
        assert_eq!(c("not json"), none("side_file_not_read"));
        assert_eq!(c("[]"), none("side_file_not_read"));
        assert_eq!(c("{}"), none("collector_absent"));
        assert_eq!(c(r#"{"collector":"collect_pg.py"}"#), none("collector_not_object"));
        assert_eq!(c(r#"{"collector":{}}"#), none("member_absent"));
        assert_eq!(
            c(r#"{"collector":{"tool":"","tool_sha256":7,"queries_sha256":"abc"}}"#),
            [(None, "empty_text"), (None, "not_a_text"), (None, "not_hex64")]
        );
    }

    #[test]
    fn memberships_rejects_empty_member_or_roleid() {
        let empty_role = object(&handed(r#"{"memberships":[{"member":"pg_monitor","roleid":""}]}"#));
        assert!(matches!(memberships(empty_role.as_deref()), Memberships::RowUnreadable));
        let empty_member = object(&handed(r#"{"memberships":[{"member":"","roleid":"pg_read_all_stats"}]}"#));
        assert!(matches!(memberships(empty_member.as_deref()), Memberships::RowUnreadable));
    }

    #[test]
    fn snapshot_collection_privileges_missing_from_memberships_is_detected() {
        let snap = object(&handed(
            r#"{"collection":{"role":"collector","privileges":["pg_read_all_stats","pg_write_all_data"]},"memberships":[{"member":"collector","roleid":"pg_read_all_stats"}]}"#,
        ));
        let sc = object(&handed(r#"{"role":"collector","privileges_observed":["pg_read_all_stats"]}"#));
        let Memberships::Complete(rows) = memberships(snap.as_deref()) else { panic!("expected complete") };
        assert!(memberships_missing_observed_privilege(&rows, snap.as_deref(), sc.as_deref()));
    }
}
