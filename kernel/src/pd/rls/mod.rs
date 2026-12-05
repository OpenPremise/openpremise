//! The row security group's fact-makers of the declared PostgreSQL profile, a group that stands apart in its own
//! folder: THE GROUP'S OWN STEP LIST (`STEPS`, in the form of `pd::STEPS`) and one module a maker. Every maker reads the
//! profile's input as the driver hands it (trunk/step.rs, `Input::Pd`) and the checked vocabulary list, and nothing
//! else: no table, no rule set, no facts document, no file and no clock; it calls no function of the evaluator, holds
//! no state between calls, gives no fact an id and no gap an index, and changes no fact an earlier step made.
//!
//! Each step reads the whole document once a call (`Doc::read`) and returns the facts of its own kind alone. The
//! readings the group shares by name with the profile's built makers are made by the built makers' own functions of
//! pd/mod.rs, called from here: the role list (`role_rows`, its word and its rows), a row's truth value (`truth`), the
//! membership list (`memberships`, which rows are read and the role each grants), the declared major (`major_word`)
//! and the server's release (`server_release::server_release`).
//!
//! THE STOPS, a closed list, each a fault of ours: the checked list holds a kind of this group with operands other
//! than the step's code writes (`fact`), the driver hands another stage's input, a path of a whole walk has a role
//! whose `superuser` or `bypassrls` is not read (`Doc::read`, unreachable by the walk's own tests), or the declaration
//! is not one JSON object with no key twice (`Doc::read`; the entry refuses such a declaration before any maker runs),
//! which stops every step of the group. Nothing the customer wrote stops a step: a snapshot that is not one JSON object
//! with no key twice makes no fact of any kind of the group, as the built makers do for such a document.

use crate::eval::kinds::KindList;
use crate::json::{self, Value};
use crate::trunk::step::{Entry, Handed, Made, Optional, PdInput, Returned, Status, Stop};

pub mod membership;
pub mod object;
pub mod rls_doc;
pub mod rls_path;
pub mod rls_path_letter;
pub mod rls_pin_letter;
pub mod rls_policy;
pub mod rls_policy_role;
pub mod rls_required;
pub mod rls_tuple;
pub mod rlsp_doc;
pub mod rlsp_pair;
pub mod rlsp_path;
pub mod rlsp_protected;
pub mod role;
pub mod server_release;

/// The group's steps' names: a closed list in code, never taken from an input. Each is apart from every name of the
/// profile's built list (`pd::Name`), since the driver refuses one step name in two handed lists.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    Role,
    Membership,
    Object,
    ServerRelease,
    RlspProtected,
    RlspDoc,
    RlsDoc,
    RlsPolicy,
    RlsPolicyRole,
    RlsPinLetter,
    RlsPath,
    RlsPathLetter,
    RlsTuple,
    RlspPath,
    RlsRequired,
    RlspPair,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::Role => "rls_role",
            Name::Membership => "rls_membership",
            Name::Object => "rls_object",
            Name::ServerRelease => "rls_server_release",
            Name::RlspProtected => "rlsp_protected",
            Name::RlspDoc => "rlsp_doc",
            Name::RlsDoc => "rls_doc",
            Name::RlsPolicy => "rls_policy",
            Name::RlsPolicyRole => "rls_policy_role",
            Name::RlsPinLetter => "rls_pin_letter",
            Name::RlsPath => "rls_path",
            Name::RlsPathLetter => "rls_path_letter",
            Name::RlsTuple => "rls_tuple",
            Name::RlspPath => "rlsp_path",
            Name::RlsRequired => "rls_required",
            Name::RlspPair => "rlsp_pair",
        }
    }
}

/// The group's list of steps, in its order of making: one entry a step, its name, its maker's module, its function and
/// the earlier steps whose facts it reads (none: each step reads the input alone).
pub const STEPS: &[Entry] = &[
    Entry { name: Name::Role.word(), module: "pd/rls/role.rs", step: role::make, reads: &[] },
    Entry { name: Name::Membership.word(), module: "pd/rls/membership.rs", step: membership::make, reads: &[] },
    Entry { name: Name::Object.word(), module: "pd/rls/object.rs", step: object::make, reads: &[] },
    Entry { name: Name::ServerRelease.word(), module: "pd/rls/server_release.rs", step: server_release::make, reads: &[] },
    Entry { name: Name::RlspProtected.word(), module: "pd/rls/rlsp_protected.rs", step: rlsp_protected::make, reads: &[] },
    Entry { name: Name::RlspDoc.word(), module: "pd/rls/rlsp_doc.rs", step: rlsp_doc::make, reads: &[] },
    Entry { name: Name::RlsDoc.word(), module: "pd/rls/rls_doc.rs", step: rls_doc::make, reads: &[] },
    Entry { name: Name::RlsPolicy.word(), module: "pd/rls/rls_policy.rs", step: rls_policy::make, reads: &[] },
    Entry { name: Name::RlsPolicyRole.word(), module: "pd/rls/rls_policy_role.rs", step: rls_policy_role::make, reads: &[] },
    Entry { name: Name::RlsPinLetter.word(), module: "pd/rls/rls_pin_letter.rs", step: rls_pin_letter::make, reads: &[] },
    Entry { name: Name::RlsPath.word(), module: "pd/rls/rls_path.rs", step: rls_path::make, reads: &[] },
    Entry { name: Name::RlsPathLetter.word(), module: "pd/rls/rls_path_letter.rs", step: rls_path_letter::make, reads: &[] },
    Entry { name: Name::RlsTuple.word(), module: "pd/rls/rls_tuple.rs", step: rls_tuple::make, reads: &[] },
    Entry { name: Name::RlspPath.word(), module: "pd/rls/rlsp_path.rs", step: rlsp_path::make, reads: &[] },
    Entry { name: Name::RlsRequired.word(), module: "pd/rls/rls_required.rs", step: rls_required::make, reads: &[] },
    Entry { name: Name::RlspPair.word(), module: "pd/rls/rlsp_pair.rs", step: rlsp_pair::make, reads: &[] },
];

/// One made fact before it is put in its kind's order: its kind and its operands by name.
struct Named {
    kind: &'static str,
    values: Vec<(&'static str, Value)>,
}

/// A made fact for the cases: its kind and its operands by name.
#[cfg(test)]
pub(in crate::pd) type CaseFact = (&'static str, Vec<(&'static str, Value)>);

/// The facts of every kind of the group for one input, each its kind and its operands by name, as every step reads
/// them (`Doc::read`): for the cases beside the makers (pd/withheld_cases.rs).
#[cfg(test)]
pub(in crate::pd) fn read_for_cases(p: &PdInput) -> Result<Option<Vec<CaseFact>>, Stop> {
    Ok(Doc::read(p)?.map(|d| d.facts.into_iter().map(|f| (f.kind, f.values)).collect()))
}

/// The facts of one kind of the group, made from the profile's input: the step of `kind` calls this with its kind's
/// id. A stop where the input is another stage's, or where the checked list does not hold the kind with exactly the
/// operands its code writes.
fn of_kind(given: &Handed, kind: &str) -> Returned {
    let p = super::input(given.input)?;
    let named = match Doc::read(p)? {
        Some(d) => d.facts,
        None => Vec::new(),
    };
    let decl = given.kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == kind).ok_or(Stop)?;
    let order: Vec<&str> = decl.operands.iter().map(|o| o.name.as_str()).collect();
    let mut out = Vec::new();
    for f in named.into_iter().filter(|f| f.kind == kind) {
        out.push(fact(&order, f)?);
    }
    let _: &KindList = given.kinds;
    Ok(out)
}

/// A made fact in the declared order of its kind's operands; a stop where the names are not exactly those operands.
fn fact(order: &[&str], f: Named) -> Result<Made, Stop> {
    if f.values.len() != order.len() {
        return Err(Stop);
    }
    let mut values = Vec::new();
    for name in order {
        let v = f.values.iter().find(|(n, _)| n == name).ok_or(Stop)?;
        values.push(v.1.clone());
    }
    Ok(Made { kind: f.kind.to_string(), status: Status::Known, values })
}

