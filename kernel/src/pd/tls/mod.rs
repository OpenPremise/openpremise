//! The TLS group's makers of the declared PostgreSQL profile: sixteen kinds, one module a kind, and the group's own
//! list of steps (`STEPS`, in the form of `pd::STEPS`). The group stands apart: no entry of `pd::STEPS` is its, and no
//! step of this list reads another step's facts. Every value is read from the profile's input by the readings of this
//! file, ONE reading of each thing, which every maker of the group calls: `Doc::read` reads the declaration, the
//! client channels file, both settings files with the sidecar file, the snapshot's settings rows and the access file
//! once a call, and each maker writes its own kind from what it returns. No state is kept between calls.
//!
//! The declaration, the snapshot and the sidecar file are read by the profile's own readings (`pd::declaration`,
//! `pd::snapshot`, `pd::sidecar`; a sidecar file that reading does not parse is taken as no sidecar file); the
//! readings below that are this group's own are each a reading a later unit may make one with the
//! profile's.

use crate::json::{self, Value};
use crate::trunk::step::{Entry, Handed, Made, PdInput, Stop};

mod tls_ca_binding;
mod tls_ca_single;
mod tls_case_cert;
mod tls_case_sens;
mod tls_channel;
mod tls_decl;
mod tls_hba_record;
mod tls_record_role;
mod tls_server;
mod tls_setting;
mod tlsp_applying;
mod tlsp_channel;
mod tlsp_decl;
mod tlsp_record;
mod tlsp_server;
mod tlsp_user_entry;

/// The steps' names: a closed list in code, never taken from an input.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    TlsDecl,
    TlsServer,
    TlsSetting,
    TlsChannel,
    TlsCaBinding,
    TlsCaSingle,
    TlsHbaRecord,
    TlsRecordRole,
    TlsCaseSens,
    TlsCaseCert,
    TlspServer,
    TlspDecl,
    TlspRecord,
    TlspUserEntry,
    TlspApplying,
    TlspChannel,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::TlsDecl => "tls_decl",
            Name::TlsServer => "tls_server",
            Name::TlsSetting => "tls_setting",
            Name::TlsChannel => "tls_channel",
            Name::TlsCaBinding => "tls_ca_binding",
            Name::TlsCaSingle => "tls_ca_single",
            Name::TlsHbaRecord => "tls_hba_record",
            Name::TlsRecordRole => "tls_record_role",
            Name::TlsCaseSens => "tls_case_sens",
            Name::TlsCaseCert => "tls_case_cert",
            Name::TlspServer => "tlsp_server",
            Name::TlspDecl => "tlsp_decl",
            Name::TlspRecord => "tlsp_record",
            Name::TlspUserEntry => "tlsp_user_entry",
            Name::TlspApplying => "tlsp_applying",
            Name::TlspChannel => "tlsp_channel",
        }
    }
}

/// The group's list of steps, in the order of the kinds on paper: one entry a step, its name, its maker's module, its
/// function and the earlier steps whose facts it reads (none: each reads the input alone).
pub const STEPS: &[Entry] = &[
    Entry { name: Name::TlsDecl.word(), module: "pd/tls/tls_decl.rs", step: tls_decl::make, reads: &[] },
    Entry { name: Name::TlsServer.word(), module: "pd/tls/tls_server.rs", step: tls_server::make, reads: &[] },
    Entry { name: Name::TlsSetting.word(), module: "pd/tls/tls_setting.rs", step: tls_setting::make, reads: &[] },
    Entry { name: Name::TlsChannel.word(), module: "pd/tls/tls_channel.rs", step: tls_channel::make, reads: &[] },
    Entry { name: Name::TlsCaBinding.word(), module: "pd/tls/tls_ca_binding.rs", step: tls_ca_binding::make, reads: &[] },
    Entry { name: Name::TlsCaSingle.word(), module: "pd/tls/tls_ca_single.rs", step: tls_ca_single::make, reads: &[] },
    Entry { name: Name::TlsHbaRecord.word(), module: "pd/tls/tls_hba_record.rs", step: tls_hba_record::make, reads: &[] },
    Entry { name: Name::TlsRecordRole.word(), module: "pd/tls/tls_record_role.rs", step: tls_record_role::make, reads: &[] },
    Entry { name: Name::TlsCaseSens.word(), module: "pd/tls/tls_case_sens.rs", step: tls_case_sens::make, reads: &[] },
    Entry { name: Name::TlsCaseCert.word(), module: "pd/tls/tls_case_cert.rs", step: tls_case_cert::make, reads: &[] },
    Entry { name: Name::TlspServer.word(), module: "pd/tls/tlsp_server.rs", step: tlsp_server::make, reads: &[] },
    Entry { name: Name::TlspDecl.word(), module: "pd/tls/tlsp_decl.rs", step: tlsp_decl::make, reads: &[] },
    Entry { name: Name::TlspRecord.word(), module: "pd/tls/tlsp_record.rs", step: tlsp_record::make, reads: &[] },
    Entry { name: Name::TlspUserEntry.word(), module: "pd/tls/tlsp_user_entry.rs", step: tlsp_user_entry::make, reads: &[] },
    Entry { name: Name::TlspApplying.word(), module: "pd/tls/tlsp_applying.rs", step: tlsp_applying::make, reads: &[] },
    Entry { name: Name::TlspChannel.word(), module: "pd/tls/tlsp_channel.rs", step: tlsp_channel::make, reads: &[] },
];

