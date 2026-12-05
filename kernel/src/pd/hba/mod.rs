//! The host access group's fact-makers (`hba`), a group of the declared PostgreSQL profile that stands apart: its own
//! list of steps (`STEPS`, in the form of the profile's `pd::STEPS`) and one module a maker. Every maker reads the
//! profile's input as the driver hands it (the declaration, the snapshot, the raw access file and the raw settings
//! file) and the checked vocabulary list, and nothing else: no table, no rule set, no facts document, no file and no
//! clock. It calls no function of the evaluator, holds no state between calls, gives no fact an id and no gap an
//! index, and changes no fact an earlier step made. Each maker calls this folder's one reading of the input (`facts`)
//! and writes the facts of its own kind alone. Nothing the customer wrote stops a maker: a form it cannot read is a
//! closed word or a null value, as the kinds' sentences say. A maker stops only on a fault of ours: the checked list
//! holds its kind with operands its code does not know, the driver hands it another stage's input, or the declaration
//! it is handed is not one JSON object with no key twice (the entry refuses such a declaration before any maker runs);
//! then every maker of the group stops, also one whose kind is written from other files alone.
//!
//! Where an operand of a kind of this group shares its name with an operand a maker of the profile's folder writes,
//! it is written by the folder's own function: the declared major by `major_word`, the membership row's place and
//! granted role by `memberships`, the role names by `role_list`, the documents by `declaration` and `snapshot`.

use crate::json::{self, Value};
use crate::trunk::step::{Entry, Optional, PdInput};

use super::{declaration, major_word, memberships, role_list, server_major, server_major_word, shown, snapshot, withheld_line, MAJORS};

mod hba_addr_in;
mod hba_decl_forbidden;
mod hba_decl_net;
mod hba_decl_role;
mod hba_decl_shadow;
mod hba_document;
mod hba_intended;
mod hba_match;
mod hba_membership;
mod hba_parse_error;
mod hba_pin_major;
mod hba_repl_domain;
mod hba_rule;
mod hba_rule_db;
mod hba_rule_reach;
mod hba_rule_user;
mod hba_tuple;
mod hbap_db;
mod hbap_entry;
mod hbap_flow;
mod hbap_rule;
mod hbap_user;

/// The group's steps' names: a closed list in code, never taken from an input. Each is distinct from every name of
/// the profile's own list, so that both lists can be handed to the driver together.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Name {
    HbaMembership,
    HbaDocument,
    HbaReplDomain,
    HbaParseError,
    HbaPinMajor,
    HbaDeclNet,
    HbaDeclForbidden,
    HbaDeclRole,
    HbaDeclShadow,
    HbaRule,
    HbaRuleDb,
    HbaRuleUser,
    HbaTuple,
    HbaAddrIn,
    HbaMatch,
    HbaRuleReach,
    HbaIntended,
    HbapUser,
    HbapDb,
    HbapRule,
    HbapEntry,
    HbapFlow,
}

impl Name {
    /// The step's name as the driver's lines write it.
    pub const fn word(self) -> &'static str {
        match self {
            Name::HbaMembership => "hba_membership",
            Name::HbaDocument => "hba_document",
            Name::HbaReplDomain => "hba_repl_domain",
            Name::HbaParseError => "hba_parse_error",
            Name::HbaPinMajor => "hba_pin_major",
            Name::HbaDeclNet => "hba_decl_net",
            Name::HbaDeclForbidden => "hba_decl_forbidden",
            Name::HbaDeclRole => "hba_decl_role",
            Name::HbaDeclShadow => "hba_decl_shadow",
            Name::HbaRule => "hba_rule",
            Name::HbaRuleDb => "hba_rule_db",
            Name::HbaRuleUser => "hba_rule_user",
            Name::HbaTuple => "hba_tuple",
            Name::HbaAddrIn => "hba_addr_in",
            Name::HbaMatch => "hba_match",
            Name::HbaRuleReach => "hba_rule_reach",
            Name::HbaIntended => "hba_intended",
            Name::HbapUser => "hbap_user",
            Name::HbapDb => "hbap_db",
            Name::HbapRule => "hbap_rule",
            Name::HbapEntry => "hbap_entry",
            Name::HbapFlow => "hbap_flow",
        }
    }
}

/// The group's list of steps, in the order of the kinds on paper: one entry a step, its name, its maker's module, its
/// function and the earlier steps whose facts it reads (none: each maker reads the input alone).
pub const STEPS: &[Entry] = &[
    Entry {
        name: Name::HbaMembership.word(),
        module: "pd/hba/hba_membership.rs",
        step: hba_membership::make,
        reads: &[],
    },
    Entry { name: Name::HbaDocument.word(), module: "pd/hba/hba_document.rs", step: hba_document::make, reads: &[] },
    Entry {
        name: Name::HbaReplDomain.word(),
        module: "pd/hba/hba_repl_domain.rs",
        step: hba_repl_domain::make,
        reads: &[],
    },
    Entry {
        name: Name::HbaParseError.word(),
        module: "pd/hba/hba_parse_error.rs",
        step: hba_parse_error::make,
        reads: &[],
    },
    Entry { name: Name::HbaPinMajor.word(), module: "pd/hba/hba_pin_major.rs", step: hba_pin_major::make, reads: &[] },
    Entry { name: Name::HbaDeclNet.word(), module: "pd/hba/hba_decl_net.rs", step: hba_decl_net::make, reads: &[] },
    Entry {
        name: Name::HbaDeclForbidden.word(),
        module: "pd/hba/hba_decl_forbidden.rs",
        step: hba_decl_forbidden::make,
        reads: &[],
    },
    Entry { name: Name::HbaDeclRole.word(), module: "pd/hba/hba_decl_role.rs", step: hba_decl_role::make, reads: &[] },
    Entry {
        name: Name::HbaDeclShadow.word(),
        module: "pd/hba/hba_decl_shadow.rs",
        step: hba_decl_shadow::make,
        reads: &[],
    },
    Entry { name: Name::HbaRule.word(), module: "pd/hba/hba_rule.rs", step: hba_rule::make, reads: &[] },
    Entry { name: Name::HbaRuleDb.word(), module: "pd/hba/hba_rule_db.rs", step: hba_rule_db::make, reads: &[] },
    Entry { name: Name::HbaRuleUser.word(), module: "pd/hba/hba_rule_user.rs", step: hba_rule_user::make, reads: &[] },
    Entry { name: Name::HbaTuple.word(), module: "pd/hba/hba_tuple.rs", step: hba_tuple::make, reads: &[] },
    Entry { name: Name::HbaAddrIn.word(), module: "pd/hba/hba_addr_in.rs", step: hba_addr_in::make, reads: &[] },
    Entry { name: Name::HbaMatch.word(), module: "pd/hba/hba_match.rs", step: hba_match::make, reads: &[] },
    Entry {
        name: Name::HbaRuleReach.word(),
        module: "pd/hba/hba_rule_reach.rs",
        step: hba_rule_reach::make,
        reads: &[],
    },
    Entry { name: Name::HbaIntended.word(), module: "pd/hba/hba_intended.rs", step: hba_intended::make, reads: &[] },
    Entry { name: Name::HbapUser.word(), module: "pd/hba/hbap_user.rs", step: hbap_user::make, reads: &[] },
    Entry { name: Name::HbapDb.word(), module: "pd/hba/hbap_db.rs", step: hbap_db::make, reads: &[] },
    Entry { name: Name::HbapRule.word(), module: "pd/hba/hbap_rule.rs", step: hbap_rule::make, reads: &[] },
    Entry { name: Name::HbapEntry.word(), module: "pd/hba/hbap_entry.rs", step: hbap_entry::make, reads: &[] },
    Entry { name: Name::HbapFlow.word(), module: "pd/hba/hbap_flow.rs", step: hbap_flow::make, reads: &[] },
];

/// The six methods a record's acceptance is read for.
const SIX: [&str; 6] = ["scram-sha-256", "md5", "password", "trust", "reject", "cert"];

/// The fourteen method words of the access file.
const FOURTEEN: [&str; 14] = [
    "scram-sha-256", "md5", "password", "trust", "reject", "cert", "ldap", "radius", "pam", "gss", "sspi", "peer",
    "ident", "oauth",
];

/// The declared majors whose server joins an access file's line ending in `\` to the next.
pub(crate) const JOINS: [&str; 5] = ["14", "15", "16", "17", "18"];

/// The six record types.
const TYPES: [&str; 6] = ["local", "host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"];

/// The six obligations of the pinned table.
const OBLIGATIONS: [&str; 6] = ["HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6"];

/// The four transports of the connection domain.
const TRANSPORTS: [&str; 4] = ["local", "plain", "tls", "gss"];

