"""REBUILD-001 P0-3 / RUST-KERNEL-001: build the Rust kernel for the comparator job, from the pinned gate copy, with
the checkout as data. Run as a package from the gate root:

    python3.14 -E -s -B -m oracle.build_kernel --pin /etc/rebuild-gate/ORACLE-PIN.json --tree CHECKOUT
        --cache-root /var/cache/rebuild/kernel [--env-out "$GITHUB_ENV"]

The pin's `kernel` section:
  rust_channel    the exact toolchain version; the tree's rust-toolchain.toml must name exactly this channel and nothing
                  else (a `path` toolchain or any other key is refused: rustup would run whatever it names)
  toolchain_dir   a host toolchain directory (bin/cargo, bin/rustc are the real binaries, not the rustup proxy)
  vendor_sha256   sha256 over the sorted "<sha256>  <path>" lines of every file under the tree's vendor/; a vendor
                  change is a pin change, never a commit alone
  build_allow     ["name@version", ...]: the only crates, vendored or workspace members, that may have a build script
                  (build.rs or package.build) or be a proc-macro; any other is refused before cargo runs
  build_scratch   where build directories are made (default /var/tmp/rebuild-kernel)

Before any build, the tree is refused for: a .cargo/config(.toml) anywhere in it (cargo would read build.rustc-wrapper,
runners, linkers from it), [patch] or [replace] in any manifest, a path dependency that leaves the tree or points into
vendor/, a Cargo.lock package with a source that is not vendored at that exact version, a vendor/ whose sha is not
the pin's, or a member's .rs source that breaks the include rule below (compile-time reads stay inside the crate and
under the cache key).

The include rule (check_sources) reads every .rs file of every workspace member and path dependency as bytes, line by
line (split on the line feed byte; a blank is a space or a tab). A line whose first non-blank bytes are `//` and which
holds neither a `"` byte nor the two bytes `*/` is skipped as a comment line: nothing on it can reach the compiler. A
`//`-first line that holds either is read as code like every other line, because it can close a string literal or a
block comment opened on an earlier line and carry code after it. Each refusal reads `<file>:<line>: <rule>: <what was
found>`, the file relative to the tree. First, on the whole file, before any of its lines is read:
  white-space     a file that holds any Rust white-space character other than the space, the tab and the line feed
                  (U+000B, U+000C, U+000D, U+0085, U+200E, U+200F, U+2028, U+2029: the bytes 0x0B, 0x0C, 0x0D and the
                  UTF-8 forms of the other five) is refused, wherever the character sits, a string and a comment
                  included: the rule fails closed. The refusal names the character by its code point, on the line
                  counted by the line feeds before it. A file with CRLF line ends is refused (each carriage return is
                  such a character). A file that is not UTF-8 is refused by the same rule. This rule is why every other
                  rule may take a blank to be a space or a tab: Rust allows white space between a macro's name and its
                  `!`, and between `#` and `[`, and no other white space reaches them.
Then, on every line read:
  include-form    every word include, include_str or include_bytes (a word: no letter, digit or underscore just before
                  or after it; a leading r# is still the word) begins one of exactly two shapes, on one line, with no
                  other byte between the parts: NAME!("LIT"), LIT taken from the source file's directory and not
                  starting with /, or NAME!(concat!(env!("CARGO_MANIFEST_DIR"), "LIT")), LIT starting with / and taken
                  from the member directory (the nearest enclosing directory in the member list). LIT holds no
                  backslash and no `..` part, and names a regular file (lstat, never followed) inside that member
                  directory that files_under lists for it, so the file is in the build's copy and under the cache key;
                  for include itself, the form that brings in code, the name also ends .rs, so this rule has read that
                  file. An absolute LIT in the first shape, or a `..` part in either, reads "a compile-time include of a
                  path outside the crate". Any other occurrence is refused when the word is followed, after blanks, by
                  `!`, by the word `as` (a renaming import from the name), or by the line's end, `//` or `/*` (what
                  follows it is on a later line or past a comment, where this rule does not read it); every other
                  occurrence is admitted and counted as bare. The rule does not ask whether the word stands in a
                  string, a comment or code: followed by anything else, in none of them can it call or rename a macro.
                  concat, env and option_env followed by blanks and `!` are refused outside
                  the second shape, and so is each of these words followed, after blanks, by the line's end, `//` or
                  `/*`: its `!` would be on a later line or past a comment, where this rule does not read it.
  include-shadow  a renaming import that gives a macro one of the names include, include_str, include_bytes, concat,
                  env: the word `as` followed by one of them. An `as` followed on its line by nothing but blanks or a
                  comment is refused too: the name would be on a later line, and the rule fails closed. (A macro
                  definition, of any name, is the macro-list rule's.)
  macro-list      the closed macro list: the word macro_rules (a word as above; a leading r# is still the word) is
                  refused wherever it stands on a line this rule reads, a string and a comment that is not
                  comment-first included (the rule fails closed), unless it begins a definition whose bytes equal a
                  pin. The definition's text is the file's bytes from the word macro_rules of `macro_rules! NAME` to
                  the bracket that closes the macro's outer bracket, inclusive, and its pin is the sha256 of that text;
                  a pin is (the file's path in the repository, the macro's name, that sha256), the list MACRO_PINS
                  below, the same list as the closure gate's TYPE_MACROS. A definition is admitted only where all
                  three agree, and only when its text holds no metavariable (`$` and a name) followed, after blanks, by
                  `!`: such a macro would write the `!` after a name it is handed. Where the text's end cannot be read
                  with certainty the word is refused: a leading r#,
                  no `!`, name and opening bracket after the word on its line, or the file ending before the outer
                  bracket closes. Every bracket byte up to that end is counted, one inside a string or a comment too,
                  so a count that differs from the compiler's can only refuse: the text is admitted only when its
                  bytes are the pinned bytes. The lines inside an admitted definition are still read by every other
                  rule.
  path-attribute  an attribute that can move a module to another file: one naming `path` anywhere inside it (#[path],
                  cfg_attr(.., path = ..)). An attribute starts at `#`, blanks, an optional `!`, blanks, `[`, and runs
                  to its matching `]`, on later lines if need be. Where its end cannot be read with certainty it is
                  refused: a string inside it that holds a bracket, a quote form this rule does not read (a prefixed or
                  raw string, a character literal, a `#` inside it), a comment inside it, or the file ending first. A
                  `#` followed on its line by nothing but blanks, an optional `!` and then a comment or the line's end
                  is refused too (its bracket is not read).
  asm             asm, global_asm and naked_asm wherever they occur as a word, with or without `!` after them (an
                  assembler directive can name a file): a renaming import (`use core::arch::global_asm as g;`, then
                  `g!(..)`) or a member macro given the name as its argument, which writes the `!` itself, puts the
                  `!` somewhere else, so a test of what follows the word is not enough.
The rule is lexical. Not established: that no member source makes the compiler read a file from outside its member.
Work that would establish it: the comparison with the compiler's own list of the files it read on this build. The
compiler's file list does not name a file an assembler directive reads. This rule's refusal of the three assembler
words is the only gate on that read. This rule does not read vendored source. Not established: that no macro a
vendored crate defines makes the compiler read a file from outside the member that calls it. The gate on that is the
pin's vendor hash; the work that would establish it is the comparison with the compiler's own list of the files it
read on this build. Not established: that no macro in scope writes the mark after a name it is handed (a member cannot
define one, by the closed macro list; the pinned macro does not: it takes no `tt` fragment and writes no mark after a
metavariable; the assertion sees one form only, a metavariable followed, after blanks, by the mark; it does not see a
metavariable followed by a comment and then the mark, nor one that closes a repetition before the mark; those are left
to the read, and a new pin is admitted only by a reviewed change in which a reader reads what the macro writes; the
standard library's and a
vendored crate's macros are not read). Work that would establish it: the compiler's own list of the files it read,
taken on the host before the build. A bare word in code (a field, a function, a plain import) is admitted; that is the
cost of asking nothing about context, and it calls nothing.

The manifest rule (manifest_closed) runs after every rule above has passed the tree, so each of their refusals keeps
its file, its line and its words: a build script or a proc-macro not on build_allow, [patch] and [replace] are refused
first. It reads the root Cargo.toml and the Cargo.toml of every workspace member and every path dependency that
members() returns, and holds each to a closed set of tables and keys. Each refusal reads `<file>: manifest-closed: <the
table or key found>`, the file relative to the tree.
  top level       only workspace (in the root manifest only), package, dependencies, dev-dependencies,
                  build-dependencies and target. Any other top-level key is refused: lib, bin, example, test, bench,
                  features, profile, lints, badges and cargo-features among them. With no target table admitted, every
                  crate root is one cargo infers, so every crate root ends .rs.
  workspace       only members and resolver (a string). Each member entry is a plain relative path: no ?, [, ], { or },
                  no empty, . or .. segment, not absolute. A * is admitted only as a whole segment, as the cargo closure
                  gate reads it (a * inside a segment is refused). Every directory the star brings in is a member, and
                  every member is held to the same manifest rule and the same source rules; main's own root manifest
                  names its member plainly. Where cargo's reading of a star and members() differ, the entry is refused
                  and nothing is guessed: on the pinned release cargo refuses a workspace whose star brings in a
                  directory with no Cargo.toml, where members() leaves that directory out, so such an entry is refused
                  (a plain file the star brings in is left out by both, and a directory whose name begins with a dot
                  is a member for both).
                  An entry with no star is held the same way: where it names a directory with no Cargo.toml (a
                  regular file), or a name that does not exist, cargo refuses the workspace and members() leaves the
                  place out, so the entry is refused, in the star's form; a plain file it names is left out by both,
                  as a plain file under a star is, and is admitted.
  package         only name, version, edition and description (each a string) and publish (a boolean). Any other key
                  is refused: build, links, metabuild, workspace, autolib, autobins, autoexamples, autotests,
                  autobenches, include and exclude among them.
  dependencies    the three dependency tables, at the top level or under target.<cfg>: each entry is a string, or a
                  table whose keys are among path, version, package, features, default-features and optional. Any other
                  key is refused: git, branch, tag, rev, registry and registry-index among them. A path is judged by
                  members() as before.
  target          each value is a table holding only the three dependency tables.
  package name    the manifest of a workspace member or of a path dependency holds a `package` table whose `name`
                  is a string that is not empty; an empty manifest, or one with no package (only a dependencies
                  table, say), is refused here rather than left to cargo, which refuses the workspace. It runs after
                  every other test of this rule has passed every manifest, so each of their refusals keeps its file
                  and its words. The root manifest is held to it only when it is itself a member (it holds a
                  package). The rule is stated on the parsed manifest: it reads no source text and needs no reader
                  of literals.
  spellings       the admitted names are the hyphen forms above and no other: dev_dependencies, build_dependencies,
                  default_features, proc_macro and crate_type are other keys, refused as any other key is.
  build_allow     for a crate whose name@version is on the pin's build_allow, and for no other, two more forms are
                  admitted: a [lib] table holding exactly proc-macro = true, and package.build holding exactly the
                  string "build.rs". Everything else of this rule still applies to that crate.
  root files      Cargo.toml, Cargo.lock and rust-toolchain.toml at the root are regular files, read with lstat and
                  never followed: a link at any of them is refused.
This rule does not read a vendored crate's manifest. The gate on it is the pin's vendor hash.
Not established: that no admitted key makes cargo compile or run a file from outside the tree. Work that would
establish it: the comparison with the compiler's own list of the files it read on this build.
A manifest whose table or entry is of an unexpected kind (a table written as a table array, a string where a table
is expected, a member entry or a dependency path that is not a string, an absolute member entry) is not judged by
this rule: a reader above it ends in a fault before the rule runs, with no REFUSED line and no report, and nothing
is built. Not established: that every such kind ends that way. Work that would establish it: a named refusal for
each, in the readers above this rule.

The attribute rule (attribute_closed) runs last, after the manifest rule, so it judges only a tree every rule above
has passed, and each of their refusals keeps its file, its line and its words. It reads the same .rs files and the
same lines as the include rule (comment lines skipped as there), and every `#` at which the path-attribute rule's
reading (attribute_at) finds an attribute, outer or inner, is judged, wherever it stands: it asks nothing about
context. Each refusal reads `<file>:<line>: attribute-closed: <what was found>`: the name when it is off the list, and
the name with what follows it when it is on the list.
  attribute-closed  an attribute's first name is exactly one of derive, allow, forbid, test and cfg, and the name
                  is directly followed, on its own line, by `(` or by `]`. The rule is stated on the bytes that
                  follow `#` on its line: blanks, an optional `!`, blanks, `[`, blanks, then the name, the run of
                  letters, digits and underscores there, then that one byte. Nothing else is admitted: a blank or a
                  tab after the name, the line's end, `::` (a path, such as core::prelude::v1::test) and every
                  other byte are refused, and cfg_attr, a raw name and a name that begins with an admitted word and
                  goes on are other names. A name followed by a blank is refused though the compiler would take it:
                  the set of admitted spellings is closed, so there is no next spelling to refuse.
                  It needs no reader of literals or comments and no lexer: the extent of the attribute is the
                  path-attribute rule's reading, which fails closed where it cannot read it. One exception, by bytes
                  and not by name: inside the text of an admitted macro definition on the pinned list (from the word
                  macro_rules to the bracket that closes its outer bracket, every bracket byte counted as the
                  macro-list rule counts them), an attribute whose first byte after the bracket and its blanks is `$`
                  is admitted. The pinned definition holds two. A call of that macro is plain text and is read by
                  the list.
The list grows only by a reviewed change. The rule reads names: it says nothing of what an attribute does, nor of
what an admitted name is bound to in the crate, and a `use` that gives another attribute an admitted name is unseen by
it. Not established: that no attribute reachable that way makes the compiler read a file from outside the member or
run code on the host. Work that would establish it: a rule that no `use` brings an admitted name into scope (as its
last name, after `as` or without it, or by a glob) and that no item declares one.
The closure gate does not yet hold the same list; that is the work that would establish the native-library limit
stated in ci/tools/closure_diff.py's header (a rule on the link attribute and the extern block in the closure gate).
Not established: that no admitted attribute makes the compiler read a file from outside the member. Work that
would establish it: the comparison with the compiler's own list of the files it read on this build.

The cache key is sha256 over: this file's sha, the pin's channel and toolchain_dir, the vendor sha, the root
Cargo.toml, Cargo.lock and rust-toolchain.toml, and every file of every workspace member and of every path dependency
they reach (transitively; a root [package] makes the whole tree outside vendor/, target/ and .git/ a member). A hit is
a root-owned cache entry whose KEY file holds the full key manifest.

The build runs in a fresh directory holding only those inputs, with a fresh, empty CARGO_HOME, under the producer
sandbox (run_oracle.sandbox_prefix: no network, the unprivileged producer user, no new privileges), with `env -i` and
only PATH, HOME, CARGO_HOME, RUSTC, CARGO_TARGET_DIR and CARGO_NET_OFFLINE set: `cargo build --locked --offline --release`
with the vendored source and net.offline given as `--config` arguments (no config file anyone could sit beside). As root
the tree is chowned to the producer user; a harness that is not root keeps the inputs its own (0755/0644) and has the
producer itself make target/ and CARGO_HOME, 0755, refusing the build unless they are the producer's own and alone in
their parent: nothing the build reads or writes is world-writable. target/release is written by the sandboxed build, so
the harness copies it into the cache without following anything: walked with lstat, the whole build refused if any
entry is a symlink, device, FIFO or socket, or is not the producer user's own or is writable by group or other, and
each regular file opened with O_NOFOLLOW (a build-time link to a root-only file, or a file another local user planted,
must never reach the cache).
The --rules mode (SEALED-RULES-HOSTED-1), for a round's hosted job, from the base commit's copy:

    python3 -E -s -B -m oracle.build_kernel --rules --tree TREE [--pin PIN] [--report FILE]

  R1  It runs the tree rules of check_tree and nothing after them: no cache key, no toolchain, no sandbox user, no
      cargo, and it writes nothing but its standard output (and --report where given). --cache-root and --env-out are
      not taken with it: a setup error. It has its own parser; without --rules, main's parser is used, unchanged.
  R2  Every refusal, not the first: each rule runs to its end, and each refusal is one line, `REFUSED <text>`, the
      text the build path's refusal carries (so a line of one can be searched for in the other). The order: the
      tree-wide rules as check_tree has them (a cargo config and a [patch] or [replace] by file, then each link,
      rust-toolchain.toml, the vendor, each Cargo.lock package not vendored, the members' reading, the build-script
      test, the manifest rule: the root files, then every table or key of each manifest, then the package name test),
      then the source rules (the include rule's and the attribute rule's) by file path, line and byte. Where one rule's
      reading rests on another's passing the mode says so and does not guess: a file the white-space rule refuses gets
      that line and `NOT-RUN <file>: the source rules past white-space`; where the members cannot be read (a refusal of
      members(), a root manifest that does not parse, or a reader's fault) the rules that walk members are named in
      one `NOT-RUN members: ...` line, and the root files and the root manifest are still judged; a path-attribute
      refusal is not judged again by the attribute rule. A manifest's tables are read until one is of an unexpected
      kind, which is named and not read under. A link the tree walk names is not named again in a member's walk.
      Each rule runs under its own guard, on each input it reads (each file, lock package, manifest, source file):
      a rule that meets an input off its form, where the build path would end in a fault (a lock package with no
      name or not a table, a `package` that is not a table, a file that cannot be read), gives one line for it,
      `REFUSED <where>: <the rule> met it off its form (<what it met>)` (a source file that cannot be read:
      `REFUSED <file>: the source rules: it cannot be read (<why>)`), and the mode goes on to the next rule.
  R3  The pin's three tests (rust_channel, vendor_sha256, build_allow): with --pin they run as the build path runs
      them; without it each is one line, `NOT-HELD <which>: no pin was handed`, counted, no refusal (all three,
      rust-toolchain.toml there or not). Without a pin, a rust-toolchain.toml key other than channel, components and
      profile is still refused (that half needs no pin), its text naming the pin's channel as not handed; and a
      manifest form only build_allow admits ([lib] holding
      proc-macro = true, package.build = "build.rs") is the NOT-HELD line's, not a refusal.
  R4  The closing line, always: `build_kernel --rules: N refused, M not run, K not held`. Exit 0 where N and M are 0,
      1 where either is not, 2 for a setup error (the outcome in --report: clean; refused where N is not 0; not_run
      where N is 0 and M is not; setup); a NOT-RUN line alone makes it 1, a reading not made is not a pass. A tree
      with no Cargo.toml gets the build path's line for it, one `NOT-RUN tree: ...` line naming every rule not run,
      and the closing line, exit 1. A fault of the mode's own past every guard keeps the lines so far, the tree-wide
      rules' and the source rules' alike (in R2's order), names the rules not yet run NOT-RUN, prints the closing
      line and exits 2.
      Every line the mode prints (each REFUSED, NOT-RUN and NOT-HELD line, the no-Cargo.toml line, a setup error,
      its parser's usage, help and errors, and the closing line) is written by ONE function, say, on one line: each
      byte outside printable ASCII, and the backslash itself, in a backslash form (\\n, \\t, \\r, \\\\, else
      \\xHH), nothing else changed; so a file or folder of the tree whose name holds a line feed cannot put what
      follows it at the start of a line of the job's log. A REFUSED text is the build path's own text in that form.
      The build path's lines are not passed through it (R5).
  R5  The build path does not move: without --rules every line, exit and report is the one main's copy gave, the
      first refusal ending the run (check_sources reads each line by line_findings, and manifest_breach is
      manifest_breaches stopped at its first). The mode's reading is the build path's: a tree it passes, check_tree
      passes, but for the pin's tests not held.
Not established: that the mode's list is every refusal the build path would give in turn as each is mended (a rule
whose reading rests on another's is named NOT-RUN, never run on a guess). Work that would establish it: the mode run
over each mended tree, as a round runs it.

Exit 0 built or cached (or no Cargo.toml yet), 1 refused, 2 setup error. Stdlib only."""
from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