/// The four protocol names, in their order.
const PROTOCOLS: [&str; 4] = ["TLSv1", "TLSv1.1", "TLSv1.2", "TLSv1.3"];

/// The five TLS settings the group reads.
const FIVE: [&str; 5] = ["ssl", "ssl_cert_file", "ssl_key_file", "ssl_ca_file", "ssl_min_protocol_version"];

/// The six record types of the access file.
const TYPES: [&str; 6] = ["local", "host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"];

/// The greatest length, in code points, of a declared role's name or a channel's name a fact is made from.
const NAME_IDLEN: usize = 128;

/// A step's start: the kind is the one its code knows, and the input is the profile's.
fn start<'a>(given: &'a Handed, kind: &str, operands: &[&str]) -> Result<&'a PdInput, Stop> {
    super::known(given.kinds, kind, operands)?;
    super::input(given.input)
}

/// A text value.
fn word(s: &str) -> Value {
    Value::Str(s.to_string())
}

/// A text value, or null.
fn opt(s: Option<&str>) -> Value {
    s.map_or(Value::Null, word)
}

/// A made fact of a known status.
fn made(kind: &str, values: Vec<Value>) -> Made {
    super::made(kind, values)
}

/// A member of an object, where it is present and not null.
fn given<'a>(m: &'a [(String, Value)], key: &str) -> Option<&'a Value> {
    match json::get(m, key) {
        None | Some(Value::Null) => None,
        Some(v) => Some(v),
    }
}

/// The last part of a path, parted at `/` or `\`.
fn base_name(t: &str) -> &str {
    t.rsplit(['/', '\\']).next().unwrap_or(t)
}

/// The declaration's TLS values, as pd.tls_decl and pd.tlsp_decl both carry them.
pub struct Decl {
    /// The major in force, where it is an integer: the declared major where the key holds a JSON integer, the
    /// server's major (`pd::server_major`) where the key is left out and the server's major is read; each held to
    /// the bound of a fact's integer (`in_bounds`).
    pub major: Option<String>,
    /// `integer`, `not_integer` or `absent`.
    pub major_form: &'static str,
    pub floor: &'static str,
    pub key_mode: &'static str,
    pub key_owner: &'static str,
    pub sens_word: &'static str,
    pub sens: Vec<String>,
    pub cert_word: &'static str,
    pub cert: Vec<String>,
    /// The CA bindings' word and, where `declared`, each binding's channel, CA and server.
    pub bind_word: &'static str,
    pub binds: Vec<(String, String, String)>,
}

/// A client channel the customer declares, as pd.tls_channel writes it.
pub struct Channel {
    pub name: String,
    pub sslmode: &'static str,
    pub root: Option<&'static str>,
    /// The root file's text where `root` is `file`.
    pub root_file: Option<String>,
    pub gssencmode: &'static str,
    pub gss_available: &'static str,
}

/// One record of the access file.
pub struct Record {
    pub id: String,
    pub kind: String,
    pub method: String,
    pub clientcert: &'static str,
    /// Its user field's names, each its item as written (`role`), its first place, whether it stands bare with a
    /// leading `+` at one place at least (`group`) and whether it stands quoted at one place at least.
    pub names: Vec<UserName>,
}

/// One distinct name of a record's user field.
pub struct UserName {
    pub item: String,
    pub index: usize,
    pub group: bool,
    pub quoted: bool,
}

/// One row of the snapshot's `pg_settings` of one of the five names.
pub struct SettingRow {
    pub row: usize,
    pub name: &'static str,
    pub source: &'static str,
    pub sourcefile: &'static str,
}

