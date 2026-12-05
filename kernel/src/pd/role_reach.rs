//! Role reaches role: the one computation of which roles a role reaches through the snapshot's memberships. It is
//! no maker: it makes no fact and is no step; a maker calls it, and what it returns reaches the facts only through
//! the operands of the maker that calls it.
//!
//! It reads the snapshot's membership list where it is SHOWN (`memberships`, the view `pg_auth_members`, mod.rs
//! `shown`) and each row as an edge from its `member` to its `roleid`, as the snapshot gives them, whatever the
//! row's options. The rows are read as a set of (member, role) pairs: a row whose pair an earlier row of the list
//! already gave (one membership the server stores on two rows, one for each grantor) is passed over, and adds
//! nothing and refuses nothing. The list's word is the first that applies of `unread` (the list is not shown),
//! `row_unreadable` (a row that is no object, or whose `member` or `roleid` is absent or no text), `end_no_role` (an
//! end that names no role of the role list), `dbo_end` (an end that is pg_database_owner), `cycle` (a role that
//! reaches itself by one or more rows), `over_bound` (more than `MAX_ROWS` pairs, or more than `MAX_ROLES` roles in
//! the role list); `complete` otherwise.
//!
//! Where the word is `complete`, it returns the pairs as (member, role) in the order of their first rows and the
//! reflexive and transitive closure of those edges over the role list: for each ordered pair of roles of the list
//! where the second is the first itself or is reached from it by one or more rows, the pair and its fewest steps (0
//! for a role with itself, else the fewest rows of a chain), and no other pair. Where the word is any other, it
//! returns no row and no pair.

use std::collections::{BTreeMap, BTreeSet, VecDeque};

use crate::json::Value;

/// The role a name can be the owner of every database by: it has no explicit membership.
const DBO: &str = "pg_database_owner";

/// The most (member, role) pairs of the membership list read whole.
pub const MAX_ROWS: usize = 4096;

/// The most roles of the role list read whole.
pub const MAX_ROLES: usize = 500;

/// The list's word, its rows and its closure.
pub struct Reach<'a> {
    /// The list's word.
    pub word: &'static str,
    /// The pairs as (member, role), in the order of their first rows; none unless the word is `complete`.
    pub rows: Vec<(&'a str, &'a str)>,
    /// Each pair (member, role) the member reaches, with its fewest steps; none unless the word is `complete`.
    closure: BTreeMap<(&'a str, &'a str), usize>,
}

impl<'a> Reach<'a> {
    /// The word alone, with no row and no pair.
    fn not_whole(word: &'static str) -> Self {
        Reach { word, rows: Vec::new(), closure: BTreeMap::new() }
    }

    /// The fewest steps by which `member` reaches `role`; none where it does not, or the word is not `complete`.
    pub fn steps(&self, member: &str, role: &str) -> Option<usize> {
        self.closure.get(&(member, role)).copied()
    }
}

/// The membership list's word and, where it is `complete`, its rows and their closure over `names`, the
/// snapshot's role list.
pub fn read<'a>(snap: &'a [(String, Value)], names: &[&'a str]) -> Reach<'a> {
    let rows = match super::shown(snap, "memberships", "pg_auth_members", &["member", "roleid"]) {
        Some(r) => r,
        None => return Reach::not_whole("unread"),
    };
    let mut pairs: Vec<(&str, &str)> = Vec::new();
    for row in rows {
        let m = row.get("member").and_then(Value::as_str);
        let r = row.get("roleid").and_then(Value::as_str);
        match (m, r) {
            (Some(m), Some(r)) => pairs.push((m, r)),
            _ => return Reach::not_whole("row_unreadable"),
        }
    }
    let roles: BTreeSet<&str> = names.iter().copied().collect();
    if pairs.iter().any(|(m, r)| !roles.contains(m) || !roles.contains(r)) {
        return Reach::not_whole("end_no_role");
    }
    if pairs.iter().any(|(m, r)| *m == DBO || *r == DBO) {
        return Reach::not_whole("dbo_end");
    }
    let mut once: BTreeSet<(&str, &str)> = BTreeSet::new();
    pairs.retain(|p| once.insert(*p));
    let mut out: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
    for (m, r) in &pairs {
        out.entry(*m).or_default().push(*r);
    }
    if cyclic(&roles, &out) {
        return Reach::not_whole("cycle");
    }
    if pairs.len() > MAX_ROWS || names.len() > MAX_ROLES {
        return Reach::not_whole("over_bound");
    }
    let mut closure: BTreeMap<(&str, &str), usize> = BTreeMap::new();
    for from in names {
        let mut seen: BTreeMap<&str, usize> = BTreeMap::new();
        let mut todo: VecDeque<&str> = VecDeque::new();
        seen.insert(*from, 0);
        todo.push_back(*from);
        while let Some(cur) = todo.pop_front() {
            let next = seen[cur] + 1;
            for r in out.get(cur).map(Vec::as_slice).unwrap_or(&[]) {
                if !seen.contains_key(r) {
                    seen.insert(*r, next);
                    todo.push_back(*r);
                }
            }
        }
        for (to, steps) in seen {
            closure.insert((*from, to), steps);
        }
    }
    Reach { word: "complete", rows: pairs, closure }
}

/// Whether some role reaches itself by one or more edges: a role is taken off only once no edge into it stands from
/// a role not yet taken off, and a role left at the end lies on a cycle (a row from a role to itself included).
fn cyclic(roles: &BTreeSet<&str>, out: &BTreeMap<&str, Vec<&str>>) -> bool {
    let mut into: BTreeMap<&str, usize> = roles.iter().map(|r| (*r, 0)).collect();
    for rs in out.values() {
        for r in rs {
            *into.entry(*r).or_default() += 1;
        }
    }
    let mut free: Vec<&str> = into.iter().filter(|(_, n)| **n == 0).map(|(r, _)| *r).collect();
    let mut off = 0;
    while let Some(cur) = free.pop() {
        off += 1;
        for r in out.get(cur).map(Vec::as_slice).unwrap_or(&[]) {
            if let Some(n) = into.get_mut(r) {
                *n -= 1;
                if *n == 0 {
                    free.push(*r);
                }
            }
        }
    }
    off != into.len()
}
