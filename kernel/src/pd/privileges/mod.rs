//! The privileges group's fact-makers of the declared PostgreSQL profile (PRIV-1 to PRIV-6 and GRANT-OPTION-POLICY):
//! one module a maker, each a step of the profile's list (`pd::STEPS`), and this module's one reading of the document
//! (`Doc::read`) that every step of the group calls. Each step writes ONE fact of its own kind, the document's case for
//! its requirement, identity `doc` (the word `privileges`), or no fact where the declaration's major is not read
//! (never: the entry refuses such a declaration first). The fact's operands, the same names on every kind of the group:
//!
//! - `inputs`: whether every list the requirement reads was read whole, the first that applies of, in this order:
//!   `snapshot_unread` (the snapshot is not one JSON object with no key twice); `major_unpinned` (the declared major is
//!   none of 14 to 18); `roles_not_whole` (the role list's word, mod.rs `role_rows`, is not `complete`);
//!   `role_fields_not_whole` (a role row does not send each of `rolcanlogin`, `rolsuper`, `rolinherit` and
//!   `rolcreaterole` as a truth value); `refused` (the input's own form is one no answer is read over: a role named
//!   `PUBLIC`, an empty name or one of more than 80 bytes; a membership row naming a name that is no role of the list,
//!   or `pg_database_owner`; one pair on two rows; a cycle of memberships); `predefined_unpinned` (a role whose name
//!   begins `pg_` is not on our pinned roster at the major); `dbowner_not_role` (the declaration's `database_owner` is
//!   no text naming a role of the list); `collection_adds` (the snapshot's `collection` block names a collection role
//!   that is no role of the list, or a predefined role of the roster it holds and no membership row shows);
//!   `members_not_whole` (the membership list is not shown, a row is not read, or a row does not send
//!   `admin_option`, and from major 16 `inherit_option` and `set_option`, as truth values); `objects_not_whole` (the
//!   snapshot holds no `objects` list, a row is no object, has no text `relname`, no text `relkind`, a name stands
//!   on two table rows, or a table's owner is no role of the list); `acl_not_whole` (a table's `relacl` is neither
//!   null nor a list of texts each read by the access item's grammar here, `item`, with a grantor and grantee of the
//!   role list (the grantee perhaps every account), every account given no grant option, one item not written twice
//!   with two grant options, and every letter one the vendor's table (letters.rs) holds for a table at the declared
//!   major; or the major has no pinned table); then the requirement's own lists (each step's module says which):
//!   `admins_not_whole`, `owners_not_whole`, `decl_not_whole`, `defaults_not_whole`; `whole` otherwise.
//! - `subjects`: `absent` where the declaration leaves out the requirement's own list (read as given and empty, no
//!   case); `none` where there is nothing to judge; `some` otherwise.
//! - `witness`, `premise_gap`, `method_gap`, `limit`: truth values, each false unless `inputs` is `whole`: a breach
//!   found; a premise the reading needs and no pinned premise gives; a method this reading has not; a case this unit
//!   does not read.
//!
//! A table is a row of the snapshot's `objects` whose `relkind` is one of the table kinds (`TABLE_KINDS`); a row of
//! any other kind is outside these requirements, and no object of another kind than a relation (a function, say) is
//! read by this group. EVERY letter of a table's ACL is read (letters.rs, the vendor's table of privilege
//! abbreviations pinned by major): each a grant of its own privilege word; a letter the table for a table at the
//! declared major does not hold makes the list not whole (`acl_not_whole`); no letter is dropped. A table whose
//! `relacl` is null has the kind's default at the declared major (letters.rs, the vendor's summary table): every
//! privilege of a table, to the owner, by the owner, with the grant option, and each privilege the table gives PUBLIC
//! by default, to every account, by the owner. The rules key on SELECT, INSERT, UPDATE and DELETE (`FOUR`) where a
//! declaration names a privilege: PRIV-1, PRIV-3 and PRIV-6 refuse a declared privilege outside the four as a form
//! the model does not carry (`refused`); PRIV-4 and PRIV-5 read every letter.
//!
//! THE STOPS: the checked list holds a kind of the group with other operands (`fact`), the driver hands another
//! stage's input, or the declaration is not one JSON object with no key twice; each a fault of ours.

use crate::json::{self, Value};
use crate::trunk::step::{Handed, Made, Returned, Status, Stop};