/// The whole document as the group reads it, once a call.
pub struct Doc {
    /// The declaration's values (a declaration that is not one JSON object with no key twice stops `Doc::read`).
    pub decl: Decl,
    pub chan_word: &'static str,
    pub channels: Vec<Channel>,
    pub settings_read: &'static str,
    /// The settings files' value of each of the five names, the last line that sets it, where they are read whole.
    pub values: Vec<(&'static str, String)>,
    pub rows: Vec<SettingRow>,
    /// Each of the three settings in effect, where the settings are read whole.
    pub ssl_in_effect: Option<&'static str>,
    pub ca_in_effect: Option<&'static str>,
    pub minp_in_effect: Option<&'static str>,
    pub records_read: &'static str,
    pub records: Vec<Record>,
}

impl Doc {
    /// The document read from the profile's input; the plain stop where the declaration is not one JSON object with no
    /// key twice (`pd::declaration`), so every step of the group stops there.
    pub fn read(p: &PdInput) -> Result<Doc, crate::trunk::step::Stop> {
        let decl = declared(&super::declaration(p)?, super::server_major(p));
        let (chan_word, channels) = channels(super::handed(&p.clients));
        let sidecar = super::sidecar(p).and_then(Result::ok);
        let entries = sidecar_entries(sidecar.as_ref());
        let (settings_read, values) = settings(p, &entries);
        let snap = super::snapshot(p);
        let list = snap.as_deref().and_then(|s| match json::get(s, "pg_settings") {
            Some(Value::Arr(a)) => Some(a.as_slice()),
            _ => None,
        });
        let rows = setting_rows(list);
        let whole = settings_read == "complete";
        let value = |n: &str| values.iter().rev().find(|(k, _)| *k == n).map(|(_, v)| v.as_str());
        let effect = |n: &str, cls: fn(&str) -> String| if whole { Some(in_effect(list, n, value(n), cls)) } else { None };
        let ssl_in_effect = effect("ssl", |v| bool_word(Some(v)).to_string());
        let ca_in_effect = effect("ssl_ca_file", |v| v.to_string());
        let minp_in_effect = effect("ssl_min_protocol_version", |v| match protocol_word(Some(v)) {
            "other" => format!("text:{v}"),
            w => w.to_string(),
        });
        let (records_read, records) = records(super::handed(&p.pg_hba_conf), &entries, super::handed(&p.sidecar));
        Ok(Doc {
            decl,
            chan_word,
            channels,
            settings_read,
            values: if whole { values } else { Vec::new() },
            rows,
            ssl_in_effect,
            ca_in_effect,
            minp_in_effect,
            records_read,
            records,
        })
    }

    /// The settings files' value of a name, where the settings are read whole; none where no line sets it.
    pub fn value(&self, name: &str) -> Option<&str> {
        self.values.iter().rev().find(|(k, _)| *k == name).map(|(_, v)| v.as_str())
    }

    /// Whether the settings files are read whole.
    pub fn whole(&self) -> bool {
        self.settings_read == "complete"
    }
}

/// A protocol's word: `unset` where none is given, one of the four names read in any case, else `other`.
fn protocol_word(v: Option<&str>) -> &'static str {
    match v {
        None => "unset",
        Some(t) => PROTOCOLS.iter().find(|p| p.eq_ignore_ascii_case(t)).copied().unwrap_or("other"),
    }
}

/// A truth setting's word as the server reads a truth value: `on`, `off`, `unset` where none is given, `other`.
fn bool_word(v: Option<&str>) -> &'static str {
    const T: [&str; 4] = ["on", "true", "yes", "1"];
    const F: [&str; 4] = ["off", "false", "no", "0"];
    let t = match v {
        None => return "unset",
        Some(t) => t.trim().to_ascii_lowercase(),
    };
    let on = !t.is_empty() && T.iter().any(|w| w.starts_with(t.as_str()));
    let off = !t.is_empty() && F.iter().any(|w| w.starts_with(t.as_str()));
    match (on, off) {
        (true, false) => "on",
        (false, true) => "off",
        _ => "other",
    }
}

/// A file setting's class: `unset` where none is given, `empty`, `none_word` where the last path part is `none`,
/// `named` otherwise.
fn file_word(v: Option<&str>) -> &'static str {
    match v {
        None => "unset",
        Some("") => "empty",
        Some(t) if base_name(t) == "none" => "none_word",
        Some(_) => "named",
    }
}

/// The declaration's values. The major's form is by the profile's one rule, `major_word`, handed the server's major
/// `server`: `absent` and `not_integer` as it says them (a null is `not_integer`; `absent` only where the key is left
/// out and the server's major is not read), `integer` for each other word of it. The major written, the declared
/// integer or the server's quotient, is held to one bound test, `in_bounds`, whichever it is.
fn declared(d: &[(String, Value)], server: Option<i128>) -> Decl {
    let major_form = match super::major_word(Some(d), server) {
        "absent" => "absent",
        "not_integer" => "not_integer",
        _ => "integer",
    };
    let major = match json::get(d, "major") {
        Some(Value::Int(t)) if major_form == "integer" && in_bounds(t) => Some(t.clone()),
        None if major_form == "integer" => server.map(|n| n.to_string()).filter(|t| in_bounds(t)),
        _ => None,
    };
    let floor = match given(d, "tls_floor") {
        None => "unset",
        Some(Value::Str(t)) => PROTOCOLS.iter().find(|p| **p == t.as_str()).copied().unwrap_or("other"),
        Some(_) => "other",
    };
    let key_mode = match given(d, "key_file_mode") {
        None => "unset",
        Some(Value::Str(t)) | Some(Value::Int(t)) => mode_word(t),
        Some(_) => "other",
    };
    let key_owner = match given(d, "key_owner") {
        None => "unset",
        Some(Value::Str(t)) => ["postgres", "root", "other"].iter().find(|w| **w == t.as_str()).copied().unwrap_or("outside"),
        Some(_) => "outside",
    };
    let (sens_word, sens) = role_list(d, "sensitive_roles");
    let (cert_word, cert) = role_list(d, "certificate_roles");
    let (bind_word, binds) = bindings(d);
    Decl { major, major_form, floor, key_mode, key_owner, sens_word, sens, cert_word, cert, bind_word, binds }
}

