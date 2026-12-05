//! The schema and database access lists as the six makers of the access lists read them (po.schema_doc,
//! po.schema_row, po.schema_grant, po.database_doc, po.database_row, po.database_grant): no maker, the reading they
//! share. Each section of the snapshot is read first by a gate in the order of the served reader's section gate: a
//! snapshot not read, a list of the views not read that is not known, the section's view among them, the section
//! absent, the section no list, a row no object, a column absent from a row, a column that may not be null written
//! null; then what this reader needs before a row can be named: the row's name a text; then a name written on two
//! rows; then, for the schemas alone, no row named `pg_catalog`. Then THE COLLECTOR's WORD (`listed`): the side
//! file's `entries` must hold exactly one item keyed by the section, its status `observed` beside a list with rows or
//! `observed_empty` beside the empty list, and its `rows`, where it carries one, the list's count. Each is its own
//! word, and a section is `complete` only where none applies. Nothing of a section not read whole is made into a row
//! fact. The served preconditions do not read this way: they take a section wherever it is a list and pass over a
//! row or an item they cannot read; this reader is the stricter, on purpose (absence is never a value).

use super::{get, Node};

/// A column of a section: its name and whether the served reader lets it be null.
pub struct Column {
    pub name: &'static str,
    pub nullable: bool,
}

/// The schemas section: the view `pg_namespace` and its three columns, the served reader's (nspacl may be null).
pub const SCHEMAS: (&str, &str, &[Column]) = (
    "schemas",
    "pg_namespace",
    &[
        Column { name: "nspname", nullable: false },
        Column { name: "nspowner", nullable: false },
        Column { name: "nspacl", nullable: true },
    ],
);

/// The databases section: the view `pg_database` and its six columns, the served reader's (datacl may be null).
pub const DATABASES: (&str, &str, &[Column]) = (
    "databases",
    "pg_database",
    &[
        Column { name: "datname", nullable: false },
        Column { name: "owner", nullable: false },
        Column { name: "datallowconn", nullable: false },
        Column { name: "datistemplate", nullable: false },
        Column { name: "datacl", nullable: true },
        Column { name: "is_current", nullable: false },
    ],
);

/// How a section of the snapshot reads: a word that it was not read whole, or its rows, each an object whose name
/// (the section's first column) is a text no other row writes.
pub enum Section<'a> {
    NotRead(&'static str),
    Complete(Vec<(&'a str, &'a [(String, Node)])>),
}

/// The list of the views not read, where `collection.unreadable_views` is a list of texts; none otherwise (only a
/// list of texts names the views not read, as po.sd4_doc's `schemas_word` reads it).
fn views(snapshot: &[(String, Node)]) -> Option<Vec<&str>> {
    match get(snapshot, "collection") {
        Some(Node::Obj(c)) => match get(c, "unreadable_views") {
            Some(Node::Arr(a)) => a.iter().map(Node::as_str).collect(),
            _ => None,
        },
        _ => None,
    }
}

/// A section of the snapshot as read, the first word that applies: `snapshot_not_read`, `views_unknown`,
/// `view_unreadable`, `section_absent`, `not_list`, `row_not_object`, `column_absent`, `column_null`,
/// `name_not_text`, `name_twice`, and for the schemas `no_catalog_row`; then the collector's word for the section's
/// key where it is not whole (`listed`, one of `LISTED`); else complete.
pub fn section<'a>(
    snapshot: Option<&'a [(String, Node)]>,
    sidecar: Option<&[(String, Node)]>,
    of: &(&str, &str, &[Column]),
) -> Section<'a> {
    let (key, view, columns) = *of;
    let Some(snapshot) = snapshot else { return Section::NotRead("snapshot_not_read") };
    let Some(views) = views(snapshot) else { return Section::NotRead("views_unknown") };
    if views.contains(&view) {
        return Section::NotRead("view_unreadable");
    }
    let rows = match get(snapshot, key) {
        None => return Section::NotRead("section_absent"),
        Some(Node::Arr(a)) => a,
        Some(_) => return Section::NotRead("not_list"),
    };
    let mut read: Vec<(&str, &[(String, Node)])> = Vec::new();
    for row in rows {
        let Node::Obj(m) = row else { return Section::NotRead("row_not_object") };
        for c in columns {
            match get(m, c.name) {
                None => return Section::NotRead("column_absent"),
                Some(Node::Null) if !c.nullable => return Section::NotRead("column_null"),
                _ => {}
            }
        }
        let Some(name) = get(m, columns[0].name).and_then(Node::as_str) else {
            return Section::NotRead("name_not_text");
        };
        read.push((name, m));
    }
    for (i, (name, _)) in read.iter().enumerate() {
        if read[..i].iter().any(|(other, _)| other == name) {
            return Section::NotRead("name_twice");
        }
    }
    if key == "schemas" && !read.iter().any(|(name, _)| *name == "pg_catalog") {
        return Section::NotRead("no_catalog_row");
    }
    if let Some(i) = listed(sidecar, key, rows.len(), false) {
        return Section::NotRead(LISTED[i]);
    }
    Section::Complete(read)
}

/// THE COLLECTOR's WORDS for a list not read whole, in the order `listed` tries them: `side_file_not_read` (the side
/// file not handed or no JSON object), `entries_unread` (its `entries` absent or no list), `not_listed` (no item of
/// `entries` an object whose `key` is the list's key), `twice` (two or more), the item's status where it is not
/// `observed` or `observed_empty` (`declared_absent`, `unreadable`, `missing`, `unsupported`, else `other_status`),
/// `observed_but_empty` (status `observed` beside the empty list), `empty_but_rows` (status `observed_empty` beside
/// a list with rows), `rows_absent` (no `rows` where the list's rule asks for one), `rows_not_count` (a `rows` that
/// is no whole number written in digits), `rows_differ` (a `rows` that is not the list's count).
pub const LISTED: [&str; 14] = [
    "side_file_not_read",
    "entries_unread",
    "not_listed",
    "twice",
    "declared_absent",
    "unreadable",
    "missing",
    "unsupported",
    "other_status",
    "observed_but_empty",
    "empty_but_rows",
    "rows_absent",
    "rows_not_count",
    "rows_differ",
];

