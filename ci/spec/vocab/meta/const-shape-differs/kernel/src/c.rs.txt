//! A synthetic file for the constants meta cases.

/// The words.
const WORDS: [&str; 3] = ["alpha", "beta", "gamma"];

/// One text.
const ONE: &str = "delta"; // a comment after it

/* a block comment that names WORDS: [&str; 9] */
pub(crate) const PAIRS: [(&str, &str, &str); 3] = [
    ("1", "alpha", "beta"),
    ("1", "alpha", "gamma"),
    ("2", "alpha", "beta"),
];

fn uses() -> usize {
    let s = "a // text, not a comment";
    assert!(WORDS.len() == 3);
    s.len() + PAIRS.len() + ONE.len()
}