/// Whether an integer's decimal text lies within a fact's integer, at most 9223372036854775807 in magnitude: an
/// integer beyond it is written as no value (its state is still `integer`).
fn in_bounds(text: &str) -> bool {
    const MAX: &str = "9223372036854775807";
    let m = text.strip_prefix('-').unwrap_or(text);
    m.len() < MAX.len() || (m.len() == MAX.len() && m <= MAX)
}

/// The key file's mode: three octal digits read as four; one of the six modes, else `other`.
fn mode_word(t: &str) -> &'static str {
    const MODES: [&str; 6] = ["0600", "0640", "0644", "0400", "0660", "0777"];
    let four = if t.len() == 3 && t.bytes().all(|b| (b'0'..=b'7').contains(&b)) { format!("0{t}") } else { t.to_string() };
    MODES.iter().find(|m| **m == four).copied().unwrap_or("other")
}

/// A declared role list's word and, where `declared`, its distinct names in the order first written.
fn role_list(d: &[(String, Value)], key: &str) -> (&'static str, Vec<String>) {
    let v = match given(d, key) {
        None => return ("none_declared", Vec::new()),
        Some(v) => v,
    };
    let items = match v {
        Value::Arr(a) if a.is_empty() => return ("none_declared", Vec::new()),
        Value::Arr(a) => a,
        _ => return ("not_of_type", Vec::new()),
    };
    let mut texts = Vec::new();
    for x in items {
        match x {
            Value::Str(t) => texts.push(t.as_str()),
            _ => return ("not_of_type", Vec::new()),
        }
    }
    if texts.iter().any(|t| t.chars().count() > NAME_IDLEN) {
        return ("item_over_length", Vec::new());
    }
    let mut names: Vec<String> = Vec::new();
    for t in texts {
        if !names.iter().any(|n| n == t) {
            names.push(t.to_string());
        }
    }
    ("declared", names)
}

/// The declaration's CA bindings: `absent` (left out or null), `not_of_type` (no list, or a member that is no object
/// of exactly the three texts `channel`, `ca`, `server`, each holding a letter that is no blank), `declared`.
fn bindings(d: &[(String, Value)]) -> (&'static str, Vec<(String, String, String)>) {
    let items = match given(d, "ca_bindings") {
        None => return ("absent", Vec::new()),
        Some(Value::Arr(a)) => a,
        Some(_) => return ("not_of_type", Vec::new()),
    };
    let mut out = Vec::new();
    for x in items {
        let m = match x {
            Value::Obj(m) if m.len() == 3 => m,
            _ => return ("not_of_type", Vec::new()),
        };
        let text = |k: &str| match json::get(m, k) {
            Some(Value::Str(t)) if t.chars().any(|c| !c.is_whitespace()) => Some(t.clone()),
            _ => None,
        };
        match (text("channel"), text("ca"), text("server")) {
            (Some(c), Some(a), Some(s)) => out.push((c, a, s)),
            _ => return ("not_of_type", Vec::new()),
        }
    }
    ("declared", out)
}

/// The client channels file's channels: the list's word and the channels a fact is made for.
fn channels(file: Option<&[u8]>) -> (&'static str, Vec<Channel>) {
    let m = match file.map(json::parse_unique) {
        None => return ("none_declared", Vec::new()),
        Some(Ok(Value::Obj(m))) => m,
        Some(_) => return ("not_of_type", Vec::new()),
    };
    let v = given(&m, "declared_channels").or_else(|| given(&m, "channels"));
    let items = match v {
        None => return ("none_declared", Vec::new()),
        Some(Value::Arr(a)) if a.is_empty() => return ("none_declared", Vec::new()),
        Some(Value::Arr(a)) => a,
        Some(_) => return ("not_of_type", Vec::new()),
    };
    let mut objs = Vec::new();
    for x in items {
        match x {
            Value::Obj(o) => objs.push(o.as_slice()),
            _ => return ("not_of_type", Vec::new()),
        }
    }
    let named: Vec<(&str, &[(String, Value)])> = objs
        .iter()
        .filter_map(|o| match json::get(o, "name") {
            Some(Value::Str(n)) => Some((n.as_str(), *o)),
            _ => None,
        })
        .collect();
    let ok: Vec<&(&str, &[(String, Value)])> = named.iter().filter(|(n, _)| n.chars().count() <= NAME_IDLEN).collect();
    let twice = |n: &str| ok.iter().filter(|(m, _)| *m == n).count() > 1;
    let w = if named.len() < objs.len() {
        "row_no_name"
    } else if ok.len() < named.len() {
        "item_over_length"
    } else if ok.iter().any(|(n, _)| twice(n)) {
        "name_twice"
    } else {
        "declared"
    };
    let chans = ok.iter().filter(|(n, _)| !twice(n)).map(|(n, o)| channel(n, o)).collect();
    (w, chans)
}