/// A word value.
fn w(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// A truth value or a null.
fn ob(b: Option<bool>) -> Value {
    match b {
        Some(b) => Value::Bool(b),
        None => Value::Null,
    }
}

/// A word or a null.
fn ow(s: Option<&str>) -> Value {
    match s {
        Some(s) => w(s),
        None => Value::Null,
    }
}

/// A truth value where the value is one; none otherwise.
fn boolean(v: Option<&Value>) -> Option<bool> {
    match v {
        Some(Value::Bool(b)) => Some(*b),
        _ => None,
    }
}

/// A text of one to `n` code points (a usable name).
fn usable(v: Option<&Value>, n: usize) -> Option<&str> {
    match v {
        Some(Value::Str(s)) if !s.is_empty() && s.chars().count() <= n => Some(s),
        _ => None,
    }
}

/// A list every member of which is a text.
fn texts(v: Option<&Value>) -> Option<Vec<&str>> {
    match v {
        Some(v) => super::texts(v),
        None => None,
    }
}

/// A policy's `polroles` as read: a list every member of which is a text that may name a role. A member names no role,
/// so the list is not read, as a list with a member that is no text, where the member is exactly the withheld-value
/// text, is exactly `<withheld option>`, or has `=` as its last character, the text taken as written with nothing
/// trimmed (the forms a value withheld from a list takes); and, only where the role list is read whole (`roles_read`
/// is `complete`), where it is neither exactly `public` nor exactly the name of a role of the list as read (`names`).
fn role_texts<'a>(v: Option<&'a Value>, roles_read: &str, names: &[&str]) -> Option<Vec<&'a str>> {
    texts(v).filter(|r| {
        !r.iter().any(|t| {
            super::withheld(t)
                || *t == "<withheld option>"
                || t.ends_with('=')
                || (roles_read == "complete" && *t != "public" && !names.iter().any(|n| n == t))
        })
    })
}

/// A relation's owner as the walk reads it: its text, or the empty text where it is not sent, is no text, or is the
/// withheld-value text (no name; the walk is not whole there and reads no path through it).
fn owner_name(o: &Value) -> String {
    super::named(o.get("owner")).and_then(Value::as_str).unwrap_or("").to_string()
}

/// THE WORD a read of the walk's sources, of the policies or of the pairs carries where the withheld-value text is the
/// only cause that left it not whole (pd.rls_doc's `doc_paths_read`, `doc_policies_read` and `doc_pairs_read`, and the
/// policies' word where the tuples, the pairs and the required policies copy it): its work id is `input`.
const WITHHELD_WORD: &str = "name_withheld";

/// The greatest length, in code points, of a relation's, a policy's or a declared name: the kinds' id length.
const NAME_LEN: usize = 128;

/// The greatest count of paths, and the greatest length of a path's or a pair's name in code points (the kinds'
/// id length), past which the walk is `capped`.
const PATH_CAP: usize = 256;
const PATH_NAME_LEN: usize = 200;

/// The four row commands, in their order, and the access letters of rows.
const FOUR: [&str; 4] = ["SELECT", "INSERT", "UPDATE", "DELETE"];
const ROW_LETTERS: [char; 4] = ['a', 'd', 'r', 'w'];

/// A text cut into pieces, each quoted or not: a piece in single quotes (a literal, `''` a quote inside) or in double
/// quotes (a name, `""` a quote inside) is quoted; an unclosed quote runs to the end and is quoted.
fn quoted_spans(t: &[char]) -> Vec<(bool, Vec<char>)> {
    let mut out = Vec::new();
    let mut buf: Vec<char> = Vec::new();
    let mut i = 0;
    while i < t.len() {
        let ch = t[i];
        if ch == '\'' || ch == '"' {
            if !buf.is_empty() {
                out.push((false, std::mem::take(&mut buf)));
            }
            let mut j = i + 1;
            while j < t.len() {
                if t[j] == ch && j + 1 < t.len() && t[j + 1] == ch {
                    j += 2;
                    continue;
                }
                if t[j] == ch {
                    break;
                }
                j += 1;
            }
            let end = (j + 1).min(t.len());
            out.push((true, t[i..end].to_vec()));
            i = j + 1;
        } else {
            buf.push(ch);
            i += 1;
        }
    }
    if !buf.is_empty() {
        out.push((false, buf));
    }
    out
}

/// Whether the `(` at the start closes at the `)` at the end, no parenthesis inside quotes counted.
fn encloses(t: &[char]) -> bool {
    let mut d: i64 = 0;
    let mut pos = 0;
    for (q, piece) in quoted_spans(t) {
        if q {
            pos += piece.len();
            continue;
        }
        for ch in piece {
            d += match ch {
                '(' => 1,
                ')' => -1,
                _ => 0,
            };
            if d == 0 && pos + 1 < t.len() {
                return false;
            }
            pos += 1;
        }
    }
    true
}

/// THE NORMAL FORM of an expression: blanks stripped at both ends; parentheses that enclose the whole dropped, again
/// and again; then, outside quotes, every run of blanks one space and every letter lower case.
fn normal(x: &str) -> String {
    let mut t: Vec<char> = x.trim().chars().collect();
    while t.len() >= 2 && t[0] == '(' && t[t.len() - 1] == ')' && encloses(&t) {
        let inner: String = t[1..t.len() - 1].iter().collect();
        t = inner.trim().chars().collect();
    }
    let mut out = String::new();
    for (q, piece) in quoted_spans(&t) {
        if q {
            out.extend(piece);
            continue;
        }
        let mut blank = false;
        for ch in piece {
            if ch.is_whitespace() {
                if !blank {
                    out.push(' ');
                }
                blank = true;
            } else {
                blank = false;
                out.extend(ch.to_lowercase());
            }
        }
    }
    out
}

/// One part of an access item, a grantee or a grantor: an unquoted name of letters, digits and `_`, a name in double
/// quotes (`""` a quote inside), or nothing. Its text as written and the place after it; none where the form is not
/// met before `stop`.
fn acl_name(s: &[char], mut i: usize) -> Option<(String, usize)> {
    let start = i;
    if i < s.len() && s[i] == '"' {
        i += 1;
        loop {
            if i >= s.len() {
                return None;
            }
            if s[i] == '"' {
                if i + 1 < s.len() && s[i + 1] == '"' {
                    i += 2;
                    continue;
                }
                i += 1;
                break;
            }
            i += 1;
        }
    } else {
        while i < s.len() && (s[i].is_ascii_alphanumeric() || s[i] == '_') {
            i += 1;
        }
    }
    Some((s[start..i].iter().collect(), i))
}

/// An access item of the form `GRANTEE=LETTERS/GRANTOR` (each name as `acl_name` reads it, the letters ASCII letters
/// and `*`): its grantee as written and its letters; none for any other text.
fn acl_item(it: &str) -> Option<(String, String)> {
    let s: Vec<char> = it.chars().collect();
    let (grantee, i) = acl_name(&s, 0)?;
    if i >= s.len() || s[i] != '=' {
        return None;
    }
    let mut j = i + 1;
    let ls = j;
    while j < s.len() && (s[j].is_ascii_alphabetic() || s[j] == '*') {
        j += 1;
    }
    let letters: String = s[ls..j].iter().collect();
    if j >= s.len() || s[j] != '/' {
        return None;
    }
    let (_, k) = acl_name(&s, j + 1)?;
    if k != s.len() {
        return None;
    }
    Some((grantee, letters))
}

/// A name as an access item writes it, its quotes taken off (`""` one quote inside).
fn unquote(t: &str) -> String {
    if t.starts_with('"') && t.len() >= 2 {
        t[1..t.len() - 1].replace("\"\"", "\"")
    } else {
        t.to_string()
    }
}

/// A list of texts written as one JSON list with `, ` between members, every letter as itself but `"`, `\` and the
/// control letters (the written form of a path's and a pair's name).
fn list_name(items: &[&str]) -> String {
    let mut out = String::from("[");
    for (i, s) in items.iter().enumerate() {
        if i > 0 {
            out.push_str(", ");
        }
        out.push('"');
        for ch in s.chars() {
            match ch {
                '"' => out.push_str("\\\""),
                '\\' => out.push_str("\\\\"),
                '\n' => out.push_str("\\n"),
                '\r' => out.push_str("\\r"),
                '\t' => out.push_str("\\t"),
                '\u{8}' => out.push_str("\\b"),
                '\u{c}' => out.push_str("\\f"),
                c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
                c => out.push(c),
            }
        }
        out.push('"');
    }
    out.push(']');
    out
}

/// A role's four switches as the group's pd.role holds them.
#[derive(Clone, Copy)]
struct Switches {
    login: Option<bool>,
    superuser: Option<bool>,
    inherit: Option<bool>,
    bypassrls: Option<bool>,
}