pub mod gop;
pub mod letters;
pub mod priv1;
pub mod priv2;
pub mod priv3;
pub mod priv4;
pub mod priv5;
pub mod priv6;

/// The operands of every kind of the group, in their declared order.
pub const OPERANDS: [&str; 7] = ["doc", "inputs", "subjects", "witness", "premise_gap", "method_gap", "limit"];

/// The table kinds of the snapshot's `relkind`.
const TABLE_KINDS: [&str; 10] =
    ["r", "p", "v", "m", "f", "table", "view", "partitioned table", "materialized view", "foreign table"];

/// The four privileges a declared question, duty or revoke may name (PRIV-1, PRIV-3, PRIV-6).
pub const FOUR: [&str; 4] = ["SELECT", "INSERT", "UPDATE", "DELETE"];

/// The predefined roles whose reach is a danger (PRIV-2).
pub const DANGER: [&str; 3] = ["pg_read_server_files", "pg_write_server_files", "pg_execute_server_program"];

/// The longest role name read.
const NAME_MAX: usize = 80;

pub struct Role {
    pub name: String,
    pub login: bool,
    pub superuser: bool,
    pub inherit: bool,
    pub createrole: bool,
}

pub struct Edge {
    pub member: String,
    pub role: String,
    pub admin: bool,
    pub inherit: bool,
    pub set: bool,
}

#[derive(Clone, PartialEq)]
pub struct Grant {
    pub grantor: String,
    pub grantee: String,
    pub privilege: &'static str,
    pub option: bool,
}

pub struct Table {
    pub name: String,
    pub owner: String,
    pub acl: Vec<Grant>,
    /// whether its `relacl` is null (`acl` is then the owner's default)
    pub null_acl: bool,
}

/// The document as the group reads it.
pub struct Doc {
    pub decl: Vec<(String, Value)>,
    pub snap: Option<Vec<(String, Value)>>,
    /// the first fault of the common lists, or none where they are whole
    pub common: Option<&'static str>,
    pub major: u32,
    pub roles: Vec<Role>,
    pub edges: Vec<Edge>,
    pub tables: Vec<Table>,
    pub dbowner: String,
}

/// What one role reaches (the server's SET ROLE and inheritance of memberships).
pub struct Reach {
    pub superuser: bool,
    pub capabilities: Vec<String>,
    pub inherited: Vec<String>,
}

fn truth(row: &Value, member: &str) -> Option<bool> {
    match row.get(member) {
        Some(Value::Bool(b)) => Some(*b),
        _ => None,
    }
}

/// An unquoted name of the access item's grammar here: one or more letters, digits or underscores.
fn plain(s: &str) -> bool {
    !s.is_empty() && s.chars().all(|c| c.is_alphanumeric() || c == '_')
}

/// A name of an item: a plain name, or a name in double quotes holding no double quote; the rest after it.
fn name_at(s: &str) -> Option<(String, &str)> {
    if let Some(r) = s.strip_prefix('"') {
        let j = r.find('"')?;
        let inside = &r[..j];
        if inside.is_empty() {
            return None;
        }
        Some((inside.to_string(), &r[j + 1..]))
    } else {
        let k = s.find(|c: char| !(c.is_alphanumeric() || c == '_')).unwrap_or(s.len());
        Some((s[..k].to_string(), &s[k..]))
    }
}

/// One access item `GRANTEE=PRIVILEGES/GRANTOR`: the grantee (`PUBLIC` for the item with no grantee), the letters
/// each with its grant option, and the grantor; none where the item is not read whole.
pub fn item(it: &str) -> Option<(String, Vec<(char, bool)>, String)> {
    let (grantee, rest) = name_at(it)?;
    let rest = rest.strip_prefix('=')?;
    let k = rest.find(|c: char| !(c.is_ascii_alphabetic() || c == '*')).unwrap_or(rest.len());
    let (letters, tail) = rest.split_at(k);
    let (grantor, end) = name_at(tail.strip_prefix('/')?)?;
    if !end.is_empty() || grantor.is_empty() || letters.starts_with('*') || letters.contains("**") {
        return None;
    }
    let b: Vec<char> = letters.chars().collect();
    let mut out = Vec::new();
    for (i, c) in b.iter().enumerate() {
        if *c != '*' {
            out.push((*c, b.get(i + 1) == Some(&'*')));
        }
    }
    let grantee = if grantee.is_empty() { "PUBLIC".to_string() } else { grantee };
    if grantee != "PUBLIC" && !it.starts_with('"') && !plain(&grantee) {
        return None;
    }
    Some((grantee, out, grantor))
}

