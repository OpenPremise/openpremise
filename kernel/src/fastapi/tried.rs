//! The values the cited rows' modules were run with, and the words that hold a checked application to them (the
//! profile's operand table, "The tried values"). A run foots the values it was run at; the read premise
//! P-LIB-FASTAPI-GUARD-VALUES-ALIKE-0-162-0 foots, for fastapi 0.162.0 with starlette 1.10.0, that every status from
//! 400 to 499 and every detail text, every registering attribute, every path of the form and every count of guards
//! is treated alike, so a maker writes `tried` for every such value; the application's name is no framework
//! behaviour and reads `tried` with no premise. A maker writes `untried` only where a value is outside what that
//! premise covers (a status outside 400 to 499, a header no row read), and `unread` where no fact tells it; the
//! route's `tried_values` reads `inside` only where every one is told and none is untried. The lists are closed and
//! in code: none is taken from an input. Two differences have no values and no word here: how many registrations an
//! application has, and in what order.

/// The statuses the read premise covers: any from 400 to 499, raised by a guard and answered by the framework's
/// handler of the error; any detail text alike.
const STATUSES: std::ops::RangeInclusive<i64> = 400..=499;
/// The header names the guard-form row's guards read.
const HEADERS: [&str; 2] = ["x-key", "x-role"];
/// The registering attributes the read premise covers (its clause 2): the eight of one method and api_route.
const GUARDED: [&str; 9] = ["get", "post", "put", "patch", "delete", "head", "options", "trace", "api_route"];

/// The word of an application's name: any name the declaration's module binds reads tried, with no premise (a name
/// is no framework behaviour); unread where no fact tells it.
pub(super) fn name(name: Option<&str>) -> &'static str {
    match name {
        None => "unread",
        Some(_) => "tried",
    }
}

/// The word of the errors a body of list G raises: each a status and a detail text, the text none where no fact
/// tells it. Any detail text is alike (the read premise's clause 1); a status outside 400 to 499 is untried.
pub(super) fn errors(seen: &[(i64, Option<String>)]) -> &'static str {
    let outside = |e: &(i64, Option<String>)| !STATUSES.contains(&e.0);
    if seen.is_empty() {
        "none"
    } else if seen.iter().any(outside) {
        "untried"
    } else if seen.iter().any(|e| e.1.is_none()) {
        "unread"
    } else {
        "tried"
    }
}

/// The word of the header names a body of list G reads.
pub(super) fn headers(seen: &[String]) -> &'static str {
    if seen.is_empty() {
        "none"
    } else if seen.iter().all(|k| HEADERS.contains(&k.as_str())) {
        "tried"
    } else {
        "untried"
    }
}

/// The word of a path's text that is of the rows' path form: every such path, whatever the count of its segments
/// (the read premise's clause 3).
pub(super) fn path(_text: &str) -> &'static str {
    "tried"
}

/// The word of a registration's method: every attribute the read premise's clause 2 covers, with parameters or
/// with none; unread for another attribute or where the parameters are not told.
pub(super) fn method(attribute: &str, parameter_form: &str) -> &'static str {
    if !GUARDED.contains(&attribute) || parameter_form == "unread" { "unread" } else { "tried" }
}

/// The word of a handler's count of parameters: any count (the read premise's clause 4).
pub(super) fn count(parameters: Option<i64>) -> &'static str {
    match parameters {
        None => "unread",
        Some(_) => "tried",
    }
}

/// The word of a handler's guards, from the two words of each of its default dependencies; `handler` false where
/// the handler is not read.
pub(super) fn guards(told: &[&str], handler: bool) -> &'static str {
    if !handler {
        "unread"
    } else if told.is_empty() {
        "none"
    } else if told.contains(&"untried") {
        "untried"
    } else if told.contains(&"unread") {
        "unread"
    } else {
        "tried"
    }
}

/// The route's one word over the five: the application's name, the path, the method, the count and the guards.
pub(super) fn whole(told: &[&str; 5]) -> &'static str {
    if told.contains(&"untried") {
        "outside"
    } else if told.contains(&"unread") {
        "unread"
    } else {
        "inside"
    }
}