/// One declared channel's values.
fn channel(name: &str, o: &[(String, Value)]) -> Channel {
    let text_word = |k: &str, words: &[&'static str]| match given(o, k) {
        None => "unset",
        Some(Value::Str(t)) => words.iter().find(|w| **w == t.as_str()).copied().unwrap_or("other"),
        Some(_) => "other",
    };
    let sslmode = text_word("sslmode", &["disable", "allow", "prefer", "require", "verify-ca", "verify-full"]);
    let gssencmode = text_word("gssencmode", &["disable", "prefer", "require"]);
    let (root, root_file) = match given(o, "sslrootcert") {
        None => (Some("unset"), None),
        Some(Value::Str(t)) if t == "system" => (Some("system"), None),
        Some(Value::Str(t)) if t.is_empty() || t == "none" => (Some("none"), None),
        Some(Value::Str(t)) => (Some("file"), Some(t.clone())),
        Some(_) => (None, None),
    };
    let gss_available = match given(o, "gss_available") {
        None => "unset",
        Some(Value::Bool(true)) => "true",
        Some(Value::Bool(false)) => "false",
        Some(_) => "other",
    };
    Channel { name: name.to_string(), sslmode, root, root_file, gssencmode, gss_available }
}

/// The channel's root file's CA as the declared bindings read it: `Some("single")`, `Some("near")` or `None`.
/// A binding is the channel's when its `ca` is the channel's root file AS WRITTEN, compared as text with no
/// normalising. `near` where any binding's `ca` has the root file's base name and is not that text: whether two texts
/// name one file, or two files hold one CA, is not told (the channel's CA reads not observed). Where every binding
/// of that base name is the root file's text, `single` where one of them is bound for the channel and all of them
/// name one server; `None` otherwise, and where no binding has that base name (as before this reading: not single).
/// The served reader keys on the base name alone; this reading is the group's own, not ported.
pub fn ca_reading(c: &Channel, binds: &[(String, String, String)]) -> Option<&'static str> {
    let root = match (c.root, c.root_file.as_deref()) {
        (Some("file"), Some(f)) => f,
        _ => return None,
    };
    let file = base_name(root);
    let same_base: Vec<&(String, String, String)> = binds.iter().filter(|(_, ca, _)| base_name(ca) == file).collect();
    if same_base.iter().any(|(_, ca, _)| ca.as_str() != root) {
        return Some("near");
    }
    let mut servers: Vec<&str> = same_base.iter().map(|(_, _, s)| s.as_str()).collect();
    servers.sort_unstable();
    servers.dedup();
    if same_base.iter().any(|(ch, _, _)| *ch == c.name) && servers.len() == 1 { Some("single") } else { None }
}

/// The sidecar file's entries, each its target, its status, its kind and its `via`, as texts (the empty text for a
/// member that is no text).
fn sidecar_entries(side: Option<&Value>) -> Vec<[String; 4]> {
    let list = match side {
        Some(Value::Obj(m)) => match json::get(m, "entries") {
            Some(Value::Arr(a)) => a.as_slice(),
            _ => &[],
        },
        _ => &[],
    };
    list.iter()
        .filter_map(|e| match e {
            Value::Obj(m) => {
                let t = |k: &str| match json::get(m, k) {
                    Some(Value::Str(s)) => s.clone(),
                    _ => String::new(),
                };
                Some([t("target"), t("status"), t("kind"), t("via")])
            }
            _ => None,
        })
        .collect()
}

/// Whether the sidecar file says the collector saw a raw file whole, and every file or folder it reached by an include
/// is a folder it saw empty.
fn seen_whole(entries: &[[String; 4]], target: &str) -> bool {
    let includes_empty =
        entries.iter().filter(|e| e[3].contains("include")).all(|e| e[2] == "directory" && e[1] == "observed_empty");
    includes_empty
        && entries.iter().any(|e| e[0] == format!("file:{target}") && (e[1] == "observed" || e[1] == "observed_empty"))
}

