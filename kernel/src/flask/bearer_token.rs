//! AUTH-6 aggregates observations of the callable registered at each Flask route.
//! The route reader joins its syntax evidence to a specific registration. The claims
//! evaluator selects the named library footing for the recorded release and floor.

use std::collections::{BTreeMap, BTreeSet};

use super::{Draft, Facts, finish, input, route};
use crate::json::Value;
use crate::trunk::step::{Handed, Returned, Stop, fact_id};

pub const KIND: &str = "flask.bearer_token";

#[derive(Clone)]
pub(super) enum Verdict {
    Neutral,
    Denied(&'static str),
    ConditionalDenied(&'static str, String, i64),
    Reaches,
    Unread(&'static str),
}

#[derive(Clone)]
pub(super) struct Reading {
    pub location: String,
    pub verdict: Verdict,
}

fn normalized(pkg: &str) -> String {
    pkg.to_ascii_lowercase().replace(['_', '.'], "-")
}

pub fn make(given: &Handed) -> Returned {
    super::with_factory_condition(given, read(given), "flask.bearer_assumption")
}

fn read(given: &Handed) -> Returned {
    input(given.input)?;
    let kinds = given.kinds;
    if !kinds
        .files
        .iter()
        .flat_map(|f| &f.kinds)
        .any(|k| k.id == KIND)
    {
        return Ok(Vec::new());
    }
    let x = Facts::from_handed(given)?;
    x.knows(
        "flask.route",
        &[
            "at",
            "listed",
            "view_form",
            "in_scope",
            "pre_view",
            "signals",
            "view_parameters",
            "same_reduced",
            "footing_key",
            "rule_form",
            "footing_exception",
        ],
    )?;
    x.knows(
        "syn.gap",
        &[
            "withholds_kind",
            "withholds_field",
            "extent",
            "construct",
            "withholds_path",
            "path",
            "line",
        ],
    )?;
    x.knows(
        "flask.route_reach",
        &["at", "footing_reach", "footing_exception", "footing_key"],
    )?;
    x.knows("pysyn.pinned_package", &["package", "release"])?;
    let mut views: BTreeMap<_, _> = route::bearer_views(given)?.into_iter().collect();
    let listing_gap = x.of("syn.gap").iter().find(|(_, g)| {
        x.s(g, "withholds_kind") == Some("flask.route")
            && x.s(g, "extent") != Some("fact")
            && x.s(g, "withholds_field").is_none()
            // These are identity-declaration gaps. The bearer reader binds its own
            // decorator stack to this same registered callable.
            && !matches!(x.s(g,"construct"), Some("flask.decorator_not_declared" | "flask.guard_definition_differs"))
    });
    let mut complete = !x.of("flask.route").is_empty() && listing_gap.is_none();
    let closed_release: BTreeSet<_> = x
        .of("flask.route_reach")
        .iter()
        .filter_map(|(_, r)| {
            (r.status == crate::trunk::step::Status::Known
                && x.s(r, "footing_reach") == Some("closes")
                && x.s(r, "footing_key") == Some("as_sent")
                && x.s(r, "footing_exception") == Some("none"))
            .then(|| x.s(r, "at"))
            .flatten()
        })
        .collect();
    let mut release_only_closed = true;
    let mut count = 0_usize;
    let mut bearer = 0_usize;
    let mut failures = 0_usize;
    let mut unread = 0_usize;
    let mut first_unread = None;
    let mut first_failure = None;
    let mut libraries = BTreeSet::new();
    let mut assumptions = BTreeSet::new();
    let supports_assumptions = kinds
        .files
        .iter()
        .flat_map(|f| &f.kinds)
        .any(|kind| kind.id == "flask.bearer_assumption");
    for (_, fact) in x.of("flask.route") {
        complete &= fact.status == crate::trunk::step::Status::Known
            && x.s(fact, "listed") == Some("closed");
        if x.s(fact, "view_form") == Some("release") {
            release_only_closed &= x.s(fact, "in_scope") == Some("no")
                && x.s(fact, "at")
                    .is_some_and(|at| closed_release.contains(at));
            continue;
        }
        let at = x.s(fact, "at").ok_or(Stop)?;
        count += 1;
        let reading = views.remove(at);
        let place = reading
            .as_ref()
            .map(|r| r.location.as_str())
            .unwrap_or("unbound view");
        let verdict = match reading.as_ref().map(|r| &r.verdict) {
            Some(v)
                if x.s(fact, "pre_view") == Some("none")
                    && x.s(fact, "signals") == Some("none")
                    && x.s(fact, "footing_key") == Some("as_sent")
                    && x.s(fact, "same_reduced") == Some("one")
                    && x.s(fact, "view_parameters") == Some("rule_variables")
                    && x.s(fact, "rule_form") == Some("plain")
                    && !(at.starts_with("OPTIONS ")
                        && matches!(v, Verdict::Denied("flask-httpauth")))
                    && x.s(fact, "footing_exception") == Some("none") =>
            {
                v.clone()
            }
            Some(_) => Verdict::Unread("pre-view or registration flow is open"),
            None => Verdict::Unread("registration has no uniquely bound source view"),
        };
        match verdict {
            Verdict::Neutral => continue,
            Verdict::ConditionalDenied(lib, path, line) if supports_assumptions => {
                assumptions.insert((path, line));
                libraries.insert(lib);
                bearer += 1;
            }
            Verdict::ConditionalDenied(_, _, _) => {
                unread += 1;
                first_unread.get_or_insert_with(|| {
                    format!("{at} at {place}: external wrapper behavior is open")
                });
            }
            Verdict::Denied(lib) => {
                libraries.insert(lib);
                bearer += 1;
            }
            Verdict::Reaches
                if fact.status != crate::trunk::step::Status::Known
                    || x.s(fact, "listed") != Some("closed") =>
            {
                unread += 1;
                first_unread
                    .get_or_insert_with(|| format!("{at} at {place}: registration is open"));
            }
            Verdict::Reaches => {
                failures += 1;
                bearer += 1;
                first_failure.get_or_insert_with(|| {
                    format!(
                        "{at} at {place}: registered view reached after an unchecked inbound read"
                    )
                });
            }
            Verdict::Unread(why) => {
                unread += 1;
                first_unread.get_or_insert_with(|| format!("{at} at {place}: {why}"));
            }
        }
    }
    complete &= views.is_empty() && (count > 0 || release_only_closed);
    let package_release = |lib: &str| {
        let values: BTreeSet<_> = x
            .of("pysyn.pinned_package")
            .iter()
            .filter_map(|(_, f)| {
                (f.status == crate::trunk::step::Status::Known
                    && normalized(x.s(f, "package")?) == lib)
                    .then(|| x.s(f, "release"))
                    .flatten()
            })
            .collect();
        (values.len() == 1)
            .then(|| values.iter().next().copied())
            .flatten()
    };
    let flask_release = package_release("flask");
    let supported = |name: &str| {
        matches!(
            (name, package_release(name)),
            ("flask", Some("3.1.2" | "3.1.3"))
                | ("flask-httpauth", Some("3.2.3" | "4.0.0"))
                | ("pyjwt", Some("2.9.0" | "2.13.0" | "2.15.1"))
                | ("itsdangerous", Some("2.2.0"))
        )
    };
    let combined = libraries.iter().copied().collect::<Vec<_>>().join(".");
    let (outcome, lib, finding) = if failures != 0 {
        ("fails", Some("flask"), first_failure)
    } else if !complete {
        {
            let gap = listing_gap.map(|(_, g)| {
                let word = x.s(g, "construct").unwrap_or("unread registration");
                let path = x.s(g, "path").or_else(|| x.s(g, "withholds_path"));
                match (path, x.i(g, "line")) {
                    (Some(p), Some(l)) => format!("{word} at {p}:{l}"),
                    (Some(p), None) => format!("{word} at {p}"),
                    _ => word.to_string(),
                }
            });
            let detail = match (gap, first_unread) {
                (Some(g), Some(r)) => Some(format!("{g}. {r}")),
                (a, b) => a.or(b),
            };
            ("route_form_unread", None, detail)
        }
    } else if unread != 0 || !libraries.iter().all(|name| supported(name)) {
        ("guard_form_outside_subset", None, first_unread)
    } else if bearer == 0 {
        ("no_case", Some("none"), None)
    } else {
        ("holds", Some(&combined[..]), None)
    };
    // These are the release ranges of the reads on which these syntax forms depend.
    // The claims evaluator independently checks the selected record and its floor.
    let release = lib.and_then(|name| {
        if !supported("flask") {
            return None;
        }
        if libraries.len() > 1 && outcome == "holds" {
            flask_release
        } else if supported(name) {
            package_release(name)
        } else {
            None
        }
    });
    let outcome = if matches!(outcome, "holds" | "fails") && release.is_none() {
        "guard_form_outside_subset"
    } else {
        outcome
    };
    let detail = match outcome {
        "route_form_unread" => {
            "The bound route inventory is incomplete. On Enterprise: verify the application registration and route list."
        }
        "guard_form_outside_subset" => {
            "The available evidence leaves the bearer check unresolved. On Enterprise: bind the verifier, its release and callback to the registered view and read its rejection path."
        }
        "no_case" => "Every registered application view was read in the closed non-bearer subset.",
        "fails" => "A bound route reaches its response after an unverified inbound read.",
        _ => "Each bearer route denies an invalid or absent token before the protected response.",
    };
    let text = |s: &str| Value::Str(s.to_string());
    let number = |n: usize| Value::Int(n.to_string());
    let mut values = vec![
        ("doc", text("bearer")),
        ("outcome", text(outcome)),
        ("primary_library", lib.map(text).unwrap_or(Value::Null)),
        ("primary_release", release.map(text).unwrap_or(Value::Null)),
        ("routes_read", number(count)),
        ("bearer_routes_seen", number(bearer)),
        ("failing_routes", number(failures)),
        ("unreadable_routes", number(unread)),
        ("listing_closed", Value::Bool(complete)),
        (
            "first_finding",
            finding
                .map(|mut note| {
                    // A method, path and two file locators can exceed one fact's note limit.
                    note.truncate(note.floor_char_boundary(super::STRING_BOUND.min(note.len())));
                    Value::Str(note)
                })
                .unwrap_or(Value::Null),
        ),
        ("detail", text(detail)),
    ];
    if let Some(kind) = kinds
        .files
        .iter()
        .flat_map(|f| &f.kinds)
        .find(|kind| kind.id == KIND)
    {
        for (field, library) in [
            ("httpauth_release", "flask-httpauth"),
            ("itsdangerous_release", "itsdangerous"),
            ("pyjwt_release", "pyjwt"),
        ] {
            if kind.operands.iter().any(|o| o.name == field) {
                values.push((
                    field,
                    package_release(library).map(text).unwrap_or(Value::Null),
                ));
            }
        }
    }
    let mut drafts = vec![Draft { kind: KIND, values }];
    if outcome == "holds" && !assumptions.is_empty() {
        let on = fact_id(kinds, KIND, &[text("bearer")])?;
        for (path, line) in assumptions {
            drafts.push(Draft {
                kind: "flask.bearer_assumption",
                values: vec![
                    ("shape", text("flask.bearer_wrapper_noninterference")),
                    ("path", Value::Str(path)),
                    ("line", Value::Int(line.to_string())),
                    ("on_kind", text(KIND)),
                    ("on", text(&on)),
                ],
            });
        }
    }
    finish(kinds, drafts)
}