/// The three clientcert words.
const CLIENTCERT: [&str; 3] = ["none", "verify-ca", "verify-full"];

/// The kinds' id lengths that bound a declared item and a record's item, from the kinds on paper.
const IDLEN_NET: usize = 128;
const IDLEN_FORBIDDEN: usize = 64;
const IDLEN_ROLE: usize = 128;
const IDLEN_SHADOW: usize = 128;
const IDLEN_RULE_ITEM: usize = 200;

/// The name of the raw access file as a parse error's `file` writes it.
const HBA_FILE: &str = "pg_hba.conf";

/// The stand-in role and the stand-in database of the connection domain, as a witness names them to the customer.
const STAND_IN_ROLE: &str = "a role that neither your connection rules file nor your declaration names";
const STAND_IN_DATABASE: &str = "a database that neither your connection rules file nor your declaration names";

// ------------------------------------------------------------------------------------------------ addresses

/// An address: its version (4 or 6) and its number.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Addr {
    v: u8,
    n: u128,
}

/// A network: its version, its first address and its prefix length.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
struct Net {
    v: u8,
    start: u128,
    len: u32,
}

impl Net {
    fn bits(self) -> u32 {
        if self.v == 4 { 32 } else { 128 }
    }
    fn last(self) -> u128 {
        let host = self.bits() - self.len;
        if host == 0 {
            self.start
        } else if host >= 128 {
            u128::MAX
        } else {
            self.start | ((1u128 << host) - 1)
        }
    }
    fn holds(self, a: Addr) -> bool {
        a.v == self.v && a.n >= self.start && a.n <= self.last()
    }
    fn within(self, other: Net) -> bool {
        self.v == other.v && self.start >= other.start && self.last() <= other.last()
    }
}

/// A dotted IPv4 address: four decimal parts each 0 to 255, no leading zero.
fn ipv4(s: &str) -> Option<u128> {
    let parts: Vec<&str> = s.split('.').collect();
    if parts.len() != 4 {
        return None;
    }
    let mut n: u128 = 0;
    for p in parts {
        let digits = !p.is_empty() && p.len() <= 3 && p.bytes().all(|b| b.is_ascii_digit());
        if !digits || (p.len() > 1 && p.starts_with('0')) {
            return None;
        }
        let x: u128 = p.parse().ok()?;
        if x > 255 {
            return None;
        }
        n = (n << 8) | x;
    }
    Some(n)
}

/// An IPv6 address in its text forms: eight groups of one to four hex digits, one `::` for one group or more, the
/// last 32 bits perhaps written as an IPv4 address.
fn ipv6(s: &str) -> Option<u128> {
    if s.is_empty() || s.matches("::").count() > 1 {
        return None;
    }
    let group = |g: &str| -> Option<u128> {
        if g.is_empty() || g.len() > 4 || !g.bytes().all(|b| b.is_ascii_hexdigit()) {
            return None;
        }
        u128::from_str_radix(g, 16).ok()
    };
    let side = |t: &str, last: bool| -> Option<Vec<u128>> {
        if t.is_empty() {
            return Some(Vec::new());
        }
        let gs: Vec<&str> = t.split(':').collect();
        let mut out = Vec::new();
        for (i, g) in gs.iter().enumerate() {
            if last && i + 1 == gs.len() && g.contains('.') {
                let v4 = ipv4(g)?;
                out.push(v4 >> 16);
                out.push(v4 & 0xffff);
            } else {
                out.push(group(g)?);
            }
        }
        Some(out)
    };
    let groups: Vec<u128> = match s.split_once("::") {
        Some((hi, lo)) => {
            let h = side(hi, lo.is_empty())?;
            let l = side(lo, true)?;
            if h.len() + l.len() > 7 {
                return None;
            }
            let mut g = h;
            g.extend(std::iter::repeat_n(0, 8 - g.len() - l.len()));
            g.extend(l);
            g
        }
        None => side(s, true)?,
    };
    if groups.len() != 8 {
        return None;
    }
    Some(groups.iter().fold(0u128, |acc, g| (acc << 16) | g))
}

/// An address literal, IPv4 or IPv6.
fn addr(s: &str) -> Option<Addr> {
    if let Some(n) = ipv4(s) {
        return Some(Addr { v: 4, n });
    }
    if s.contains(':') {
        return ipv6(s).map(|n| Addr { v: 6, n });
    }
    None
}

/// An address as its text: IPv4 dotted; IPv6 in lower-case groups with no leading zero and the first longest run of
/// two zero groups or more written `::`.
fn addr_text(a: Addr) -> String {
    if a.v == 4 {
        let n = a.n as u32;
        return format!("{}.{}.{}.{}", n >> 24, (n >> 16) & 255, (n >> 8) & 255, n & 255);
    }
    let g: Vec<u16> = (0..8).map(|i| ((a.n >> (112 - 16 * i)) & 0xffff) as u16).collect();
    let (mut best, mut best_len, mut i) = (0usize, 0usize, 0usize);
    while i < 8 {
        if g[i] == 0 {
            let j = (i..8).find(|&j| g[j] != 0).unwrap_or(8);
            if j - i > best_len {
                best = i;
                best_len = j - i;
            }
            i = j;
        } else {
            i += 1;
        }
    }
    let hex = |s: &[u16]| s.iter().map(|x| format!("{x:x}")).collect::<Vec<_>>().join(":");
    if best_len > 1 {
        format!("{}::{}", hex(&g[..best]), hex(&g[best + best_len..]))
    } else {
        hex(&g)
    }
}

/// A prefix length from its text: decimal digits, or for IPv4 a dotted mask of leading ones.
fn prefix(p: &str, v: u8) -> Option<u32> {
    let bits = if v == 4 { 32 } else { 128 };
    if !p.is_empty() && p.bytes().all(|b| b.is_ascii_digit()) {
        let n: u32 = p.parse().ok()?;
        return if n <= bits { Some(n) } else { None };
    }
    if v == 4 {
        let m = ipv4(p)? as u32;
        let ones = m.leading_ones();
        if m.checked_shl(ones).unwrap_or(0) == 0 {
            return Some(ones);
        }
    }
    None
}

/// A network `ADDRESS[/PREFIX]`; with `strict`, none where a bit past the mask is set; without, those bits cleared.
fn net(s: &str, strict: bool) -> Option<Net> {
    let (a, p) = match s.split_once('/') {
        Some((a, p)) => (a, Some(p)),
        None => (s, None),
    };
    let a = addr(a)?;
    let bits = if a.v == 4 { 32 } else { 128 };
    let len = match p {
        Some(p) => prefix(p, a.v)?,
        None => bits,
    };
    let host = bits - len;
    let mask: u128 = if host == 0 { 0 } else if host >= 128 { u128::MAX } else { (1u128 << host) - 1 };
    if strict && a.n & mask != 0 {
        return None;
    }
    Some(Net { v: a.v, start: a.n & !mask, len })
}

// ------------------------------------------------------------------------------------------------ the declaration

/// A declared list's word and, where it is `declared`, its items in their order: `absent` (no key, or JSON null);
/// `not_of_type` (no list, or an item that is no text); `item_over_length` (an item longer, in code points, than the
/// kind's id allows); the form's own word where an item fails the form; `name_twice`; `declared` otherwise.
fn list_word<'a>(
    decl: &'a [(String, Value)],
    key: &str,
    idlen: usize,
    form: Option<(fn(&str) -> bool, &'static str)>,
) -> (&'static str, Vec<&'a str>) {
    let v = match json::get(decl, key) {
        None | Some(Value::Null) => return ("absent", Vec::new()),
        Some(v) => v,
    };
    let items: Vec<&str> = match v {
        Value::Arr(a) => match a.iter().map(Value::as_str).collect::<Option<Vec<&str>>>() {
            Some(t) => t,
            None => return ("not_of_type", Vec::new()),
        },
        _ => return ("not_of_type", Vec::new()),
    };
    if items.iter().any(|x| x.chars().count() > idlen) {
        return ("item_over_length", Vec::new());
    }
    if let Some((ok, word)) = form
        && items.iter().any(|x| !ok(x))
    {
        return (word, Vec::new());
    }
    if items.iter().enumerate().any(|(i, x)| items[..i].contains(x)) {
        return ("name_twice", Vec::new());
    }
    ("declared", items)
}

/// A network literal with no bit set past its mask.
fn is_network(x: &str) -> bool {
    net(x, true).is_some()
}

/// A method word of the fourteen.
fn is_method(x: &str) -> bool {
    FOURTEEN.contains(&x)
}