/// The collector's word for the list keyed `key` whose list in the snapshot holds `count` rows (COMMON-2 rules 1 and
/// 8, and the rows of the role list's rule): none where the one decision (listed.rs, `decide`) reads it whole; else
/// the place in `LISTED` of its word: `side_file_not_read` where no side file is handed, then the decision's
/// (`rows_absent` for a `rows` absent or null, `rows_not_count` for one no whole number, `rows_differ` for one
/// unequal to the count). `rows_needed` is kept for the callers' form; every list needs its rows now.
pub fn listed(sidecar: Option<&[(String, Node)]>, key: &str, count: usize, _rows_needed: bool) -> Option<usize> {
    use super::listed::Decision as D;
    let at = |w: &str| LISTED.iter().position(|l| *l == w);
    if sidecar.is_none() {
        return at("side_file_not_read");
    }
    match super::listed::decide(sidecar, key, count) {
        D::Whole(_) => None,
        D::EntriesUnread => at("entries_unread"),
        D::NotListed => at("not_listed"),
        D::Twice => at("twice"),
        D::Status(w) => at(w),
        D::Other => at("other_status"),
        D::ObservedBesideNone => at("observed_but_empty"),
        D::EmptyBesideRows => at("empty_but_rows"),
        D::RowsAbsent | D::RowsNull => at("rows_absent"),
        D::RowsNotCount => at("rows_not_count"),
        D::RowsDiffer => at("rows_differ"),
    }
}

/// The word of a schema's name, the first that applies: `pg_catalog`, `information_schema`, `pg_toast`,
/// `pg_prefix` (any other name beginning `pg_`), else `user`. The served reader sets the first four aside as system
/// schemas. Names are compared as written.
pub fn system_word(name: &str) -> &'static str {
    match name {
        "pg_catalog" => "pg_catalog",
        "information_schema" => "information_schema",
        "pg_toast" => "pg_toast",
        n if n.starts_with("pg_") => "pg_prefix",
        _ => "user",
    }
}

/// An owner as read: its word and its name. `database_owner` where it is the text `pg_database_owner` (schemas
/// alone), `withheld` (and no name) where it is the collector's withheld text (repl_doc.rs, `withheld`: a name not
/// sent is no name, so no rule reads it as one), `named` for any other text, `not_text` (and no name) where it is no
/// text.
pub fn owner(at: Option<&Node>, database_owner_word: bool) -> (&'static str, Option<&str>) {
    match at.and_then(Node::as_str) {
        Some("pg_database_owner") if database_owner_word => ("database_owner", Some("pg_database_owner")),
        Some(n) if super::repl_doc::withheld(n) => ("withheld", None),
        Some(n) => ("named", Some(n)),
        None => ("not_text", None),
    }
}

/// One item of an access list as read: whether its PRIVILEGES hold `C`, and its grantee, none for PUBLIC.
pub type Grant = (bool, Option<String>);

/// An access list as read: `null` where it is JSON null (the owner's default list), `not_list` where it is anything
/// else that is no list, `empty` for a list of no item, `item_unreadable` where one item is no text or is not read
/// by THE ACCESS ITEM's GRAMMAR (mod.rs, `access_item`), else `items` with each item's grant, in the list's order.
pub fn acl(at: Option<&Node>) -> (&'static str, Vec<Grant>) {
    let items = match at {
        Some(Node::Null) | None => return ("null", Vec::new()),
        Some(Node::Arr(a)) => a,
        Some(_) => return ("not_list", Vec::new()),
    };
    if items.is_empty() {
        return ("empty", Vec::new());
    }
    let read: Option<Vec<Grant>> = items.iter().map(|v| v.as_str().and_then(grant)).collect();
    match read {
        Some(g) => ("items", g),
        None => ("item_unreadable", Vec::new()),
    }
}

/// An item's grant, where THE ACCESS ITEM's GRAMMAR reads it: (the letter `C` among its PRIVILEGES, its GRANTEE),
/// the grantee none where it is the empty text (PUBLIC), the text inside the quotes with each `""` read as one `"`
/// where it is quoted, else as written: the served reader's unquoting.
fn grant(item: &str) -> Option<Grant> {
    let (create, _) = super::access_item(item)?;
    let (grantee, rest) = item.split_once('=')?;
    // the served pattern reads a grantor of no line feed, and a quoted grantee only where each inner quote is doubled
    if rest.contains('\n') {
        return None;
    }
    if grantee.starts_with('"') && grantee[1..grantee.len() - 1].replace("\"\"", "").contains('"') {
        return None;
    }
    let name = if grantee.is_empty() {
        None
    } else if grantee.starts_with('"') {
        Some(grantee[1..grantee.len() - 1].replace("\"\"", "\""))
    } else {
        Some(grantee.to_string())
    };
    Some((create, name))
}

/// The word of a grant's grantee: `public`, `database_owner` (the role `pg_database_owner`), `withheld` (the
/// collector's withheld text, mod.rs `name_withheld`: no role, and the grantee written is null), else `named`.
pub fn grantee_word(grantee: Option<&str>) -> &'static str {
    match grantee {
        None => "public",
        Some(g) if super::name_withheld(g) => "withheld",
        Some("pg_database_owner") => "database_owner",
        Some(_) => "named",
    }
}