from oracle import run_oracle

SKIP_DIRS = {".git", "target", "vendor"}
DEP_TABLES = ("dependencies", "dev-dependencies", "build-dependencies")
# the include rule (the module docstring states it; check_sources applies it): every pattern is written out by hand over
# bytes, so what a line holds is read exactly as the compiler would receive it
BLANKS = b" \t"
WORD_BYTES = frozenset(b"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_")   # ASCII only: any other
# byte ends a word, so a name after a non-ASCII white space is still read (fails closed)
INCLUDE_NAMES = (b"include", b"include_str", b"include_bytes")
SHADOW_NAMES = INCLUDE_NAMES + (b"concat", b"env")
PATH_MACROS = (b"concat", b"env", b"option_env")
ASM_NAMES = (b"asm", b"global_asm", b"naked_asm")
SHAPE_LITERAL = b'!("'                                    # shape (i): NAME!("LIT")
SHAPE_MANIFEST = b'!(concat!(env!("CARGO_MANIFEST_DIR"), "'  # shape (ii): NAME!(concat!(env!("CARGO_MANIFEST_DIR"), "LIT"))
OUTSIDE = "a compile-time include of a path outside the crate"
# the white-space rule: Rust's white space other than the space, the tab and the line feed, as (bytes, code point)
OTHER_WHITE_SPACE = ((b"\x0b", 0x0B), (b"\x0c", 0x0C), (b"\x0d", 0x0D), (b"\xc2\x85", 0x85), (b"\xe2\x80\x8e", 0x200E),
                     (b"\xe2\x80\x8f", 0x200F), (b"\xe2\x80\xa8", 0x2028), (b"\xe2\x80\xa9", 0x2029))