/// One row of the membership list as the group's pd.membership holds it.
struct Mem {
    member: Option<String>,
    role: Option<String>,
    inherit_option: Option<bool>,
    set_option: Option<bool>,
}

/// An access list's letters for a role: every row letter held, none held (the list there and JSON null), or the
/// member not in the row.
#[derive(Clone, PartialEq, Eq)]
enum Letters {
    Held(Vec<char>),
    Null,
    Absent,
}

/// The whole document as the group reads it, once a call: the facts of every kind of the group.
struct Doc {
    facts: Vec<Named>,
}

impl Doc {
    /// The document's facts; the plain stop where the declaration is not one JSON object with no key twice
    /// (`pd::declaration`), and none where the snapshot is not. The
    /// walk is not whole where a row of the snapshot's `inherits` names T as `parent` and, the same, where one names T
    /// as `child` (T inherits from another table or is a partition of one): the profile's paper has not ruled it.
    /// THE WITHHELD-VALUE TEXT is never a name where the group matches names (T among the objects, a policy and an
    /// inherits row to T, a view's base relations to the objects and to T, a declared view exemption to a view): it is
    /// never equal to another text, two such texts are two unknown names, and a match or a drop that would rest on it
    /// leaves the read not whole by its existing word: T's rows `unread`, the policies `row_not_of_type` (a policy
    /// named by it `row_no_name`), the walk not whole.
    /// WHAT LEFT THE WALK, AND THE POLICIES, NOT WHOLE is kept apart (`super::Causes`): the withheld-value text where a
    /// name stands, and every other fault. Every check of the walk's sources and of the policies is made, none skipped
    /// because an earlier one failed (the role list's and the membership list's own readers, `role_read` and
    /// `membership_read`, look at every row too); the words the facts carry are read from the same checks. Where the
    /// withheld-value text is the only cause, the walk reads `name_withheld` (not `unread`), the policies
    /// `name_withheld` (not the word of their first failed check), and the pairs `name_withheld` where neither of the
    /// two stopped on any other cause and the pairs are not too long; any other cause beside it keeps the existing
    /// word.
    /// A stop where a path's role stands on no role row whose `superuser` and `bypassrls` are read (the walk makes that
    /// unreachable: a fault of ours).
    fn read(p: &PdInput) -> Result<Option<Doc>, Stop> {
        let decl = super::declaration(p)?;
        let Some(snap) = super::snapshot(p) else { return Ok(None) };
        let mut facts: Vec<Named> = Vec::new();
        let mut put = |kind: &'static str, values: Vec<(&'static str, Value)>| facts.push(Named { kind, values });

        // ---- the major, by the profile's one rule (pd/mod.rs `major_word`): its word where it is one of 14 to 18
        let major: Option<&'static str> = super::declared_major(&decl, super::server_major(p));
        let major_n: Option<i64> = major.and_then(|m| m.parse().ok());

        // ---- pd.server_release, by the profile's one release function
        let sr = server_release::values(p, &decl);
        put(server_release::KIND, sr);

        // ---- pd.role: the role list by the profile's one test (`role_rows`), each switch by `truth`
        let (roles_read, rows, roles_causes) = super::role_read(Some(&snap));
        let mut role: Vec<(String, Switches)> = Vec::new();
        for (row, name) in rows {
            let t = |m: &str| boolean(Some(&super::truth(row, m)));
            let s = Switches {
                login: t(role::LOGIN),
                superuser: t(role::SUPERUSER),
                inherit: t(role::INHERIT),
                bypassrls: t(role::BYPASSRLS),
            };
            role.push((name.to_string(), s));
            put(
                role::KIND,
                vec![
                    ("name", w(name)),
                    ("login", ob(s.login)),
                    ("superuser", ob(s.superuser)),
                    ("inherit", ob(s.inherit)),
                    ("bypassrls", ob(s.bypassrls)),
                    ("roles_read", w(roles_read)),
                ],
            );
        }
        let role_of = |n: &str| role.iter().find(|(m, _)| m == n).map(|(_, s)| *s);

        // ---- pd.membership: every row of the shown list; the rows the profile's one test reads take their role from it
        let (_, read, edges_causes) = super::membership_read(Some(&snap));
        let mem_rows = super::shown(&snap, "memberships", "pg_auth_members", &["member", "roleid"]);
        let mut mems: Vec<Mem> = Vec::new();
        for (i, r) in mem_rows.unwrap_or(&[]).iter().enumerate() {
            let text = |k: &str| r.get(k).and_then(Value::as_str).map(str::to_string);
            let granted = match read.iter().find(|(j, _)| *j == i) {
                Some((_, g)) => Some(g.to_string()),
                None => text("roleid"),
            };
            let m = Mem {
                member: text("member"),
                role: granted,
                inherit_option: boolean(r.get("inherit_option")),
                set_option: boolean(r.get("set_option")),
            };
            put(
                membership::KIND,
                vec![
                    ("row", Value::Int(i.to_string())),
                    ("member", ow(m.member.as_deref())),
                    ("role", ow(m.role.as_deref())),
                    ("inherit_option", ob(m.inherit_option)),
                    ("set_option", ob(m.set_option)),
                ],
            );
            mems.push(m);
        }