/// The default search path as read from the snapshot's `pg_settings` section: a word that it was not read, or its
/// schema names. The served reader reads the same row from raw/pg_settings.json, which no maker is handed; this
/// reader reads the snapshot's copy of the view. The first that applies: `snapshot_not_read`, `views_unknown`,
/// `view_unreadable` (`pg_settings` among the views not read), `section_not_read` (absent or no list),
/// `row_not_object` (a row of the list no object), the collector's word for `pg_settings` where it is not whole
/// (`settings_` and a word of `LISTED`), `no_row` (no row has `name` the text `search_path`), `twice`, `not_text` (its
/// `setting` no text), `setting_withheld` (the collector's fixed text in its place), `path_unsplit` (a text the
/// server's identifier splitter does not read: function_read.rs, `split_path`); then, where the path names `$user`,
/// the role list (`roles`): `roles_not_read` (absent or no list), `roles_row_not_object`, `roles_name_not_text`,
/// `roles_name_withheld` (a row's name the collector's withheld text: `$user` may stand for a name not sent),
/// `roles_name_twice`, then the login family's one test of the role list (mod.rs, `roles_whole`: its views, the one
/// entries item, status `observed` alone, `rows` the count, the named collector's sum); else read: the path's names
/// as the server's splitter reads them (an unquoted name folded to lower case, a quoted name kept, a doubled quote
/// one, a comma inside quotes part of the name), `$user` replaced by every role's name.
pub enum SearchPath<'a> {
    NotRead(&'static str),
    Read { named: Vec<String>, roles: Vec<&'a str> },
}

/// `settings_` before each word of `LISTED`, in its order.
pub const SETTINGS_LISTED: [&str; 14] = [
    "settings_side_file_not_read",
    "settings_entries_unread",
    "settings_not_listed",
    "settings_twice",
    "settings_declared_absent",
    "settings_unreadable",
    "settings_missing",
    "settings_unsupported",
    "settings_other_status",
    "settings_observed_but_empty",
    "settings_empty_but_rows",
    "settings_rows_absent",
    "settings_rows_not_count",
    "settings_rows_differ",
];

pub fn search_path<'a>(snapshot: Option<&'a [(String, Node)]>, sidecar: Option<&[(String, Node)]>) -> SearchPath<'a> {
    let Some(snapshot) = snapshot else { return SearchPath::NotRead("snapshot_not_read") };
    let Some(views) = views(snapshot) else { return SearchPath::NotRead("views_unknown") };
    if views.contains(&"pg_settings") {
        return SearchPath::NotRead("view_unreadable");
    }
    let Some(Node::Arr(rows)) = get(snapshot, "pg_settings") else {
        return SearchPath::NotRead("section_not_read");
    };
    if rows.iter().any(|r| !matches!(r, Node::Obj(_))) {
        return SearchPath::NotRead("row_not_object");
    }
    if let Some(i) = listed(sidecar, "pg_settings", rows.len(), false) {
        return SearchPath::NotRead(SETTINGS_LISTED[i]);
    }
    let found: Vec<&Node> =
        rows.iter().filter(|r| r.get("name").and_then(Node::as_str) == Some("search_path")).collect();
    let setting = match found.as_slice() {
        [] => return SearchPath::NotRead("no_row"),
        [one] => match one.get("setting").and_then(Node::as_str) {
            Some(t) if super::repl_doc::withheld(t) => return SearchPath::NotRead("setting_withheld"),
            Some(t) => t,
            None => return SearchPath::NotRead("not_text"),
        },
        _ => return SearchPath::NotRead("twice"),
    };
    // the server's identifier splitter (function_read.rs, `split_path`), the one splitter of both paths
    let Some(parts) = super::function_read::split_path(setting) else { return SearchPath::NotRead("path_unsplit") };
    let mut roles: Vec<&str> = Vec::new();
    if parts.iter().any(|p| p == "$user") {
        let Some(Node::Arr(rs)) = get(snapshot, "roles") else { return SearchPath::NotRead("roles_not_read") };
        for r in rs {
            let Node::Obj(m) = r else { return SearchPath::NotRead("roles_row_not_object") };
            match get(m, "rolname").and_then(Node::as_str) {
                // `$user` may stand for a name the collector did not send
                Some(n) if super::repl_doc::withheld(n) => return SearchPath::NotRead("roles_name_withheld"),
                Some(n) if roles.contains(&n) => return SearchPath::NotRead("roles_name_twice"),
                Some(n) => roles.push(n),
                None => return SearchPath::NotRead("roles_name_not_text"),
            }
        }
        // the role list's one test, the login family's (mod.rs, `roles_whole`): the named collector, status
        // observed alone, `rows` the count
        if let Some(why) = super::roles_whole(Some(snapshot), sidecar, rs.len()) {
            return SearchPath::NotRead(why);
        }
    }
    SearchPath::Read { named: parts.into_iter().filter(|p| p != "$user").collect(), roles }
}

/// A schema's place on the default search path: `path_not_read`, `on_path` (named by the path), `user_path` (a
/// role's name the path's `$user` stands for), else `off_path`.
pub fn path_word(name: &str, path: &SearchPath) -> &'static str {
    match path {
        SearchPath::NotRead(_) => "path_not_read",
        SearchPath::Read { named, .. } if named.iter().any(|n| n == name) => "on_path",
        SearchPath::Read { roles, .. } if roles.contains(&name) => "user_path",
        SearchPath::Read { .. } => "off_path",
    }
}