# the macro-list rule: the only macro definitions a member may hold, as (the file's path in the repository, the macro's
# name, the sha256 of its text from the word macro_rules to the bracket that closes its outer bracket); the closure
# gate's TYPE_MACROS, held here as a literal (the two lists must be the same)
MACRO_PINS = frozenset({("kernel/src/eval/types.rs", "spelled",
                         "cfb9f7e5b69a23e6040a8c363dae5fe46f87cc0e7ffed5b69368be37a4aff985")})
OPEN_BRACKETS, CLOSE_BRACKETS = b"([{", b")]}"
# the attribute rule: the closed list of an attribute's first name (grows only by a reviewed change)
ATTRIBUTE_NAMES = (b"derive", b"allow", b"forbid", b"test", b"cfg")
# the manifest rule (the module docstring states it; manifest_closed applies it): the closed sets of tables and keys
MANIFEST_TOP = ("workspace", "package") + DEP_TABLES + ("target",)
WORKSPACE_KEYS = ("members", "resolver")
PACKAGE_KEYS = ("name", "version", "edition", "publish", "description")
DEP_KEYS = ("path", "version", "package", "features", "default-features", "optional")
ROOT_FILES = ("Cargo.toml", "Cargo.lock", "rust-toolchain.toml")


def words(line):
    """(start, word) for every maximal run of word bytes in a line."""
    out, i, n = [], 0, len(line)
    while i < n:
        if line[i] in WORD_BYTES:
            j = i
            while j < n and line[j] in WORD_BYTES:
                j += 1
            out.append((i, line[i:j]))
            i = j
        else:
            i += 1
    return out


def skip_blanks(line, i):
    while i < len(line) and line[i] in BLANKS:
        i += 1
    return i


def name_at(line, i):
    """The word that starts at i, a leading r# kept out of it (r#env is still env), or b""."""
    if line.startswith(b"r#", i):
        i += 2
    j = i
    while j < len(line) and line[j] in WORD_BYTES:
        j += 1
    return line[i:j]


def bang_after(line, e):
    """True when the word ending at e is followed by blanks and `!` (a macro call or macro_rules!)."""
    j = skip_blanks(line, e)
    return line.startswith(b"!", j)


def nothing_after(line, e):
    """True when the word ending at e is followed, after blanks, by the line's end, `//` or `/*` (what comes next is
    not on this line, or is past a comment)."""
    j = skip_blanks(line, e)
    return j == len(line) or line.startswith(b"//", j) or line.startswith(b"/*", j)


def include_shape(line, e):
    """At the end e of an include name: ("i" or "ii", LIT) when one of the two shapes begins there, else None."""
    for shape, head, tail in (("ii", SHAPE_MANIFEST, b'"))'), ("i", SHAPE_LITERAL, b'")')):
        if line.startswith(head, e):
            q = line.find(b'"', e + len(head))
            if q >= 0 and line.startswith(tail, q):
                return shape, line[e + len(head):q]
            return None
    return None


def include_target(name, shape, lit, src, member, listed):
    """The refusal text for an include in one of the two shapes, or None when the file it names is a build input."""
    if b"\\" in lit:
        return "%s! names a literal with a backslash (an escape this rule does not read)" % name.decode()
    if (shape == "i" and lit.startswith(b"/")) or b".." in lit.split(b"/"):
        return OUTSIDE
    if shape == "ii" and not lit.startswith(b"/"):
        return "%s! after CARGO_MANIFEST_DIR names a literal that does not start with /" % name.decode()
    target = (src.parent if shape == "i" else member) / os.fsdecode(lit.lstrip(b"/"))
    if target not in listed or not stat.S_ISREG(os.lstat(target).st_mode):
        return "%s! names %s, which is not a regular file of the member that files_under lists (not in the build's " \
               "copy, not under the cache key)" % (name.decode(), os.fsdecode(lit))
    if name == b"include" and not target.name.endswith(".rs"):
        return "include! names %s, which does not end .rs (include! brings in code, and this rule reads only .rs " \
               "files)" % os.fsdecode(lit)
    return None


def white_space(data):
    """The white-space rule over a whole file's bytes: None, or (line, what was found), the line counted by the line
    feeds before it. A file that is not UTF-8 is refused first: in UTF-8 each of the byte forms is that character."""
    try:
        data.decode("utf-8")
    except UnicodeDecodeError as e:
        return data.count(b"\n", 0, e.start) + 1, "the file is not UTF-8 (byte 0x%02X does not decode; the rule fails " \
                                                   "closed)" % data[e.start]
    hits = [(data.find(b), cp) for b, cp in OTHER_WHITE_SPACE if b in data]
    if not hits:
        return None
    at, cp = min(hits)
    return data.count(b"\n", 0, at) + 1, "U+%04X (Rust white space other than the space, the tab and the line feed; " \
                                         "refused wherever it sits, a string and a comment included: the rule fails " \
                                         "closed)" % cp


def macro_definition(data, at, rel):
    """At the word macro_rules (byte at of the file's bytes, rel the file's path): None when it begins a definition
    whose path, name and text sha256 equal a pin, else what was found. The text runs from the word to the bracket that
    closes the macro's outer bracket, inclusive, every bracket byte counted; where that end is not read the word is
    refused (fails closed)."""
    if data[max(at - 2, 0):at] == b"r#":
        return "r#macro_rules (a definition is admitted only from the bare word; the rule fails closed)"
    end = data.find(b"\n", at)
    line = data[:len(data) if end < 0 else end]
    e = at + len(b"macro_rules")
    j = skip_blanks(line, e)
    n = b""
    if line.startswith(b"!", j):
        j = skip_blanks(line, j + 1)
        n = name_at(line, j)
        j = skip_blanks(line, j + len(n) + (2 if line.startswith(b"r#", j) else 0)) if n else j
    if not n or j == len(line) or line[j] not in OPEN_BRACKETS:
        return "macro_rules not followed on its line by `!`, a name and an opening bracket (the definition's text " \
               "is not read; the rule fails closed)"
    depth, k = 0, j
    while k < len(data):
        if data[k] in OPEN_BRACKETS:
            depth += 1
        elif data[k] in CLOSE_BRACKETS:
            depth -= 1
            if depth == 0:
                break
        k += 1
    else:
        return "macro_rules! %s whose outer bracket the file ends inside (the definition's text is not read; the " \
               "rule fails closed)" % n.decode()
    pin = (rel, n.decode(), sha_bytes(data[at:k + 1]))
    if pin in MACRO_PINS:
        return pinned_text(data[at:k + 1], n)
    return "macro_rules! %s, a macro definition that is not on the closed list (text sha256 %s; a definition is " \
           "admitted only where its file, its name and that sha256 equal a pin)" % (n.decode(), pin[2])


def pinned_text(text, n):
    """The assertion on an admitted pinned definition's text: None when no metavariable (`$`, blanks, a name) in it is
    followed, after blanks and line feeds, by `!`, else what was found (such a macro writes the `!` after a name it is
    handed, where the include rule does not read it)."""
    i = text.find(b"$")
    while i >= 0:
        j = skip_blanks(text, i + 1)
        v = name_at(text, j)
        if v:
            j += len(v) + (2 if text.startswith(b"r#", j) else 0)
            while j < len(text) and text[j] in b" \t\n":
                j += 1
            if text.startswith(b"!", j):
                return "macro_rules! %s, a pinned definition whose text holds the metavariable $%s followed by " \
                       "`!` (it would write the `!` after a name it is handed; the rule fails closed)" \
                       % (n.decode(), v.decode())
        i = text.find(b"$", i + 1)
    return None


def attribute_at(lines, li, i):
    """At a `#` (byte i of line li): None when no attribute starts here, else the refusal text or "" (an attribute
    whose extent was read, naming no `path`). The extent runs from `[` to its matching `]`, on later lines if need be;
    where the end cannot be read with certainty the attribute is refused (fails closed)."""
    line = lines[li]
    j = skip_blanks(line, i + 1)
    if line.startswith(b"!", j):
        j = skip_blanks(line, j + 1)
    if j == len(line) or line.startswith(b"//", j) or line.startswith(b"/*", j):
        return "a # whose bracket is not on its line (the attribute's extent is not read)"
    if not line.startswith(b"[", j):
        return None
    text, depth = [line[i:j]], 0
    while True:
        k = j
        while k < len(line):
            c = line[k:k + 1]
            if c == b"[":
                depth += 1
            elif c == b"]":
                depth -= 1
                if depth == 0:
                    text.append(line[j:k + 1])
                    names = [w for _, w in words(b"\n".join(text))]
                    if b"path" in names:
                        return "an attribute that can move a module to another file: one naming `path` anywhere " \
                               "inside it (#[path], cfg_attr(.., path = ..))"
                    return ""
            elif c == b'"':
                if k > 0 and line[k - 1] in WORD_BYTES:
                    return "an attribute holding a prefixed or raw string (a quote form this rule does not read)"
                k += 1
                while True:   # the string, read to its closing quote, on later lines if need be
                    if k >= len(line):
                        text.append(line[j:])
                        li, j, k = li + 1, 0, 0
                        if li == len(lines):
                            return "an attribute the file ends inside (its end is not read)"
                        line = lines[li]
                        continue
                    c = line[k:k + 1]
                    if c in (b"[", b"]"):
                        return "an attribute holding a string with a bracket (its end is not read)"
                    if c == b"\\":
                        k += 2
                        continue
                    if c == b'"':
                        break
                    k += 1
            elif c in (b"'", b"#"):
                return "an attribute holding %s (a quote form this rule does not read)" % c.decode()
            elif line.startswith(b"//", k) or line.startswith(b"/*", k):
                return "an attribute holding a comment (its end is not read)"
            k += 1
        text.append(line[j:])
        li, j = li + 1, 0
        if li == len(lines):
            return "an attribute the file ends inside (its end is not read)"
        line = lines[li]