/// The settings files' word and their lines' values of the five names, in the order read (the auto file last). A
/// file is not read where any of its `include_dir` lines lacks its own clearing entry in the sidecar: an entry whose
/// `via` is the file's path, a colon, that line's number, a blank and `include_dir`, of kind `directory` and status
/// `observed_empty`. One entry clears one line.
fn settings(p: &PdInput, entries: &[[String; 4]]) -> (&'static str, Vec<(&'static str, String)>) {
    let conf = super::handed(&p.postgresql_conf);
    let auto = super::handed(&p.postgresql_auto_conf);
    let (c, a) = match (conf, auto) {
        (None, None) => return ("not_handed", Vec::new()),
        (Some(c), Some(a)) => (c, a),
        _ => return ("unread", Vec::new()),
    };
    let mut values = Vec::new();
    let mut read = seen_whole(entries, "raw/postgresql.conf") && seen_whole(entries, "raw/postgresql.auto.conf");
    for (f, path) in [(c, "raw/postgresql.conf"), (a, "raw/postgresql.auto.conf")] {
        let mut dirs = Vec::new();
        read &= conf_values(f, &mut values, &mut dirs);
        read &= dirs.iter().all(|n| {
            let via = format!("{path}:{n} include_dir");
            entries.iter().any(|e| e[3] == via && e[2] == "directory" && e[1] == "observed_empty")
        });
    }
    (if read { "complete" } else { "unread" }, values)
}

/// One settings file's lines that set one of the five names, in their order, and the numbers (counted from 1) of
/// its `include_dir` lines that are not commented out, for the caller to clear: whether the file is read (no line is
/// an `include` or `include_if_exists`, and every line of the five names has a value that is read).
pub(super) fn conf_values(file: &[u8], out: &mut Vec<(&'static str, String)>, dirs: &mut Vec<usize>) -> bool {
    if super::settings_file_has_marker(file) {
        return false;
    }
    let text = String::from_utf8_lossy(file);
    let mut read = true;
    for (i, line) in text.split('\n').enumerate() {
        let s = line.trim_start();
        let n = s.find(|c: char| !(c.is_ascii_alphanumeric() || c == '_' || c == '.')).unwrap_or(s.len());
        let name = s[..n].to_ascii_lowercase();
        if name.is_empty() || !s.starts_with(|c: char| c.is_ascii_alphabetic() || c == '_') {
            continue;
        }
        if name == "include" || name == "include_if_exists" {
            read = false;
            continue;
        }
        if name == "include_dir" {
            dirs.push(i + 1);
            continue;
        }
        let known = match FIVE.iter().find(|f| **f == name) {
            Some(f) => *f,
            None => continue,
        };
        let rest = s[n..].trim_start();
        let rest = rest.strip_prefix('=').unwrap_or(rest).trim_start();
        match conf_value(rest) {
            Some(v) if v == super::WITHHELD_VALUE => read = false,
            Some(v) => out.push((known, v)),
            None => read = false,
        }
    }
    read
}

/// A setting line's value: a quoted text (a doubled quote, or a backslash before a backslash or a quote mark, taken
/// as the mark it escapes; a backslash before any other character is not read), then at most blanks and a comment;
/// or the text up to a `#`, its blanks at both ends taken off. None where not read.
fn conf_value(rest: &str) -> Option<String> {
    let mut chars = rest.chars();
    if rest.starts_with('\'') {
        chars.next();
        let mut v = String::new();
        loop {
            match chars.next()? {
                '\\' => match chars.next()? {
                    e @ ('\\' | '\'') => v.push(e),
                    _ => return None,
                },
                '\'' => {
                    let after: String = chars.clone().collect();
                    if after.starts_with('\'') {
                        chars.next();
                        v.push('\'');
                        continue;
                    }
                    let after = after.trim_start();
                    return if after.is_empty() || after.starts_with('#') { Some(v) } else { None };
                }
                c => v.push(c),
            }
        }
    }
    Some(rest.split('#').next().unwrap_or("").trim().to_string())
}

/// The snapshot's `pg_settings` rows of the five names, each with its place in the list.
fn setting_rows(list: Option<&[Value]>) -> Vec<SettingRow> {
    let mut out = Vec::new();
    for (i, r) in list.unwrap_or(&[]).iter().enumerate() {
        let m = match r {
            Value::Obj(m) => m,
            _ => continue,
        };
        let name = match json::get(m, "name") {
            Some(Value::Str(n)) => match FIVE.iter().find(|f| **f == n.as_str()) {
                Some(f) => *f,
                None => continue,
            },
            _ => continue,
        };
        let source = match json::get(m, "source") {
            Some(Value::Str(s)) if s == "configuration file" => "configuration_file",
            Some(Value::Str(s)) if s == "command line" => "command_line",
            Some(Value::Str(s)) if s == "default" => "default",
            _ => "other",
        };
        let sourcefile = match json::get(m, "sourcefile") {
            None | Some(Value::Null) => "none",
            Some(Value::Str(s)) if s.is_empty() => "none",
            Some(Value::Str(s)) => match base_name(s) {
                "postgresql.conf" => "postgresql.conf",
                "postgresql.auto.conf" => "postgresql.auto.conf",
                _ => "other",
            },
            Some(_) => "other",
        };
        out.push(SettingRow { row: i, name, source, sourcefile });
    }
    out
}

/// A setting's value in effect: `not_sent` where the list holds no row of the name or there is no list; `differ`
/// where two rows stand, or the row's `setting` is no text; where no line sets the name, `agree` where the row's
/// `source` is `default`, else `differ`; else `agree` where the row's `setting` reads as the file's value by `cls`.
fn in_effect(list: Option<&[Value]>, name: &str, file: Option<&str>, cls: fn(&str) -> String) -> &'static str {
    let rows: Vec<&[(String, Value)]> = list
        .unwrap_or(&[])
        .iter()
        .filter_map(|r| match r {
            Value::Obj(m) if matches!(json::get(m, "name"), Some(Value::Str(n)) if n == name) => Some(m.as_slice()),
            _ => None,
        })
        .collect();
    let row = match rows.as_slice() {
        [] => return "not_sent",
        [one] => *one,
        _ => return "differ",
    };
    let setting = match json::get(row, "setting") {
        Some(Value::Str(s)) => s,
        _ => return "differ",
    };
    match file {
        None => {
            if matches!(json::get(row, "source"), Some(Value::Str(s)) if s == "default") {
                "agree"
            } else {
                "differ"
            }
        }
        Some(f) => {
            if cls(setting) == cls(f) {
                "agree"
            } else {
                "differ"
            }
        }
    }
}