        // ---- pd.object: identity schema and name; the relations list's word
        let objs = json::get(&snap, "objects");
        let kind_word = |o: &Value| -> &'static str {
            match o.get("relkind").and_then(Value::as_str) {
                Some("r") => "table",
                Some("p") => "partitioned_table",
                Some("v") => "view",
                Some("m") => "materialized_view",
                Some("f") => "foreign_table",
                Some("S") => "sequence",
                _ => "other_kind",
            }
        };
        let (objects_read, orows): (&str, Vec<&Value>) = match objs {
            Some(Value::Arr(a)) => {
                let good: Vec<&Value> = a
                    .iter()
                    .filter(|o| {
                        matches!(o, Value::Obj(_))
                            && usable(o.get("schema"), NAME_LEN).is_some()
                            && usable(o.get("relname"), NAME_LEN).is_some()
                    })
                    .collect();
                fn pair(o: &Value) -> (Option<&str>, Option<&str>) {
                    (o.get("schema").and_then(Value::as_str), o.get("relname").and_then(Value::as_str))
                }
                let twice = |o: &Value| good.iter().filter(|x| pair(x) == pair(o)).count() > 1;
                let word = if good.len() != a.len() {
                    "row_no_identity"
                } else if good.iter().any(|o| twice(o)) {
                    "identity_twice"
                } else if good.iter().any(|o| !matches!(o.get("relkind"), Some(Value::Str(_)))) {
                    "row_not_of_type"
                } else {
                    "complete"
                };
                (word, good.iter().filter(|o| !twice(o)).copied().collect())
            }
            _ => ("unread", Vec::new()),
        };
        let sname = |o: &Value, k: &str| o.get(k).and_then(Value::as_str).unwrap_or("").to_string();
        for o in &orows {
            put(
                object::KIND,
                vec![
                    ("schema", w(&sname(o, "schema"))),
                    ("name", w(&sname(o, "relname"))),
                    ("owner", ow(super::named(o.get("owner")).and_then(Value::as_str))),
                    ("obj_kind", w(kind_word(o))),
                    ("objects_read", w(objects_read)),
                ],
            );
        }

        // ---- the protected tables, pd.rlsp_protected, pd.rlsp_doc, and T
        let (shape, prot): (&str, Vec<&str>) = match json::get(&decl, "protected_tables") {
            None => ("none_named", Vec::new()),
            Some(v) => match v {
                Value::Arr(a) if a.iter().all(|x| usable(Some(x), NAME_LEN).is_some()) => {
                    let mut seen: Vec<&str> = Vec::new();
                    for x in a.iter().filter_map(Value::as_str) {
                        if !seen.contains(&x) {
                            seen.push(x);
                        }
                    }
                    if seen.is_empty() { ("none_named", seen) } else { ("list", seen) }
                }
                _ => ("not_of_type", Vec::new()),
            },
        };
        let mut t_found: Vec<&Value> = Vec::new();
        let t_rows = if shape != "list" {
            "no_name"
        } else if objects_read != "complete" {
            "unread"
        } else {
            t_found = orows
                .iter()
                .filter(|o| {
                    o.get("relname").and_then(Value::as_str) == Some(prot[0])
                        && matches!(kind_word(o), "table" | "partitioned_table")
                })
                .copied()
                .collect();
            // a table named by the withheld-value text may be T: T is neither found once nor found absent on it,
            // and the objects are read for T not whole
            let t_withheld = orows.iter().any(|o| {
                o.get("relname").and_then(Value::as_str).is_some_and(super::withheld)
                    && matches!(kind_word(o), "table" | "partitioned_table")
            });
            match (t_found.len(), t_withheld) {
                (0 | 1, true) => "unread",
                (0, false) => "no_row",
                (1, false) => "once",
                _ => "many_rows",
            }
        };
        let t: Option<&Value> = if t_rows == "once" { Some(t_found[0]) } else { None };
        for n in &prot {
            put(rlsp_protected::KIND, vec![("name", w(n))]);
        }
        put(
            rlsp_doc::KIND,
            vec![
                ("name", w("rls_table")),
                ("rlsp_major", ow(major)),
                ("rlsp_prot_shape", w(shape)),
                ("rlsp_prot_count", if shape == "list" { Value::Int(prot.len().to_string()) } else { Value::Null }),
                ("rlsp_t_rows", w(t_rows)),
            ],
        );
        let t_schema = t.map(|t| sname(t, "schema"));
        let t_name = t.map(|t| sname(t, "relname"));
        // the withheld-value text is never equal to another text: no pair is on T by it
        let on_t = |s: Option<&Value>, n: Option<&Value>| -> bool {
            match (&t_schema, &t_name, s.and_then(Value::as_str), n.and_then(Value::as_str)) {
                (Some(ts), Some(tn), Some(s), Some(n)) => {
                    ts == s && tn == n && ![ts.as_str(), tn.as_str(), s, n].iter().any(|x| super::withheld(x))
                }
                _ => false,
            }
        };
        // a pair that may name T though it is not on T: a withheld-value text in T's schema or name or in the pair's,
        // where no other part of the two is plainly another name; nothing is read as off T on it
        let may_be_t = |s: &str, n: &str| -> bool {
            match (&t_schema, &t_name) {
                (Some(ts), Some(tn)) => {
                    let part = |a: &str, b: &str| (!super::withheld(a) && !super::withheld(b)).then(|| a == b);
                    let (ps, pn) = (part(ts.as_str(), s), part(tn.as_str(), n));
                    ps != Some(false) && pn != Some(false) && (ps.is_none() || pn.is_none())
                }
                _ => false,
            }
        };
        let may_be_on_t = |s: Option<&Value>, n: Option<&Value>| -> bool {
            match (s.and_then(Value::as_str), n.and_then(Value::as_str)) {
                (Some(s), Some(n)) => may_be_t(s, n),
                // a withheld-value text with the other part not sent: whether the pair is T's is not known
                (None, Some(n)) => t_name.is_some() && super::withheld(n),
                (Some(s), None) => t_schema.is_some() && super::withheld(s),
                _ => false,
            }
        };

        // ---- the declared predicate and one expression's word
        let dp = json::get(&decl, "declared_predicate").and_then(Value::as_str);
        let dp_n = dp.map(normal);
        let dpw: Option<&str> = match dp_n.as_deref() {
            None | Some("") => None,
            Some("true") => Some("true"),
            Some("false") => Some("false"),
            Some(_) => Some("tenant_eq"),
        };
        // a word and its state: 0 known, 1 not known (no declared predicate), 2 outside the grammar
        let term = |x: &Value, check: bool| -> (Option<&'static str>, u8) {
            let x = match x {
                Value::Str(s) => s,
                // an absent USING is its own word, never `null` (a restrictive policy with no expression restricts
                // nothing: the vendor's rowsecurity.c at 14.24 to 18.7)
                _ => return (Some(if check { "implicit_using" } else { "absent" }), 0),
            };
            let n = normal(x);
            if n == "true" {
                return (Some("true"), 0);
            }
            if n == "false" {
                return (Some("false"), 0);
            }
            if dpw == Some("tenant_eq") && Some(&n) == dp_n.as_ref() {
                return (Some("tenant_eq"), 0);
            }
            if dpw.is_none() {
                return (None, 1);
            }
            (None, 2)
        };

        // the roles a role reaches by the membership rows whose option is true, the role itself among them
        let closure = |x: &str, inherit: bool| -> Vec<String> {
            let mut seen = vec![x.to_string()];
            let mut q = vec![x.to_string()];
            while !q.is_empty() {
                let c = q.remove(0);
                for m in &mems {
                    let opt = if inherit { m.inherit_option } else { m.set_option };
                    if m.member.as_deref() == Some(c.as_str()) && !super::withheld(&c) && opt == Some(true) {
                        if let Some(r) = &m.role {
                            if !seen.contains(r) {
                                seen.push(r.clone());
                                q.push(r.clone());
                            }
                        }
                    }
                }
            }
            seen
        };
        // ---- the policies on T, tied by both operands; the list's word
        let cmd_word = |v: Option<&Value>| -> Option<&'static str> {
            match v.and_then(Value::as_str) {
                Some("*") => Some("ALL"),
                Some("r") => Some("SELECT"),
                Some("a") => Some("INSERT"),
                Some("w") => Some("UPDATE"),
                Some("d") => Some("DELETE"),
                _ => None,
            }
        };
        let nullable_text = |p: &Value, k: &str| matches!(p.get(k), Some(Value::Null) | Some(Value::Str(_)));
        // the role list's names as read, for a policy's role members (`role_texts`)
        let role_names: Vec<&str> = role.iter().map(|(n, _)| n.as_str()).collect();
        let typed = |p: &Value| -> bool {
            cmd_word(p.get("polcmd")).is_some()
                && matches!(role_texts(p.get("polroles"), roles_read, &role_names), Some(r) if !r.is_empty())
                && matches!(p.get("polpermissive"), Some(Value::Bool(_)))
                && nullable_text(p, "polqual")
                && nullable_text(p, "polwithcheck")
        };
        // the causes a policy's own fields give it, each check made: its command, each role member (the withheld text
        // the withheld cause; the option text, a name whose last character is `=`, and, where the role list is read
        // whole, a name neither `public` nor a role of the list, each another fault, as `role_texts` reads them; no
        // list, or an empty one, another fault), its permissive flag and its two expressions
        let type_causes = |p: &Value, c: &mut super::Causes| {
            if cmd_word(p.get("polcmd")).is_none() {
                c.add(false);
            }
            match texts(p.get("polroles")) {
                None => c.add(false),
                Some(r) if r.is_empty() => c.add(false),
                Some(r) => {
                    for t in r {
                        if super::withheld(t) {
                            c.add(true);
                        } else if t == "<withheld option>"
                            || t.ends_with('=')
                            || (roles_read == "complete" && t != "public" && !role_names.contains(&t))
                        {
                            c.add(false);
                        }
                    }
                }
            }
            if !matches!(p.get("polpermissive"), Some(Value::Bool(_))) {
                c.add(false);
            }
            if !nullable_text(p, "polqual") || !nullable_text(p, "polwithcheck") {
                c.add(false);
            }
        };
        let pols = json::get(&snap, "policies");
        let mut pol_rows: Vec<&Value> = Vec::new();
        // what left the policies not whole, kept apart: every check of every policy is made
        let mut pol_causes = super::Causes::default();
        let pol_word: &str = match (pols, t) {
            (Some(Value::Arr(all)), Some(_)) => {
                let ont: Vec<&Value> =
                    all.iter().filter(|p| matches!(p, Value::Obj(_)) && on_t(p.get("schema"), p.get("polrelid"))).collect();
                // a policy with a part not sent, the other part T's or not sent too: whether it is on T is not known
                let cannot_tell_plain = |p: &Value| {
                    let rel_text = p.get("polrelid").and_then(Value::as_str);
                    (p.get("schema").and_then(Value::as_str).is_none() || rel_text.is_none())
                        && (rel_text.is_none() || rel_text == t_name.as_deref())
                };
                // a withheld-value text in T's names or the policy's: whether it is on T is not known
                let cannot_tell_withheld = |p: &Value| may_be_on_t(p.get("schema"), p.get("polrelid"));
                let cannot_tell = |p: &Value| cannot_tell_plain(p) || cannot_tell_withheld(p);
                // a policy named by the withheld-value text names none, as a policy with no name
                let named: Vec<&Value> =
                    ont.iter().filter(|p| usable(super::named(p.get("polname")), NAME_LEN).is_some()).copied().collect();
                fn pn(p: &Value) -> Option<&str> {
                    p.get("polname").and_then(Value::as_str)
                }
                let twice = |p: &Value| named.iter().filter(|q| pn(q) == pn(p)).count() > 1;
                for p in &ont {
                    // a policy on T with no usable name: the withheld text, or a name of another form
                    if usable(super::named(p.get("polname")), NAME_LEN).is_none() {
                        pol_causes.add(p.get("polname").and_then(Value::as_str).is_some_and(super::withheld));
                    }
                    // every policy on T is read for its type, a policy with no name among them
                    type_causes(p, &mut pol_causes);
                }
                if named.iter().any(|p| twice(p)) {
                    pol_causes.add(false);
                }
                for p in all {
                    if !matches!(p, Value::Obj(_)) || cannot_tell_plain(p) {
                        pol_causes.add(false);
                    }
                    if matches!(p, Value::Obj(_)) && cannot_tell_withheld(p) {
                        pol_causes.add(true);
                    }
                }
                let word = if named.len() != ont.len() {
                    "row_no_name"
                } else if named.iter().any(|p| twice(p)) {
                    "name_twice"
                } else if all.iter().any(|p| !matches!(p, Value::Obj(_)) || cannot_tell(p)) || named.iter().any(|p| !typed(p))
                {
                    "row_not_of_type"
                } else {
                    "complete"
                };
                pol_rows = named.iter().filter(|p| !twice(p) && typed(p)).copied().collect();
                word
            }
            (Some(Value::Arr(_)), None) => "complete",
            _ => {
                pol_causes.add(false);
                "unread"
            }
        };
        // THE WORD `name_withheld`: the policies are not whole and the withheld-value text is their only cause; any
        // other cause keeps the word its check gives
        let pol_read: &str = if pol_causes.withheld_only() { WITHHELD_WORD } else { pol_word };
        let mut states: Vec<u8> = Vec::new();
        let mut pol_names: Vec<String> = Vec::new();
        for p in &pol_rows {
            let name = p.get("polname").and_then(Value::as_str).unwrap_or("");
            let cmd = cmd_word(p.get("polcmd"));
            let (u, su) = term(p.get("polqual").unwrap_or(&Value::Null), false);
            let (c, sc) = term(p.get("polwithcheck").unwrap_or(&Value::Null), true);
            states.push(su);
            states.push(sc);
            pol_names.push(name.to_string());
            put(
                rls_policy::KIND,
                vec![
                    ("name", w(name)),
                    ("command", ow(cmd)),
                    ("command_all", ob(cmd.map(|c| c == "ALL"))),
                    ("using", ow(u)),
                    ("check", ow(c)),
                ],
            );
            // the expression a new row is checked by: the policy's check, or where it has none its USING (the vendor's
            // create_policy page: a policy FOR ALL or FOR UPDATE with no WITH CHECK applies its USING to new rows); a
            // policy with neither reads `absent`, which admits no row and restricts none, as its USING reads
            let nc: Option<&str> = if c == Some("implicit_using") { u } else { c };
            // the roles the policy applies to: each role it names, and each role of the role list whose member closure
            // (`closure(.., true)`) reaches a role it names
            let mut seen: Vec<String> = Vec::new();
            let mut applies: Vec<String> = Vec::new();
            for r in role_texts(p.get("polroles"), roles_read, &role_names).unwrap_or_default() {
                let r = if r == "public" { "PUBLIC".to_string() } else { r.to_string() };
                applies.push(r.clone());
                if r != "PUBLIC" {
                    for (x, _) in &role {
                        if x != &r && closure(x, true).contains(&r) {
                            applies.push(x.clone());
                        }
                    }
                }
            }
            for r in applies {
                if seen.contains(&r) {
                    continue;
                }
                seen.push(r.clone());
                put(
                    rls_policy_role::KIND,
                    vec![
                        ("policy", w(name)),
                        ("role", w(&r)),
                        ("permissive", ob(boolean(p.get("polpermissive")))),
                        ("command", ow(cmd)),
                        ("using", ow(u)),
                        ("check", ow(c)),
                        ("new_check", ow(nc)),
                    ],
                );
            }
        }
        let grammar: Option<&str> = if t.is_none() {
            None
        } else if states.contains(&2) {
            Some("outside_finite_tenant")
        } else if states.contains(&1) {
            None
        } else {
            Some("finite_tenant")
        };

        // ---- THE PINS (the kinds page, 9): read from our pinned table, the input's `pins`, where it is handed;
        // both words `unpinned` and no pd.rls_pin_letter fact where it is not, or where it is not one JSON object with
        // no key twice whose `members` is an object.
        let pins = pin_blocks(p);
        let block = |name: &str| pins.as_ref().and_then(|m| json::get(m, name));
        let mut letters_pinned = "unpinned";
        if let Some(lp) = major_n.and_then(|m| at_major(block("privilege_letter_pins"), m, |_| true).map(|p| (m, p))) {
            let (m, lp) = lp;
            if lp.get("id").and_then(Value::as_str) == Some("PG-M5-PRIV-1") && digest_ok(lp) && flags_ok(lp) && sources_ok(lp, m) {
                if let Some(rows) = pin_letters(lp) {
                    letters_pinned = "pinned";
                    for (command, letter, column) in rows {
                        put(rls_pin_letter::KIND, vec![("command", w(command)), ("letter", w(&letter)), ("column_level", Value::Bool(column))]);
                    }
                }
            }
        }
        let cmd_pinned = match major_n.and_then(|m| {
            at_major(block("command_policy_pins"), m, |p| p.get("id").and_then(Value::as_str) == Some("PG-M5-CMD-1")).map(|p| (m, p))
        }) {
            Some((m, cp)) if digest_ok(cp) && flags_ok(cp) && sources_ok(cp, m) => "pinned",
            _ => "unpinned",
        };

        // ---- THE WALK: whether its sources are whole
        let viewlike = |o: &Value| matches!(o.get("relkind").and_then(Value::as_str), Some("v") | Some("m"));
        let bases = |o: &Value| -> Option<Vec<(String, String)>> {
            match o.get("base_relations") {
                Some(Value::Arr(a)) => a
                    .iter()
                    .map(|x| match (x.get("schema").and_then(Value::as_str), x.get("relname").and_then(Value::as_str)) {
                        (Some(s), Some(n)) if matches!(x, Value::Obj(_)) => Some((s.to_string(), n.to_string())),
                        _ => None,
                    })
                    .collect(),
                _ => None,
            }
        };
        // the withheld-value text is never equal to another text: a base so named finds no object
        let find = |s: &str, n: &str| {
            if super::withheld(s) || super::withheld(n) {
                return None;
            }
            orows.iter().find(|o| o.get("schema").and_then(Value::as_str) == Some(s) && o.get("relname").and_then(Value::as_str) == Some(n)).copied()
        };
        // a view object named by the withheld-value text in its schema or name may be the base a view names where no
        // plain object holds that pair (a relation's name is one in its schema): whether the base is a view is not
        // known
        let may_be_view = |s: &str, n: &str| -> bool {
            let part = |x: Option<&str>, y: &str| -> Option<bool> {
                match x {
                    Some(x) if !super::withheld(x) && !super::withheld(y) => Some(x == y),
                    Some(_) => None,
                    None => Some(false),
                }
            };
            orows.iter().any(|b| {
                let ps = part(b.get("schema").and_then(Value::as_str), s);
                let pn = part(b.get("relname").and_then(Value::as_str), n);
                viewlike(b) && ps != Some(false) && pn != Some(false) && (ps.is_none() || pn.is_none())
            })
        };
        // what left the walk's sources not whole, kept apart (`super::Causes`): every check below is made, none
        // skipped because an earlier one failed; the walk is whole where no cause stands
        let mut walk = super::Causes::default();
        walk.join(roles_causes);
        // a role row's four switches are tested on every row of the shown list, its name read or not: a row named by
        // the withheld-value text is no role, and its switches are still a source of the walk
        if let Some(Value::Arr(all)) = json::get(&snap, "roles") {
            let switch_unread = |row: &Value| {
                [role::LOGIN, role::SUPERUSER, role::INHERIT, role::BYPASSRLS]
                    .iter()
                    .any(|&m| boolean(Some(&super::truth(row, m))).is_none())
            };
            if all.iter().any(|row| matches!(row, Value::Obj(_)) && switch_unread(row)) {
                walk.add(false);
            }
        }
        match mem_rows {
            None => walk.add(false),
            Some(rs) => {
                walk.join(edges_causes);
                if rs.len() != mems.len() {
                    walk.add(false);
                }
                for m in &mems {
                    if m.inherit_option.is_none() || m.set_option.is_none() {
                        walk.add(false);
                    }
                    // a membership's end that stands on no read row of the role list: the withheld cause where the
                    // end is the withheld-value text, another fault where it is a plain name or not sent
                    for end in [m.member.as_deref(), m.role.as_deref()] {
                        match end {
                            Some(x) if super::withheld(x) => walk.add(true),
                            Some(x) if role_of(x).is_none() => walk.add(false),
                            Some(_) => {}
                            None => walk.add(false),
                        }
                    }
                }
            }
        }
        if objects_read != "complete" {
            walk.add(false);
        }
        if orows.iter().any(|o| viewlike(o) && bases(o).is_none()) {
            walk.add(false);
        }
        for o in orows.iter().filter(|o| viewlike(o)) {
            for (s, n) in bases(o).unwrap_or_default() {
                match find(&s, &n) {
                    // a view over a view
                    Some(b) => {
                        if viewlike(b) {
                            walk.add(false);
                        }
                    }
                    // a view object named by the withheld-value text may be the base
                    None => {
                        if may_be_view(&s, &n) {
                            walk.add(true);
                        }
                    }
                }
                // a view's base relation named by the withheld-value text is no relation found: whether it is T, or
                // a view, is not known
                if super::withheld(&s) || super::withheld(&n) {
                    walk.add(true);
                }
            }
        }
        for k in ["rls_exempt_logins", "view_exemptions"] {
            if let Some(v) = json::get(&decl, k) {
                if super::texts(v).is_none() {
                    walk.add(false);
                }
            }
        }
        // the withheld-value text is never equal to another text: no base is T's by it
        let on_t_pair = |s: &str, n: &str| {
            t_schema.as_deref() == Some(s)
                && t_name.as_deref() == Some(n)
                && ![s, n].iter().any(|x| super::withheld(x))
                && !t_schema.as_deref().is_some_and(super::withheld)
        };
        // the owner of a relation not read as a name: the withheld cause where it is the withheld-value text
        let owner_withheld = |o: &Value| o.get("owner").and_then(Value::as_str).is_some_and(super::withheld);
        let mut views: Vec<&Value> = Vec::new();
        let invoker = |v: &Value| {
            texts(v.get("reloptions")).unwrap_or_default().iter().any(|x| {
                let x: String = x.to_lowercase().replace(' ', "");
                matches!(x.as_str(), "security_invoker=true" | "security_invoker=on" | "security_invoker=yes" | "security_invoker=1")
            })
        };
        // a login stands where a row of the shown role list, its name read or not, can log in: each login leads a path
        // through every view over T
        let has_login = matches!(json::get(&snap, "roles"), Some(Value::Arr(all))
            if all.iter().any(|row| matches!(super::truth(row, role::LOGIN), Value::Bool(true))));
        // T's own checks are made wherever T is found once, whatever an earlier check gave
        if let Some(tv) = t {
            if tv.get("relkind").and_then(Value::as_str) == Some("p") {
                walk.add(false);
            }
            match json::get(&snap, "inherits") {
                Some(Value::Arr(inh)) if inh.iter().all(|x| matches!(x, Value::Obj(_))) => {
                    if inh.iter().any(|x| {
                        on_t(x.get("parent_schema"), x.get("parent")) || on_t(x.get("child_schema"), x.get("child"))
                    }) {
                        walk.add(false);
                    }
                    if inh.iter().any(|x| {
                        may_be_on_t(x.get("parent_schema"), x.get("parent"))
                            || may_be_on_t(x.get("child_schema"), x.get("child"))
                    }) {
                        walk.add(true);
                    }
                }
                _ => walk.add(false),
            }
            let over_t = |o: &Value| bases(o).unwrap_or_default().iter().any(|(s, n)| on_t_pair(s, n));
            if orows.iter().any(|o| o.get("relkind").and_then(Value::as_str) == Some("m") && over_t(o)) {
                walk.add(false);
            }
            // a view whose base is T's but for a withheld-value text of T's own names, or of the base's, may be over
            // T: it is read neither as over T nor as not over it, and the walk is not whole
            if orows.iter().any(|o| viewlike(o) && bases(o).unwrap_or_default().iter().any(|(s, n)| may_be_t(s, n))) {
                walk.add(true);
            }
            // an owner sent as the withheld-value text is no name: read as not sent, the walk not whole
            if super::named(tv.get("owner")).and_then(Value::as_str).is_none() {
                walk.add(owner_withheld(tv));
            }
            let acl_bad = |o: &Value| match o.get("relacl") {
                None | Some(Value::Null) => false,
                v => texts(v).is_none(),
            };
            if acl_bad(tv) {
                walk.add(false);
            }
            views = orows.iter().filter(|o| o.get("relkind").and_then(Value::as_str) == Some("v") && over_t(o)).copied().collect();
            views.sort_by(|a, b| (sname(a, "schema"), sname(a, "relname")).cmp(&(sname(b, "schema"), sname(b, "relname"))));
            for v in &views {
                // a view row with no `reloptions` key is a view source not read (a key left out is never read as
                // null, nor as a view with no options): the walk is not whole; a null is the catalog's no options
                let opts_bad = match v.get("reloptions") {
                    None => true,
                    Some(Value::Null) => false,
                    o => texts(o).is_none() || texts(o).unwrap_or_default().iter().any(|x| invoker_unread(x)),
                };
                if super::named(v.get("owner")).and_then(Value::as_str).is_none() {
                    walk.add(owner_withheld(v));
                }
                // a security definer view leads each login's path through it to its owner: an owner that is a plain
                // name on no read row of the role list is another fault wherever a login stands, the walk whole or
                // not (each path's role on a read row, read here before any path is built)
                if has_login
                    && !invoker(v)
                    && super::named(v.get("owner")).and_then(Value::as_str).is_some_and(|x| role_of(x).is_none())
                {
                    walk.add(false);
                }
                if acl_bad(v) || opts_bad {
                    walk.add(false);
                }
            }
            let mut rels = vec![tv];
            rels.extend(views.iter().copied());
            for r in rels {
                if let Some(Value::Arr(items)) = r.get("relacl") {
                    // an item that is no access item: the withheld cause where it is exactly the withheld-value text
                    // (the collector's other list markers are other faults), another fault otherwise
                    for it in items {
                        match it.as_str() {
                            Some(x) if acl_item(x).is_none() => walk.add(super::withheld(x)),
                            Some(_) => {}
                            None => walk.add(false),
                        }
                    }
                }
            }
            if let Some(Value::Arr(ex)) = json::get(&decl, "view_exemptions") {
                for e in ex.iter().filter_map(Value::as_str) {
                    // an object named by the withheld-value text may bear the exempted name: it is counted with them
                    let is_e = |o: &&Value| o.get("relname").and_then(Value::as_str) == Some(e);
                    let is_w = |o: &&Value| o.get("relname").and_then(Value::as_str).is_some_and(super::withheld);
                    let (ne, nw) = (orows.iter().filter(|o| is_e(o)).count(), orows.iter().filter(|o| is_w(o)).count());
                    if ne >= 2 {
                        walk.add(false);
                    }
                    if nw >= 1 && ne + nw >= 2 {
                        walk.add(true);
                    }
                }
                // a view over T named by the withheld-value text may be one the declaration exempts: it is read
                // neither as exempt nor as not, and the walk is not whole
                if !ex.is_empty()
                    && views.iter().any(|v| v.get("relname").and_then(Value::as_str).is_some_and(super::withheld))
                {
                    walk.add(true);
                }
            }
        }

        // THE LETTERS a role holds on a relation
        let letters = |e: &str, r: &Value| -> Letters {
            if role_of(e).and_then(|s| s.superuser) == Some(true) {
                return Letters::Held(ROW_LETTERS.to_vec());
            }
            let acl = match r.get("relacl") {
                None => return Letters::Absent,
                Some(Value::Null) => return Letters::Null,
                Some(v) => texts(Some(v)).unwrap_or_default(),
            };
            let mut inh = closure(e, true);
            inh.push("PUBLIC".to_string());
            let mut held: Vec<char> = Vec::new();
            for it in acl {
                if let Some((g, ls)) = acl_item(it) {
                    let g = unquote(&g);
                    let g = if g.is_empty() { "PUBLIC".to_string() } else { g };
                    if inh.contains(&g) {
                        for ch in ls.chars().filter(|c| ROW_LETTERS.contains(c)) {
                            if !held.contains(&ch) {
                                held.push(ch);
                            }
                        }
                    }
                }
            }
            if inh.iter().any(|r| r == "pg_read_all_data") && !held.contains(&'r') {
                held.push('r');
            }
            if inh.iter().any(|r| r == "pg_write_all_data") {
                for ch in ['a', 'w', 'd'] {
                    if !held.contains(&ch) {
                        held.push(ch);
                    }
                }
            }
            held.sort();
            Letters::Held(held)
        };
        let meet = |a: Letters, b: Letters| -> Letters {
            match (a, b) {
                (Letters::Absent, _) | (_, Letters::Absent) => Letters::Absent,
                (Letters::Null, _) | (_, Letters::Null) => Letters::Null,
                (Letters::Held(x), Letters::Held(y)) => Letters::Held(x.into_iter().filter(|c| y.contains(c)).collect()),
            }
        };
        // one path: its name's five parts, its effective role, its letters, its view mode and its view
        struct Path {
            parts: [String; 5],
            role: String,
            letters: Letters,
            mode: &'static str,
            view: Option<usize>,
        }
        let mut paths: Vec<Path> = Vec::new();
        // the paths are built only on a whole walk: where a cause stands they are not, and the checks that read them
        // (the count and the names' lengths, the pairs' lengths) are not reached; each path's role on a read row is
        // read before them, on every security definer view's owner above, and again here
        if let (Some(tv), true) = (t, walk.whole()) {
            let mut logins: Vec<&str> =
                role.iter().filter(|(_, s)| s.login == Some(true)).map(|(n, _)| n.as_str()).collect();
            logins.sort();
            let via = |paths: &mut Vec<Path>, l: &str, route: &str, r: &str| {
                for (vi, v) in views.iter().enumerate() {
                    let inv = invoker(v);
                    let e = if inv { r.to_string() } else { owner_name(v) };
                    let lets = meet(letters(r, v), letters(&e, tv));
                    paths.push(Path {
                        parts: [l.to_string(), route.to_string(), if route == "view" { String::new() } else { r.to_string() }, sname(v, "schema"), sname(v, "relname")],
                        role: e,
                        letters: lets,
                        mode: if inv { "invoker" } else { "owner" },
                        view: Some(vi),
                    });
                }
            };
            for l in logins {
                paths.push(Path {
                    parts: [l.to_string(), "direct".to_string(), String::new(), String::new(), String::new()],
                    role: l.to_string(),
                    letters: letters(l, tv),
                    mode: "direct",
                    view: None,
                });
                via(&mut paths, l, "view", l);
                let mut set: Vec<String> = closure(l, false).into_iter().filter(|r| r != l).collect();
                set.sort();
                for r in set {
                    paths.push(Path {
                        parts: [l.to_string(), "set".to_string(), r.clone(), String::new(), String::new()],
                        role: r.clone(),
                        letters: letters(&r, tv),
                        mode: "direct",
                        view: None,
                    });
                    via(&mut paths, l, "set_view", &r);
                }
            }
            // an effective role that stands on no read row of the role list: the walk is not whole
            if paths.iter().any(|p| role_of(&p.role).is_none()) {
                walk.add(false);
                paths.clear();
            }
        }
        let pname = |p: &Path| list_name(&[&p.parts[0], &p.parts[1], &p.parts[2], &p.parts[3], &p.parts[4]]);
        // THE WORD `name_withheld`: the walk is not whole and the withheld-value text is its only cause, every check of
        // its sources made; any other cause keeps `unread`
        let doc_paths = if walk.withheld_only() {
            WITHHELD_WORD
        } else if !walk.whole() {
            "unread"
        } else if paths.len() > PATH_CAP || paths.iter().any(|p| pname(p).chars().count() > PATH_NAME_LEN) {
            "capped"
        } else {
            "complete"
        };
        let pairs_long = doc_paths == "complete"
            && paths.iter().any(|p| pol_names.iter().any(|q| list_name(&[&pname(p), q]).chars().count() > PATH_NAME_LEN));
        // THE WORD `name_withheld` on the pairs: the pairs are not too long, and every cause that left the paths or the
        // policies not whole is the withheld-value text (each of the two `complete` or `name_withheld`, one of them the
        // word); where the paths stopped on it the pairs' lengths are not reached
        let held = |x: &str| x == "complete" || x == WITHHELD_WORD;
        let one_held = doc_paths == WITHHELD_WORD || pol_read == WITHHELD_WORD;
        let doc_pairs = if !pairs_long && held(doc_paths) && held(pol_read) && one_held {
            WITHHELD_WORD
        } else if doc_paths != "complete" || pairs_long {
            "paths_not_whole"
        } else if pol_read != "complete" {
            "policies_not_whole"
        } else {
            "complete"
        };
        // the two exemption lists, each by the profile's one test (`declared_list`): only `absent` (none declared, the
        // customer's own list left out) and `declared` are read; in any other state the list is not read, and every
        // tuple that reads it reads its walk not whole
        let (exempt_word, exempt) = super::declared_list(&decl, "rls_exempt_logins");
        let (vex_word, vex) = super::declared_list(&decl, "view_exemptions");
        let list_state = |w: &str| match w {
            "declared" => "declared",
            "absent" => "none_declared",
            _ => "not_read",
        };
        let (exempt_state, vex_state) = (list_state(exempt_word), list_state(vex_word));
        if let (Some(tv), "complete") = (t, doc_paths) {
            let t_owner = owner_name(tv);
            for p in &paths {
                let nm = pname(p);
                let login = p.parts[0].as_str();
                let exempt_v = if exempt_state == "not_read" { Value::Null } else { Value::Bool(exempt.contains(&login)) };
                put(rls_path::KIND, vec![("name", w(&nm)), ("login", w(login)), ("exempt", exempt_v)]);
                if let Letters::Held(ls) = &p.letters {
                    for l in ls {
                        put(rls_path_letter::KIND, vec![("path", w(&nm)), ("letter", w(&l.to_string()))]);
                    }
                }
                put(rlsp_path::KIND, vec![("name", w(&nm)), ("view_mode", w(p.mode))]);
                let Some(Switches { superuser: Some(su), bypassrls: Some(by), .. }) = role_of(&p.role) else {
                    return Err(Stop);
                };
                let owner = closure(&p.role, true).contains(&t_owner);
                let view_exempt = p.view.is_some_and(|vi| vex.contains(&sname(views[vi], "relname").as_str()));
                // a path through a view reads the view exemptions; every path reads the exempt logins
                // an owner's path where the forced flag is not read is not whole: never read as forced, nor as not
                let force_unread = owner && boolean(tv.get("relforcerowsecurity")).is_none();
                let tuple_paths = if exempt_state == "not_read" || (p.view.is_some() && vex_state == "not_read") || force_unread {
                    "unread"
                } else {
                    doc_paths
                };
                let form = match p.letters {
                    Letters::Absent => "absent",
                    Letters::Null => "null",
                    Letters::Held(_) => "list",
                };
                for c in FOUR {
                    for o in ["tenant_a", "tenant_b"] {
                        for n in ["tenant_a", "tenant_b"] {
                            put(
                                rls_tuple::KIND,
                                vec![
                                    ("path", w(&nm)),
                                    ("command", w(c)),
                                    ("old_row", w(o)),
                                    ("new_row", w(n)),
                                    ("login", w(login)),
                                    ("role", w(&p.role)),
                                    ("tenant", w("tenant_a")),
                                    ("superuser", Value::Bool(su)),
                                    ("bypass", Value::Bool(by)),
                                    ("table_owner", Value::Bool(owner)),
                                    ("view_exempt", Value::Bool(view_exempt)),
                                    ("view_mode", w(p.mode)),
                                    ("privileges_form", w(form)),
                                    ("member_of_form", w("absent")),
                                    ("policies_read", w(pol_read)),
                                    ("paths_read", w(tuple_paths)),
                                    ("exempt_logins_list", w(exempt_state)),
                                    ("view_exemptions_list", w(vex_state)),
                                ],
                            );
                        }
                    }
                }
                if doc_pairs == "complete" {
                    for q in &pol_names {
                        put(
                            rlsp_pair::KIND,
                            vec![
                                ("name", w(&list_name(&[&nm, q]))),
                                ("path", w(&nm)),
                                ("policy", w(q)),
                                ("login", w(login)),
                                ("role", w(&p.role)),
                                ("superuser", Value::Bool(su)),
                                ("bypass", Value::Bool(by)),
                                ("table_owner", Value::Bool(owner)),
                                // the member list is read whole on every whole walk, and the policy's roles are
                                // taken by its closure (pd.rls_policy_role): the pair reads membership as read
                                ("rlsp_memberof", w("list")),
                                ("policies_read", w(pol_read)),
                                ("paths_read", w(if force_unread { "unread" } else { doc_paths })),
                            ],
                        );
                    }
                }
            }
        }

        // ---- pd.rls_required
        let rq = json::get(&decl, "required_policies");
        let rq_ok: Option<Vec<&str>> = match rq {
            Some(Value::Arr(a)) if a.iter().all(|x| usable(Some(x), NAME_LEN).is_some()) => {
                Some(a.iter().filter_map(Value::as_str).collect())
            }
            _ => None,
        };
        let doc_required = match (rq, &rq_ok) {
            (None, _) => "none_declared",
            (Some(_), Some(l)) if l.is_empty() => "none_declared",
            (Some(_), Some(_)) => "complete",
            (Some(_), None) => "not_of_type",
        };
        let mut seen: Vec<&str> = Vec::new();
        for n in rq_ok.unwrap_or_default() {
            if !seen.contains(&n) {
                seen.push(n);
                put(rls_required::KIND, vec![("name", w(n)), ("policies_read", w(pol_read))]);
            }
        }

        // ---- pd.rls_doc
        put(
            rls_doc::KIND,
            vec![
                ("section", w("rls_table")),
                ("protected", Value::Bool(t.is_some())),
                ("enabled", ob(t.and_then(|t| boolean(t.get("relrowsecurity"))))),
                ("force", ob(t.and_then(|t| boolean(t.get("relforcerowsecurity"))))),
                ("paths_complete", ob(boolean(json::get(&decl, "access_paths_complete")))),
                ("input_form", w("normalized_declaration")),
                ("grammar", ow(grammar)),
                ("declared_predicate", ow(dpw)),
                ("letters_pinned", w(letters_pinned)),
                ("cmd_pinned", w(cmd_pinned)),
                ("doc_paths_read", w(doc_paths)),
                ("doc_policies_read", w(pol_read)),
                ("doc_required_read", w(doc_required)),
                ("doc_pairs_read", w(doc_pairs)),
            ],
        );
        let _ = major_n;
        Ok(Some(Doc { facts }))
    }
}