/// An access list's grants, every letter of every item each under its own privilege word, where every item is read,
/// names roles of `names` (the grantee perhaps every account, `PUBLIC`) and holds only letters the vendor's table
/// `at` holds for a table; none where not (no letter is dropped).
pub fn grants(items: &[Value], names: &[&str], at: &letters::Major) -> Option<Vec<Grant>> {
    let mut out: Vec<Grant> = Vec::new();
    for x in items {
        let (grantee, letters, grantor) = item(x.as_str()?)?;
        if !names.contains(&grantor.as_str()) || !(grantee == "PUBLIC" || names.contains(&grantee.as_str())) {
            return None;
        }
        for (c, option) in letters {
            let privilege = at.table_word(c)?;
            if grantee == "PUBLIC" && option {
                return None;
            }
            let g = Grant { grantor: grantor.clone(), grantee: grantee.clone(), privilege, option };
            match out.iter().find(|o| o.grantor == g.grantor && o.grantee == g.grantee && o.privilege == g.privilege) {
                Some(o) if o.option != g.option => return None,
                Some(_) => {}
                None => out.push(g),
            }
        }
    }
    Some(out)
}

impl Doc {
    pub fn read(given: &Handed) -> Result<Doc, Stop> {
        let p = super::input(given.input)?;
        let decl = super::declaration(p)?;
        let snap = super::snapshot(p);
        let mut d = Doc { decl, snap: None, common: None, major: 0, roles: Vec::new(), edges: Vec::new(), tables: Vec::new(), dbowner: String::new() };
        d.common = d.read_common(p, snap.as_deref());
        d.snap = snap;
        Ok(d)
    }