def line_findings(lines, li, data, starts, rel, p, member, listed, counts):
    """The include rule's reading of one line (line li of a file's lines; the file's bytes, line starts, path in the
    tree, path, member directory and that member's listed files): every (byte, rule, what was found) on it, the counts
    updated. check_sources refuses the least; the --rules mode prints each."""
    line = lines[li]
    found, exempt = [], set()
    for s, w in words(line):
        e = s + len(w)
        if w in INCLUDE_NAMES:
            m = include_shape(line, e)
            if m is None:
                j = skip_blanks(line, e)
                if bang_after(line, e) or nothing_after(line, e) or (line.startswith(b"as", j) and (
                        j + 2 == len(line) or line[j + 2] not in WORD_BYTES)):
                    found.append((s, "include-form", "%s followed by `!`, `as`, the line's end or a "
                                  "comment, outside the two closed compile-time include shapes, NAME!(\""
                                  "LIT\") and NAME!(concat!(env!(\"CARGO_MANIFEST_DIR\"), \"/LIT\")), on "
                                  "one line (it could call or rename the macro; the rule fails closed)"
                                  % w.decode()))
                else:
                    counts["bare"] += 1
                continue
            if m[0] == "ii":
                exempt.update((e + 2, e + 2 + len(b"concat!(")))
            why = include_target(w, m[0], m[1], p, member, listed)
            if why:
                found.append((s, "include-form", why))
            else:
                counts["accepted"] += 1
        elif w in PATH_MACROS and s not in exempt and bang_after(line, e):
            found.append((s, "include-form", "%s! outside the shape NAME!(concat!(env!("
                          "\"CARGO_MANIFEST_DIR\"), \"/LIT\"))" % w.decode()))
        elif w in PATH_MACROS and s not in exempt and nothing_after(line, e):
            found.append((s, "include-form", "%s followed on its line by nothing but blanks and then the "
                          "line's end or a comment (its `!` is not read; the rule fails closed)"
                          % w.decode()))
        elif w == b"macro_rules":
            why = macro_definition(data, starts[li] + s, rel)
            if why:
                found.append((s, "macro-list", why))
        elif w == b"as":
            j = skip_blanks(line, e)
            n = name_at(line, j) if j > e else b""
            if n in SHADOW_NAMES:
                found.append((s, "include-shadow", "`as %s` renames a macro to %s" % (n.decode(), n.decode())))
            elif j == len(line) or line.startswith(b"//", j) or line.startswith(b"/*", j):
                found.append((s, "include-shadow", "a line whose last word is `as` (the name is not read; "
                              "the rule fails closed)"))
        elif w in ASM_NAMES:
            found.append((s, "asm", "%s, an assembler macro's name, refused as a word with or without `!` "
                          "after it (an assembler directive can name a file; a renaming import or a macro "
                          "argument puts the `!` somewhere else)" % w.decode()))
    k = line.find(b"#")
    while k >= 0:
        why = attribute_at(lines, li, k)
        if why:
            found.append((k, "path-attribute", why))
        k = line.find(b"#", k + 1)
    return found


def check_sources(tree, mem):
    """The include rule of the module docstring over every .rs file of every member. Returns the counts it read:
    {"accepted": include occurrences accepted, "skipped": comment lines skipped, "comment_read": `//`-first lines read
    as code, "bare": include words admitted as bare}; the first breach is Refused, naming its rule, the file and the
    line."""
    counts = {"accepted": 0, "skipped": 0, "comment_read": 0, "bare": 0}
    seen, listing = set(), {}
    for d in mem:
        for p in files_under(d):
            if p.suffix != ".rs" or p in seen:
                continue
            seen.add(p)
            member = max((m for m in mem if m == p.parent or m in p.parents), key=lambda m: len(m.parts))
            listed = listing.setdefault(member, set(files_under(member)))
            rel = p.relative_to(tree).as_posix()
            data = p.read_bytes()
            ws = white_space(data)
            if ws:
                raise Refused("%s:%d: white-space: %s" % (rel, ws[0], ws[1]))
            lines = data.split(b"\n")
            starts = [0]
            for line in lines:
                starts.append(starts[-1] + len(line) + 1)
            for li, line in enumerate(lines):
                lead = line[skip_blanks(line, 0):]
                if lead.startswith(b"//"):
                    if b'"' not in line and b"*/" not in line:
                        counts["skipped"] += 1
                        continue
                    counts["comment_read"] += 1
                found = line_findings(lines, li, data, starts, rel, p, member, listed, counts)
                if found:
                    s, rule, why = min(found)
                    raise Refused("%s:%d: %s: %s" % (rel, li + 1, rule, why))
    return counts


def pinned_spans(data, lines, starts, rel):
    """The byte spans (from the word macro_rules to the bracket that closes the macro's outer bracket, inclusive) of
    every definition on a read line that the macro-list rule admits (macro_definition gives None), every bracket byte
    counted as that rule counts them."""
    spans = []
    for li, line in enumerate(lines):
        for s, w in words(line):
            at = starts[li] + s
            if w != b"macro_rules" or macro_definition(data, at, rel) is not None:
                continue
            j = at + len(b"macro_rules")
            while data[j] not in OPEN_BRACKETS:
                j += 1
            depth, k = 0, j
            while True:
                if data[k] in OPEN_BRACKETS:
                    depth += 1
                elif data[k] in CLOSE_BRACKETS:
                    depth -= 1
                    if depth == 0:
                        break
                k += 1
            spans.append((at, k))
    return spans


def attribute_name(line, i, at, spans):
    """At a `#` (byte i of the line; at, its byte in the file) where attribute_at found an attribute: None when its
    first name is on the closed list and is directly followed on the line by `(` or `]` (or it is the `$` exception
    inside a pinned definition), else the name found, with what follows it when the name is on the list."""
    j = skip_blanks(line, i + 1)
    if line.startswith(b"!", j):
        j = skip_blanks(line, j + 1)
    j = skip_blanks(line, j + 1)   # past the bracket
    e = j
    while e < len(line) and line[e] in WORD_BYTES:
        e += 1
    name = line[j:e]
    if not name:
        if line.startswith(b"$", j) and any(a <= at <= b for a, b in spans):
            return None
        return line[j:].decode()[:1] if j < len(line) else "the line's end"
    if name not in ATTRIBUTE_NAMES:
        return name.decode()
    if e == len(line):
        return "%s followed by the line's end" % name.decode()
    c = line[e]
    if c in b"(]":
        return None
    what = {0x20: "a blank", 0x09: "a tab"}.get(c) or ("`%c`" % c if 0x20 < c < 0x7f else "byte 0x%02x" % c)
    return "%s followed by %s" % (name.decode(), what)


def attribute_closed(tree, mem):
    """The attribute rule of the module docstring over every .rs file of every member, on the lines check_sources
    reads, at every `#` where attribute_at finds an attribute; the first breach is Refused, naming the file, the line
    and the name found."""
    seen = set()
    for d in mem:
        for p in files_under(d):
            if p.suffix != ".rs" or p in seen:
                continue
            seen.add(p)
            rel = p.relative_to(tree).as_posix()
            data = p.read_bytes()
            lines = data.split(b"\n")
            starts = [0]
            for line in lines:
                starts.append(starts[-1] + len(line) + 1)
            spans = None
            for li, line in enumerate(lines):
                lead = line[skip_blanks(line, 0):]
                if lead.startswith(b"//") and b'"' not in line and b"*/" not in line:
                    continue
                k = line.find(b"#")
                while k >= 0:
                    why = attribute_at(lines, li, k)
                    if why:   # the path-attribute rule refuses it first (it has, when check_sources ran)
                        raise Refused("%s:%d: path-attribute: %s" % (rel, li + 1, why))
                    if why == "":
                        if spans is None:
                            spans = pinned_spans(data, lines, starts, rel)
                        name = attribute_name(line, k, starts[li] + k, spans)
                        if name is not None:
                            raise Refused("%s:%d: attribute-closed: %s" % (rel, li + 1, name))
                    k = line.find(b"#", k + 1)


class Refused(Exception):
    pass


def sha_bytes(b):
    return hashlib.sha256(b).hexdigest()


def files_under(root, skip=SKIP_DIRS):
    out = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in skip)
        for d in dirnames:   # os.walk never descends a directory link: refuse it, as a file link is
            if (Path(dirpath) / d).is_symlink():
                raise Refused("symlink %s (the build inputs are regular files only)" % (Path(dirpath) / d).relative_to(root))
        for f in sorted(filenames):
            p = Path(dirpath) / f
            if p.is_symlink():
                raise Refused("symlink %s (the build inputs are regular files only)" % p.relative_to(root))
            out.append(p)
    return out


def tree_sha(root, rel_to, skip=SKIP_DIRS):
    return "\n".join("%s  %s" % (sha_bytes(p.read_bytes()), p.relative_to(rel_to).as_posix())
                     for p in files_under(root, skip))


def vendor_sha(tree):
    v = tree / "vendor"
    if v.is_symlink():
        raise Refused("vendor/ is a symlink (the build inputs are regular files only)")
    if not v.is_dir():
        return sha_bytes(b"")
    return sha_bytes(tree_sha(v, tree, skip=set()).encode())


def load_toml(p):
    try:
        return tomllib.loads(p.read_text(encoding="utf-8"))
    except (OSError, tomllib.TOMLDecodeError) as e:
        raise Refused("%s does not parse: %s" % (p, e))


def dep_paths(manifest):
    """Every `path` a manifest's dependency tables name (incl. target.*.* and workspace.dependencies)."""
    tables = [manifest.get(t) or {} for t in DEP_TABLES]
    for tgt in (manifest.get("target") or {}).values():
        tables += [tgt.get(t) or {} for t in DEP_TABLES]
    tables.append((manifest.get("workspace") or {}).get("dependencies") or {})
    return [d["path"] for tab in tables for d in tab.values() if isinstance(d, dict) and "path" in d]


def has_build_script(crate_dir, manifest):
    b = (manifest.get("package") or {}).get("build")
    if b is False:
        return False
    return bool(b) or (crate_dir / "build.rs").is_file()


def is_proc_macro(manifest):
    lib = manifest.get("lib") or {}
    return bool(lib.get("proc-macro") or lib.get("proc_macro"))


def crate_id(manifest):
    pkg = manifest.get("package") or {}
    return "%s@%s" % (pkg.get("name"), pkg.get("version"))