/// A view option that names security_invoker with a value outside both closed lists (true, on, yes, 1; false, off,
/// no, 0), letter case and blanks aside: the option is not read, and the walk is not whole.
fn invoker_unread(x: &str) -> bool {
    let x: String = x.to_lowercase().replace(' ', "");
    match x.strip_prefix("security_invoker") {
        Some(rest) => !matches!(rest, "=true" | "=on" | "=yes" | "=1" | "=false" | "=off" | "=no" | "=0"),
        None => false,
    }
}

/// The seven flags of a pin and of its block, each at its value (the kinds page, 9).
const FLAGS7: [(&str, bool); 7] = [
    ("execution_authorized", false),
    ("hardware_authorized", false),
    ("industrial_release_authorized", false),
    ("release_allowed", false),
    ("physical_validation", false),
    ("simulation", true),
    ("self_approved", false),
];

/// Our pinned table's blocks: the members of its `members` object, where the input hands the table and it is one
/// JSON object with no key twice whose `members` is an object; none otherwise.
fn pin_blocks(p: &PdInput) -> Option<Vec<(String, Value)>> {
    let bytes = handed(&p.pins)?;
    match json::parse_unique(bytes) {
        Ok(Value::Obj(m)) => match json::get(&m, "members") {
            Some(Value::Obj(b)) => Some(b.clone()),
            _ => None,
        },
        _ => None,
    }
}

