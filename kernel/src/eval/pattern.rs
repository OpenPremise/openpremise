//! The anchored patterns of kernel/vocab/ROW-SCHEMA.json, matched against a whole string. A pattern is `^`, then
//! pieces, then `$`; a piece is one atom (a literal character, an escaped character such as `\.`, or a bracket class
//! of characters and `a-z` ranges) with an optional `{m,n}` count. Any other form panics when the vocabulary is
//! loaded, so a pattern this reader cannot read is never skipped. `$` ends the string (a trailing newline is not
//! admitted).

enum Atom {
    Char(char),
    Class(Vec<(char, char)>),
}

impl Atom {
    fn admits(&self, c: char) -> bool {
        match self {
            Atom::Char(a) => *a == c,
            Atom::Class(ranges) => ranges.iter().any(|&(lo, hi)| lo <= c && c <= hi),
        }
    }
}

struct Piece {
    atom: Atom,
    min: usize,
    max: usize,
}

pub struct Pattern {
    pieces: Vec<Piece>,
}

fn unreadable(src: &str) -> ! {
    panic!("ROW-SCHEMA.json: the pattern {src} is outside the anchored form this reader reads")
}

fn count(text: &str, src: &str) -> usize {
    match text.parse::<usize>() {
        Ok(n) if !text.is_empty() && text.bytes().all(|b| b.is_ascii_digit()) => n,
        _ => unreadable(src),
    }
}

impl Pattern {
    pub fn compile(src: &str) -> Pattern {
        let body = match src.strip_prefix('^').and_then(|s| s.strip_suffix('$')) {
            Some(b) => b,
            None => unreadable(src),
        };
        let cs: Vec<char> = body.chars().collect();
        let mut pieces = Vec::new();
        let mut i = 0;
        while i < cs.len() {
            let atom = match cs[i] {
                '\\' => match cs.get(i + 1) {
                    Some(&c) if !c.is_ascii_alphanumeric() => {
                        i += 2;
                        Atom::Char(c)
                    }
                    _ => unreadable(src),
                },
                '[' => {
                    i += 1;
                    let mut ranges = Vec::new();
                    loop {
                        let c = match cs.get(i) {
                            Some(&c) => c,
                            None => unreadable(src),
                        };
                        if c == ']' && !ranges.is_empty() {
                            i += 1;
                            break;
                        }
                        if matches!(c, '\\' | '[' | ']' | '^') {
                            unreadable(src);
                        }
                        match (cs.get(i + 1), cs.get(i + 2)) {
                            (Some('-'), Some(&hi)) if hi != ']' => {
                                if hi < c {
                                    unreadable(src);
                                }
                                ranges.push((c, hi));
                                i += 3;
                            }
                            _ => {
                                ranges.push((c, c));
                                i += 1;
                            }
                        }
                    }
                    Atom::Class(ranges)
                }
                '.' | '*' | '+' | '?' | '(' | ')' | '|' | '{' | '}' | ']' | '^' | '$' => unreadable(src),
                c => {
                    i += 1;
                    Atom::Char(c)
                }
            };
            let (min, max) = if cs.get(i) == Some(&'{') {
                let close = match cs[i..].iter().position(|&c| c == '}') {
                    Some(k) => i + k,
                    None => unreadable(src),
                };
                let inner: String = cs[i + 1..close].iter().collect();
                i = close + 1;
                match inner.split_once(',') {
                    Some((lo, hi)) => (count(lo, src), count(hi, src)),
                    None => {
                        let n = count(&inner, src);
                        (n, n)
                    }
                }
            } else {
                (1, 1)
            };
            if max < min {
                unreadable(src);
            }
            pieces.push(Piece { atom, min, max });
        }
        Pattern { pieces }
    }

    /// Whether the whole of `s` matches.
    pub fn matches(&self, s: &str) -> bool {
        let cs: Vec<char> = s.chars().collect();
        self.from(0, &cs, 0)
    }

    /// Whether pieces `p..` match exactly `cs[i..]` (each count tried from its least, so the search backtracks).
    fn from(&self, p: usize, cs: &[char], i: usize) -> bool {
        let piece = match self.pieces.get(p) {
            Some(piece) => piece,
            None => return i == cs.len(),
        };
        let mut n = 0;
        while n < piece.min {
            match cs.get(i + n) {
                Some(&c) if piece.atom.admits(c) => n += 1,
                _ => return false,
            }
        }
        loop {
            if self.from(p + 1, cs, i + n) {
                return true;
            }
            match cs.get(i + n) {
                Some(&c) if n < piece.max && piece.atom.admits(c) => n += 1,
                _ => return false,
            }
        }
    }
}