def members(tree, root_manifest):
    """The workspace member directories plus every path dependency they reach, transitively, all inside the tree."""
    ws = root_manifest.get("workspace") or {}
    dirs = set()
    if "package" in root_manifest:
        dirs.add(tree)
    excl = set(ws.get("exclude") or [])
    for pat in ws.get("members") or []:
        for cand in sorted(tree.glob(pat)):
            rel = cand.relative_to(tree).as_posix()
            if cand.is_dir() and (cand / "Cargo.toml").is_file() and not any(fnmatch.fnmatch(rel, e) for e in excl):
                real = cand.resolve()
                if real != tree and tree not in real.parents:   # a member reached through a link that leaves the tree
                    raise Refused("workspace member %s leaves the tree" % rel)
                dirs.add(real)
    todo, seen = list(dirs), set()
    while todo:
        d = todo.pop()
        if d in seen:
            continue
        seen.add(d)
        m = root_manifest if d == tree else load_toml(d / "Cargo.toml")
        for p in dep_paths(m):
            t = (d / p).resolve()
            if t != tree and tree not in t.parents:
                raise Refused("path dependency %s of %s leaves the tree" % (p, d.relative_to(tree) or "."))
            if (tree / "vendor") in t.parents or t == tree / "vendor":
                raise Refused("path dependency %s points into vendor/" % p)
            if not (t / "Cargo.toml").is_file():
                raise Refused("path dependency %s has no Cargo.toml" % p)
            todo.append(t)
    return sorted(seen)


def check_tree(tree, pin):
    """Every refusal that needs no cargo. Returns (member dirs, vendored crate ids)."""
    k = pin["kernel"]
    for p in files_under(tree, skip={".git", "target"}):
        rel = p.relative_to(tree).as_posix()
        if p.parent.name == ".cargo" and p.name in ("config", "config.toml"):
            raise Refused("%s: a cargo config in the tree (it could name a rustc wrapper, runner or linker)" % rel)
        if p.name == "Cargo.toml":
            m = load_toml(p)
            if "patch" in m or "replace" in m:
                raise Refused("%s: [patch] or [replace] (the lockfile and the vendored sources are the only sources)" % rel)
    tc = tree / "rust-toolchain.toml"
    if not tc.is_file():
        raise Refused("no rust-toolchain.toml (P0-1 pins the exact toolchain)")
    t = load_toml(tc).get("toolchain") or {}
    if set(t) - {"channel", "components", "profile"} or t.get("channel") != k["rust_channel"]:
        raise Refused("rust-toolchain.toml must name exactly channel %s (no path or other override)" % k["rust_channel"])
    if vendor_sha(tree) != k["vendor_sha256"]:
        raise Refused("vendor/ is not the pinned vendor (sha %s, pin %s)" % (vendor_sha(tree)[:12], k["vendor_sha256"][:12]))
    vendored = {}
    vdir = tree / "vendor"
    for cm in sorted(vdir.glob("*/Cargo.toml")) if vdir.is_dir() else []:
        m = load_toml(cm)
        vendored[crate_id(m)] = (cm.parent, m)
    if not (tree / "Cargo.lock").is_file():
        raise Refused("no Cargo.lock (--locked needs it)")
    lock = load_toml(tree / "Cargo.lock")
    for pkg in lock.get("package") or []:
        if pkg.get("source") and "%s@%s" % (pkg["name"], pkg["version"]) not in vendored:
            raise Refused("%s@%s comes from %s and is not vendored at that version" % (pkg["name"], pkg["version"], pkg["source"]))
    root_m = load_toml(tree / "Cargo.toml")
    mem = members(tree, root_m)
    check_sources(tree, mem)
    allow = set(k.get("build_allow") or [])
    for d in mem:
        m = root_m if d == tree else load_toml(d / "Cargo.toml")
        if "package" in m and (has_build_script(d, m) or is_proc_macro(m)) and crate_id(m) not in allow:
            raise Refused("workspace crate %s has a build script or is a proc-macro, and is not on the pin's build_allow" % crate_id(m))
    for cid, (d, m) in vendored.items():
        if (has_build_script(d, m) or is_proc_macro(m)) and cid not in allow:
            raise Refused("vendored crate %s has a build script or is a proc-macro, and is not on the pin's build_allow" % cid)
    manifest_closed(tree, root_m, mem, allow)
    attribute_closed(tree, mem)
    return mem, sorted(vendored)


def member_entry(tree, e):
    """The manifest rule on one workspace.members entry: None, or what was found."""
    if not isinstance(e, str):
        return "a member entry that is not a string"
    if e.startswith("/"):
        return "an absolute path"
    for c in "?[]{}":
        if c in e:
            return "a glob form this rule does not read (%s)" % c
    segs = e.split("/")
    for seg in segs:
        if seg in ("", ".", ".."):
            return "an empty, . or .. segment"
        if "*" in seg and seg != "*":
            return "a * inside a segment (a * is admitted only as a whole segment)"
    if "*" in segs:
        for cand in sorted(tree.glob(e)):
            if cand.is_dir() and not (cand / "Cargo.toml").is_file():
                return "the * brings in %s, a directory with no Cargo.toml (cargo refuses the workspace there and " \
                       "members() leaves it out: the two readings differ, so the entry is refused)" \
                       % cand.relative_to(tree).as_posix()
    if "*" not in segs:
        named = tree / e
        if named.is_dir() and not (named / "Cargo.toml").is_file():
            return "it names %s, a directory with no Cargo.toml (cargo refuses the workspace there and members() " \
                   "leaves it out: the two readings differ, so the entry is refused)" % e
        if not named.exists():
            return "it names %s, which does not exist (cargo refuses the workspace there and members() leaves it " \
                   "out: the two readings differ, so the entry is refused)" % e
    return None


class _First(Exception):
    pass


def manifest_breach(tree, m, root, allowed):
    """The manifest rule on one manifest (root: the root Cargo.toml; allowed: its crate is on build_allow): None, or
    the table or key found (the first that manifest_breaches finds, where it stops)."""
    found = manifest_breaches(tree, m, root, allowed, first=True)
    return found[0] if found else None


def manifest_breaches(tree, m, root, allowed, first=False):
    """The manifest rule on one manifest: every table or key found, in the order the rule reads them; with first, it
    stops at the first (the build path's reading). A table of an unexpected kind is named, and what is under it is
    not read."""
    out = []

    def add(why):
        out.append(why)
        if first:
            raise _First

    try:
        for k, v in m.items():
            if k == "lib" and allowed and isinstance(v, dict) and list(v) == ["proc-macro"] and v["proc-macro"] is True:
                continue
            if k not in MANIFEST_TOP or (k == "workspace" and not root):
                add("the top-level key `%s` is not on the closed list" % k)
        ws = m.get("workspace")
        if ws is not None:
            if not isinstance(ws, dict):
                add("`workspace` is not a table")
            else:
                for k in ws:
                    if k not in WORKSPACE_KEYS:
                        add("the key `workspace.%s` is not on the closed list" % k)
                if "resolver" in ws and not isinstance(ws["resolver"], str):
                    add("`workspace.resolver` is not a string")
                if not isinstance(ws.get("members", []), list):
                    add("`workspace.members` is not a list")
                else:
                    for e in ws.get("members", []):
                        why = member_entry(tree, e)
                        if why:
                            add("the `workspace.members` entry %s: %s" % (json.dumps(e), why))
        pkg = m.get("package")
        if pkg is not None:
            if not isinstance(pkg, dict):
                add("`package` is not a table")
            else:
                for k, v in pkg.items():
                    if k == "build" and allowed and v == "build.rs" and isinstance(v, str):
                        continue
                    if k not in PACKAGE_KEYS:
                        add("the key `package.%s` is not on the closed list" % k)
                    elif not isinstance(v, bool if k == "publish" else str):
                        add("`package.%s` is not a %s" % (k, "boolean" if k == "publish" else "string"))
        tables = [(t, m[t]) for t in DEP_TABLES if t in m]
        tgt = m.get("target")
        if tgt is not None:
            if not isinstance(tgt, dict):
                add("`target` is not a table")
            else:
                for c, v in tgt.items():
                    if not isinstance(v, dict):
                        add("`target.%s` is not a table" % c)
                        continue
                    for k, t in v.items():
                        if k not in DEP_TABLES:
                            add("the key `target.%s.%s` is not a dependency table" % (c, k))
                            continue
                        tables.append(("target.%s.%s" % (c, k), t))
        for name, t in tables:
            if not isinstance(t, dict):
                add("`%s` is not a table" % name)
                continue
            for dn, d in t.items():
                if isinstance(d, str):
                    continue
                if not isinstance(d, dict):
                    add("the entry `%s.%s` is neither a string nor a table" % (name, dn))
                    continue
                for k in d:
                    if k not in DEP_KEYS:
                        add("the key `%s.%s.%s` is not on the closed list" % (name, dn, k))
    except _First:
        pass
    return out


def manifest_closed(tree, root_m, mem, allow):
    """The manifest rule of the module docstring: the three root files are regular files (lstat, never followed), and
    the root manifest and every member's and path dependency's manifest hold only the closed tables and keys; the
    first breach is Refused, naming the file and the table or key."""
    for f in ROOT_FILES:
        if not stat.S_ISREG(os.lstat(tree / f).st_mode):
            raise Refused("%s: manifest-closed: not a regular file (a link or another kind of file; the root files the "
                          "build reads are read with lstat and never followed)" % f)
    for d in [tree] + [x for x in mem if x != tree]:
        m = root_m if d == tree else load_toml(d / "Cargo.toml")
        allowed = "package" in m and crate_id(m) in allow
        why = manifest_breach(tree, m, d == tree, allowed)
        if why:
            rel = "Cargo.toml" if d == tree else (d.relative_to(tree) / "Cargo.toml").as_posix()
            raise Refused("%s: manifest-closed: %s" % (rel, why))
    for d in mem:   # a member's manifest holds a package table with a name (after every other test has passed)
        m = root_m if d == tree else load_toml(d / "Cargo.toml")
        pkg = m.get("package")
        why = "no `package` table (a member's manifest holds a package table with a name)" if pkg is None else \
            "no `package.name` (a member's manifest holds a package table with a name)" if "name" not in pkg else \
            "`package.name` is empty" if pkg["name"] == "" else None
        if why:
            rel = "Cargo.toml" if d == tree else (d.relative_to(tree) / "Cargo.toml").as_posix()
            raise Refused("%s: manifest-closed: %s" % (rel, why))


def cache_key(tree, pin, mem):
    k = pin["kernel"]
    lines = ["gate %s" % sha_bytes(Path(__file__).read_bytes()), "channel %s" % k["rust_channel"],
             "toolchain_dir %s" % k["toolchain_dir"], "vendor %s" % k["vendor_sha256"]]
    for f in ("Cargo.toml", "Cargo.lock", "rust-toolchain.toml"):
        lines.append("%s  %s" % (sha_bytes((tree / f).read_bytes()), f))
    seen = set()
    for d in mem:
        for p in files_under(d):
            rel = p.relative_to(tree).as_posix()
            if rel not in seen:
                seen.add(rel)
                lines.append("%s  %s" % (sha_bytes(p.read_bytes()), rel))
    manifest = "\n".join(sorted(lines[4:], key=lambda l: l.split("  ", 1)[1])) + "\n"
    manifest = "\n".join(lines[:4]) + "\n" + manifest
    return sha_bytes(manifest.encode()), manifest