/// One item of a field as the access file's grammar reads it: its kept text (quote marks not kept), its text as
/// written (quote marks kept), whether any part was quoted and whether all of it was.
struct Item {
    text: String,
    written: String,
    any_quoted: bool,
    all_quoted: bool,
}

/// A line's fields, each a list of items: fields are parted by blanks outside quotes, items by commas outside
/// quotes; a `#` outside quotes ends the line. An item holding a doubled quote mark inside quote marks is not
/// all quoted, so it is read as written, quote marks kept (not plain).
fn fields(line: &str) -> Vec<Vec<Item>> {
    let mut out = Vec::new();
    let mut items: Vec<Item> = Vec::new();
    let mut cur = Item { text: String::new(), written: String::new(), any_quoted: false, all_quoted: true };
    let mut q = false;
    let mut started = false;
    let mut closed = false;
    let end = |cur: &mut Item, items: &mut Vec<Item>| {
        let done = std::mem::replace(cur, Item { text: String::new(), written: String::new(), any_quoted: false, all_quoted: true });
        items.push(done);
    };
    for c in line.chars() {
        if c == '"' && closed {
            cur.all_quoted = false;
        }
        closed = c == '"' && q;
        if c == '"' {
            q = !q;
            cur.any_quoted = true;
            cur.written.push(c);
            started = true;
            continue;
        }
        if c == '#' && !q {
            break;
        }
        if c.is_whitespace() && !q {
            if started {
                end(&mut cur, &mut items);
                out.push(std::mem::take(&mut items));
                started = false;
            }
            continue;
        }
        if c == ',' && !q {
            end(&mut cur, &mut items);
            continue;
        }
        if !q {
            cur.all_quoted = false;
        }
        cur.text.push(c);
        cur.written.push(c);
        started = true;
    }
    if started {
        end(&mut cur, &mut items);
        out.push(items);
    }
    out
}

/// Whether a text is an address of four dotted numbers or of hexadecimal groups parted by colons.
fn is_address(t: &str) -> bool {
    let v4 = t.split('.').count() == 4 && t.split('.').all(|p| !p.is_empty() && p.bytes().all(|b| b.is_ascii_digit()));
    let v6 = t.contains(':') && t.bytes().all(|b| b.is_ascii_hexdigit() || b == b':' || b == b'.');
    v4 || v6
}

