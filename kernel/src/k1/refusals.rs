//! The refusal table kernel/vocab/K1-REFUSALS.json, read at build time with include_str! (the crate directory's
//! vocab/K1-REFUSALS.json; nothing is read at run time): the same rows
//! grammar/K1Refusals.lean mirrors (vocab-agree checks the mirror). Every refusal K1 writes takes its class, rule,
//! expected and actual texts, stage and locator from its row, and the file bound from `file_bytes_bound`.
//! A refusal object's key order is the old core's refusal() (assure/checkers/identity/adapters/python_fastapi/pipeline.py:49-57):
//! class, rule, expected, actual, stage, then pointer or path.

use crate::json::{self, Value};

const TABLE: &str = include_str!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/K1-REFUSALS.json"));

struct Row {
    code: String,
    class: String,
    rule: String,
    stage: String,
    expected: String,
    actual: String,
    locator_key: String,
    locator: String,
}

pub struct Table {
    pub bound: usize,
    rows: Vec<Row>,
}

fn text(v: &Value, key: &str) -> String {
    match v.get(key) {
        Some(Value::Str(s)) => s.clone(),
        _ => panic!("K1-REFUSALS.json: a row without its {key}"),
    }
}

impl Table {
    /// The table, its rows checked to carry the emission slots 0, 1, 2, ... in row order.
    pub fn load() -> Table {
        let doc = match json::parse(TABLE.as_bytes()) {
            Ok(v) => v,
            Err(e) => panic!("K1-REFUSALS.json: {}", e.reason()),
        };
        let bound = match doc.get("file_bytes_bound") {
            Some(Value::Int(s)) => s.parse::<usize>().expect("K1-REFUSALS.json: file_bytes_bound"),
            _ => panic!("K1-REFUSALS.json: no file_bytes_bound"),
        };
        let items = match doc.get("rows") {
            Some(Value::Arr(a)) => a,
            _ => panic!("K1-REFUSALS.json: no rows"),
        };
        let mut rows = Vec::with_capacity(items.len());
        for (slot, item) in items.iter().enumerate() {
            match item.get("order") {
                Some(Value::Int(s)) if *s == slot.to_string() => {}
                _ => panic!("K1-REFUSALS.json: a row out of its emission slot"),
            }
            let (locator_key, locator) = match item.get("locator") {
                Some(Value::Arr(l)) if l.len() == 2 => match (&l[0], &l[1]) {
                    (Value::Str(k), Value::Str(t)) if k == "pointer" || k == "path" => (k.clone(), t.clone()),
                    _ => panic!("K1-REFUSALS.json: a bad locator"),
                },
                _ => panic!("K1-REFUSALS.json: a bad locator"),
            };
            let row = Row {
                code: text(item, "code"),
                class: text(item, "class"),
                rule: text(item, "rule"),
                stage: text(item, "stage"),
                expected: text(item, "expected"),
                actual: text(item, "actual"),
                locator_key,
                locator,
            };
            // MEDIUM-5: a row's variants are its " | "-separated parts; `expected` and `actual` must agree in count,
            // so `refusal_variant` reads the same slot from each (the locator splits on " or " and may hold fewer).
            if row.expected.split(" | ").count() != row.actual.split(" | ").count() {
                panic!("K1-REFUSALS.json: row {} has mismatched expected/actual variant counts", row.code);
            }
            rows.push(row);
        }
        Table { bound, rows }
    }

    /// The refusal of row `code`, its templates filled from `vars` ({name} placeholders, one pass, so a value that
    /// itself holds braces is copied as it is).
    pub fn refusal(&self, code: &str, vars: &[(&str, &str)]) -> Value {
        let row = match self.rows.iter().find(|r| r.code == code) {
            Some(r) => r,
            None => panic!("K1-REFUSALS.json: no row {code}"),
        };
        Value::Obj(vec![
            ("class".to_string(), Value::Str(row.class.clone())),
            ("rule".to_string(), Value::Str(row.rule.clone())),
            ("expected".to_string(), Value::Str(fill(&row.expected, vars))),
            ("actual".to_string(), Value::Str(fill(&row.actual, vars))),
            ("stage".to_string(), Value::Str(row.stage.clone())),
            (row.locator_key.clone(), Value::Str(fill(&row.locator, vars))),
        ])
    }

    /// The k-th variant of row `code` (MEDIUM-5), for a row whose texts carry several " | "-separated variants (only
    /// row 12, parser_pin): `expected` and `actual` split on " | " and the locator template on " or ", the k-th part
    /// of each taken (the locator clamped to its last part, so parser_pin's two locators `/parser_pins` |
    /// `/parser_pins/{i}` serve its three variants: slot 0 the first, slots 1 and 2 the second), then filled.
    ///
    /// k1/pins.rs::pin_refusals calls it for the three row-12 variants (plan step 4). A row with one variant and
    /// k = 0 is exactly `refusal`.
    pub fn refusal_variant(&self, code: &str, k: usize, vars: &[(&str, &str)]) -> Value {
        let row = match self.rows.iter().find(|r| r.code == code) {
            Some(r) => r,
            None => panic!("K1-REFUSALS.json: no row {code}"),
        };
        Value::Obj(vec![
            ("class".to_string(), Value::Str(row.class.clone())),
            ("rule".to_string(), Value::Str(row.rule.clone())),
            ("expected".to_string(), Value::Str(fill(variant(&row.expected, " | ", k), vars))),
            ("actual".to_string(), Value::Str(fill(variant(&row.actual, " | ", k), vars))),
            ("stage".to_string(), Value::Str(row.stage.clone())),
            (row.locator_key.clone(), Value::Str(fill(variant(&row.locator, " or ", k), vars))),
        ])
    }
}

/// The k-th `sep`-separated part of `text`, clamped to the last part when k is past the end.
fn variant<'a>(text: &'a str, sep: &str, k: usize) -> &'a str {
    let parts: Vec<&str> = text.split(sep).collect();
    parts[k.min(parts.len() - 1)]
}

fn fill(template: &str, vars: &[(&str, &str)]) -> String {
    let mut out = String::with_capacity(template.len());
    let mut rest = template;
    while let Some(open) = rest.find('{') {
        out.push_str(&rest[..open]);
        let after = &rest[open + 1..];
        match after.find('}') {
            Some(close) => {
                let name = &after[..close];
                match vars.iter().find(|(k, _)| *k == name) {
                    Some((_, v)) => out.push_str(v),
                    None => {
                        out.push('{');
                        out.push_str(name);
                        out.push('}');
                    }
                }
                rest = &after[close + 1..];
            }
            None => {
                out.push_str(&rest[open..]);
                rest = "";
            }
        }
    }
    out.push_str(rest);
    out
}