/// The current database among complete rows: `not_boolean` where some row's `is_current` is no boolean; else `one`
/// with its row, `none` or `many` by the count of rows whose `is_current` is true.
pub fn current<'a>(rows: &[(&'a str, &'a [(String, Node)])]) -> (&'static str, Option<&'a [(String, Node)]>) {
    if rows.iter().any(|(_, m)| !matches!(get(m, "is_current"), Some(Node::Bool(_)))) {
        return ("not_boolean", None);
    }
    let cur: Vec<&[(String, Node)]> =
        rows.iter().filter(|(_, m)| matches!(get(m, "is_current"), Some(Node::Bool(true)))).map(|(_, m)| *m).collect();
    match cur.as_slice() {
        [one] => ("one", Some(*one)),
        [] => ("none", None),
        _ => ("many", None),
    }
}

/// A boolean column's word: `yes` for true, `no` for false, `not_boolean` for anything else.
pub fn bool_word(at: Option<&Node>) -> &'static str {
    match at {
        Some(Node::Bool(true)) => "yes",
        Some(Node::Bool(false)) => "no",
        _ => "not_boolean",
    }
}

#[cfg(test)]
mod tests {
    use super::super::{Name, STEPS};
    use crate::eval::kinds::KindList;
    use crate::trunk::step::{Input, Optional, PoInput};