    fn read_common(&mut self, p: &crate::trunk::step::PdInput, snap: Option<&[(String, Value)]>) -> Option<&'static str> {
        let snap = match snap {
            Some(s) => s,
            None => return Some("snapshot_unread"),
        };
        let major = match super::declared_major(&self.decl, super::server_major(p)) {
            Some(m) => m,
            None => return Some("major_unpinned"),
        };
        self.major = major.parse().unwrap_or(0);
        let (word, rows) = super::role_rows(Some(snap));
        if word != "complete" {
            return Some("roles_not_whole");
        }
        for (row, name) in &rows {
            let f = |m: &str| truth(row, m);
            match (f("rolcanlogin"), f("rolsuper"), f("rolinherit"), f("rolcreaterole")) {
                (Some(login), Some(superuser), Some(inherit), Some(createrole)) => self.roles.push(Role {
                    name: name.to_string(),
                    login,
                    superuser,
                    inherit,
                    createrole,
                }),
                _ => return Some("role_fields_not_whole"),
            }
        }
        let names: Vec<String> = self.roles.iter().map(|r| r.name.clone()).collect();
        let has = |n: &str| names.iter().any(|m| m == n);
        if names.iter().any(|n| n == "PUBLIC" || n.is_empty() || n.len() > NAME_MAX) {
            return Some("refused");
        }
        // the membership list's form (a refusal of the input's form comes before the roster's test)
        let mlist = match json::get(snap, "memberships") {
            Some(Value::Arr(a)) => Some(a),
            _ => None,
        };
        let mut refused = false;
        let mut not_whole = false;
        let (mword, _) = super::memberships(Some(snap));
        if mword != "complete" || mlist.is_none() {
            not_whole = true;
        }
        for row in mlist.map(|a| a.as_slice()).unwrap_or(&[]) {
            let member = row.get("member").and_then(Value::as_str);
            let role = row.get("roleid").and_then(Value::as_str);
            let (member, role) = match (member, role) {
                (Some(m), Some(r)) => (m, r),
                _ => {
                    not_whole = true;
                    continue;
                }
            };
            if !has(member) || !has(role) || member == "pg_database_owner" || role == "pg_database_owner" {
                refused = true;
                continue;
            }
            if self.edges.iter().any(|e| e.member == member && e.role == role) {
                refused = true;
                continue;
            }
            let admin = truth(row, "admin_option");
            let (inherit, set) = if self.major >= 16 {
                (truth(row, "inherit_option"), truth(row, "set_option"))
            } else {
                (Some(true), Some(true))
            };
            match (admin, inherit, set) {
                (Some(admin), Some(inherit), Some(set)) => {
                    self.edges.push(Edge { member: member.to_string(), role: role.to_string(), admin, inherit, set })
                }
                _ => not_whole = true,
            }
        }
        if refused {
            return Some("refused");
        }
        if !not_whole {
            for e in &self.edges {
                if self.closure(&e.role, Mode::Member).iter().any(|n| *n == e.member) {
                    return Some("refused");
                }
            }
        }
        // the pinned roster at the major
        let roster = match json::parse_unique(&p.roster) {
            Ok(Value::Obj(m)) => m,
            _ => return Some("predefined_unpinned"),
        };
        let pinned: Vec<&str> = json::get(&roster, "majors").and_then(|m| m.get(major)).and_then(super::texts).unwrap_or_default();
        if names.iter().any(|n| n.starts_with("pg_") && !pinned.contains(&n.as_str())) {
            return Some("predefined_unpinned");
        }
        match json::get(&self.decl, "database_owner").and_then(Value::as_str) {
            Some(o) if has(o) => self.dbowner = o.to_string(),
            _ => return Some("dbowner_not_role"),
        }
        if self.collection_adds(snap, &pinned) {
            return Some("collection_adds");
        }
        if not_whole {
            return Some("members_not_whole");
        }
        // the tables
        let objs = match super::shown(snap, "objects", "pg_class", &["relname", "relkind", "owner", "relacl"]) {
            Some(a) => a,
            None => return Some("objects_not_whole"),
        };
        let name_refs: Vec<&str> = names.iter().map(String::as_str).collect();
        let at = letters::at(self.major);
        let mut acl_bad = false;
        for row in objs {
            let (name, kind) = match (row.get("relname").and_then(Value::as_str), row.get("relkind").and_then(Value::as_str)) {
                (Some(n), Some(k)) => (n, k),
                _ => return Some("objects_not_whole"),
            };
            if !TABLE_KINDS.contains(&kind) {
                continue;
            }
            if self.tables.iter().any(|t| t.name == name) {
                return Some("objects_not_whole");
            }
            let owner = match row.get("owner").and_then(Value::as_str) {
                Some(o) if has(o) => o.to_string(),
                _ => return Some("objects_not_whole"),
            };
            let null_acl = matches!(row.get("relacl"), Some(Value::Null));
            let acl = match (row.get("relacl"), at) {
                (_, None) => {
                    acl_bad = true;
                    Vec::new()
                }
                (Some(Value::Null), Some(at)) => at.table_default(&owner),
                (Some(Value::Arr(items)), Some(at)) => match grants(items, &name_refs, at) {
                    Some(g) => g,
                    None => {
                        acl_bad = true;
                        Vec::new()
                    }
                },
                _ => {
                    acl_bad = true;
                    Vec::new()
                }
            };
            self.tables.push(Table { name: name.to_string(), owner, acl, null_acl });
        }
        if acl_bad {
            return Some("acl_not_whole");
        }
        None
    }

    /// Whether the snapshot's collection block names a role or a membership the snapshot's lists do not show.
    fn collection_adds(&self, snap: &[(String, Value)], pinned: &[&str]) -> bool {
        let block = match json::get(snap, "collection") {
            Some(Value::Obj(m)) => m,
            _ => return false,
        };
        let usable = |v: Option<&Value>| -> Option<String> {
            let s = v?.as_str()?;
            let first = s.chars().next()?;
            let ok = (first.is_ascii_alphabetic() || first == '_')
                && s.len() <= 64
                && s.chars().all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '.' || c == '-');
            (ok && s != "PUBLIC" && !s.starts_with("pg_")).then(|| s.to_string())
        };
        let collector = match usable(json::get(block, "role")).or_else(|| usable(json::get(&self.decl, "collection_role"))) {
            Some(c) => c,
            None => return false,
        };
        if !self.roles.iter().any(|r| r.name == collector) {
            return true;
        }
        if let Some(Value::Arr(privs)) = json::get(block, "privileges") {
            for p in privs.iter().filter_map(Value::as_str) {
                if pinned.contains(&p)
                    && self.roles.iter().any(|r| r.name == p)
                    && !self.edges.iter().any(|e| e.member == collector && e.role == p)
                {
                    return true;
                }
            }
        }
        false
    }

    pub fn role(&self, name: &str) -> Option<&Role> {
        self.roles.iter().find(|r| r.name == name)
    }

    /// The roles reached from `origin` by memberships whose way `mode` admits, `origin` first.
    pub fn closure(&self, origin: &str, mode: Mode) -> Vec<String> {
        let mut seen = vec![origin.to_string()];
        let mut i = 0;
        while i < seen.len() {
            let current = seen[i].clone();
            for e in self.edges.iter().filter(|e| e.member == current) {
                let enabled = match mode {
                    Mode::Member => true,
                    Mode::Inherit => {
                        if self.major >= 16 {
                            e.inherit
                        } else {
                            self.role(&current).map(|r| r.inherit).unwrap_or(false)
                        }
                    }
                    Mode::Set => self.major < 16 || e.set,
                };
                if enabled && !seen.contains(&e.role) {
                    seen.push(e.role.clone());
                }
            }
            i += 1;
            if seen.len() > 100_000 {
                break;
            }
        }
        seen
    }

    pub fn reach(&self, origin: &str) -> Reach {
        let is_super = self.role(origin).map(|r| r.superuser).unwrap_or(false);
        let switches: Vec<String> =
            if is_super { self.roles.iter().map(|r| r.name.clone()).collect() } else { self.closure(origin, Mode::Set) };
        let mut capabilities: Vec<String> = Vec::new();
        let mut superuser = false;
        for s in &switches {
            if self.role(s).map(|r| r.superuser).unwrap_or(false) {
                superuser = true;
            }
            for t in self.closure(s, Mode::Inherit) {
                if !capabilities.contains(&t) {
                    capabilities.push(t);
                }
            }
        }
        Reach { superuser, capabilities, inherited: self.closure(origin, Mode::Inherit) }
    }

    pub fn table(&self, name: &str) -> Option<&Table> {
        self.tables.iter().find(|t| t.name == name)
    }

    /// A declared list: `Ok(None)` where the key is left out, `Ok(Some(items))` where it is a list, `Err` otherwise.
    pub fn list(&self, key: &str) -> Result<Option<&[Value]>, ()> {
        match json::get(&self.decl, key) {
            None => Ok(None),
            Some(Value::Arr(a)) => Ok(Some(a)),
            Some(_) => Err(()),
        }
    }

    /// The declared administrators and kept table owners (PRIV-2 and GRANT-OPTION-POLICY), or the word of the first
    /// fault: `admins_not_whole` where `administrators` is not a list of texts each a role; `owners_not_whole` where
    /// `table_owners` is left out, is not a list of texts, or names a text that is no role, an administrator, a name
    /// twice, a superuser, or a login that holds CREATEROLE or is a member of a role.
    pub fn admins(&self) -> Result<Vec<String>, &'static str> {
        let mut out: Vec<String> = Vec::new();
        let a = match json::get(&self.decl, "administrators").and_then(super::texts) {
            Some(a) => a,
            None => return Err("admins_not_whole"),
        };
        for n in a {
            if self.role(n).is_none() {
                return Err("admins_not_whole");
            }
            if !out.iter().any(|m| m == n) {
                out.push(n.to_string());
            }
        }
        let t = match json::get(&self.decl, "table_owners").and_then(super::texts) {
            Some(t) => t,
            None => return Err("owners_not_whole"),
        };
        for n in t {
            let r = match self.role(n) {
                Some(r) => r,
                None => return Err("owners_not_whole"),
            };
            if out.iter().any(|m| m == n) || r.superuser {
                return Err("owners_not_whole");
            }
            if r.login && (r.createrole || self.edges.iter().any(|e| e.member == n)) {
                return Err("owners_not_whole");
            }
            out.push(n.to_string());
        }
        Ok(out)
    }

    /// The answer of one question, the server's: does `role` hold `privilege` on `table` (the table is of the list).
    pub fn query(&self, role: &str, table: &Table, privilege: &str) -> Answer {
        let found = self.reach(role);
        let acl: Vec<&Grant> = table.acl.iter().filter(|g| g.privilege == privilege).collect();
        if acl.iter().any(|g| g.grantee == role || g.grantee == "PUBLIC") {
            return Answer::Held;
        }
        if acl.iter().any(|g| found.inherited.contains(&g.grantee)) {
            return Answer::Held;
        }
        if found.superuser {
            return Answer::Held;
        }
        if acl.iter().any(|g| found.capabilities.contains(&g.grantee)) {
            return Answer::Held;
        }
        if acl.iter().any(|g| g.grantee == "pg_database_owner") {
            return Answer::PremiseGap;
        }
        let broad = if privilege == "SELECT" { "pg_read_all_data" } else { "pg_write_all_data" };
        if found.capabilities.iter().any(|c| c == broad) {
            return Answer::MethodGap;
        }
        Answer::NotHeld
    }

    /// Whether `p` is one of the four a declared question, duty or revoke may name.
    pub fn is_privilege(p: &str) -> bool {
        FOUR.contains(&p)
    }

    /// The vendor's table pinned at the declared major (letters.rs), none where no table is pinned.
    pub fn letters(&self) -> Option<&'static letters::Major> {
        letters::at(self.major)
    }

    /// A grant's id as a declared revoke names it: `GRANTEE=LETTER/GRANTOR`, the grantee `PUBLIC` for every account.
    pub fn grant_id(&self, g: &Grant) -> String {
        let letter = self.letters().and_then(|m| m.table_letter(g.privilege)).unwrap_or('?');
        format!("{}={}/{}", g.grantee, letter, g.grantor)
    }
}