/// An object holding each of the seven flags at its value, each exactly a truth value.
fn flags_ok(o: &Value) -> bool {
    matches!(o, Value::Obj(_)) && FLAGS7.iter().all(|(k, v)| matches!(o.get(k), Some(Value::Bool(b)) if b == v))
}

/// The one pin of a block at the major: the block an object with the seven flags at their values whose `pins` is a
/// list, and exactly one member of it an object whose `major_range` is the one-member list [the major] and which the
/// test takes; none otherwise.
fn at_major<'a>(block: Option<&'a Value>, major: i64, take: impl Fn(&Value) -> bool) -> Option<&'a Value> {
    let block = block?;
    if !flags_ok(block) {
        return None;
    }
    let pins = match block.get("pins") {
        Some(Value::Arr(a)) => a,
        _ => return None,
    };
    let at: Vec<&Value> = pins
        .iter()
        .filter(|p| matches!(p, Value::Obj(_)))
        .filter(|p| match p.get("major_range") {
            Some(Value::Arr(r)) if r.len() == 1 => matches!(&r[0], Value::Int(i) if i.parse::<i64>().ok() == Some(major)),
            _ => false,
        })
        .filter(|p| take(p))
        .collect();
    if at.len() == 1 { Some(at[0]) } else { None }
}