def toolchain(pin):
    td = Path(pin["kernel"]["toolchain_dir"])
    cargo, rustc = td / "bin/cargo", td / "bin/rustc"
    for b in (cargo, rustc):
        if not b.is_file() or os.path.basename(os.path.realpath(b)).startswith("rustup"):
            raise RuntimeError("%s is not a real toolchain binary" % b)
    return cargo, rustc


def copy_regular_only(src, dst, owner_uid=None):
    """Copy the sandbox-written tree as root without following anything; any non-regular entry refuses the build. With
    owner_uid, every directory and file must be that uid's and writable by no one else (group or other): an entry
    another local user planted, or could have, refuses the build."""
    entries = []
    def owned(p, st):
        if owner_uid is not None and (st.st_uid != owner_uid or st.st_mode & 0o022):
            raise RuntimeError("the build left %s, which is not the producer user's own (uid %d, mode %o): refused, "
                               "nothing cached" % (os.path.relpath(p, src) or ".", st.st_uid, st.st_mode & 0o7777))
    owned(src, os.lstat(src))
    for dirpath, dirnames, filenames in os.walk(src, followlinks=False):
        for n in dirnames + filenames:
            p = os.path.join(dirpath, n)
            st = os.lstat(p)
            if stat.S_ISDIR(st.st_mode):
                owned(p, st)
                continue
            if not stat.S_ISREG(st.st_mode):
                raise RuntimeError("the build left %s, which is not a regular file (a link, device, FIFO or socket): "
                                   "refused, nothing cached" % os.path.relpath(p, src))
            owned(p, st)
            entries.append(os.path.relpath(p, src))
    # the copy's modes are set, never left to the harness's umask: directories 0755, files 0755 when the producer made
    # them executable and 0644 otherwise, so the producer user can run the kernel binary from the cache
    Path(dst).mkdir(parents=True, exist_ok=True)
    os.chmod(dst, 0o755)
    for rel in entries:
        q = Path(dst) / rel
        for d in reversed([x for x in q.parents if Path(dst) in x.parents]):
            if not d.is_dir():
                d.mkdir()
                os.chmod(d, 0o755)
        fd = os.open(os.path.join(src, rel), os.O_RDONLY | os.O_NOFOLLOW)
        with os.fdopen(fd, "rb") as fin, open(q, "wb") as fout:
            st = os.fstat(fin.fileno())
            if not stat.S_ISREG(st.st_mode):
                raise RuntimeError("%s changed type during the copy: refused" % rel)
            shutil.copyfileobj(fin, fout)
        os.chmod(q, 0o755 if st.st_mode & 0o100 else 0o644)


def reachable_dir(d, what):
    """Make directory d (with its parents) so the producer user can cross it: d, and each parent made for it here, gets
    traverse-only for others when the harness owns it (made under a 077 umask it is 0700); any directory the producer
    still cannot cross is named, a build error, never left to fail inside the sandbox."""
    made = [x for x in [d, *d.parents] if not x.exists()]
    d.mkdir(parents=True, exist_ok=True)
    for x in {d, *made}:
        st = os.stat(x)
        if st.st_uid == os.geteuid() and not st.st_mode & 0o001:
            os.chmod(x, stat.S_IMODE(st.st_mode) | 0o011)
    for anc in [d, *d.parents]:
        mode = stat.S_IMODE(os.stat(anc).st_mode)
        if not mode & 0o001:
            raise RuntimeError("the producer user cannot reach the %s: %s (mode %o) is not traversable by others"
                               % (what, anc, mode))


def build(tree, pin, mem, cache_dir, manifest):
    cargo, rustc = toolchain(pin)
    scratch = Path(pin["kernel"].get("build_scratch", "/var/tmp/rebuild-kernel"))
    reachable_dir(scratch, "build directory")   # the producer works in a directory under the scratch
    for anc in [scratch, *scratch.parents]:
        if (anc / ".cargo/config.toml").exists() or (anc / ".cargo/config").exists():
            raise RuntimeError("a cargo config at %s would apply to the build" % anc)
    b = Path(tempfile.mkdtemp(prefix="kernel-", dir=scratch))
    try:
        # every copy keeps a link as a link (never its target), and the copy is then read for links: check_tree saw
        # none, so one here means the tree changed after the check, and the build refuses before anything is chowned
        for f in ("Cargo.toml", "Cargo.lock"):
            shutil.copyfile(tree / f, b / f, follow_symlinks=False)
        for d in mem:
            try:
                ps = files_under(d)
            except Refused as e:
                raise RuntimeError("the tree changed after the check: %s" % e) from None
            for p in ps:
                q = b / p.relative_to(tree)
                q.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(p, q, follow_symlinks=False)
        if (tree / "vendor").is_symlink():
            raise RuntimeError("the tree changed after the check: vendor/ is a symlink")
        if (tree / "vendor").is_dir():
            shutil.copytree(tree / "vendor", b / "vendor", symlinks=True)
        for dirpath, dirnames, filenames in os.walk(b):
            for n in dirnames + filenames:
                if os.path.islink(os.path.join(dirpath, n)):
                    raise RuntimeError("the tree changed after the check: %s is a symlink in the build's copy"
                                       % Path(dirpath, n).relative_to(b))
        # the copy is what cargo reads, so it must be what check_tree passed and cache_key hashed: a vendor/ swapped for
        # a directory link between the is_symlink() test and copytree is followed by copytree and leaves no link behind
        if vendor_sha(b) != pin["kernel"]["vendor_sha256"]:
            raise RuntimeError("the tree changed after the check: the build's copy of vendor/ is not the pinned vendor")
        hashed = dict(reversed(l.split("  ", 1)) for l in manifest.splitlines()[4:])
        copied = {q.relative_to(b).as_posix(): q for q in files_under(b)}
        if "rust-toolchain.toml" not in copied:   # hashed for the key; copied only as a root [package]'s member
            hashed.pop("rust-toolchain.toml", None)
        differ = sorted(set(copied) ^ set(hashed)) or sorted(r for r, q in copied.items()
                                                             if sha_bytes(q.read_bytes()) != hashed[r])
        if differ:
            raise RuntimeError("the tree changed after the check: the build's copy is not what cache_key hashed (%s)"
                               % ", ".join(differ))
        import pwd
        pw = pwd.getpwnam(run_oracle.SANDBOX_USER[0])
        root = os.geteuid() == 0
        if root:
            target, home = b / "target", b / ".cargo-home"
            home.mkdir()
            for dirpath, dirnames, filenames in os.walk(b):
                for n in [dirpath] + [os.path.join(dirpath, x) for x in filenames]:
                    os.chown(n, pw.pw_uid, pw.pw_gid)
        else:
            # a harness that is not root cannot give the tree away. The inputs stay the harness's, readable (0755/0644)
            # and writable by no one else. The two places cargo writes are made by the producer user itself, 0755, in w:
            # w is sticky 1777 only while the producer makes them, then the harness's 0755 again; both must then be the
            # producer's own directories and w must hold nothing else (another local user who raced into w refuses
            # the build). Nothing the build reads or writes is world-writable.
            for dirpath, dirnames, filenames in os.walk(b):
                os.chmod(dirpath, 0o755)
                for x in filenames:
                    os.chmod(os.path.join(dirpath, x), 0o644)
            w = b / "w"
            w.mkdir()
            os.chmod(w, 0o1777)
            target, home = w / "target", w / "home"
            mk = subprocess.run(run_oracle.sandbox_prefix() + ["/bin/mkdir", "-m", "0755", "--", str(target),
                                                                str(home)], capture_output=True, timeout=600)
            os.chmod(w, 0o755)
            got = sorted(os.listdir(w))
            for d in (target, home):
                st = os.lstat(d) if os.path.lexists(d) else None
                if got != ["home", "target"] or st is None or not stat.S_ISDIR(st.st_mode) or st.st_uid != pw.pw_uid \
                        or st.st_mode & 0o7777 != 0o755:
                    raise RuntimeError("the build's writable directories are not the producer user's own 0755 "
                                       "directories, alone in their parent (%s): refused (the producer's mkdir exited "
                                       "%d: %s)" % (", ".join(got), mk.returncode,
                                                    mk.stderr.decode("utf-8", "replace").strip()[-300:] or "no output"))
        env = ["PATH=%s:/usr/bin:/bin" % cargo.parent, "HOME=%s" % b, "CARGO_HOME=%s" % home, "RUSTC=%s" % rustc,
               "CARGO_TARGET_DIR=%s" % target, "CARGO_NET_OFFLINE=true"]
        # the vendored source and offline mode as arguments, never a config file anyone could sit beside
        build_cmd = [str(cargo), "build", "--locked", "--offline", "--release",
                     "--config", 'source.crates-io.replace-with="vendored"',
                     "--config", 'source.vendored.directory="%s"' % (b / "vendor"), "--config", "net.offline=true"]
        if not root:
            build_cmd = ["/bin/sh", "-c", 'umask 022 && exec "$@"', "sh"] + build_cmd
        cmd = run_oracle.sandbox_prefix() + ["/usr/bin/env", "-i", *env] + build_cmd
        proc = subprocess.run(cmd, cwd=b, capture_output=True, timeout=3600)
        if proc.returncode != 0:
            raise RuntimeError("cargo build failed (exit %d): %s" % (proc.returncode, proc.stderr.decode("utf-8", "replace")[-400:]))
        rel = target / "release"
        if not rel.is_dir():
            raise RuntimeError("cargo build left no target/release")
        tmp = Path(str(cache_dir) + ".partial")
        shutil.rmtree(tmp, ignore_errors=True)
        reachable_dir(tmp.parent, "cache")   # the producer later runs the kernel from the cache entry
        tmp.mkdir()
        os.chmod(tmp, 0o755)   # the cache entry the producer later reads the kernel from
        copy_regular_only(rel, tmp / "release", owner_uid=pw.pw_uid)
        return tmp
    finally:
        if os.geteuid() != 0:
            # what cargo wrote is the producer user's, which the harness may not delete: remove it as that user
            subprocess.run(run_oracle.sandbox_prefix() + ["/bin/rm", "-rf", "--", str(b / "w" / "target"), str(b / "w" / "home")],
                           capture_output=True, timeout=600)
        shutil.rmtree(b, ignore_errors=True)


# ---- the --rules mode (R1 to R5 of the opening text): the tree rules of check_tree, every refusal, nothing after ----

NOT_HELD = ("rust_channel", "vendor_sha256", "build_allow")   # the pin's three tests, in check_tree's order
MEMBER_RULES = "the rules that walk members (the source rules, the members' build-script test and their manifest rule)"


