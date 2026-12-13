//! Streaming facts-file entry point. Compile next to an unmodified kernel source copy.
#![allow(dead_code)]
#![forbid(unsafe_code)]

mod base64;
mod check;
mod collected;
mod pqc_collect;
#[cfg(test)]
mod collected_tests;
mod entries {
    pub mod eval;
}
mod claims;
mod declaration;
mod declaration_entry;
mod django;
mod eval;
mod express;
mod nextjs;
mod facts_lines;
#[cfg(test)]
mod facts_entry_tests;
mod fastapi;
mod flask;
pub mod guard_dominance;
mod ho;
mod json;
mod jsread;
mod k1;
mod k2;
mod k3;
mod lists;
mod my;
mod pd;
mod po;
mod pysyn;
mod reading_grades;
mod requirements_parse;
mod rfa_ctl;
mod sentences;
mod sequence;
mod sha256;
mod stdhttp;
mod admission_source;
mod trunk;

use std::ffi::OsString;
use std::io::{self, BufRead, Write};
use std::os::unix::ffi::OsStringExt;

/// Each request is four NUL-terminated strings. An empty stream ends the session.
/// Stop on the first refusal. A new check resets admission and rereads all pins.
fn serve(mut input: impl BufRead, mut output: impl Write) -> io::Result<()> {
    while !input.fill_buf()?.is_empty() {
        let mut args = Vec::with_capacity(8);
        for flag in ["--profile", "--pinned", "--facts-file", "--out"] {
            let mut value = Vec::new();
            input.read_until(0, &mut value)?;
            if value.pop() != Some(0) || value.is_empty() || value.len() > 4096 {
                return Err(io::Error::other("invalid batch argument"));
            }
            args.push(OsString::from(flag));
            args.push(OsString::from_vec(value));
        }
        match check::run(args.into_iter()) {
            Ok((ending, stopped)) if ending.exit() == 0 && stopped.is_empty() => {
                output.write_all(b"OK\n")?;
                output.flush()?;
            }
            _ => return Err(io::Error::other("kernel refused an observation")),
        }
    }
    Ok(())
}

fn main() -> io::Result<()> {
    use std::os::unix::net::UnixListener;
    let worker = || std::thread::Builder::new().stack_size(256 << 20);
    let join = |h: std::thread::JoinHandle<io::Result<()>>| {
        h.join().map_err(|_| io::Error::other("kernel worker failed"))?
    };
    let Some(arg) = std::env::args().nth(1) else {
        return join(worker().spawn(|| serve(io::stdin().lock(), io::stdout().lock()))?);
    };
    let channels = arg.parse::<usize>().ok().filter(|n| (1..=4).contains(n))
        .ok_or_else(|| io::Error::other("expected one to four channels"))?;
    // The private working directory belongs to this one invocation. Each
    // client keeps its own stream, kernel thread and output directories.
    let listener = UnixListener::bind("batch.sock")?;
    println!("READY");
    io::stdout().flush()?;
    let mut threads = Vec::new();
    for _ in 0..channels {
        let (socket, _) = listener.accept()?;
        threads.push(worker().spawn(move || {
            let reader = io::BufReader::new(socket.try_clone()?);
            serve(reader, socket)
        })?);
    }
    drop(listener);
    for handle in threads {
        join(handle)?;
    }
    Ok(())
}

fn setup(cmd: &str, doc: &str, reason: &str) -> k1::Fail {
    match cmd {
        "k1" => k1::Fail::setup(doc, reason),
        _ => k1::Fail(format!("{cmd}: {doc}: {reason}")),
    }
}