/// A pin's digest verifies: its `pin_sha256` is the lower-case hexadecimal SHA-256 of the pin without that member,
/// written as JSON with its keys sorted, the separators `,` and `:` and non-ASCII letters as themselves.
fn digest_ok(pin: &Value) -> bool {
    let (members, want) = match (pin, pin.get("pin_sha256").and_then(Value::as_str)) {
        (Value::Obj(m), Some(want)) => (m, want),
        _ => return false,
    };
    let body = Value::Obj(members.iter().filter(|(k, _)| k != "pin_sha256").cloned().collect());
    crate::sha256::hex(&json::canonical(&body)) == want
}

/// A pin's sources verify: `source_refs` a list of one member or more, each an object whose `url` holds `/docs/M/`
/// (M the major in decimal), whose `sha256` is 64 lower-case hexadecimal letters and whose `quoted_passage` is a text
/// with a letter other than white space.
fn sources_ok(pin: &Value, major: i64) -> bool {
    let refs = match pin.get("source_refs") {
        Some(Value::Arr(a)) if !a.is_empty() => a,
        _ => return false,
    };
    let docs = format!("/docs/{major}/");
    refs.iter().all(|r| {
        matches!(r, Value::Obj(_))
            && r.get("url").and_then(Value::as_str).is_some_and(|u| u.contains(&docs))
            && r.get("sha256").and_then(Value::as_str).is_some_and(|h| h.len() == 64 && h.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b)))
            && r.get("quoted_passage").and_then(Value::as_str).is_some_and(|q| q.chars().any(|c| !c.is_whitespace()))
    })
}