def walk_all(root, skip=SKIP_DIRS):
    """files_under, reading on past a link: (the regular files and the files it lists, every link's refusal text)."""
    out, links = [], []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d not in skip)
        for d in list(dirnames):
            if (Path(dirpath) / d).is_symlink():
                links.append("symlink %s (the build inputs are regular files only)" % (Path(dirpath) / d).relative_to(root))
                dirnames.remove(d)
        for f in sorted(filenames):
            p = Path(dirpath) / f
            if p.is_symlink():
                links.append("symlink %s (the build inputs are regular files only)" % p.relative_to(root))
                continue
            out.append(p)
    return out, links


def off_form(e):
    """What a reader met, for a line of the --rules mode: the fault's kind and its text (an OSError by its strerror,
    so no absolute path of the host is printed)."""
    if isinstance(e, OSError) and e.strerror:
        return "%s: %s" % (type(e).__name__, e.strerror)
    return "%s: %s" % (type(e).__name__, e)


def rules_read(tree, pin, head, src):
    """check_tree's rules, each run to its end and each under its own guard: the lines of the --rules mode, as (kind,
    text), kind one of REFUSED, NOT-RUN and NOT-HELD, in R2's order. Each REFUSED text a rule gives is the text the
    build path's Refused carries; a rule that meets an input off its form (where the build path would end in a fault)
    gives one REFUSED line naming what it met, and the mode goes on to the next rule. The tree-wide lines are appended
    to head as they come and the source rules' lines, with their sort key, to src, so a caller holds every line found
    before a fault of the mode's own."""
    k = pin["kernel"] if pin else None

    def refused(text):
        if ("REFUSED", text) not in head:
            head.append(("REFUSED", text))

    def guard(where, rule, f, *xs):
        """One rule on one input under its own guard: (True, its value), or (False, the refusal's text)."""
        try:
            return True, f(*xs)
        except Refused as e:
            refused(str(e))
            return False, str(e)
        except Exception as e:   # an input off its form: one line for it, never a traceback (R2, R4)
            why = "%s: %s met it off its form (%s)" % (where, rule, off_form(e))
            refused(why)
            return False, why

    def rel_of(d):
        return "Cargo.toml" if d == tree else (d.relative_to(tree) / "Cargo.toml").as_posix()

    ok, walked = guard(".", "the tree walk", walk_all, tree, {".git", "target"})
    files, links = walked if ok else ([], [])
    for p in files:
        rel = p.relative_to(tree).as_posix()

        def config_patch(p=p, rel=rel):
            if p.parent.name == ".cargo" and p.name in ("config", "config.toml"):
                refused("%s: a cargo config in the tree (it could name a rustc wrapper, runner or linker)" % rel)
            if p.name == "Cargo.toml":
                m = load_toml(p)
                if "patch" in m or "replace" in m:
                    refused("%s: [patch] or [replace] (the lockfile and the vendored sources are the only sources)"
                            % rel)
        guard(rel, "the cargo-config and [patch] rule", config_patch)
    for t in links:
        refused(t)
    tc = tree / "rust-toolchain.toml"

    def toolchain_rule():
        if not tc.is_file():
            refused("no rust-toolchain.toml (P0-1 pins the exact toolchain)")
            return
        t = load_toml(tc).get("toolchain") or {}
        if k is None:
            if set(t) - {"channel", "components", "profile"}:   # the override half needs no pin
                refused("rust-toolchain.toml must name exactly channel (the pin's, not handed) (no path or other "
                        "override)")
        elif set(t) - {"channel", "components", "profile"} or t.get("channel") != k["rust_channel"]:
            refused("rust-toolchain.toml must name exactly channel %s (no path or other override)" % k["rust_channel"])
    guard("rust-toolchain.toml", "the toolchain rule", toolchain_rule)
    if k is None:   # one line, the file there or not (R3)
        head.append(("NOT-HELD", "rust_channel: no pin was handed"))
    if k is None:
        head.append(("NOT-HELD", "vendor_sha256: no pin was handed"))
    else:
        def vendor_rule():
            v = vendor_sha(tree)
            if v != k["vendor_sha256"]:
                refused("vendor/ is not the pinned vendor (sha %s, pin %s)" % (v[:12], k["vendor_sha256"][:12]))
        guard("vendor/", "the vendor rule", vendor_rule)
    vendored = {}
    vdir = tree / "vendor"
    ok, cms = guard("vendor/", "the vendor reader", lambda: sorted(vdir.glob("*/Cargo.toml"))
                    if vdir.is_dir() and not vdir.is_symlink() else [])
    for cm in cms if ok else []:
        def vendored_one(cm=cm):
            m = load_toml(cm)
            vendored[crate_id(m)] = (cm.parent, m)
        guard(cm.relative_to(tree).as_posix(), "the vendor reader", vendored_one)

    def lock_rule():
        if not (tree / "Cargo.lock").is_file():
            refused("no Cargo.lock (--locked needs it)")
            return
        pkgs = load_toml(tree / "Cargo.lock").get("package") or []
        if not isinstance(pkgs, list):
            refused("Cargo.lock: [[package]]: the lock rule met it off its form (a %s, not a list of tables)"
                    % type(pkgs).__name__)
            return
        for i, pkg in enumerate(pkgs, 1):
            where = "Cargo.lock: [[package]] %d" % i
            if not isinstance(pkg, dict):
                refused("%s: the lock rule met it off its form (a %s, not a table)" % (where, type(pkg).__name__))
                continue

            def lock_one(pkg=pkg):
                if pkg.get("source") and "%s@%s" % (pkg["name"], pkg["version"]) not in vendored:
                    refused("%s@%s comes from %s and is not vendored at that version" % (pkg["name"], pkg["version"],
                                                                                        pkg["source"]))
            guard(where, "the lock rule", lock_one)
    guard("Cargo.lock", "the lock rule", lock_rule)
    ok, root_m = guard("Cargo.toml", "the manifest reader", load_toml, tree / "Cargo.toml")
    why, mem = (None, None) if ok else (root_m, None)
    root_m = root_m if ok else None
    if root_m is not None:
        ok, v = guard("Cargo.toml", "the members' reader", members, tree, root_m)
        mem, why = (v, None) if ok else (None, v)
    if mem is None:
        head.append(("NOT-RUN", "members: %s: the workspace's members cannot be read (%s)" % (MEMBER_RULES, why)))
    else:
        guard("members", "the source rules", rules_sources, tree, mem, src)
    allow = set(k.get("build_allow") or []) if k else set()
    if k is None:
        head.append(("NOT-HELD", "build_allow: no pin was handed"))
    else:
        for d in mem or []:
            def allow_member(d=d):
                m = root_m if d == tree else load_toml(d / "Cargo.toml")
                if not isinstance(m.get("package"), dict):
                    return   # no package table, or one of another kind: the manifest rule's, below
                if (has_build_script(d, m) or is_proc_macro(m)) and crate_id(m) not in allow:
                    refused("workspace crate %s has a build script or is a proc-macro, and is not on the pin's "
                            "build_allow" % crate_id(m))
            guard(rel_of(d), "the build-script test", allow_member)
        for cid, (d, m) in vendored.items():
            def allow_vendored(cid=cid, d=d, m=m):
                if (has_build_script(d, m) or is_proc_macro(m)) and cid not in allow:
                    refused("vendored crate %s has a build script or is a proc-macro, and is not on the pin's "
                            "build_allow" % cid)
            guard((d.relative_to(tree) / "Cargo.toml").as_posix(), "the build-script test", allow_vendored)
    for f in ROOT_FILES:
        def root_file(f=f):
            if os.path.lexists(tree / f) and not stat.S_ISREG(os.lstat(tree / f).st_mode):
                refused("%s: manifest-closed: not a regular file (a link or another kind of file; the root files the "
                        "build reads are read with lstat and never followed)" % f)
        guard(f, "the manifest rule", root_file)
    if root_m is not None:
        for d in [tree] + [x for x in mem or [] if x != tree]:
            def manifest_one(d=d):
                m = root_m if d == tree else load_toml(d / "Cargo.toml")
                on = isinstance(m.get("package"), dict) and crate_id(m) in allow
                found = manifest_breaches(tree, m, d == tree, on)
                if k is None and not on:   # without the pin, a form only build_allow admits is the NOT-HELD line's
                    loose = manifest_breaches(tree, m, d == tree, True)
                    found = found if found == loose else loose
                for w in found:
                    refused("%s: manifest-closed: %s" % (rel_of(d), w))
            guard(rel_of(d), "the manifest rule", manifest_one)
        for d in mem or []:
            def name_one(d=d):
                m = root_m if d == tree else load_toml(d / "Cargo.toml")
                pkg = m.get("package")
                if pkg is not None and not isinstance(pkg, dict):
                    return   # `package` is not a table: refused above
                w = "no `package` table (a member's manifest holds a package table with a name)" if pkg is None else \
                    "no `package.name` (a member's manifest holds a package table with a name)" if "name" not in pkg \
                    else "`package.name` is empty" if pkg["name"] == "" else None
                if w:
                    refused("%s: manifest-closed: %s" % (rel_of(d), w))
            guard(rel_of(d), "the package name test", name_one)
    return head + [line for _, line in sorted(src, key=lambda x: x[0])]