/// The plain-name form: a letter or `_`, then letters, digits, `_`, `.` or `-`, all ASCII.
fn ascii_plain(s: &str) -> bool {
    let mut c = s.chars();
    match c.next() {
        Some(f) if f.is_ascii_alphabetic() || f == '_' => {}
        _ => return false,
    }
    c.all(|x| x.is_ascii_alphanumeric() || x == '_' || x == '.' || x == '-')
}

// ------------------------------------------------------------------------------------------------ the access file

/// One item of a record's databases or users field, as the file's grammar splits the field.
#[derive(Clone, Debug)]
struct Item {
    /// The item's text as the kinds write it: the inside of an item wholly between quote marks, else as written.
    name: String,
    /// Whether the grammar reads the item between quote marks, wholly or in part.
    quoted: bool,
}

impl Item {
    /// The item written bare with exactly this text.
    fn bare(&self, t: &str) -> bool {
        !self.quoted && self.name == t
    }
    /// The role a bare `+` item names, its every leading `+` taken off; none for any other item.
    fn group(&self) -> Option<&str> {
        if !self.quoted && self.name.starts_with('+') {
            Some(self.name.trim_start_matches('+'))
        } else {
            None
        }
    }
}

/// One record read from the access file.
#[derive(Clone, Debug)]
struct Record {
    rule: String,
    rtype: &'static str,
    dbs: Vec<Item>,
    users: Vec<Item>,
    /// The address column: `local`, `all`, a network read, or other text (none).
    address: Address,
    word: String,
    clientcert: String,
}

#[derive(Clone, Debug)]
enum Address {
    Local,
    All,
    Net(Net),
    Other,
}

/// The access file as read: its word, its records, the lines it could not read as a record, the lines the collecting
/// program withheld whole, and whether a record was left out for an item over length. The word is `complete` where
/// every line is read; `unparsed` where a line is not read as a record (the customer's line to mend, whatever else the
/// file holds); `unread` where no line is unparsed and the file is not handed, is no UTF-8, joins a line no release of
/// the declared major joins, or holds a line the collecting program withheld whole (`withheld_line`: the rule is not
/// seen, so the file is not read whole; the line is no parse error); `beyond_reader` otherwise where the file holds a
/// line this reading does not follow or a form it does not read (an `include` line, a quoted item that begins with
/// `+`, `@` or `/`, a `#` between double quotes); `item_over_length` otherwise where a record was left out for an
/// item over length. Every word but `complete` leaves every tuple unread.
struct Hba {
    read: &'static str,
    records: Vec<Record>,
    parse_errors: Vec<usize>,
    /// Each line the collecting program withheld whole: its number and the reason its marker gives.
    withheld: Vec<(usize, String)>,
    over: bool,
}

/// A line split into its fields at blanks outside quote marks, the comment (`#` outside quote marks) left off.
fn fields(line: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut cur = String::new();
    let mut inq = false;
    for ch in line.chars() {
        if ch == '"' {
            inq = !inq;
            cur.push(ch);
        } else if !inq && ch == '#' {
            break;
        } else if !inq && ch.is_whitespace() {
            if !cur.is_empty() {
                out.push(std::mem::take(&mut cur));
            }
        } else {
            cur.push(ch);
        }
    }
    if !cur.is_empty() {
        out.push(cur);
    }
    out
}

/// Whether a line holds a `#` between double quotes, before any `#` outside them.
fn hash_in_quotes(line: &str) -> bool {
    let mut inq = false;
    for ch in line.chars() {
        if ch == '"' {
            inq = !inq;
        } else if ch == '#' {
            return inq;
        }
    }
    false
}

/// A field split into its items at commas outside quote marks.
fn items(field: &str) -> Vec<Item> {
    let mut raw = Vec::new();
    let mut cur = String::new();
    let mut inq = false;
    for ch in field.chars() {
        if ch == '"' {
            inq = !inq;
            cur.push(ch);
        } else if !inq && ch == ',' {
            raw.push(std::mem::take(&mut cur));
        } else {
            cur.push(ch);
        }
    }
    raw.push(cur);
    raw.into_iter()
        .map(|r| {
            if r.len() >= 2 && r.starts_with('"') && r.ends_with('"') && !r[1..r.len() - 1].contains('"') {
                Item { name: r[1..r.len() - 1].to_string(), quoted: true }
            } else {
                let quoted = r.contains('"');
                Item { name: r, quoted }
            }
        })
        .collect()
}

/// The access file, where handed: each line not blank or a comment read as a record (at a declared major of 14 or
/// later, a line ending in `\` joined to the next; at any other major word such a line leaves the file not read
/// whole, `unread`, as a release that joins no line reads it otherwise); a line that is exactly the collecting
/// program's marker for itself (`withheld_line`; a last line with no line feed after it read less the one `\r` that
/// ends it) is no record and no parse error, its number and reason kept, and leaves the file not read whole,
/// `unread`, where no line is unparsed; a line whose first field is no record type,
/// or with too few fields, a parse error, and then the file is `unparsed`; an `include` line is not followed, and a
/// record with a quoted item that begins with `+`, `@` or `/` or with a `#` between double quotes is a reading this
/// reader does not make: the file is `beyond_reader` where it is otherwise read whole; a file that is no UTF-8 or not
/// handed is `unread`. A record with an item longer than its kind's id allows makes no record (`item_over_length`
/// where the file is otherwise read).
fn hba(file: &Optional, major: &str, sidecar: Option<&[u8]>) -> Hba {
    let mut out =
        Hba { read: "complete", records: Vec::new(), parse_errors: Vec::new(), withheld: Vec::new(), over: false };
    let (bytes, text) = match file {
        Optional::Handed(b) => match std::str::from_utf8(b) {
            Ok(t) => (b.as_slice(), t),
            Err(_) => {
                out.read = "unread";
                return out;
            }
        },
        Optional::NotHanded => {
            out.read = "unread";
            return out;
        }
    };
    if !super::earlier_hba_markers_ok(bytes, sidecar) {
        out.read = "unread";
        return out;
    }
    let lines: Vec<&str> = text.lines().collect();
    if lines.iter().any(|l| l.ends_with('\r') && l.trim_end_matches('\r').ends_with('\\')) {
        out.read = "unread";
        return out;
    }
    let mut beyond = false;
    let marker_on = |idx: usize| -> Option<&str> {
        let last_cr = idx + 1 == lines.len() && !text.ends_with('\n');
        let body = if last_cr { lines[idx].strip_suffix('\r').unwrap_or(lines[idx]) } else { lines[idx] };
        withheld_line(body, idx + 1)
    };
    let mut i = 0;
    while i < lines.len() {
        let n = i + 1;
        if let Some(reason) = marker_on(i) {
            out.withheld.push((n, reason.to_string()));
            i += 1;
            continue;
        }
        let mut line = lines[i].to_string();
        if line.ends_with('\\') && !JOINS.contains(&major) {
            out.read = "unread";
        }
        while line.ends_with('\\') && i + 1 < lines.len() && JOINS.contains(&major) {
            line.pop();
            i += 1;
            if let Some(reason) = marker_on(i) {
                out.withheld.push((i + 1, reason.to_string()));
                line.clear();
                break;
            }
            line.push_str(lines[i]);
        }
        i += 1;
        let tok = fields(&line);
        if tok.is_empty() {
            continue;
        }
        if ["include", "include_if_exists", "include_dir"].contains(&tok[0].to_ascii_lowercase().as_str()) {
            beyond = true;
            continue;
        }
        let rtype = match TYPES.iter().find(|t| **t == tok[0]) {
            Some(t) => *t,
            None => {
                out.parse_errors.push(n);
                continue;
            }
        };
        let need = if rtype == "local" { 4 } else { 5 };
        if tok.len() < need {
            out.parse_errors.push(n);
            continue;
        }
        let dbs = items(&tok[1]);
        let users = items(&tok[2]);
        if hash_in_quotes(&line)
            || dbs.iter().chain(users.iter()).any(|x| x.quoted && x.name.trim_start_matches('"').starts_with(['+', '@', '/']))
        {
            beyond = true;
        }
        if dbs.iter().chain(users.iter()).any(|x| x.name.chars().count() > IDLEN_RULE_ITEM) {
            out.over = true;
            continue;
        }
        let mut rest: Vec<&str> = tok[3..].iter().map(String::as_str).collect();
        let address = if rtype == "local" {
            Address::Local
        } else {
            let a = rest.remove(0);
            if a == "all" {
                Address::All
            } else if a.contains('/') {
                net(a, false).map_or(Address::Other, Address::Net)
            } else if let (Some(_), Some(m)) = (addr(a), rest.first()) {
                // an address and its mask in a column of its own
                match net(&format!("{a}/{m}"), false) {
                    Some(nt) if addr(m).is_some() => {
                        rest.remove(0);
                        Address::Net(nt)
                    }
                    _ => Address::Other,
                }
            } else {
                Address::Other
            }
        };
        if rest.is_empty() {
            out.parse_errors.push(n);
            continue;
        }
        let clientcert = rest[1..]
            .iter()
            .filter_map(|o| o.split_once('='))
            .filter(|(k, _)| *k == "clientcert")
            .map(|(_, v)| v.to_string())
            .next_back()
            .unwrap_or_else(|| "none".to_string());
        out.records.push(Record {
            rule: format!("hba-{n}"),
            rtype,
            dbs,
            users,
            address,
            word: rest[0].to_string(),
            clientcert,
        });
    }
    if !out.parse_errors.is_empty() {
        out.read = "unparsed";
    } else if !out.withheld.is_empty() {
        out.read = "unread";
    } else if beyond && out.read == "complete" {
        out.read = "beyond_reader";
    } else if out.over && out.read == "complete" {
        out.read = "item_over_length";
    }
    out
}

