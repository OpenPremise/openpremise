//! A closed statement grammar for route-registration modules. Strings and comments are lexical
//! atoms. Delimiters are checked before any call is interpreted. Outside this grammar the whole
//! module is unread. No JavaScript, application configuration, or regular expression is executed.
use crate::jsread::text::line_terminator_len;

pub type Expr<'s> = Vec<&'s str>;

pub fn identifier(s: &str) -> bool {
    let mut bytes = s.bytes();
    let letter = |c: u8| c.is_ascii_alphabetic() || c == b'_' || c == b'$';
    bytes.next().is_some_and(letter)
        && bytes.all(|c| letter(c) || c.is_ascii_digit())
        && !matches!(
            s,
            "this"
                | "super"
                | "return"
                | "class"
                | "function"
                | "var"
                | "const"
                | "import"
                | "export"
                | "new"
                | "let"
                | "if"
                | "while"
                | "await"
                | "for"
                | "default"
                | "null"
                | "true"
                | "false"
                | "throw"
                | "try"
                | "catch"
                | "case"
                | "switch"
                | "else"
                | "delete"
                | "break"
                | "continue"
                | "do"
                | "extends"
                | "in"
                | "instanceof"
                | "typeof"
                | "void"
                | "with"
                | "yield"
                | "enum"
                | "implements"
                | "interface"
                | "package"
                | "private"
                | "protected"
                | "public"
                | "static"
                | "finally"
                | "debugger"
                | "arguments"
                | "eval"
        )
}

pub fn literal(t: &str) -> Option<&str> {
    let first = *t.as_bytes().first()?;
    (matches!(first, b'\'' | b'"') && t.len() >= 2 && t.as_bytes().last() == Some(&first))
        .then(|| &t[1..t.len() - 1])
}

pub fn statements(source: &str) -> Option<Vec<(usize, Expr<'_>)>> {
    // Checked by the same pinned UTF-8 text reader used for the TypeScript snapshot.
    if source.len() > 262_144 || !crate::jsread::text::well_formed(source.as_bytes()) {
        return None;
    }
    let b = source.as_bytes();
    let mut i = 0;
    let mut tokens = Vec::new();
    let mut newline = false;
    let mut source_line = 1;
    while i < b.len() {
        let start = i;
        let term = line_terminator_len(&b[i..]);
        if term != 0 {
            newline = true;
            source_line += 1;
            i += term;
            continue;
        }
        let c = b[i];
        i += 1;
        if matches!(c, b' ' | b'\t') {
            continue;
        }
        if c == b'/' && b.get(i) == Some(&b'/') {
            while i < b.len() && line_terminator_len(&b[i..]) == 0 {
                if !b[i].is_ascii() {
                    return None;
                }
                i += 1;
            }
            continue;
        }
        if c == b'/' && b.get(i) == Some(&b'*') {
            i += 1;
            while b.get(i..i + 2) != Some(b"*/") {
                let term = line_terminator_len(&b[i..]);
                if term != 0 {
                    newline = true;
                    source_line += 1;
                    i += term;
                } else if b.get(i)?.is_ascii() {
                    i += 1;
                } else {
                    return None;
                }
            }
            i += 2;
            continue;
        }
        if matches!(c, b'\'' | b'"') {
            while *b.get(i)? != c {
                if !matches!(b[i], 32..=126) || b[i] == b'\\' {
                    return None;
                }
                i += 1;
            }
            i += 1;
        } else if c.is_ascii_alphanumeric() || matches!(c, b'_' | b'$') {
            while b
                .get(i)
                .is_some_and(|v| v.is_ascii_alphanumeric() || matches!(v, b'_' | b'$'))
            {
                i += 1;
            }
        } else if c == b'=' && b.get(i) == Some(&b'>') {
            i += 1;
        } else if !b"{}[](),;.!:=".contains(&c) {
            return None;
        }
        let token = source.get(start..i)?;
        if newline
            && (token == "=>"
                || tokens.last().is_some_and(|(t, _, _)| {
                    matches!(*t, "throw" | "return") || (*t == "async" && token == "(")
                }))
        {
            return None;
        }
        tokens.push((token, newline, source_line));
        if tokens.len() > 32_768 {
            return None;
        }
        newline = false;
    }
    let mut out = Vec::new();
    let mut current = Vec::new();
    let mut stack = Vec::new();
    let mut first_line = 1;
    for (t, line, source_line) in tokens {
        let head = identifier(t) || matches!(t, "const" | "function" | "import" | "export");
        if stack.is_empty() && line && head && !current.is_empty() && current.last() != Some(&"=>")
        {
            out.push((first_line, std::mem::take(&mut current)));
        }
        if stack.is_empty() && t == ";" {
            if !current.is_empty() {
                out.push((first_line, std::mem::take(&mut current)));
            }
            continue;
        }
        match t {
            "(" => stack.push(")"),
            "[" => stack.push("]"),
            "{" => stack.push("}"),
            ")" | "]" | "}" if stack.pop() != Some(t) => return None,
            _ => {}
        }
        if stack.len() > 64 {
            return None;
        }
        if current.is_empty() {
            first_line = source_line;
        }
        current.push(t);
    }
    if !stack.is_empty() {
        return None;
    }
    if !current.is_empty() {
        out.push((first_line, current));
    }
    Some(out)
}

/// Separate arguments at their own depth. An empty operand is outside this slice.
pub fn arguments<'t, 's>(body: &'t [&'s str]) -> Option<Vec<&'t [&'s str]>> {
    let mut args = Vec::new();
    let mut depth = 0usize;
    let mut start = 0;
    for (i, t) in body.iter().enumerate() {
        match *t {
            "(" | "[" | "{" => depth += 1,
            ")" | "]" | "}" => depth = depth.checked_sub(1)?,
            "," if depth == 0 => {
                if i == start {
                    return None;
                }
                args.push(&body[start..i]);
                start = i + 1;
            }
            _ => {}
        }
    }
    if depth != 0 || start == body.len() {
        return None;
    }
    args.push(&body[start..]);
    Some(args)
}