def rules_sources(tree, mem, out):
    """The include rule and the attribute rule over every .rs file of every member, each to its end, appended to out
    as ((path, line, byte, order), (kind, text)). A file the white-space rule refuses gets that line and one NOT-RUN
    line; a file that cannot be read, or that a rule meets off its form, gets one REFUSED line naming what it met, its
    lines found before that kept, and the next file is read."""
    seen, listing = set(), {}
    counts = {"accepted": 0, "skipped": 0, "comment_read": 0, "bare": 0}
    for d in mem:
        try:
            files = walk_all(d)[0]
        except Exception as e:
            rel = (d.relative_to(tree).as_posix() or ".")
            out.append(((rel, 0, -2, 0), ("REFUSED", "%s: the source rules met it off its form (%s)"
                                          % (rel, off_form(e)))))
            continue
        for p in files:
            if p.suffix != ".rs" or p in seen:
                continue
            seen.add(p)
            rel = p.relative_to(tree).as_posix()
            mine = []
            try:
                data = p.read_bytes()
            except OSError as e:
                out.append(((rel, 0, -2, 0), ("REFUSED", "%s: the source rules: it cannot be read (%s)"
                                              % (rel, off_form(e)))))
                continue
            try:
                member = max((m for m in mem if m == p.parent or m in p.parents), key=lambda m: len(m.parts))
                listed = listing.get(member)
                if listed is None:
                    listed = listing[member] = set(walk_all(member)[0])
                ws = white_space(data)
                if ws:
                    mine.append(((rel, ws[0], -1, 0), ("REFUSED", "%s:%d: white-space: %s" % (rel, ws[0], ws[1]))))
                    mine.append(((rel, ws[0], -1, 1), ("NOT-RUN", "%s: the source rules past white-space" % rel)))
                    continue
                lines = data.split(b"\n")
                starts = [0]
                for line in lines:
                    starts.append(starts[-1] + len(line) + 1)
                spans = None
                for li, line in enumerate(lines):
                    lead = line[skip_blanks(line, 0):]
                    if lead.startswith(b"//") and b'"' not in line and b"*/" not in line:
                        continue
                    for s, rule, why in sorted(line_findings(lines, li, data, starts, rel, p, member, listed, counts)):
                        mine.append(((rel, li + 1, s, 0), ("REFUSED", "%s:%d: %s: %s" % (rel, li + 1, rule, why))))
                    k = line.find(b"#")
                    while k >= 0:
                        if attribute_at(lines, li, k) == "":   # a refused extent is the path-attribute line above
                            if spans is None:
                                spans = pinned_spans(data, lines, starts, rel)
                            name = attribute_name(line, k, starts[li] + k, spans)
                            if name is not None:
                                mine.append(((rel, li + 1, k, 1), ("REFUSED", "%s:%d: attribute-closed: %s"
                                                                   % (rel, li + 1, name))))
                        k = line.find(b"#", k + 1)
            except Exception as e:   # a rule met the file off its form: one line for it, and on to the next file
                mine.append(((rel, 0, -2, 0), ("REFUSED", "%s: the source rules met it off its form (%s)"
                                               % (rel, off_form(e)))))
            finally:
                out.extend(mine)
    return out


RULES_OUTCOMES = ("clean", "refused", "not_run", "setup")   # --report's outcome set under --rules
NO_MANIFEST = "tree: every tree rule of check_tree and the pin's three tests: no Cargo.toml (the build path builds nothing)"


def say(text, file=None):
    """Every line the --rules mode prints, and only its lines, is written here, on one line: each byte of its
    UTF-8 (a name's undecodable bytes as they were) outside printable ASCII, and the backslash, in a backslash form
    (\\n, \\t, \\r, \\\\, else \\xHH); every other byte as it is. A name holding a line feed starts no line."""
    try:
        data = str(text).encode("utf-8", "surrogateescape")
    except UnicodeEncodeError:   # a surrogate no undecodable byte gave: its UTF-8 form, in backslash form below
        data = str(text).encode("utf-8", "surrogatepass")
    out = []
    for b in data:
        out.append(ONE_LINE.get(b) or (chr(b) if 0x20 <= b < 0x7F else "\\x%02x" % b))
    print("".join(out), file=file if file is not None else sys.stdout)


ONE_LINE = {0x0A: "\\n", 0x09: "\\t", 0x0D: "\\r", 0x5C: "\\\\"}


def run_rules(a) -> tuple:
    """The --rules mode: (exit, outcome, reason); it prints its lines and the closing line, and writes nothing."""
    def setup(why):
        say("build_kernel --rules: setup error: %s" % why)
        return 2, "setup", why
    if a.cache_root is not None or a.env_out is not None:
        return setup("--cache-root and --env-out are not taken with --rules (the mode builds and writes nothing)")
    tree = Path(a.tree).resolve()
    if not tree.is_dir():
        return setup("the tree %s is not a directory" % a.tree)
    pin = None
    if a.pin is not None:
        try:
            pin = json.loads(Path(a.pin).read_text(encoding="utf-8"))
            pin["kernel"]["rust_channel"], pin["kernel"]["toolchain_dir"], pin["kernel"]["vendor_sha256"]
        except (OSError, ValueError, KeyError, TypeError) as e:
            return setup("the pin has no usable kernel section (%s)" % e)
    fault = None
    if not (tree / "Cargo.toml").is_file():
        say("build_kernel: no Cargo.toml yet (P0-1 layout pending): nothing to build")
        lines = [("NOT-RUN", NO_MANIFEST)]
    else:
        head, src = [], []
        try:
            lines = rules_read(tree, pin, head, src)
        except Exception as e:   # a fault of the mode's own, past every rule's guard: a setup error, the page kept
            fault = "the mode ends in a fault (%s)" % off_form(e)
            lines = head + [line for _, line in sorted(src, key=lambda x: x[0])] + [
                ("NOT-RUN", "the rules not yet run: %s" % fault)]
    for kind, text in lines:
        say("%s %s" % (kind, text))
    n, m, h = (sum(1 for kind, _ in lines if kind == x) for x in ("REFUSED", "NOT-RUN", "NOT-HELD"))
    close = "build_kernel --rules: %d refused, %d not run, %d not held" % (n, m, h)
    say(close)
    if fault:
        return 2, "setup", fault
    return (1, "refused", close) if n else (1, "not_run", close) if m else (0, "clean", close)


OUTCOMES = ("built", "cached", "refused", "setup", "nothing")   # --report's closed outcome set


def write_report(path: str, rc: int, outcome: str, reason, outcomes=OUTCOMES) -> None:
    """--report FILE: {exit, outcome, reason}, written whole or not at all (a temporary file beside it, then os.replace)."""
    if outcome not in outcomes:
        raise ValueError("outcome %r is not one of %s" % (outcome, ", ".join(outcomes)))
    p = Path(path)
    tmp = p.with_name(p.name + ".partial")
    tmp.write_text(json.dumps({"exit": rc, "outcome": outcome, "reason": reason}, sort_keys=True) + "\n", encoding="utf-8")
    os.replace(tmp, p)


def run(a) -> tuple:
    """One build_kernel run: (exit, outcome, reason). Each line it prints is the line main() printed before --report."""
    tree = Path(a.tree).resolve()
    if not (tree / "Cargo.toml").is_file():
        print("build_kernel: no Cargo.toml yet (P0-1 layout pending): nothing to build")
        return 0, "nothing", None
    try:
        pin = json.loads(Path(a.pin).read_text(encoding="utf-8"))
        pin["kernel"]["rust_channel"], pin["kernel"]["toolchain_dir"], pin["kernel"]["vendor_sha256"]
    except (OSError, ValueError, KeyError, TypeError) as e:
        print("build_kernel: setup error: the pin has no usable kernel section (%s)" % e)
        return 2, "setup", "the pin has no usable kernel section (%s)" % e
    run_oracle.SANDBOX_USER[0] = pin.get("producer_user", "nobody")
    run_oracle.SANDBOX_HELPER[0] = pin.get("sandbox_helper")
    try:
        mem, vendored = check_tree(tree, pin)
        key, manifest = cache_key(tree, pin, mem)
    except Refused as e:
        print("REFUSED %s" % e)
        return 1, "refused", str(e)
    out = Path(a.cache_root) / key
    if (out / "KEY").is_file() and (out / "KEY").read_text(encoding="utf-8") == manifest and (out / "release").is_dir():
        print("build_kernel: cached %s (%d members, %d vendored crates)" % (key[:16], len(mem), len(vendored)))
        outcome = "cached"
    else:
        try:
            tmp = build(tree, pin, mem, out, manifest)
        except (RuntimeError, OSError, subprocess.TimeoutExpired) as e:
            shutil.rmtree(Path(str(out) + ".partial"), ignore_errors=True)
            print("build_kernel: build error: %s" % e)
            return 2, "setup", "build error: %s" % e
        (tmp / "KEY").write_text(manifest, encoding="utf-8")
        shutil.rmtree(out, ignore_errors=True)
        tmp.rename(out)
        print("build_kernel: built %s (%d members, %d vendored crates)" % (key[:16], len(mem), len(vendored)))
        outcome = "built"
    if a.env_out:
        with open(a.env_out, "a", encoding="utf-8") as f:
            f.write("KERNEL_TARGET=%s\n" % (out / "release"))
    return 0, outcome, None


def main(argv=None):
    args = sys.argv[1:] if argv is None else list(argv)
    if any(x == "--rules" or x.startswith("--rules=") for x in args):
        return main_rules(args)
    ap = argparse.ArgumentParser(description="REBUILD-001: build the Rust kernel in the producer sandbox.", allow_abbrev=False)
    ap.add_argument("--pin", required=True)
    ap.add_argument("--tree", required=True)
    ap.add_argument("--cache-root", required=True)
    ap.add_argument("--env-out")
    ap.add_argument("--report", help="write {exit, outcome, reason} here as JSON (outcome: %s)" % ", ".join(OUTCOMES))
    seen = [x.split("=", 1)[0] for x in args if x.startswith("--")]
    if len(seen) != len(set(seen)):   # a flag given twice is refused, never resolved to its last value
        ap.error("an option is given more than once: %s" % sorted({f for f in seen if seen.count(f) > 1}))
    a = ap.parse_args(args)
    rc, outcome, reason = run(a)
    if a.report:
        write_report(a.report, rc, outcome, reason)
    return rc


class RulesParser(argparse.ArgumentParser):
    """The mode's parser: its usage, help and error lines are written by say, each on one line (its usage and help
    are the parser's own lines; an error, which can quote an argument, is one line)."""
    def _print_message(self, message, file=None):
        if message:
            for line in message.rstrip("\n").split("\n"):
                say(line, file if file is not None else sys.stderr)

    def error(self, message):
        self.print_usage(sys.stderr)
        say("%s: error: %s" % (self.prog, message), sys.stderr)
        sys.exit(2)


def main_rules(args):
    """The --rules mode's own parser (the build path's is main's, unchanged): --tree, an optional --pin and --report;
    --cache-root and --env-out are parsed only to be refused, a setup error."""
    ap = RulesParser(description="REBUILD-001: the sealed build's tree rules, every refusal, nothing built.",
                     allow_abbrev=False)
    ap.add_argument("--rules", action="store_true", required=True)
    ap.add_argument("--tree", required=True)
    ap.add_argument("--pin")
    ap.add_argument("--cache-root")
    ap.add_argument("--env-out")
    ap.add_argument("--report", help="write {exit, outcome, reason} here as JSON (outcome: %s)"
                    % ", ".join(RULES_OUTCOMES))
    seen = [x.split("=", 1)[0] for x in args if x.startswith("--")]
    if len(seen) != len(set(seen)):   # a flag given twice is refused, never resolved to its last value
        ap.error("an option is given more than once: %s" % sorted({f for f in seen if seen.count(f) > 1}))
    a = ap.parse_args(args)
    rc, outcome, reason = run_rules(a)
    if a.report:
        write_report(a.report, rc, outcome, reason, outcomes=RULES_OUTCOMES)
    return rc


if __name__ == "__main__":
    sys.exit(main())