/// A pin's letters and column words, one row each of the four commands in their order: its `letters` an object whose
/// keys are exactly the four commands, each a one-letter text and the four distinct, and its `column_level` an object
/// with exactly the same keys, each a truth value; none otherwise.
fn pin_letters(pin: &Value) -> Option<Vec<(&'static str, String, bool)>> {
    fn exactly_four(v: Option<&Value>) -> Option<&[(String, Value)]> {
        match v {
            Some(Value::Obj(m)) if m.len() == 4 && FOUR.iter().all(|c| m.iter().any(|(k, _)| k == c)) => Some(m),
            _ => None,
        }
    }
    let letters = exactly_four(pin.get("letters"))?;
    let columns = exactly_four(pin.get("column_level"))?;
    let mut rows = Vec::new();
    for c in FOUR {
        let letter = match json::get(letters, c) {
            Some(Value::Str(s)) if s.chars().count() == 1 => s.clone(),
            _ => return None,
        };
        let column = match json::get(columns, c) {
            Some(Value::Bool(b)) => *b,
            _ => return None,
        };
        rows.push((c, letter, column));
    }
    let mut seen: Vec<&str> = rows.iter().map(|r| r.1.as_str()).collect();
    seen.sort();
    seen.dedup();
    if seen.len() == 4 { Some(rows) } else { None }
}

/// A file of the input that is not required: its bytes where handed.
fn handed(o: &Optional) -> Option<&[u8]> {
    super::handed(o)
}