#[derive(Clone, Copy, PartialEq)]
pub enum Mode {
    Member,
    Inherit,
    Set,
}

#[derive(Clone, Copy, PartialEq)]
pub enum Answer {
    Held,
    NotHeld,
    PremiseGap,
    MethodGap,
}

/// One requirement's case, as its fact carries it.
pub struct Case {
    pub inputs: &'static str,
    pub subjects: &'static str,
    pub witness: bool,
    pub premise_gap: bool,
    pub method_gap: bool,
    pub limit: bool,
}

impl Case {
    pub fn not_whole(word: &'static str) -> Case {
        Case { inputs: word, subjects: "none", witness: false, premise_gap: false, method_gap: false, limit: false }
    }
    pub fn whole(subjects: &'static str) -> Case {
        Case { inputs: "whole", subjects, witness: false, premise_gap: false, method_gap: false, limit: false }
    }
}

/// The one fact of `kind` for the case `case` returns, the document read once.
pub fn fact(given: &Handed, kind: &str, case: fn(&Doc) -> Case) -> Returned {
    super::known(given.kinds, kind, &OPERANDS)?;
    let d = Doc::read(given)?;
    let c = match d.common {
        Some(w) => Case::not_whole(w),
        None => case(&d),
    };
    let w = |s: &str| Value::Str(s.to_string());
    Ok(vec![Made {
        kind: kind.to_string(),
        status: Status::Known,
        values: vec![
            w("privileges"),
            w(c.inputs),
            w(c.subjects),
            Value::Bool(c.witness),
            Value::Bool(c.premise_gap),
            Value::Bool(c.method_gap),
            Value::Bool(c.limit),
        ],
    }])
}

