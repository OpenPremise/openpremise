//! The table of a fold, made from a profile's order of words, transcribing grammar/OpsFold.lean's `orderTable` and
//! `combine` and the definitions they are made of (`wordTest`, `wordRow`, `rowsFrom`, `tableWords`). Each function is
//! pure and total over its arguments, the no-case word and the order: it reads no file and holds no rule of the load.
//! The load (admit.rs) calls `fold_table` to hold a fold's table to the words file's order, a fold of a part and a fold
//! of an obligation alike. `part_table`, the second form, transcribes grammar/OpsFoldPart.lean's `partTable`.

use super::types::*;

/// wordTest: the one predicate of a word's row: `word` equals the word.
pub fn word_test(w: &str) -> Predicate {
    Predicate { kind: PredicateKind::Literal, field: Field { name: "word".to_string() }, value: w.to_string(), set: Vec::new(), op: None }
}

/// wordRow: a word's row: at its rank, the one test of `word`, a selection whose `reason_ref` is the word.
pub fn word_row(rank: u64, w: &str) -> PrecedenceRow {
    PrecedenceRow { rank, when: vec![word_test(w)], outcome: Outcome::Selection, reason_ref: Some(w.to_string()) }
}

/// rowsFrom: the rows of a list of words from a rank on, one a word, in the list's order.
pub fn rows_from(i: u64, ws: &[String]) -> Vec<PrecedenceRow> {
    match ws.split_first() {
        None => Vec::new(),
        Some((w, rest)) => {
            let mut out = vec![word_row(i, w)];
            out.extend(rows_from(i + 1, rest));
            out
        }
    }
}

/// tableWords: the words of an order that have a row: every word but the no-case word, in the order's order.
pub fn table_words(no_case: &str, order: &[String]) -> Vec<String> {
    order.iter().filter(|w| w.as_str() != no_case).cloned().collect()
}

/// orderTable: the one function that makes a fold's table from an order: one row for each word of the order but the
/// no-case word, in the order's rank, each testing `word` and nothing else.
pub fn order_table(no_case: &str, order: &[String]) -> PrecedenceTable {
    PrecedenceTable { rows: rows_from(0, &table_words(no_case, order)) }
}

/// combine: the first word of the order, the no-case word set aside, that some member carries; none where the members
/// carry no such word.
pub fn combine(no_case: &str, order: &[String], words: &[String]) -> Option<String> {
    table_words(no_case, order).into_iter().find(|w| words.contains(w))
}

/// partTable: the second form, the table of a part's fold: the rows of `orderTable` and one last row, at the next
/// rank, that tests `word` against the no-case word and gives the no-case word.
pub fn part_table(no_case: &str, order: &[String]) -> PrecedenceTable {
    let mut rows = order_table(no_case, order).rows;
    rows.push(word_row(table_words(no_case, order).len() as u64, no_case));
    PrecedenceTable { rows }
}

/// The one table the load holds a fold to, of a part and of an obligation alike: partTable's. Its last row gives the
/// no-case word to a group every member of which carries it, so an obligation every part of which reads the no-case
/// word reads the no-case word, its status known; a group with a member at another word fires that word's row first.
pub fn fold_table(no_case: &str, order: &[String]) -> PrecedenceTable {
    part_table(no_case, order)
}