    /// The checked list of the six kinds, with their operands' names alone: `known` reads no more.
    fn six_kinds() -> KindList {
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
        let kinds: [(&str, &[&str]); 6] = [
            ("po.schema_doc", &["doc", "schemas_read", "search_path_read"]),
            ("po.schema_row", &["schema", "system_word", "owner_word", "owner", "acl_state", "search_path_word"]),
            ("po.schema_grant", &["schema", "index", "create", "grantee_word", "grantee"]),
            ("po.database_doc", &["doc", "databases_read", "current_word", "owner_word", "owner", "datacl_state"]),
            ("po.database_row", &["datname", "current_word", "allowconn_word", "owner_word", "owner", "datacl_state"]),
            ("po.database_grant", &["datname", "index", "create", "grantee_word", "grantee"]),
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

    /// Each fact the named step makes of a planted snapshot and side file (none: not handed), one line a fact, its
    /// values as texts.
    fn made_with(step: Name, snapshot: Option<&str>, sidecar: Option<&str>) -> Vec<String> {
        use crate::json::Value;
        let handed = |t: Option<&str>| t.map_or(Optional::NotHanded, |s| Optional::Handed(s.as_bytes().to_vec()));
        let input = Input::Po(PoInput {
            roster: Vec::new(),
            snapshot: handed(snapshot),
            sidecar: handed(sidecar),
            timing: Optional::NotHanded,
            command_line: Optional::NotHanded,
            declaration: Optional::NotHanded,
            clients: Optional::NotHanded,
            pg_hba_conf: Optional::NotHanded,
            postgresql_conf: Optional::NotHanded,
            postgresql_auto_conf: Optional::NotHanded,
        });
        let kinds = six_kinds();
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
                        Value::Bool(b) => b.to_string(),
                        Value::Null => "null".to_string(),
                        _ => panic!("a value of another type"),
                    })
                    .collect();
                format!("{} {}", m.kind, v.join(" "))
            })
            .collect()
    }

    /// The facts of a planted snapshot beside THE PLANTED SIDE FILE.
    fn made(step: Name, snapshot: Option<&str>) -> Vec<String> {
        made_with(step, snapshot, Some(SIDE))
    }

    /// THE PLANTED SIDE FILE: the collector named by its sum, and one entries item for each of the four lists the
    /// planted snapshot holds, each `observed` with its count.
    const SIDE: &str = r#"{"collector":{"tool":"collect_pg.py","tool_sha256":
        "2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a"},
        "entries":[{"target":"file:raw/pg_hba.conf","status":"observed"},
          {"key":"databases","rows":3,"status":"observed","target":"query:databases"},
          {"key":"pg_settings","rows":1,"status":"observed","target":"query:pg_settings"},
          {"key":"roles","rows":2,"status":"observed","target":"query:roles"},
          {"key":"schemas","rows":7,"status":"observed","target":"query:schemas"}]}"#;

    /// The planted side file with the text `from` replaced by `to` (once, and it must stand).
    fn side(from: &str, to: &str) -> String {
        assert_eq!(SIDE.matches(from).count(), 1, "{from}");
        SIDE.replacen(from, to, 1)
    }

    /// THE PLANTED SNAPSHOT: every section read whole; seven schemas, one of each word of `system_word`, `owner_word`
    /// and `acl_state`, the path `"$user", public`; three databases, the current one with three items,
    /// template0 with two, `other` with a null list.
    const PLANTED: &str = r#"{"collection":{"role":"assure","unreadable_views":[]},
        "roles":[{"rolname":"alice"},{"rolname":"postgres"}],
        "pg_settings":[{"name":"search_path","setting":"\"$user\", public"}],
        "schemas":[
          {"nspname":"pg_catalog","nspowner":"postgres","nspacl":["postgres=UC/postgres","=U/postgres"]},
          {"nspname":"public","nspowner":"pg_database_owner",
           "nspacl":["pg_database_owner=UC/pg_database_owner","=UC/pg_database_owner"]},
          {"nspname":"alice","nspowner":"alice","nspacl":null},
          {"nspname":"app","nspowner":7,"nspacl":["\"we\"\"ird\"=C/postgres"]},
          {"nspname":"pg_temp_1","nspowner":"postgres","nspacl":[]},
          {"nspname":"pg_toast","nspowner":"postgres","nspacl":["PUBLIC=U/postgres"]},
          {"nspname":"information_schema","nspowner":"postgres","nspacl":"x"}],
        "databases":[
          {"datname":"app_db","owner":"alice","datallowconn":true,"datistemplate":false,
           "datacl":["=Tc/alice","alice=CTc/alice","bob=C/alice"],"is_current":true},
          {"datname":"template0","owner":"postgres","datallowconn":false,"datistemplate":true,
           "datacl":["=c/postgres","postgres=CTc/postgres"],
           "is_current":false},
          {"datname":"other","owner":"postgres","datallowconn":"t","datistemplate":false,"datacl":null,
           "is_current":false}]}"#;

    #[test]
    fn each_of_the_six_makers_makes_its_facts_of_the_planted_snapshot() {
        let s = Some(PLANTED);
        assert_eq!(made(Name::SchemaDoc, s), ["po.schema_doc snapshot complete read"]);
        assert_eq!(
            made(Name::SchemaRow, s),
            [
                "po.schema_row pg_catalog pg_catalog named postgres items off_path",
                "po.schema_row public user database_owner pg_database_owner items on_path",
                "po.schema_row alice user named alice null user_path",
                "po.schema_row app user not_text null items off_path",
                "po.schema_row pg_temp_1 pg_prefix named postgres empty off_path",
                "po.schema_row pg_toast pg_toast named postgres item_unreadable off_path",
                "po.schema_row information_schema information_schema named postgres not_list off_path",
            ]
        );
        assert_eq!(
            made(Name::SchemaGrant, s),
            [
                "po.schema_grant pg_catalog 0 true named postgres",
                "po.schema_grant pg_catalog 1 false public null",
                "po.schema_grant public 0 true database_owner pg_database_owner",
                "po.schema_grant public 1 true public null",
                "po.schema_grant app 0 true named we\"ird",
            ]
        );
        assert_eq!(made(Name::DatabaseDoc, s), ["po.database_doc snapshot complete one named alice items"]);
        assert_eq!(
            made(Name::DatabaseRow, s),
            [
                "po.database_row app_db yes yes named alice items",
                "po.database_row template0 no no named postgres items",
                "po.database_row other no not_boolean named postgres null",
            ]
        );
        assert_eq!(
            made(Name::DatabaseGrant, s),
            [
                "po.database_grant app_db 0 false public null",
                "po.database_grant app_db 1 true named alice",
                "po.database_grant app_db 2 true named bob",
                "po.database_grant template0 0 false public null",
                "po.database_grant template0 1 true named postgres",
            ]
        );
    }

    /// The planted snapshot with the text `from` replaced by `to` (once, and it must stand).
    fn with(from: &str, to: &str) -> String {
        assert_eq!(PLANTED.matches(from).count(), 1, "{from}");
        PLANTED.replacen(from, to, 1)
    }

    /// The word of each list's document as made of a snapshot and a side file: the schemas', the databases' and the
    /// search path's.
    fn words(snapshot: &str, sidecar: Option<&str>) -> [String; 3] {
        let doc = |step: Name, at: usize| {
            let d = made_with(step, Some(snapshot), sidecar);
            assert_eq!(d.len(), 1, "{d:?}");
            d[0].split(' ').nth(at).expect("a word").to_string()
        };
        [doc(Name::SchemaDoc, 2), doc(Name::DatabaseDoc, 2), doc(Name::SchemaDoc, 3)]
    }

    /// COMMON-2 RULE 1 AND THE PAIR RULE, for each of the three lists: the list is whole only on the collector's one
    /// entries item, its status against the list and its count; every other side file says why, and no row or grant
    /// fact is made of a list not whole.
    #[test]
    fn a_list_is_whole_only_on_the_collectors_one_entries_item() {
        let all = |w: &str| [w.to_string(), w.to_string(), format!("settings_{w}")];
        // the side file itself: not handed, no object, entries no list
        assert_eq!(words(PLANTED, None), all("side_file_not_read"));
        assert_eq!(words(PLANTED, Some("[1]")), all("side_file_not_read"));
        assert_eq!(words(PLANTED, Some(r#"{"entries":7}"#)), all("entries_unread"));
        assert_eq!(words(PLANTED, Some(r#"{"entries":[]}"#)), all("not_listed"));
        for step in [Name::SchemaRow, Name::SchemaGrant, Name::DatabaseRow, Name::DatabaseGrant] {
            assert!(made_with(step, Some(PLANTED), None).is_empty(), "{step:?}");
            assert!(made_with(step, Some(PLANTED), Some(r#"{"entries":[]}"#)).is_empty(), "{step:?}");
        }
        assert!(made_with(Name::SchemaRow, Some(PLANTED), None).is_empty());
        let item = |k: &str, rows: &str| format!(r#"{{"key":"{k}","rows":{rows},"status":"observed","target":"query:{k}"}}"#);
        let lists = [("schemas", "7", 0usize), ("databases", "3", 1), ("pg_settings", "1", 2)];
        for (key, rows, at) in lists {
            let me = item(key, rows);
            let word = |w: &str| if at == 2 { format!("settings_{w}") } else { w.to_string() };
            let cases: Vec<(String, String)> = vec![
                // rule 1: the list present in the snapshot, its entries item absent; then two items
                (side(&me, r#"{"key":"inherits","rows":0,"status":"observed_empty"}"#), word("not_listed")),
                (side(&me, &format!("{me},{me}")), word("twice")),
                (side(&me, &me.replace("\"observed\"", "\"unreadable\"")), word("unreadable")),
                (side(&me, &me.replace("\"observed\"", "\"missing\"")), word("missing")),
                (side(&me, &me.replace("\"observed\"", "\"declared_absent\"")), word("declared_absent")),
                (side(&me, &me.replace("\"observed\"", "\"unsupported\"")), word("unsupported")),
                (side(&me, &me.replace("\"observed\"", "\"partial\"")), word("other_status")),
                (side(&me, &me.replace(",\"status\":\"observed\"", "")), word("other_status")),
                // the pair crossed: observed_empty beside rows
                (side(&me, &me.replace("\"observed\"", "\"observed_empty\"")), word("empty_but_rows")),
                // the count: differing, no number
                (side(&me, &item(key, "99")), word("rows_differ")),
                (side(&me, &item(key, "\"7\"")), word("rows_not_count")),
                (side(&me, &item(key, "1.0")), word("rows_not_count")),
                // no count carried: not whole (the collector at the one admitted sum always writes it)
                (side(&me, &item(key, "null")), word("rows_absent")),
            ];
            for (sc, want) in cases {
                let got = words(PLANTED, Some(&sc));
                assert_eq!(got[at], want, "{key}: {sc}");
                for (i, w) in got.iter().enumerate() {
                    if i != at && !(at == 0 && i == 2) {
                        assert!(w == "complete" || w == "read", "{key} {i}: {w}");
                    }
                }
                if at == 0 && want != "complete" {
                    assert!(made_with(Name::SchemaRow, Some(PLANTED), Some(&sc)).is_empty(), "{want}");
                    assert!(made_with(Name::SchemaGrant, Some(PLANTED), Some(&sc)).is_empty(), "{want}");
                }
                if at == 1 && want != "complete" {
                    assert!(made_with(Name::DatabaseRow, Some(PLANTED), Some(&sc)).is_empty(), "{want}");
                    assert!(made_with(Name::DatabaseGrant, Some(PLANTED), Some(&sc)).is_empty(), "{want}");
                }
                if at == 2 && want != "read" {
                    let rows = made_with(Name::SchemaRow, Some(PLANTED), Some(&sc));
                    assert!(rows.len() == 7 && rows.iter().all(|f| f.ends_with(" path_not_read")), "{want}");
                }
            }
        }
        // the pair crossed the other way: observed beside the empty list; and the one whole empty pair
        let empty_dbs = with(&PLANTED[PLANTED.find(r#""databases":["#).unwrap()..PLANTED.len() - 1], r#""databases":[]"#);
        let db0 = side(&item("databases", "3"), &item("databases", "0"));
        assert_eq!(words(&empty_dbs, Some(&db0))[1], "observed_but_empty");
        let db0e = db0.replace(r#""databases","rows":0,"status":"observed""#, r#""databases","rows":0,"status":"observed_empty""#);
        assert_eq!(made_with(Name::DatabaseDoc, Some(&empty_dbs), Some(&db0e)), ["po.database_doc snapshot complete none no_current null no_current"]);
        let pg = r#"{"name":"search_path","setting":"\"$user\", public"}"#;
        let no_settings = with(pg, "");
        let st0 = side(&item("pg_settings", "1"), &item("pg_settings", "0"));
        assert_eq!(words(&no_settings, Some(&st0))[2], "settings_observed_but_empty");
        let st0e = st0.replace(r#""rows":0,"status":"observed""#, r#""rows":0,"status":"observed_empty""#);
        assert_eq!(words(&no_settings, Some(&st0e))[2], "no_row");
        // the schemas list empty beside observed: the gate's `no_catalog_row` comes first, and it is not whole either
        let empty_sch = side(&item("schemas", "7"), &item("schemas", "0"));
        let (at_schemas, at_databases) = (PLANTED.find(r#""schemas":["#), PLANTED.find(r#""databases":["#));
        let s0 = format!(r#"{}"schemas":[],{}"#, &PLANTED[..at_schemas.unwrap()], &PLANTED[at_databases.unwrap()..]);
        assert_eq!(words(&s0, Some(&empty_sch))[0], "no_catalog_row");
    }

    /// Each not-read word of the schemas section: its document says why, and no row or grant fact is made.
    #[test]
    fn a_schemas_section_not_read_whole_says_why_and_makes_no_row() {
        let first = r#"{"nspname":"pg_catalog","nspowner":"postgres","nspacl":["postgres=UC/postgres","=U/postgres"]}"#;
        let cases: Vec<(Option<String>, &str)> = vec![
            (None, "snapshot_not_read"),
            (Some("[1]".to_string()), "snapshot_not_read"),
            (Some(with(r#""collection":{"role":"assure","unreadable_views":[]},"#, "")), "views_unknown"),
            (Some(with(r#""unreadable_views":[]"#, r#""unreadable_views":[7]"#)), "views_unknown"),
            (Some(with(r#""unreadable_views":[]"#, r#""unreadable_views":["pg_namespace"]"#)), "view_unreadable"),
            (Some(with(r#""schemas":["#, r#""schemas_other":["#)), "section_absent"),
            (Some(with(r#""schemas":["#, r#""schemas":7,"x":["#)), "not_list"),
            (Some(with(first, "1")), "row_not_object"),
            (Some(with(first, r#"{"nspname":"pg_catalog","nspowner":"postgres"}"#)), "column_absent"),
            (Some(with(first, r#"{"nspname":"pg_catalog","nspowner":null,"nspacl":null}"#)), "column_null"),
            (Some(with(r#""nspname":"alice""#, r#""nspname":["alice"]"#)), "name_not_text"),
            (Some(with(r#""nspname":"alice""#, r#""nspname":"public""#)), "name_twice"),
            (Some(with(r#""nspname":"pg_catalog""#, r#""nspname":"pg_catalog2""#)), "no_catalog_row"),
        ];
        for (s, word) in cases {
            let doc = made(Name::SchemaDoc, s.as_deref());
            let head = format!("po.schema_doc snapshot {word} ");
            assert!(doc.len() == 1 && doc[0].starts_with(&head), "{word}: {doc:?}");
            assert!(made(Name::SchemaRow, s.as_deref()).is_empty(), "{word}");
            assert!(made(Name::SchemaGrant, s.as_deref()).is_empty(), "{word}");
        }
    }

    /// Each not-read word of the search path, said on the document and as `path_not_read` on every row: the
    /// settings list, the collector's fixed text, and the role list behind `$user`.
    #[test]
    fn a_search_path_not_read_says_why() {
        let row = r#"{"name":"search_path","setting":"\"$user\", public"}"#;
        let roles = r#""roles":[{"rolname":"alice"},{"rolname":"postgres"}],"#;
        let sum = r#""2831fd0c6163a954dc05bae2d4b29d54617c912c091774779d19bcb344c80b7a""#;
        let ritem = r#"{"key":"roles","rows":2,"status":"observed","target":"query:roles"}"#;
        let cases: Vec<(String, String, &str)> = vec![
            (with(r#""unreadable_views":[]"#, r#""unreadable_views":["pg_settings"]"#), SIDE.into(), "view_unreadable"),
            (with(r#""pg_settings":["#, r#""pg_settings_x":["#), SIDE.into(), "section_not_read"),
            (with(row, &format!("7,{row}")), side(r#""rows":1,"status":"observed","target":"query:pg_settings""#, r#""rows":2,"status":"observed","target":"query:pg_settings""#), "row_not_object"),
            (with(row, r#"{"name":"work_mem","setting":"4MB"}"#), SIDE.into(), "no_row"),
            (with(row, &format!("{row},{row}")), side(r#""rows":1,"status":"observed","target":"query:pg_settings""#, r#""rows":2,"status":"observed","target":"query:pg_settings""#), "twice"),
            (with(row, r#"{"name":"search_path","setting":null}"#), SIDE.into(), "not_text"),
            // the collector's fixed text in the setting's place
            (with(row, r#"{"name":"search_path","setting":"<withheld: structured value>"}"#), SIDE.into(), "setting_withheld"),
            (with(row, r#"{"name":"search_path","setting":"  [collect_pg: withheld]"}"#), SIDE.into(), "setting_withheld"),
            // the role list behind `$user`
            (with(r#""unreadable_views":[]"#, r#""unreadable_views":["pg_roles"]"#), SIDE.into(), "roles_view_unreadable"),
            (with(roles, ""), SIDE.into(), "roles_not_read"),
            (with(roles, r#""roles":{},"#), SIDE.into(), "roles_not_read"),
            (with(roles, r#""roles":[],"#), side(ritem, &ritem.replace("2", "0")), "roles_observed_beside_none"),
            (with(r#"{"rolname":"alice"}"#, "1"), SIDE.into(), "roles_row_not_object"),
            (with(r#"{"rolname":"alice"}"#, r#"{"rolname":1}"#), SIDE.into(), "roles_name_not_text"),
            (with(r#"{"rolname":"alice"}"#, r#"{"rolname":"postgres"}"#), SIDE.into(), "roles_name_twice"),
            (PLANTED.into(), side(&format!(r#""tool_sha256":
        {sum}"#), r#""tool_sha256":null"#), "collector_sum_not_stated"),
            (PLANTED.into(), side(sum, r#""0d181c""#), "collector_sum_not_stated"),
            (PLANTED.into(), side(sum, r#""0d181c324fc4638558a1c44f91dde82683d804559642650113eb9d556e310e75""#), "collector_sum_not_named"),
            (PLANTED.into(), side(ritem, r#"{"key":"inherits","rows":0,"status":"observed_empty"}"#), "roles_not_listed"),
            (PLANTED.into(), side(ritem, &format!("{ritem},{ritem}")), "roles_listed_twice"),
            (PLANTED.into(), side(ritem, &ritem.replace(r#""rows":2,"#, "")), "roles_rows_absent"),
            (PLANTED.into(), side(ritem, &ritem.replace(r#""rows":2,"#, r#""rows":null,"#)), "roles_rows_differ"),
            (PLANTED.into(), side(ritem, &ritem.replace("2", "3")), "roles_rows_differ"),
            (PLANTED.into(), side(ritem, &ritem.replace("\"observed\"", "\"observed_empty\"")), "roles_status_not_observed"),
        ];
        for (s, sc, word) in cases {
            assert_eq!(made_with(Name::SchemaDoc, Some(&s), Some(&sc)), [format!("po.schema_doc snapshot complete {word}")], "{word}");
            let rows = made_with(Name::SchemaRow, Some(&s), Some(&sc));
            assert!(rows.len() == 7 && rows.iter().all(|f| f.ends_with(" path_not_read")), "{word}");
        }
        // a path without `$user` reads no role, nor the collector's sum; quotes and white space come off each part
        let s = with(r#""\"$user\", public""#, r#""  \"alice\" , public""#);
        let s = s.replace(roles, "");
        let sc = side(sum, "null");
        assert_eq!(made_with(Name::SchemaDoc, Some(&s), Some(&sc)), ["po.schema_doc snapshot complete read"]);
        let rows = made_with(Name::SchemaRow, Some(&s), Some(&sc));
        assert!(rows[1].ends_with(" on_path") && rows[2].ends_with(" on_path") && rows[0].ends_with(" off_path"));
        // an empty name between two commas is no list the server reads: not read, with its own word
        let s = with(r#""\"$user\", public""#, r#""  \"alice\" ,, public""#).replace(roles, "");
        assert_eq!(made_with(Name::SchemaDoc, Some(&s), Some(&sc)), ["po.schema_doc snapshot complete path_unsplit"]);
        // a path the collector kept whole, a schema named in double quotes on it
        let s = with(r#""\"$user\", public""#, r#""public, \"alice\"""#);
        assert_eq!(made(Name::SchemaDoc, Some(&s)), ["po.schema_doc snapshot complete read"]);
        assert!(made(Name::SchemaRow, Some(&s))[2].ends_with(" alice null on_path"));
    }

    /// The access items in their own forms, on a schema's list and a database's: the collector's fixed text, an item
    /// cut at its equals sign, an item no text, a quoted grantee whose inner quote is not doubled, a line feed in the
    /// grantor. Each leaves the row's list `item_unreadable` and no grant fact of the row; a doubled inner quote reads.
    #[test]
    fn an_access_item_in_its_own_form_is_read_as_no_item() {
        let nsp = r#""nspacl":["pg_database_owner=UC/pg_database_owner","=UC/pg_database_owner"]"#;
        let dat = r#""datacl":["=Tc/alice","alice=CTc/alice","bob=C/alice"]"#;
        let forms = [
            r#""<withheld: structured value>""#,
            r#""alice=""#,
            "7",
            r#""\"a\"b\"=C/postgres""#,
            r#""\"\"\"=C/postgres""#,
            r#""=C/a\nb""#,
        ];
        for form in forms {
            let s = with(nsp, &format!(r#""nspacl":["=U/postgres",{form}]"#));
            assert_eq!(made(Name::SchemaDoc, Some(&s)), ["po.schema_doc snapshot complete read"], "{form}");
            assert_eq!(made(Name::SchemaRow, Some(&s))[1], "po.schema_row public user database_owner pg_database_owner item_unreadable on_path", "{form}");
            assert!(!made(Name::SchemaGrant, Some(&s)).iter().any(|f| f.starts_with("po.schema_grant public ")), "{form}");
            let s = with(dat, &format!(r#""datacl":["=Tc/alice",{form}]"#));
            assert_eq!(made(Name::DatabaseDoc, Some(&s)), ["po.database_doc snapshot complete one named alice item_unreadable"], "{form}");
            assert_eq!(made(Name::DatabaseRow, Some(&s))[0], "po.database_row app_db yes yes named alice item_unreadable", "{form}");
            let g = made(Name::DatabaseGrant, Some(&s));
            assert!(!g.iter().any(|f| f.starts_with("po.database_grant app_db ")) && g.len() == 2, "{form}: {g:?}");
        }
        let s = with(nsp, r#""nspacl":["\"a\"\"b\"=C/postgres"]"#);
        let g = made(Name::SchemaGrant, Some(&s));
        assert!(g.contains(&"po.schema_grant public 0 true named a\"b".to_string()), "{g:?}");
    }

    /// Each not-read word of the databases section and of the current database.
    #[test]
    fn a_databases_section_not_read_whole_says_why() {
        let not_read = |w: &str| {
            format!("po.database_doc snapshot {w} databases_not_read databases_not_read null databases_not_read")
        };
        let cur = r#""datacl":["=Tc/alice","alice=CTc/alice","bob=C/alice"],"is_current":true"#;
        let cases: Vec<(Option<String>, String)> = vec![
            (None, not_read("snapshot_not_read")),
            (
                Some(with(r#""unreadable_views":[]"#, r#""unreadable_views":["pg_database"]"#)),
                not_read("view_unreadable"),
            ),
            (Some(with(r#""databases":["#, r#""databases_x":["#)), not_read("section_absent")),
            (Some(with(r#""is_current":false}]}"#, r#""is_current":false},[]]}"#)), not_read("row_not_object")),
            (Some(with(r#""datistemplate":true,"#, "")), not_read("column_absent")),
            (Some(with(r#""datallowconn":"t""#, r#""datallowconn":null"#)), not_read("column_null")),
            (Some(with(r#""datname":"other""#, r#""datname":"app_db""#)), not_read("name_twice")),
            (Some(with(r#""datname":"other""#, r#""datname":null"#)), not_read("column_null")),
            (Some(with(r#""datname":"other""#, r#""datname":7"#)), not_read("name_not_text")),
            (Some(with(r#""databases":["#, r#""databases":7,"x":["#)), not_read("not_list")),
            (Some(with(r#""collection":{"role":"assure","unreadable_views":[]},"#, "")), not_read("views_unknown")),
        ];
        for (s, line) in cases {
            assert_eq!(made(Name::DatabaseDoc, s.as_deref()), [line.clone()]);
            assert!(made(Name::DatabaseRow, s.as_deref()).is_empty(), "{line}");
            assert!(made(Name::DatabaseGrant, s.as_deref()).is_empty(), "{line}");
        }
        // the current database, and its access list: a null datacl is the owner's default list, said as `null`; the
        // grants of every database are made whichever is current
        let none = "no_current null no_current";
        let cases: [(String, String, usize); 8] = [
            (with(cur, r#""datacl":null,"is_current":false"#), format!("none {none}"), 2),
            (with(r#""is_current":false}]}"#, r#""is_current":true}]}"#), format!("many {none}"), 5),
            (with(cur, r#""datacl":null,"is_current":"t""#), format!("not_boolean {none}"), 2),
            (with(cur, r#""datacl":null,"is_current":true"#), "one named alice null".to_string(), 2),
            (with(cur, r#""datacl":[],"is_current":true"#), "one named alice empty".to_string(), 2),
            (with(cur, r#""datacl":["x"],"is_current":true"#), "one named alice item_unreadable".to_string(), 2),
            (with(cur, r#""datacl":"x","is_current":true"#), "one named alice not_list".to_string(), 2),
            (with(r#""owner":"alice""#, r#""owner":1"#), "one not_text null items".to_string(), 5),
        ];
        for (s, words, grants) in cases {
            assert_eq!(made(Name::DatabaseDoc, Some(&s)), [format!("po.database_doc snapshot complete {words}")]);
            assert_eq!(made(Name::DatabaseGrant, Some(&s)).len(), grants, "{words}");
        }
        let s = with(r#""owner":"alice""#, r#""owner":1"#);
        assert_eq!(made(Name::DatabaseRow, Some(&s))[0], "po.database_row app_db yes yes not_text null items");
        let s = with(cur, r#""datacl":null,"is_current":"t""#);
        assert_eq!(made(Name::DatabaseRow, Some(&s))[0], "po.database_row app_db not_boolean yes named alice null");
    }
}