#[cfg(test)]
mod tests {
    use super::*;

    fn texts(items: &[&str]) -> Vec<Value> {
        items.iter().map(|s| Value::Str(s.to_string())).collect()
    }

    #[test]
    fn every_major_of_the_model_has_a_pinned_table() {
        for m in 14..=18 {
            assert!(letters::at(m).is_some(), "major {m}");
        }
        assert!(letters::at(13).is_none() && letters::at(19).is_none());
    }

    #[test]
    fn every_letter_is_read_and_none_dropped() {
        let at = letters::at(16).unwrap();
        let g = grants(&texts(&["o=arwdDxt/o", "=D/o"]), &["o"], at).unwrap();
        assert_eq!(g.iter().filter(|g| g.grantee == "o").count(), 7);
        assert!(g.iter().any(|g| g.grantee == "PUBLIC" && g.privilege == "TRUNCATE" && !g.option));
    }

    #[test]
    fn a_letter_no_table_holds_makes_the_list_not_whole() {
        let at = letters::at(16).unwrap();
        assert!(grants(&texts(&["o=rX/o"]), &["o"], at).is_none());
        assert!(grants(&texts(&["o=rU/o"]), &["o"], at).is_none());
    }

    #[test]
    fn a_null_list_is_the_kinds_default_at_the_major() {
        for m in 14..=18 {
            let at = letters::at(m).unwrap();
            let d = at.table_default("o");
            assert_eq!(d.len(), at.table_all.chars().count() + at.table_public.chars().count());
            assert!(d.iter().filter(|g| g.grantee == "o").all(|g| g.option && g.grantor == "o"));
        }
    }
}