/// The access file's word and its records: `unread` where it is not handed or not seen whole, or a line of it is
/// not read as a record (an include directive, a line continued, a type not known, a record short of fields, an
/// address with no mask), `complete` otherwise. A record's id is `hba-` and its line's number, the first line 1.
pub(super) fn records(file: Option<&[u8]>, entries: &[[String; 4]], sidecar: Option<&[u8]>) -> (&'static str, Vec<Record>) {
    let file = match file {
        None => return ("unread", Vec::new()),
        Some(f) => f,
    };
    let mut read = seen_whole(entries, "raw/pg_hba.conf") && super::earlier_hba_markers_ok(file, sidecar);
    let mut out = Vec::new();
    let text = String::from_utf8_lossy(file);
    for (n, line) in text.split('\n').enumerate() {
        let line = line.strip_suffix('\r').unwrap_or(line);
        if line.trim_end().ends_with('\\') {
            read = false;
            continue;
        }
        let f = fields(line);
        if f.is_empty() {
            continue;
        }
        let kind = f[0][0].text.as_str();
        if !TYPES.contains(&kind) || f.len() < if kind == "local" { 4 } else { 5 } {
            read = false;
            continue;
        }
        let mut rest = if kind == "local" { &f[3..] } else { &f[4..] };
        if kind != "local" {
            let addr = f[3][0].text.as_str();
            if !addr.contains('/') && is_address(addr) {
                match rest.first() {
                    Some(m) if is_address(&m[0].text) => rest = &rest[1..],
                    _ => {
                        read = false;
                        continue;
                    }
                }
            }
        }
        let method = match rest.first() {
            Some(m) => m[0].text.clone(),
            None => {
                read = false;
                continue;
            }
        };
        let cc = rest[1..].iter().filter_map(|o| o[0].text.split_once('=')).filter(|(k, _)| *k == "clientcert").last();
        let clientcert = match cc {
            None => "unset",
            Some((_, v)) => ["none", "verify-ca", "verify-full"].iter().find(|w| **w == v).copied().unwrap_or("other"),
        };
        let mut names: Vec<UserName> = Vec::new();
        for (index, it) in f[2].iter().enumerate() {
            let bare = !it.any_quoted;
            let (item, group) = if bare {
                match it.text.strip_prefix('+') {
                    Some(r) => (r.to_string(), true),
                    None => (it.text.clone(), false),
                }
            } else if it.all_quoted {
                (it.text.clone(), false)
            } else {
                (it.written.clone(), false)
            };
            match names.iter_mut().find(|u| u.item == item) {
                Some(u) => {
                    u.group |= group;
                    u.quoted |= !bare;
                }
                None => names.push(UserName { item, index, group, quoted: !bare }),
            }
        }
        out.push(Record { id: format!("hba-{}", n + 1), kind: kind.to_string(), method, clientcert, names });
    }
    (if read { "complete" } else { "unread" }, out)
}

/// The settings' value of a name as its class, null where the settings are not read whole.
fn file_class(d: &Doc, name: &str) -> Value {
    if d.whole() { word(file_word(d.value(name))) } else { Value::Null }
}

/// pd.tls_decl's and pd.tlsp_decl's three declared values.
fn decl_three(d: &Decl) -> [Value; 3] {
    [word(d.floor), word(d.key_mode), word(d.key_owner)]
}

/// Whether a name is a plain name: a letter or `_`, then letters, digits, `_`, `.` or `-`, all of ASCII.
fn plain_name(t: &str) -> bool {
    let mut b = t.bytes();
    matches!(b.next(), Some(c) if c.is_ascii_alphabetic() || c == b'_')
        && b.all(|c| c.is_ascii_alphanumeric() || c == b'_' || c == b'.' || c == b'-')
}

#[cfg(test)]
mod ca_reading_tests {
    use super::{ca_reading, Channel};

    fn app() -> Channel {
        Channel {
            name: "app".to_string(),
            sslmode: "verify-ca",
            root: Some("file"),
            root_file: Some("/etc/ssl/a/root.crt".to_string()),
            gssencmode: "disable",
            gss_available: "false",
        }
    }

    fn b(ch: &str, ca: &str, s: &str) -> (String, String, String) {
        (ch.to_string(), ca.to_string(), s.to_string())
    }

    #[test]
    fn the_whole_text_binds_and_a_near_miss_is_not_told() {
        let c = app();
        assert_eq!(ca_reading(&c, &[b("app", "/etc/ssl/b/root.crt", "db1")]), Some("near"));
        assert_eq!(ca_reading(&c, &[b("app", "/etc/ssl/a/root.crt", "db1")]), Some("single"));
        let three = [b("app", "/etc/ssl/a/root.crt", "db1"), b("app2", "/etc/ssl/b/root.crt", "db2")];
        assert_eq!(ca_reading(&c, &three), Some("near"));
        let four = [b("app", "/etc/ssl/a/root.crt", "db1"), b("app", "/etc/ssl/a/root.crt", "db2")];
        assert_eq!(ca_reading(&c, &four), None);
        assert_eq!(ca_reading(&c, &[b("app", "/etc/ssl/a/other.crt", "db1")]), None);
        assert_eq!(ca_reading(&c, &[b("app", "/etc/ssl/a/./root.crt", "db1")]), Some("near"));
        assert_eq!(ca_reading(&c, &[b("other", "/etc/ssl/a/root.crt", "db1")]), None);
    }
}