/// The `ssl` setting from the two settings files (`auto` over `conf`, last winning line in each file).
/// Accepts optional `=` and case-insensitive `ssl` with either a single-quoted value or an unquoted ASCII
/// alphanumeric word, with optional `#` comment. Fails closed (`None`) on any marker, uncommented `include*`,
/// command-line `ssl`, or withheld, empty, or malformed value (including trailing non-comment text).
pub(super) fn ssl_on(conf: &Optional, auto: &Optional, command_line: &Optional) -> Option<bool> {
    let (conf_bytes, conf_text) = match conf {
        Optional::Handed(b) => (b.as_slice(), std::str::from_utf8(b).ok()?),
        Optional::NotHanded => return None,
    };
    let auto_pair = match auto {
        Optional::Handed(b) => Some((b.as_slice(), std::str::from_utf8(b).ok()?)),
        Optional::NotHanded => None,
    };
    if super::settings_file_has_marker(conf_bytes)
        || auto_pair.is_some_and(|(b, _)| super::settings_file_has_marker(b))
    {
        return None;
    }
    if let Optional::Handed(b) = command_line
        && b.windows(3).any(|w| w.eq_ignore_ascii_case(b"ssl"))
    {
        return None;
    }
    let includes = |text: &str| {
        text.lines().any(|line| {
            let t = line.trim_start();
            ["include_dir", "include_if_exists", "include"].iter().any(|k| {
                t.len() >= k.len()
                    && t.is_char_boundary(k.len())
                    && t[..k.len()].eq_ignore_ascii_case(k)
                    && t[k.len()..].starts_with([' ', '\t', '=', '\''])
            })
        })
    };
    let auto_text = auto_pair.map(|(_, t)| t);
    if includes(conf_text) || auto_text.is_some_and(includes) {
        return None;
    }
    let last = |text: &str| -> Result<Option<String>, ()> {
        let mut last: Option<String> = None;
        for line in text.lines() {
            let t = line.trim_start();
            if !(t.len() >= 3
                && t.is_char_boundary(3)
                && t[..3].eq_ignore_ascii_case("ssl")
                && !t[3..].starts_with(|c: char| c.is_ascii_alphanumeric() || c == '_' || c == '.'))
            {
                continue;
            }
            let rest = t[3..].trim_start();
            let rest = rest.strip_prefix('=').unwrap_or(rest).trim_start();
            let val = if let Some(after_q) = rest.strip_prefix('\'') {
                let Some(end) = after_q.find('\'') else { return Err(()) };
                let inside = &after_q[..end];
                let tail = after_q[end + 1..].trim_start();
                if (!tail.is_empty() && !tail.starts_with('#')) || inside == super::WITHHELD_VALUE {
                    return Err(());
                }
                inside
            } else {
                let raw = rest.split('#').next().unwrap_or("").trim();
                if raw == super::WITHHELD_VALUE {
                    return Err(());
                }
                raw
            };
            if val.is_empty() || !val.chars().all(|c| c.is_ascii_alphanumeric()) {
                return Err(());
            }
            last = Some(val.to_string());
        }
        Ok(last)
    };
    let auto_val = match auto_text {
        Some(t) => last(t).ok()?,
        None => None,
    };
    let conf_val = last(conf_text).ok()?;
    let w = auto_val.or(conf_val)?.to_ascii_lowercase();
    let on = ["on", "true", "yes", "1"].iter().any(|t| t.starts_with(w.as_str()));
    let off = ["off", "false", "no", "0"].iter().any(|f| f.starts_with(w.as_str()));
    match (on, off) {
        (true, false) => Some(true),
        (false, true) => Some(false),
        _ => None,
    }
}

// ------------------------------------------------------------------------------------------------ the model

/// The facts of the group, each its kind and its values in the kind's declared order, read once a call from the
/// profile's input (no state is kept between calls). Each maker keeps those of its own kind. A declaration that is
/// not one JSON object with no key twice is the plain stop (the folder's `declaration`), for every kind of the group.
pub(super) fn facts(p: &PdInput) -> Result<Vec<(&'static str, Vec<Value>)>, crate::trunk::step::Stop> {
    let decl = declaration(p)?;
    let d: &[(String, Value)] = &decl;
    let snap = snapshot(p);
    let s = snap.as_deref();
    let mut out: Vec<(&'static str, Vec<Value>)> = Vec::new();
    let txt = |t: &str| Value::Str(t.to_string());
    let int = |n: usize| Value::Int(n.to_string());
    let opt_txt = |t: Option<&str>| t.map_or(Value::Null, |t| Value::Str(t.to_string()));
    let opt_bool = |b: Option<bool>| b.map_or(Value::Null, Value::Bool);

    // the declaration's words
    let srv_major = server_major(p);
    let mw = major_word(Some(d), srv_major);
    let major = if MAJORS.contains(&mw) { mw } else { "outside" };
    let major_mismatch = json::get(d, "major").is_some()
        && srv_major.is_some_and(|sm| server_major_word(sm) != mw);
    let loaded = match json::get(d, "loaded_identity") {
        None => "absent",
        Some(Value::Str(t)) => match t.as_str() {
            "same" => "same",
            "different" => "different",
            "unknown" => "unknown",
            _ => "other_text",
        },
        Some(_) => "not_of_type",
    };
    let (w_trusted, net_t) = list_word(d, "trusted_addresses", IDLEN_NET, Some((is_network, "item_not_network")));
    let (w_standby, net_s) = list_word(d, "standby_addresses", IDLEN_NET, Some((is_network, "item_not_network")));
    let (w_forbidden, forb) = list_word(d, "forbidden_methods", IDLEN_FORBIDDEN, Some((is_method, "item_not_method")));
    let (w_repl, repl) = list_word(d, "replication_roles", IDLEN_ROLE, None);
    let (w_sens, sens) = list_word(d, "sensitive_roles", IDLEN_ROLE, None);
    let (w_cert, cert) = list_word(d, "certificate_roles", IDLEN_ROLE, None);
    let (w_shadow, shadow) = list_word(d, "shadow_allowed", IDLEN_SHADOW, None);
    let flows_raw = json::get(d, "intended_flows");
    let flows_listed = match flows_raw {
        None | Some(Value::Null) => "absent",
        Some(Value::Arr(a)) if a.is_empty() => "absent",
        Some(Value::Arr(a)) => {
            if a.iter().all(|x| matches!(x, Value::Obj(_))) { "declared" } else { "entry_not_object" }
        }
        Some(_) => "not_of_type",
    };
    let flows: Vec<(usize, &[(String, Value)])> = match flows_raw {
        Some(Value::Arr(a)) => a
            .iter()
            .enumerate()
            .filter_map(|(i, x)| match x {
                Value::Obj(m) => Some((i, m.as_slice())),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    };
    // the declaration is read here (a declaration not read stopped above)
    let flows_read = "complete";

    // the access file
    let mut file = hba(&p.pg_hba_conf, major, super::handed(&p.sidecar));
    if major_mismatch && file.read == "complete" {
        file.read = "unread";
    }
    let rules = &file.records;

    // the snapshot: the membership list (the profile's one test of its rows), the role names, the file rules' count
    let (mem_word, mem_read) = memberships(s);
    let mem_rows: &[Value] =
        s.and_then(|s| shown(s, "memberships", "pg_auth_members", &["member", "roleid"])).unwrap_or(&[]);
    let (_, role_names) = role_list(s);
    // each read row: its member and the role it grants
    let edges: Vec<(&str, &str)> =
        mem_read.iter().filter_map(|(i, role)| mem_rows.get(*i).and_then(member_of).map(|m| (m, *role))).collect();
    let both_roles = |(m, r): &(&str, &str)| role_names.contains(m) && role_names.contains(r);
    let mem_whole = mem_word == "complete" && edges.iter().all(both_roles);
    let pfr = s.and_then(|s| json::get(s, "pg_hba_file_rules"));
    let count = |v: &Value| -> Option<usize> {
        match v {
            Value::Int(t) if !t.starts_with('-') => t.parse().ok(),
            _ => None,
        }
    };
    let snap_errors: Option<usize> = match pfr {
        Some(Value::Obj(m)) => {
            let v = json::get(m, "error_rows").or_else(|| json::get(m, "error_rows_count"));
            v.and_then(count)
        }
        Some(Value::Arr(a)) => Some(
            a.iter()
                .filter(|r| matches!(r.get("error"), Some(Value::Str(e)) if !e.is_empty()))
                .count(),
        ),
        _ => None,
    };
    let snap_errors_held = if snap_errors.is_some() {
        "held"
    } else if matches!(pfr, None | Some(Value::Null)) {
        "not_sent"
    } else {
        "not_of_type"
    };
    let group_item = rules.iter().any(|r| r.users.iter().any(|i| i.group().is_some()));
    let domain_read = if file.read == "complete"
        && [w_repl, w_sens, w_cert].iter().all(|w| *w == "declared" || *w == "absent")
        && (flows_listed == "declared" || flows_listed == "absent")
        && (!group_item || mem_whole)
    {
        "complete"
    } else {
        "unread"
    };
    let domain_files = if file.read == "complete" && (!group_item || mem_whole) { "complete" } else { "unread" };
    let ssl = ssl_on(&p.postgresql_conf, &p.postgresql_auto_conf, &p.command_line);

    // the role a `+` item names and every role that is a member of it, directly or through other members
    let reach_of = |role: &str| -> Vec<String> {
        let mut got = vec![role.to_string()];
        let mut todo = vec![role.to_string()];
        while let Some(x) = todo.pop() {
            for (m, r) in &edges {
                if *r == x && !got.iter().any(|g| g == m) {
                    got.push(m.to_string());
                    todo.push(m.to_string());
                }
            }
        }
        got
    };
    // a record reaches the user only by its own name: a bare `+` item whose role is the user, no bare `all`, the
    // user's name not written, no other bare `+` item of a role the user is a member of
    let only_self = |r: &Record, u: &str| -> bool {
        let its = &r.users;
        if !its.iter().any(|i| i.group() == Some(u)) || its.iter().any(|i| i.bare("all")) {
            return false;
        }
        if its.iter().any(|i| i.group().is_none() && i.name == u) {
            return false;
        }
        !its.iter().any(|i| matches!(i.group(), Some(g) if g != u && reach_of(g).iter().any(|x| x == u)))
    };

    // the domain
    let mut users: Vec<String> = Vec::new();
    let mut dbs: Vec<String> = Vec::new();
    let mut addrs: Vec<Addr> = Vec::new();
    let add = |t: &mut Vec<String>, v: &str| {
        if !t.iter().any(|x| x == v) {
            t.push(v.to_string());
        }
    };
    for r in rules {
        for it in &r.users {
            if it.quoted {
                add(&mut users, &it.name);
            } else if it.name != "all" && !it.name.starts_with('@') {
                let n = it.name.trim_start_matches('+');
                if !n.is_empty() {
                    add(&mut users, n);
                }
            }
        }
        for it in &r.dbs {
            if it.quoted {
                add(&mut dbs, &it.name);
            } else if !["all", "sameuser", "samerole", "samegroup"].contains(&it.name.as_str())
                && !it.name.starts_with('@')
                && !it.name.is_empty()
            {
                add(&mut dbs, &it.name);
            }
        }
    }
    for x in repl.iter().chain(sens.iter()).chain(cert.iter()) {
        add(&mut users, x);
    }
    let fget = |fl: &[(String, Value)], k: &str| -> Option<Value> { json::get(fl, k).cloned() };
    for (_, fl) in &flows {
        if let Some(Value::Str(u)) = fget(fl, "user") {
            add(&mut users, &u);
        }
        if let Some(Value::Str(db)) = fget(fl, "database") {
            add(&mut dbs, &db);
        }
        if let Some(Value::Str(a)) = fget(fl, "address")
            && let Some(a) = addr(&a)
        {
            addrs.push(a);
        }
    }
    // the names the file and the declaration write, whose forms the part checks read
    let (named_users, named_dbs) = (users.clone(), dbs.clone());
    // the members of each `+` group that the membership list shows and that nothing names
    let groups: Vec<&str> =
        rules.iter().flat_map(|r| r.users.iter().filter_map(Item::group)).filter(|g| !g.is_empty()).collect();
    let members: Vec<String> = groups.iter().flat_map(|g| reach_of(g)).collect();
    for m in &members {
        add(&mut users, m);
    }
    // the stand-ins: one role and one database that no field names and that are in no `+` group, so that an `all`
    // item is tried on a role and a database it decides; every rule's match is constant on such a name, so one of
    // each kind is enough
    let unnamed = |base: &str, taken: &[String]| -> String {
        let mut n = 1usize;
        let mut cand = base.to_string();
        while taken.iter().any(|x| *x == cand) || members.iter().any(|x| *x == cand) {
            n += 1;
            cand = format!("{base} ({n})");
        }
        cand
    };
    let stand_role = unnamed(STAND_IN_ROLE, &users);
    let stand_db = unnamed(STAND_IN_DATABASE, &dbs);
    add(&mut users, &stand_role);
    add(&mut dbs, &stand_db);
    let mut gens: Vec<Net> = Vec::new();
    for r in rules {
        if let Address::Net(nt) = r.address
            && !gens.contains(&nt)
        {
            gens.push(nt);
        }
    }
    for x in net_t.iter().chain(net_s.iter()) {
        if let Some(nt) = net(x, true)
            && !gens.contains(&nt)
        {
            gens.push(nt);
        }
    }
    // the least address of a region that no smaller network of the domain's holds
    let rep = |region: Net| -> Option<u128> {
        let inner: Vec<Net> = gens.iter().copied().filter(|c| *c != region && c.within(region)).collect();
        let mut cand = region.start;
        loop {
            match inner.iter().find(|c| c.holds(Addr { v: region.v, n: cand })) {
                Some(c) => {
                    let next = c.last().checked_add(1)?;
                    if next > region.last() {
                        return None;
                    }
                    cand = next;
                }
                None => return Some(cand),
            }
        }
    };
    let mut chosen: Vec<Addr> = gens.iter().map(|g| Addr { v: g.v, n: g.start }).collect();
    let mut regions = gens.clone();
    regions.push(Net { v: 4, start: 0, len: 0 });
    regions.push(Net { v: 6, start: 0, len: 0 });
    for region in regions {
        if let Some(n) = rep(region) {
            chosen.push(Addr { v: region.v, n });
        }
    }
    chosen.extend(addrs.iter().copied());
    chosen.sort();
    chosen.dedup();
    let dom_addr: Vec<(Addr, String)> = chosen.into_iter().map(|a| (a, addr_text(a))).collect();

    // a record and a connection under one reading of `all` (incl: `all` matches the replication keyword): true,
    // false, or none where it is not read (a bare `+` item with the membership list not whole, an item the grammar
    // gives another form, an address that is no network, a tls connection with the ssl setting not read)
    let and3 = |xs: [Option<bool>; 4]| -> Option<bool> {
        if xs.contains(&Some(false)) {
            Some(false)
        } else if xs.contains(&None) {
            None
        } else {
            Some(true)
        }
    };
    let matches = |r: &Record, t: &str, db: &str, u: &str, a: Option<Addr>, incl: bool| -> Option<bool> {
        let tm = match r.rtype {
            "local" => Some(t == "local"),
            "host" => Some(t != "local"),
            "hostssl" => if t == "local" { Some(false) } else { ssl.map(|on| t == "tls" && on) },
            "hostnossl" => if t == "local" { Some(false) } else { ssl.map(|on| !(t == "tls" && on)) },
            "hostgssenc" => Some(t == "gss"),
            _ => Some(t == "plain" || t == "tls"),
        };
        let dm = if r.dbs.iter().any(|i| {
            (i.quoted && i.name == db)
                || (!i.quoted && !i.name.starts_with('@') && !i.name.starts_with('/') && i.name == db
                    && !["all", "sameuser", "samerole", "samegroup"].contains(&i.name.as_str()))
                || (i.bare("all") && (incl || db != "replication"))
                || (i.bare("sameuser") && db == u)
        }) {
            Some(true)
        } else if r.dbs.iter().any(|i| {
            let other = i.name.starts_with('@') || i.name.starts_with('/');
            !i.quoted && (other || i.name == "samerole" || i.name == "samegroup")
        }) {
            None
        } else {
            Some(false)
        };
        let um = if r.users.iter().any(|i| {
            i.bare("all")
                || (i.quoted && i.name == u)
                || (!i.quoted && !i.name.starts_with(['+', '@', '/']) && i.name == u)
                || matches!(i.group(), Some(g) if !g.is_empty() && reach_of(g).iter().any(|x| x == u))
        }) {
            Some(true)
        } else if (group_item_in(r) && !mem_whole)
            || r.users.iter().any(|i| !i.quoted && (i.name.starts_with('@') || i.name.starts_with('/')))
        {
            None
        } else {
            Some(false)
        };
        let am = match (&r.address, a) {
            (Address::Local, _) | (Address::All, _) => Some(true),
            (Address::Net(nt), Some(a)) => Some(nt.holds(a)),
            (Address::Net(_), None) => Some(false),
            (Address::Other, _) => None,
        };
        let am = if r.rtype == "local" { Some(true) } else { am };
        and3([tm, dm, um, am])
    };
    let accepts = |r: &Record, ok: bool| -> Option<bool> {
        if !SIX.contains(&r.word.as_str()) || !CLIENTCERT.contains(&r.clientcert.as_str()) {
            return None;
        }
        if r.word == "reject" {
            return Some(false);
        }
        if r.word == "cert" || r.clientcert != "none" {
            return Some(ok);
        }
        Some(r.word == "trust" || ok)
    };
    // the first match: Ok(Some(record)), Ok(None) where no record matches, Err(()) where it is not read
    let first = |t: &str, db: &str, u: &str, a: Option<Addr>, incl: bool| -> Result<Option<&Record>, ()> {
        for r in rules {
            match matches(r, t, db, u, a, incl) {
                None => return Err(()),
                Some(true) => return Ok(Some(r)),
                Some(false) => {}
            }
        }
        Ok(None)
    };

    // pd.hba_membership: one fact a row of the shown list, its place and granted role by the profile's one test
    for (i, row) in mem_rows.iter().enumerate() {
        let role = mem_read.iter().find(|(j, _)| *j == i).map(|(_, r)| *r);
        out.push(("pd.hba_membership", vec![int(i), opt_txt(member_of(row)), opt_txt(role)]));
    }
    // pd.hba_document
    out.push((
        "pd.hba_document",
        vec![
            txt("m2"),
            txt(major),
            txt(loaded),
            Value::Null,
            snap_errors.map_or(Value::Null, int),
            txt(file.read),
            txt(snap_errors_held),
            txt(flows_listed),
            txt(domain_read),
            txt(flows_read),
            txt(domain_files),
            txt("unit_not_built"),
            int(file.parse_errors.len()),
        ],
    ));
    // whether the domain holds the replication keyword's database, so that a tuple of it stands
    out.push((
        "pd.hba_repl_domain",
        vec![txt("m2"), txt(if dbs.iter().any(|d| d == "replication") { "named" } else { "empty" })],
    ));
    for n in &file.parse_errors {
        out.push(("pd.hba_parse_error", vec![txt(HBA_FILE), int(*n)]));
    }
    if major != "outside" {
        for o in OBLIGATIONS {
            out.push(("pd.hba_pin_major", vec![txt(o), txt(major)]));
        }
    }
    for x in &net_t {
        out.push(("pd.hba_decl_net", vec![txt("trusted"), txt(x)]));
    }
    for x in &net_s {
        out.push(("pd.hba_decl_net", vec![txt("standby"), txt(x)]));
    }
    for x in &forb {
        out.push(("pd.hba_decl_forbidden", vec![txt(x)]));
    }
    for (l, xs) in [("replication", &repl), ("sensitive", &sens), ("certificate", &cert)] {
        for x in xs.iter() {
            out.push(("pd.hba_decl_role", vec![txt(l), txt(x)]));
        }
    }
    for x in &shadow {
        out.push(("pd.hba_decl_shadow", vec![txt(x)]));
    }

    // the tuples, their first matches, the matches, the reach
    let nets_t: Vec<Net> = net_t.iter().filter_map(|x| net(x, true)).collect();
    let nets_s: Vec<Net> = net_s.iter().filter_map(|x| net(x, true)).collect();
    let mut not_read = false;
    let mut self_reach: Vec<&str> = Vec::new();
    let mut reach: Vec<(String, &'static str, &'static str)> = Vec::new();
    let mut addr_in: Vec<(String, &'static str)> = Vec::new();
    let mut match_facts: Vec<(&'static str, Vec<Value>)> = Vec::new();
    for t in TRANSPORTS {
        for db in &dbs {
            for u in &users {
                for (a, at) in &dom_addr {
                    for ok in [false, true] {
                        let ok_w = txt(if ok { "true" } else { "false" });
                        let fe = first(t, db, u, Some(*a), false);
                        let fi = first(t, db, u, Some(*a), true);
                        let fm = file.read == "complete" && fe.is_ok() && fi.is_ok();
                        let (fe, fi) = if fm { (fe.unwrap_or(None), fi.unwrap_or(None)) } else { (None, None) };
                        if !fm {
                            not_read = true;
                        }
                        let hit = |f: Option<&Record>| hit_word(fm, f.is_some());
                        let acc = |f: Option<&Record>| {
                            if !fm {
                                Value::Null
                            } else {
                                match f {
                                    Some(r) => opt_bool(accepts(r, ok)),
                                    None => Value::Bool(false),
                                }
                            }
                        };
                        let by_self = if fm {
                            Value::Bool(fe.is_some_and(|r| only_self(r, u)) || fi.is_some_and(|r| only_self(r, u)))
                        } else {
                            Value::Null
                        };
                        out.push((
                            "pd.hba_tuple",
                            vec![
                                txt(t),
                                txt(db),
                                txt(u),
                                txt(at),
                                ok_w.clone(),
                                txt(if db == "replication" { "replication" } else { "named" }),
                                hit(fe),
                                opt_txt(fe.map(|r| r.rule.as_str())),
                                acc(fe),
                                hit(fi),
                                opt_txt(fi.map(|r| r.rule.as_str())),
                                acc(fi),
                                txt(w_trusted),
                                txt(w_standby),
                                txt(w_forbidden),
                                txt(w_repl),
                                by_self,
                            ],
                        ));
                        for (l, w, nets) in [("trusted", w_trusted, &nets_t), ("standby", w_standby, &nets_s)] {
                            if w == "declared"
                                && nets.iter().any(|nt| nt.holds(*a))
                                && !addr_in.iter().any(|(x, y)| x == at && *y == l)
                            {
                                addr_in.push((at.clone(), l));
                            }
                        }
                        for (incl, fx) in [(false, fe), (true, fi)] {
                            if let Some(fr) = fx
                                && only_self(fr, u)
                            {
                                for r in rules {
                                    let m = matches(r, t, db, u, Some(*a), incl);
                                    if m == Some(true) && !self_reach.contains(&r.rule.as_str()) {
                                        self_reach.push(&r.rule);
                                    }
                                }
                            }
                        }
                        let mut push_reach = |rule: &str, reading: &'static str, what: &'static str| {
                            if !reach.iter().any(|(r, x, y)| r == rule && *x == reading && *y == what) {
                                reach.push((rule.to_string(), reading, what));
                            }
                        };
                        if let Some(r) = fe {
                            push_reach(&r.rule, "excl", "first");
                        }
                        if let Some(r) = fi {
                            push_reach(&r.rule, "incl", "first");
                        }
                        for r in rules {
                            let ie = matches(r, t, db, u, Some(*a), false);
                            let ii = matches(r, t, db, u, Some(*a), true);
                            if ie != Some(false) || ii != Some(false) {
                                let read = ie.is_some() && ii.is_some();
                                let bs = if read { Value::Bool(only_self(r, u)) } else { Value::Null };
                                match_facts.push((
                                    "pd.hba_match",
                                    vec![
                                        txt(&r.rule),
                                        txt(t),
                                        txt(db),
                                        txt(u),
                                        txt(at),
                                        ok_w.clone(),
                                        opt_bool(ie),
                                        opt_bool(ii),
                                        txt(w_sens),
                                        txt(w_cert),
                                        bs,
                                    ],
                                ));
                            }
                            if ie == Some(true) {
                                push_reach(&r.rule, "excl", "matched");
                            }
                            if ii == Some(true) {
                                push_reach(&r.rule, "incl", "matched");
                            }
                        }
                    }
                }
            }
        }
    }
    out.extend(match_facts);
    for (a, l) in &addr_in {
        out.push(("pd.hba_addr_in", vec![txt(a), txt(l)]));
    }
    for (r, x, y) in &reach {
        out.push(("pd.hba_rule_reach", vec![txt(r), txt(x), txt(y)]));
    }
    let tuples_unread = not_read || file.over;
    for r in rules {
        out.push((
            "pd.hba_rule",
            vec![
                txt(&r.rule),
                txt(r.rtype),
                opt_txt(SIX.iter().find(|m| **m == r.word).copied()),
                opt_txt(CLIENTCERT.iter().find(|c| **c == r.clientcert).copied()),
                txt(w_shadow),
                txt(if tuples_unread { "unread" } else { "complete" }),
                if tuples_unread { Value::Null } else { Value::Bool(self_reach.contains(&r.rule.as_str())) },
            ],
        ));
        let mut seen_db: Vec<&str> = Vec::new();
        for it in &r.dbs {
            if !seen_db.contains(&it.name.as_str()) {
                seen_db.push(&it.name);
                out.push(("pd.hba_rule_db", vec![txt(&r.rule), txt(&it.name)]));
            }
        }
        let mut seen_user: Vec<&str> = Vec::new();
        for it in &r.users {
            if !seen_user.contains(&it.name.as_str()) {
                seen_user.push(&it.name);
                out.push(("pd.hba_rule_user", vec![txt(&r.rule), txt(&it.name)]));
            }
        }
        let af = match r.address {
            Address::Local => "local",
            Address::All => "all",
            Address::Net(_) => "ip_network",
            Address::Other => "other_text",
        };
        let af = if r.rtype == "local" { "local" } else { af };
        out.push((
            "pd.hbap_rule",
            vec![
                txt(&r.rule),
                txt(r.rtype),
                txt(af),
                txt(FOURTEEN.iter().find(|m| **m == r.word).copied().unwrap_or("other_text")),
                txt(CLIENTCERT.iter().find(|c| **c == r.clientcert).copied().unwrap_or("other_text")),
            ],
        ));
        for (field, its) in [("databases", &r.dbs), ("users", &r.users)] {
            for (k, it) in its.iter().enumerate() {
                let form = if it.quoted {
                    "name"
                } else if field == "users" && it.name.trim_start_matches('+').is_empty() || it.name.is_empty() {
                    "empty"
                } else if field == "users" && it.name.starts_with('+') {
                    "group"
                } else if it.name.starts_with('@') {
                    "file_list"
                } else if it.name.starts_with('/') {
                    "regex"
                } else {
                    "name"
                };
                let same = its.iter().filter(|x| x.name == it.name).count();
                out.push((
                    "pd.hbap_entry",
                    vec![
                        txt(&format!("{}:{}:{}", r.rule, field, k)),
                        Value::Bool(it.quoted),
                        Value::Bool(ascii_plain(&it.name)),
                        txt(&r.rule),
                        txt(field),
                        txt(&it.name),
                        txt(form),
                        int(same),
                    ],
                ));
            }
        }
    }

    // the intended connections
    for (i, fl) in &flows {
        let g = |k: &str| fget(fl, k);
        let s_of = |k: &str| match g(k) {
            Some(Value::Str(t)) => Some(t),
            _ => None,
        };
        let transport = s_of("transport").filter(|t| TRANSPORTS.contains(&t.as_str()));
        let address = s_of("address").and_then(|a| addr(&a));
        let field_ok = transport.is_some() && s_of("user").is_some() && s_of("database").is_some() && address.is_some();
        let method = s_of("method").filter(|m| SIX.contains(&m.as_str()));
        let ff = if !field_ok {
            "field_outside"
        } else if method.is_some() {
            "read"
        } else {
            "method_outside"
        };
        let mut fmf = field_ok && file.read == "complete";
        let (mut fe, mut fi) = (None, None);
        if fmf {
            let t = transport.clone().unwrap_or_default();
            let (db, u) = (s_of("database").unwrap_or_default(), s_of("user").unwrap_or_default());
            match (first(&t, &db, &u, address, false), first(&t, &db, &u, address, true)) {
                (Ok(a), Ok(b)) => {
                    fe = a;
                    fi = b;
                }
                _ => fmf = false,
            }
        }
        let user = s_of("user").unwrap_or_default();
        let hit = |f: Option<&Record>| hit_word(fmf, f.is_some());
        out.push((
            "pd.hba_intended",
            vec![
                int(*i),
                opt_txt(method.as_deref()),
                hit(fe),
                opt_txt(fe.map(|r| r.rule.as_str())),
                hit(fi),
                opt_txt(fi.map(|r| r.rule.as_str())),
                if fmf {
                    Value::Bool(fe.is_some_and(|r| only_self(r, &user)) || fi.is_some_and(|r| only_self(r, &user)))
                } else {
                    Value::Null
                },
                txt(ff),
            ],
        ));
        let jw = |k: &str| match g(k) {
            None => "absent",
            Some(Value::Str(_)) => "string",
            Some(_) => "not_string",
        };
        let word_of = |k: &str, closed: &[&str]| -> String {
            match g(k) {
                None => "absent".to_string(),
                Some(Value::Str(t)) if closed.contains(&t.as_str()) => t,
                Some(Value::Str(_)) => "other_text".to_string(),
                Some(_) => "not_string".to_string(),
            }
        };
        let rid = s_of("rule_id");
        out.push((
            "pd.hbap_flow",
            vec![
                txt(&i.to_string()),
                txt(&word_of("transport", &TRANSPORTS)),
                txt(jw("user")),
                txt(jw("database")),
                txt(jw("address")),
                match s_of("address") {
                    Some(a) => txt(if addr(&a).is_some() { "ip_address" } else { "other_text" }),
                    None => Value::Null,
                },
                txt(&word_of("method", &SIX)),
                txt(jw("rule_id")),
                opt_txt(rid.as_deref()),
                rid.as_deref().map_or(Value::Null, |r| Value::Bool(ascii_plain(r))),
            ],
        ));
    }
    for u in &named_users {
        out.push(("pd.hbap_user", vec![txt(u), Value::Bool(ascii_plain(u))]));
    }
    for db in &named_dbs {
        out.push(("pd.hbap_db", vec![txt(db), Value::Bool(ascii_plain(db))]));
    }
    Ok(out)
}

/// A first match's `hit_` word: `matched` or `no_match` where the first match is read; null where it is not.
fn hit_word(read: bool, matched: bool) -> Value {
    if !read {
        Value::Null
    } else {
        Value::Str(if matched { "matched" } else { "no_match" }.to_string())
    }
}

/// A membership row's `member` where it is a text; none otherwise.
fn member_of(r: &Value) -> Option<&str> {
    match r {
        Value::Obj(m) => json::get(m, "member").and_then(Value::as_str),
        _ => None,
    }
}

/// Whether a record's users field holds a bare `+` item.
fn group_item_in(r: &Record) -> bool {
    r.users.iter().any(|i| i.group().is_some())
}

/// A step of the group: a stop where the checked list does not hold the kind with exactly these operands, the driver
/// hands another stage's input, or the declaration is not one JSON object with no key twice (`facts`); otherwise the
/// facts of that kind of this folder's one reading.
fn step(given: &crate::trunk::step::Handed, kind: &str, operands: &[&str]) -> crate::trunk::step::Returned {
    super::known(given.kinds, kind, operands)?;
    let p = super::input(given.input)?;
    Ok(facts(p)?.into_iter().filter(|(k, _)| *k == kind).map(|(k, v)| super::made(k, v)).collect())
}

#[cfg(test)]
pub(super) fn probe_hba(bytes: &[u8], major: &str, sidecar: Option<&[u8]>) -> (&'static str, usize) {
    let h = hba(&Optional::Handed(bytes.to_vec()), major, sidecar);
    (h.read, h.records.len())
}

#[cfg(test)]
mod withheld_line_tests {
    //! The access file's reading of a line the collecting program withheld whole (`withheld_line`): a marker of the
    //! exact form for its own line is no record and no parse error, its number and reason kept, and leaves the file
    //! `unread`; a line that only looks like one, or gives a reason outside the marker contract's closed list, is a
    //! parse error as before; a real parse error beside a marker keeps the file `unparsed`. Each file is read at a
    //! declared major of 16.
    use super::{hba, Hba};
    use crate::trunk::step::Optional;

    fn read(text: &str) -> Hba {
        hba(&Optional::Handed(text.as_bytes().to_vec()), "16", None)
    }

    fn rules(h: &Hba) -> Vec<&str> {
        h.records.iter().map(|r| r.rule.as_str()).collect()
    }

    fn kept(pairs: &[(usize, &str)]) -> Vec<(usize, String)> {
        pairs.iter().map(|(n, r)| (*n, r.to_string())).collect()
    }

    const FIRST: &str = "local   all   all                 trust\n";
    const LAST: &str = "host    all   all   all           scram-sha-256\n";

    #[test]
    fn a_marker_is_a_withheld_line_and_no_parse_error() {
        let h = read(&format!("{FIRST}!collect_pg-withheld line 2 reason HBA-SECRET-LEFT\n{LAST}"));
        assert_eq!(h.read, "unread");
        assert!(h.parse_errors.is_empty());
        assert_eq!(h.withheld, kept(&[(2, "HBA-SECRET-LEFT")]));
        assert_eq!(rules(&h), ["hba-1", "hba-3"]);
        // the same file with the rule as written is read whole
        let plain = read(&format!("{FIRST}host    all   all   samehost      trust\n{LAST}"));
        assert_eq!((plain.read, plain.parse_errors.len(), plain.withheld.len()), ("complete", 0, 0));
    }

    #[test]
    fn the_line_and_the_reason_are_kept() {
        let h = read(&format!(
            "!collect_pg-withheld line 1 reason HBA-OVER-LENGTH\n# a comment\n{FIRST}\
             !collect_pg-withheld line 4 reason HBA-CONTROL-CHARACTER\n\
             !collect_pg-withheld line 5 reason MARKER-COLLISION setting listen_addresses\n{LAST}"
        ));
        assert_eq!(h.read, "unread");
        assert!(h.parse_errors.is_empty());
        assert_eq!(
            h.withheld,
            kept(&[(1, "HBA-OVER-LENGTH"), (4, "HBA-CONTROL-CHARACTER"), (5, "MARKER-COLLISION")])
        );
        assert_eq!(rules(&h), ["hba-3", "hba-6"]);
    }

    #[test]
    fn every_reason_of_the_contract_list_is_a_withheld_line() {
        for code in super::super::WITHHELD_LINE_REASONS {
            let h = read(&format!("{FIRST}!collect_pg-withheld line 2 reason {code}\n{LAST}"));
            assert_eq!((h.read, h.parse_errors.len()), ("unread", 0), "{code}");
            assert_eq!(h.withheld, kept(&[(2, code)]), "{code}");
        }
    }

    #[test]
    fn a_marker_with_a_reason_outside_the_contract_list_is_a_parse_error() {
        // of the marker's form, but not one of the contract's sixteen codes: codes of no list, a code cut short or
        // run on, and two codes of the program's other list, the reasons of a line kept in part
        for code in ["ZZ-9", "HBA-SECRET", "HBA-SECRET-LEFTX", "COMMENT-WITHHELD", "CONF-VALUE-WITHHELD", "HBA"] {
            for m in [
                format!("!collect_pg-withheld line 2 reason {code}"),
                format!("!collect_pg-withheld line 2 reason {code} setting ssl"),
            ] {
                let h = read(&format!("{FIRST}{m}\n{LAST}"));
                assert_eq!(h.read, "unparsed", "{m:?}");
                assert_eq!(h.parse_errors, [2], "{m:?}");
                assert!(h.withheld.is_empty(), "{m:?}");
            }
        }
    }

    #[test]
    fn a_marker_on_a_last_line_ending_in_a_carriage_return_alone_is_a_withheld_line() {
        // the program keeps the last line's own ending, here one `\r` with no line feed after it
        let h = read(&format!("{FIRST}!collect_pg-withheld line 2 reason HBA-SECRET-LEFT\r"));
        assert_eq!((h.read, h.parse_errors.len()), ("unread", 0));
        assert_eq!(h.withheld, kept(&[(2, "HBA-SECRET-LEFT")]));
        assert_eq!(rules(&h), ["hba-1"]);
        // exactly one `\r` is the line's ending: a second one, before a line feed or at the end, is part of the line
        let m = "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT";
        let n = "!collect_pg-withheld line 3 reason HBA-SECRET-LEFT";
        for (text, error, withheld) in [
            (format!("{FIRST}{m}\r\r\n{LAST}"), 2, vec![]),
            (format!("{FIRST}{m}\r\r"), 2, vec![]),
            (format!("{FIRST}{m}\r\n{n}\r\r"), 3, kept(&[(2, "HBA-SECRET-LEFT")])),
        ] {
            let h = read(&text);
            assert_eq!((h.read, h.parse_errors.clone()), ("unparsed", vec![error]), "{text:?}");
            assert_eq!(h.withheld, withheld, "{text:?}");
        }
        // a `\r` that ends a line before the last, with no line feed after it, ends no line: the marker runs on
        let h = read(&format!("{FIRST}!collect_pg-withheld line 2 reason HBA-SECRET-LEFT\r{LAST}"));
        assert_eq!((h.read, h.parse_errors.clone(), h.withheld.len()), ("unparsed", vec![2], 0));
    }

    #[test]
    fn a_malformed_marker_is_still_a_parse_error() {
        let bad = [
            "!collect_pg-withheld line 3 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line 1 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line 02 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line +2 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line two reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line 2 reason hba-secret-left",
            "!collect_pg-withheld line 2 reason H",
            "!collect_pg-withheld line 2 reason -HBA",
            "!collect_pg-withheld line 2 reason HBA_SECRET",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT ",
            " !collect_pg-withheld line 2 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld  line 2 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld\tline 2 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT # note",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT setting",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT setting Listen",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT setting a=b",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT name ssl",
            "!collect_pg-withheld line 2 reason HBA-SECRET-LEFT setting ssl extra",
            "!collect_pg-withheld line 2",
            "!collect_pg-withheld",
            "!collect_pg-withheld-x line 2 reason HBA-SECRET-LEFT",
            "collect_pg-withheld line 2 reason HBA-SECRET-LEFT",
            "!collect_pg-withheld line 2 cause HBA-SECRET-LEFT",
        ];
        for m in bad {
            let h = read(&format!("{FIRST}{m}\n{LAST}"));
            assert_eq!(h.read, "unparsed", "{m:?}");
            assert_eq!(h.parse_errors, [2], "{m:?}");
            assert!(h.withheld.is_empty(), "{m:?}");
            assert_eq!(rules(&h), ["hba-1", "hba-3"], "{m:?}");
        }
        // a setting name of 64 characters is one too long; of 63, the marker's
        let long = format!("!collect_pg-withheld line 2 reason CONF-SECRET-LEFT setting a{}", "b".repeat(63));
        assert_eq!(read(&format!("{FIRST}{long}\n")).parse_errors, [2]);
        let most = format!("!collect_pg-withheld line 2 reason CONF-SECRET-LEFT setting a{}", "b".repeat(62));
        assert_eq!(read(&format!("{FIRST}{most}\n")).withheld, kept(&[(2, "CONF-SECRET-LEFT")]));
    }

    #[test]
    fn a_marker_beside_a_parse_error_keeps_the_parse_error() {
        let h = read(&format!("{FIRST}!collect_pg-withheld line 2 reason HBA-SECRET-LEFT\nlokal all all trust\n{LAST}"));
        assert_eq!(h.read, "unparsed");
        assert_eq!(h.parse_errors, [3]);
        assert_eq!(h.withheld, kept(&[(2, "HBA-SECRET-LEFT")]));
        assert_eq!(rules(&h), ["hba-1", "hba-4"]);
    }

    #[test]
    fn a_marker_never_leaves_the_file_read_more_whole() {
        // beside a line this reading does not follow, the file is not read whole: `unread`, never `beyond_reader`
        let h = read(&format!("include other.conf\n!collect_pg-withheld line 2 reason HBA-POSITIONAL\n{LAST}"));
        assert_eq!((h.read, h.parse_errors.len()), ("unread", 0));
        // a marker on the last line, with no line feed after it, and with a carriage return before the line feed
        assert_eq!(read(&format!("{FIRST}!collect_pg-withheld line 2 reason HBA-SECRET-LEFT")).read, "unread");
        assert_eq!(read("!collect_pg-withheld line 1 reason HBA-SECRET-LEFT\r\n").read, "unread");
    }

    #[test]
    fn backslash_continuation_joins_at_majors_14_and_15() {
        let text = "host appdb app \\
  198.51.100.0/24 scram-sha-256
";
        for major in ["14", "15", "16", "17", "18"] {
            let h = hba(&Optional::Handed(text.as_bytes().to_vec()), major, None);
            assert_eq!(h.read, "complete", "major {major}");
            assert!(h.parse_errors.is_empty(), "major {major}");
            assert_eq!(rules(&h), ["hba-1"], "major {major}");
        }
        let h_out = hba(&Optional::Handed(text.as_bytes().to_vec()), "outside", None);
        assert_eq!(h_out.read, "unparsed");
        assert!(!h_out.parse_errors.is_empty());
    }
}
