#!/usr/bin/env python3
"""Clean-history gate. Every commit in a range, not only the tip, is checked, and any
commit carrying one of these is refused:

  key       a key shape: a private-key block header, an AWS access key id, a GitHub token, an OpenAI/OpenRouter-style
            `sk-` secret, a Stripe live key, a Slack token, or an assignment of a long literal to a name holding
            key/token/secret/password
  sealed    private evaluation markers configured by SEALED_SEG and SEALED_ROW. The gate reads matching
            path segments and added data lines. The supported extensions are .json, .jsonl, .csv, .yaml and
            .yml.
  customer  customer data: an e-mail address outside the allowed domains (ci/clean-history/ALLOWED-EMAIL-DOMAINS.txt), or
            a token whose sha256 is in the external customer-token hash list (option `--customer-tokens`, default
            /etc/rebuild-gate/CUSTOMER-TOKENS.sha256; hashes only, never committed in the tree)
  lane      a coordination record (rule name `lane`): a structured record body (`"record_type"` with
            FREEZE/VERDICT/DECISION/ASK), a literal `x-atlas-token` header, a `sha256:` record id beside `"addressee"`,
            or a coordination record reference: one to three words whose sha256 (lower case, single-spaced or hyphenated
            where joined by `_` or `-`) is in the external restricted-name hash list (option `--lane-names`, default
            /etc/rebuild-gate/LANE-NAMES.sha256; hashes only, never committed in the tree) followed by a five- or
            six-digit record number (not a decimal `.<digits>`, though a sentence full stop or file extension is caught),
            directly or across at most two filler words (verdict, decision, ask, freeze, record, records, passed, holds,
            refuted, any letter case) and either hyphen-joined (`<name>-12345`, `<name>-<filler>-12345`) or separated by
            whitespace and the marks `'s`, `:`, `,`, `#`, `(`, `_`, `/`, `.`, `=`, `[` (exactly what is matched:
            lane_refs). A word is a letter, then letters, digits and `-` (so `alpha-2` is one word); `_` inside a listed
            name is read as `-` or whitespace; `'s` is a mark only where it follows a word and is not followed by a
            letter, a digit or `-`; beside each word its tail after its last digit, leading `-` dropped, is hashed too
            (so `x7-name` reads as `name`); and where `'s` is a mark with whitespace after it, its letter is hashed too
            as the first of the words (so `xs's 41234` reads the name `s`, as the older rule read it).
            Where `lane_refs` does not fire on a line or path, a listed name from `--lane-names` standing alone with NO
            record number is also refused (`lane_standalone`) across added lines, added or renamed paths, commit
            messages and author/committer names whenever any hyphen- or underscore-delimited sub-span (normalizing `_`
            to `-`, including inside longer runs such as `<name>-work-001`, `<name>-12345`, `--<name>`, `<name>--`) has
            the shape of a numbered hyphenated name (`word-number`, one or more alphabetic segments ending in `-<digits>`)
            or one of the three zero-hit hyphenated shapes `A-A-A` (three alphabetic segments), `A-AN` (two segments,
            second mixing letters and digits) or `A-A-AN` (three segments, third mixing letters and digits); ordinary
            single words and two-word alphabetic hyphenations (`A-A`) are never refused standing alone.
            Independent of `--lane-names` (so it runs on seats and in the public history job), rule `lane` also refuses:
            (1) an undeclared unit-shaped name (an ASCII token of uppercase letters and digits joined by two or more
            hyphens and ending in a hyphen and digits, bounded away from ASCII letters and digits, a leading `[A-Z]-`,
            and a trailing all-caps `-(?:[A-Z0-9]+-)*[A-Z]`, so `_`, lowercase/digit hyphen prefixes such as `fix-` or
            `20261124-`, lowercase/hex hyphen suffixes such as `-notes.md` or `-a801af0b`, and double hyphens `--` do
            not hide an edge) on an added line, an added or renamed path, a commit message line or an author/committer
            name, whenever that token matches none of the anchored patterns in the pinned manifest's `unit_token_families`
            (a list of full-match regex strings `^...$`) and does not stand in the tree of the commit's first parent
            (a root commit has an empty parent tree); commits that are ancestors of the pinned manifest's optional
            `unit_token_floor` commit are passed over by this check (and counted on stdout; a floor that is not a commit
            of the repository is a setup error in both commit and `--tree` modes, and a floor that is not an ancestor of
            the checked head prints an explicit notice); in `--tree` mode this check is not run and the final stdout
            line states so; and
            (2) a revision-of-a-block phrase (the word `block`, optionally possessive `'s`, separated by whitespace,
            `-`, `_` or `/` from `rev`, `rev.`, `revision` or `revisions`, in any letter case, bounded away from ASCII
            letters and digits with only the exact two manifest key names `block_revision_exempt_commits` and
            `block_revision_exempt_tree` excepted) on an added line, an added or renamed path, a commit message line, an
            author/committer name or a `--tree` line/path.
            Not established (by class):
            - Class A (coordination record references and standalone listed names): single-word or two-word alphabetic
              (`A-A`) listed names standing alone without a record number; wrapping marks around a single-word or `A-A`
              listed name before a record number (backticks, quotes, parentheses, space-hyphen ` - `, semicolons);
              spaces, slashes or dots inside a numbered listed name (`<word> 1 12345`, `<word>/1`, `<word>.1`) or
              attached alphanumeric suffixes (`<word>-1s`, `<word>-1v2`); a listed name holding a digit written directly
              after a digit or prefix holding one (only the tail after the last digit is hashed); author/committer e-mail
              local-parts (e-mail addresses are checked only against allowed domains and customer-token hashes); a
              standalone listed name sharing the exact line of an immutable historical commit dropped by
              `lane_ref_exempt_commits` (`lane_standalone` is gated behind `elif`); without `--lane-names`, Class A does
              not run (bare five- or six-digit numbers in commit messages are still caught by the message-number rule);
              one standing comment line in `kernel/src/pysyn/modules.rs` exempted by exact count in `lane_ref_exempt_tree`
              (and in `lane_ref_exempt_commits` for its two historical commits) until its scrub deletes both the line and
              the exemptions.
            - Class B (undeclared unit-shaped names): lowercase or mixed-case spellings; non-hyphen separators (`_`, `/`,
              `.`); single-hyphen tokens (`WORD-1`); trailing all-caps non-digit hyphen suffixes (`WORD-WORD-1-NOTES`,
              excluded so standing all-caps aliases ending in `-TIE` are not split); author/committer e-mail local-parts;
              tokens split across line breaks; tokens already standing in the first parent's tree (passed by design);
              commits at or below `unit_token_floor`; and `--tree` mode (no parent commit to test novelty against).
            - Class C (house revision phrases): left-out general phrases (`"Revision N"`, `"Rev N"`, `"narrowing N"`,
              which main already holds in `grammar/`, `publish_carry` and `premises/footings` and are left to review
              outside this tool); inverted word order (`"revision of the block"`, `"rev 3 of block"`); punctuation
              separators (`"block: revision"`, `"block, revision"`, `"block.revision"`, `"block (revision 2)"`); glued
              digits or shorter abbreviations (`"block rev2"`, `"block-rev2"`, `"block_revision2"`, `"block r2"`);
              intervening words (`"block's 2nd revision"`); non-ASCII apostrophes; phrases split across line breaks; and
              18 standing comment lines in `ci/tools/contributed_admit.py` exempted by exact count in
              `block_revision_exempt_tree` (and in `block_revision_exempt_commits` for the two historical commits that
              wrote them) until their scrub deletes both the lines and the exemptions.
            - Cross-cutting and `--tree` exemptions: non-UTF-8 encodings, compressed payloads, deliberate obfuscation,
              and absent manifest keys (which default to strict empty sets/no floor rather than setup error). Exact-count
              `--tree` exemptions (`block_revision_exempt_tree`, `lane_ref_exempt_tree`) pin file path and count rather
              than line numbers or digests, so in `--tree` mode alone a different set of lines of the same count in that
              file would satisfy the count; `--tree` therefore stands beside `--range` (which keys commit exemptions
              strictly to immutable 40-hex commit SHAs and never applies `--tree` exemptions).
            Work that would establish any of the above: review of the diff by hand (and the planned scrubs for the two
            standing tree files).
            The pinned manifest may exempt exact `(commit, path)` findings of one commit by exact count:
            `lane_ref_exempt_commits` (for record-reference findings, file paths only),
            `lane_standalone_exempt_commits` (for standalone restricted-name findings, file paths or `"<commit>"`), and
            `block_revision_exempt_commits` (for revision-of-a-block phrase findings, file paths or `"<commit>"`), each
            entry `{commit: the full 40-hex sha, path, count: a positive whole number, reason}`, and in `--tree` mode
            only `lane_ref_exempt_tree` and `block_revision_exempt_tree`, each entry `{path, count: a positive whole
            number, reason}` (a missing or extra field, a short id, a pattern, a duplicate key, a count that is not a
            positive whole number, a non-object manifest or a key that is not a list is a setup error). Lines that predate
            the rule and have since left the file stay in history, which is never rewritten. The findings are dropped
            only when the findings of that exact reason in that path number exactly the count: more or fewer, and every
            one of them is reported. A finding of any other rule, or in any other path, is reported as before; `--tree`
            applies no commit-exemption entry; the manifest in the checkout under test is never read for it, and a named
            manifest absent from disk is a setup error. The final line states every exemption count applied and how many
            commits were passed over by `unit_token_floor`, and each applied entry prints its own line before the final
            line and is listed in the report.
  oracle    an oracle input or result, which stays on the suite hosts: oracle-out/, compare-*.json, *.detail.json,
            SET-MANIFEST*.json, LANDINGS.jsonl, *.reading.json, *.reach.json. The one exception is a directory named
            in `oracle_public_roots` of the GATE's pinned boundary manifest (each `oracle/<name>/`, never oracle/
            itself): synthetic inputs written for the purpose and the reference projections of them, which are the
            specification the kernel is built against. It is exempt from this rule only; every other rule reads it.
  corpus    a corpus row id or repository slug: an entry of the external corpus-id list (option `--corpus-ids`, default
            /etc/rebuild-gate/sealed/CORPUS-IDS.txt; plain, one per line: row ids and owner/name slugs), matched
            whole-token and case-insensitively, never as a substring; a list that begins with a byte-order mark is a
            setup error (its first id could never match). A token is a run of letters, digits and
            `._:/-`; it matches when the token, any part of it split at `/` or `:` (with or without its `.` suffixes),
            or any two adjacent such parts joined by `/` (an owner/name slug inside a URL or a path) is in the list.
            It reads every added line, every added or renamed path, and the commit's message and author and
            committer names, anywhere in the tree. The list is never hashed into the tree or exposed to contributors: short ids would reverse
            from any hash, so the check runs only when that external file is present at the default or `--corpus-ids`
            path; any path carrying a matched id is redacted in findings rather than printed. Without the list the rule
            is reported as not checked. No real corpus row,
            private evaluation data or customer data may appear under an oracle public root.
  host      an IP address literal the shared rule ci/tools/iplit.py refuses: any address outside the documentation
            ranges, except loopback and unspecified as bare rule text; loopback in a connectable form (URL, host:port,
            after @, localhost:<port>); a non-canonical IPv4 spelling in a connectable position. A removal in a later
            commit leaves the address in history, so the sets are fixed in that code, not read from any manifest a
            commit could edit. The only exceptions are
            the exact paths in `ip_literal_exempt` of the GATE's pinned boundary manifest (--pinned-manifest, default
            the manifest beside this gate copy: a self-test's planted addresses), and the exact (commit, path) pairs
            in its `ip_literal_exempt_commits` (each {commit: the full 40-hex sha, path, reason}: that one commit's
            added lines in that one path, a fixture that predates the rule; the same path in any other commit is
            still read, and --tree reads every line), for this rule only; the manifest in the checkout under test is
            never read for it.
  metadata  the commit itself, not only its diff: an author or committer e-mail outside the allowed domains, a host
            name (a `.local`, `.lan`, `.internal` or `.home` name, or a literal `atlas@` address), or a disallowed
            coordination word in an author or committer name (literal `atlas` or `lane`); and in the message, every rule
            above (key shapes, e-mail addresses, customer tokens, coordination records, IP literals) plus a number, as
            below, that is no git file mode and
            stands outside every code span, or a `sha256:` record id. A number is a run of decimal digits, as long as it
            can be made, five or six long, with no ASCII letter, no digit and no underscore directly before or after it;
            a digit is any character Python's regular expressions take for a decimal digit, the digits of other scripts
            among them. So a run of four, or of seven and more, holds no number, nor does a run inside a commit id or a
            digest, where a letter or a digit stands beside it. A line of the message (as str.splitlines splits it) is
            refused where it holds a number that is neither one of the five git file modes 040000, 100644, 100755,
            120000 and 160000, written so in ASCII digits, nor inside a code span. On each line backticks pair from the
            left, the first with the second and the third with the fourth; a last backtick with no partner opens a span
            that never closes, so a number after it is outside every span. A line that holds a `sha256:` record id
            (`sha256:` then 64 lower-case hex digits, with no word character, a letter, a digit or an underscore of any
            script as Python's regular expressions read one, directly before or after it) is refused as well, inside a
            code span or not; a line with both gives two findings, the number's first. Not established: that a record's
            number written with a separator between its digits, in words, or in a code span is seen; the rule reads
            digits standing together outside a code span. Work that would establish it: none in the tool; the readers of
            a change read its messages. Not established: that a number of four digits is no record's or pull request's
            of a private repository. Work that would establish it: a rule of its own, with the list of what a four-digit
            number may be. Not established: that a five- or six-digit number that is a count or a port and stands
            outside a code span should be refused; it is refused, and the reason says how to write it. Work that would
            establish it: none planned. Not established: that the rule on file content sees a record's number on a
            hosted runner; it needs a list that only a host holds. Work that would establish it: a run of this gate in
            the place that holds that list.
            The pinned manifest may exempt this rule's one committer-address finding of a named commit: the exact
            entries of `metadata_exempt_commits` of the GATE's pinned boundary manifest (--pinned-manifest; each
            exactly {commit: the full 40-hex sha, lower case, who: the one word `committer`, reason: a text with a
            letter in it}; a key that is not a list, a missing or extra field, a short id, any other `who` (`author`
            among them: the exemption is of the committer's address and no wider) or the same commit twice is a setup
            error; an absent key is an empty list). The key is read and held to its form on every run, and applied only
            on asking and only over a whole history: with --all and --apply-metadata-exempt (the flag with --range or
            --tree is a setup error). Then a named commit's finding `committer e-mail outside the allowed domains`
            (path `<commit>`, line 0) is dropped, and nothing else of that commit: its author's address, a host name, a
            disallowed word (`atlas` or `lane`) in a name, every finding of its message and every finding of its diff are reported as before.
            An entry whose commit is not judged in the run, or whose finding is not there, does nothing and prints
            nothing. Each entry applied prints one line after the lines of the other exemptions applied and before the
            final line, in the order of the commit ids; the report gives `metadata_exempt_commits` (the commits read,
            sorted) and `metadata_exempt_commits_applied`. The final line is unchanged; its count of refused commits is
            of what stands after the drop. The manifest in the checkout under test is never read for it.

    python3 -I -B ci/tools/clean_history.py --range BASE..HEAD | --all | --tree  [--repo DIR] [--out clean-history.json]
        [--customer-tokens FILE] [--lane-names FILE] [--corpus-ids FILE] [--pinned-manifest GATE/ci/boundary/BOUNDARY.json]
        [--require-lists NAMES] [--apply-metadata-exempt (with --all only)]

The three lists (customer-tokens, lane-names, corpus-ids: each list's option name without its dashes) are read once,
before any commit. An entry is a line that is not blank and does not start with `#`. A list is present when its path
is a file (Path.is_file, as before); a present list that cannot be read or decoded as UTF-8 is a setup error, and so is
a present hash list (customer-tokens, lane-names) with a line that is not exactly 64 hex digits (either case): the
refusal says `malformed` and gives the count of such lines, never a line. A present corpus-id list (plain) whose text
begins with a byte-order mark is a setup error too: the refusal says `malformed` and that it begins with a byte-order
mark, never an entry. --require-lists names lists that must be
present, readable and hold at least one entry (a comma list of list names; a name given twice counts once; an empty
value or an unknown name is a setup error; the option may be given more than once, and every value counts: the lists
any of them names are all required, so a second use never drops the first); otherwise the run stops before any commit is read, with one line naming
the list's option and the class `absent`, `unreadable` or `empty`. Without it a list that is absent or holds no entry
is not checked, as before. The report's `lists` gives each list's state (checked when it holds at least one entry,
else not_checked), its entry count (null when no file was read) and, for the two hash lists, the sha256 of the file's
bytes (null when no file was read); `not_checked` names the lists that were not checked; a stdout line before the
final count says which lists were checked. "Checked" says the list was read against every added line of every file
in the range, text or not, and its added paths and messages where its rule reads them; it says nothing of lines the
range does not add. No entry is ever printed or written.
The first stdout line of every run past argument parsing is `clean_history: gate tool sha256 <hex>`, the sha256 of
the bytes of this running file, also written at gate.tool_sha256 in the report.

Each commit is diffed against its first parent (a root commit against the empty tree); only ADDED lines and added or
renamed paths are checked, so a commit that removes a violation is not refused for it (the earlier commit still is).
The content rules read every added line of every added, changed or renamed file, whatever git would call the file: the
diff that feeds them is taken with --text, --no-textconv and --no-ext-diff, so a NUL byte in the file, an attributes
file (at any depth, committed earlier or in the same commit) that marks the path `-diff` or `binary` or names a macro
or a diff driver, and a driver's textconv or external command change nothing it prints; a line ends at a line feed
only (a carriage return stays inside its line), and a path git prints quoted (a byte outside printable ASCII, a tab,
a quote) is unquoted before it is read. The paths are listed NUL-separated (-z), never quoted. The allowed-domains file
is read with --no-textconv; replace refs are never followed (--no-replace-objects).
The patch is read by its structure, never by what a line begins with: it is taken with no context lines, so after a
hunk header `@@ -a,b +c,d @@` come exactly b removed lines and d added lines (a count left out is 1; the marker line
that says a file has no final line feed is not counted). Inside a hunk every line that starts with a plus sign is an
added line and is read, whatever follows the plus sign (more plus signs, a space, `b/` and a path); a file
header (`+++ b/<path>`) is looked for only before a file's first hunk and after a hunk's counted lines are used up. A
patch that does not fit (a count that runs past the patch's end, a line inside a hunk that starts with neither sign nor
the marker, a line outside a hunk that starts with a sign and is no file header) is a setup error naming the commit,
never a line: it is never read as far as it goes and passed. The two diff calls name their prefixes (--src-prefix=a/,
--dst-prefix=b/), so neither diff.noprefix nor diff.mnemonicPrefix changes the header lines.
Before any other git call the tool reads `git --version` once; a version it cannot read, or one older than 2.28.0, is a
setup error. The floor is set by --no-relative, the newest option the tool passes: it countermands diff.relative, and
both came in git 2.28.0 (the other options are older). A git call that fails for any other reason is a setup error
naming the git sub-command and the commit.
Each commit's author, committer and message are checked too (`metadata`, path `<commit>`, line = the message line).
--tree judges the tree at HEAD as if one commit added every file: today's rules over every line, so a rule that came
after a line was added still reads it. It checks no metadata (the range run judges each commit's own).
A finding prints `REFUSED <commit> <rule> <path>:<line>`; the matched text is never printed or written, and a path that
itself carries a corpus row id is shown as `<a path carrying a corpus row id>`. Exit 0 when
every commit is clean, 1 when any is refused, 2 on a setup error. Stdlib only."""
from __future__ import annotations

import argparse
import functools
import hashlib
import ipaddress
import json
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import iplit  # noqa: E402  the one IP-literal rule both guards apply

DASH5 = "-" * 5
KEY_RULES = (
    ("private key block", re.compile(DASH5 + r"BEGIN (?:RSA |EC |DSA |OPENSSH |ENCRYPTED |PGP )?PRIVATE KEY" + DASH5)),
    ("AWS access key id", re.compile(r"\b(?:AKIA|ASIA)[0-9A-Z]{16}\b")),
    ("GitHub token", re.compile(r"\bgh[pousr]_[A-Za-z0-9]{36,}\b|\bgithub_pat_[A-Za-z0-9_]{60,}\b")),
    ("sk- secret", re.compile(r"\bsk-(?:or-v1-|proj-|ant-)?[A-Za-z0-9_\-]{24,}\b")),
    ("Stripe live key", re.compile(r"\b(?:sk|rk|pk)_live_[A-Za-z0-9]{16,}\b")),
    ("Slack token", re.compile(r"\bxox[abprs]-[A-Za-z0-9\-]{10,}\b")),
    ("secret assignment", re.compile(r"(?i)\b[\w.-]*(?:api[_-]?key|token|secret|passw(?:or)?d)[\w.-]*\s*[:=]\s*[\"']"
                                     r"(?=[A-Za-z0-9+/=_\-]{24,}[\"'])(?=[^\"']*\d)(?=[^\"']*[A-Za-z])[A-Za-z0-9+/=_\-]{24,}[\"']")),
)
SEALED_SEG = re.compile(r"(?i)(?:^|/)[^/]*(?:held[-_]?out|trial-heldout|sealed)[^/]*(?:/|$)")
DATA_EXT = (".json", ".jsonl", ".csv", ".yaml", ".yml")
SEALED_ROW = re.compile(r"(?i)\"(?:held_out|heldout|sealed)\"\s*:\s*true|\"split\"\s*:\s*\"(?:held_out|heldout|sealed)\"")
EMAIL = re.compile(r"\b[A-Za-z0-9._%+\-]+@([A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.[A-Za-z][A-Za-z0-9\-]*[A-Za-z])\b")
LANE_RULES = (
    ("Atlas record body", re.compile(r"\"record_type\"\s*:\s*\"(?:FREEZE|VERDICT|DECISION|ASK)\"")),
    ("Atlas token header", re.compile(r"(?i)x-atlas-token\s*:")),
    ("Atlas record id with addressee", re.compile(r"sha256:[0-9a-f]{64}.*\"addressee\"|\"addressee\".*sha256:[0-9a-f]{64}")),
)
ORACLE_PATH = re.compile(r"(?:^|/)(?:oracle-out/|compare-[^/]*\.json$|[^/]*\.detail\.json$|SET-MANIFEST[^/]*\.json$|"
                         r"LANDINGS\.jsonl$|[^/]*\.reading\.json$|[^/]*\.reach\.json$)")
EMPTY_TREE = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"
HOST_NAME = re.compile(r"(?i)\batlas@|\b[a-z0-9-]+(?:\.[a-z0-9-]+)*\.(?:local|lan|internal|home)\b")
LANE_NAME = re.compile(r"(?i)\b(?:atlas|lane)\b")
RECORD_REF = re.compile(r"\bsha256:[0-9a-f]{64}\b")
MESSAGE_NUMBER = re.compile(r"(?<![A-Za-z_\d])\d{5,6}(?![A-Za-z_\d])")
GIT_FILE_MODES = frozenset(("040000", "100644", "100755", "120000", "160000"))
MESSAGE_NUMBER_WHY = ("message holds a five- or six-digit number that is no git file mode: a coordination record is "
                      "cited by such a number; write any other such number in a code span")


def message_number(line):
    """True where the line holds a five- or six-digit number that is no git file mode, outside every code span."""
    ticks = iter([j for j, ch in enumerate(line) if ch == "`"])
    spans = list(zip(ticks, ticks))   # left to right: the first with the second, the third with the fourth
    return any(m.group(0) not in GIT_FILE_MODES and not any(a < m.start() and m.end() <= b for a, b in spans)
               for m in MESSAGE_NUMBER.finditer(line))


LANE_WORD = re.compile(r"[A-Za-z][A-Za-z0-9-]*")
PUBLIC_ROOT = re.compile(r"oracle/[A-Za-z0-9][A-Za-z0-9._-]*/")
SHA40 = re.compile(r"[0-9a-f]{40}")
CORPUS_WORD = re.compile(r"[A-Za-z0-9](?:[A-Za-z0-9._:/-]*[A-Za-z0-9])?")


class SetupError(Exception):
    """A setup error (exit 2): the message names a git sub-command or a commit, never a line's content."""


def git_version():
    """(the version git reports, as text; its (major, minor, patch)), or (None, None) when it cannot be read."""
    try:
        p = subprocess.run(["git", "--version"], capture_output=True, timeout=60)
    except (OSError, subprocess.SubprocessError):
        return None, None
    m = re.match(r"git version (\d+)\.(\d+)(?:\.(\d+))?", p.stdout.decode("utf-8", errors="replace"))
    if p.returncode != 0 or not m:
        return None, None
    return m.group(0)[len("git version "):], tuple(int(x or 0) for x in m.groups())


def git(repo, *args):
    # bytes that are not UTF-8 (a planted or binary file) are replaced, never fatal: every rule still reads the rest.
    # The output is read as bytes and decoded here, so a carriage return stays inside its line (a text-mode pipe would
    # turn it into a line break); --no-replace-objects: a replace ref of the repository never stands in for an object.
    p = subprocess.run(["git", "--no-replace-objects", "-C", repo, *args], capture_output=True, check=True)
    return p.stdout.decode("utf-8", errors="replace")


HUNK = re.compile(r"@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@")


def added_lines(patch):
    """Each added line of a patch taken with --unified=0, as (path, line number, text), read by the patch's structure:
    after a hunk header `@@ -a,b +c,d @@` exactly b removed and d added lines (a count left out is 1; the marker
    `\\ No newline at end of file` is not counted), every `+` line among them an added line whatever follows the plus
    sign; a file header `+++ ` is read only outside a hunk. The number is the hunk's c, counted up per added line. A
    patch that does not fit raises SetupError, whose message holds no line of the patch. A file whose header is not
    `b/<path>` (a deletion: /dev/null) yields nothing."""
    out, path, lineno, rem, add = [], None, 0, 0, 0
    lines = patch.split("\n")   # a line ends at a line feed only, as git numbers it
    if lines and lines[-1] == "":
        lines.pop()              # the text after the patch's last line feed
    for n, line in enumerate(lines, 1):
        if rem or add:           # inside a hunk: its counted lines, and the marker
            if line.startswith("-") and rem:
                rem -= 1
            elif line.startswith("+") and add:
                add -= 1
                if path is not None:
                    out.append((path, lineno, line[1:]))
                lineno += 1
            elif line.startswith("\\"):
                pass
            else:
                raise SetupError("patch line %d: a line inside a hunk is not one of its counted lines" % n)
            continue
        if line.startswith("@@"):
            m = HUNK.match(line)
            if not m:
                raise SetupError("patch line %d: a hunk header that cannot be read" % n)
            rem = 1 if m.group(2) is None else int(m.group(2))
            add = 1 if m.group(4) is None else int(m.group(4))
            lineno = int(m.group(3))
        elif line.startswith("+++ "):
            path = diff_path(line[4:])
        elif line.startswith("diff --git "):
            path = None
        elif line.startswith("+") or (line.startswith("-") and not line.startswith("--- ")):
            raise SetupError("patch line %d: a changed line outside a hunk" % n)
    if rem or add:
        raise SetupError("a hunk's counts run past the patch's end")
    return out


# the flags every diff call carries, so that no attribute of the tree under test (a `-diff` or `binary` mark, a macro,
# a diff driver's textconv or external command) and none of these settings decides what the call prints
DIFF_PINS = ("--text", "--no-textconv", "--no-ext-diff", "--no-relative", "--src-prefix=a/", "--dst-prefix=b/")
GIT_FLOOR = (2, 28, 0)   # --no-relative (with diff.relative) came in git 2.28.0; every other option is older
C_ESC = {"a": 7, "b": 8, "t": 9, "n": 10, "v": 11, "f": 12, "r": 13, '"': 34, "\\": 92}


def diff_path(text):
    """The path of a `+++ ` line's text: `b/<path>` as is, or git's C-quoted form ("b/..." with backslash escapes and
    octal bytes, used for a path holding a byte outside printable ASCII, a tab, a quote or a backslash), unquoted. A
    path holding a space ends in one tab, which is dropped (a tab of the path itself is always quoted)."""
    if text.endswith("\t"):
        text = text[:-1]
    if text.startswith('"') and text.endswith('"') and len(text) >= 2:
        out, body, i = bytearray(), text[1:-1], 0
        while i < len(body):
            ch = body[i]
            if ch == "\\" and i + 1 < len(body):
                nxt = body[i + 1]
                octal = body[i + 1:i + 4]
                if len(octal) == 3 and all(c in "01234567" for c in octal):
                    out.append(int(octal, 8) & 0xFF)
                    i += 4
                    continue
                out += bytes([C_ESC[nxt]]) if nxt in C_ESC else nxt.encode("utf-8")
                i += 2
                continue
            out += ch.encode("utf-8")
            i += 1
        text = out.decode("utf-8", errors="replace")
    return text[2:] if text.startswith("b/") else None


def ip_literals(text):
    """The IP literals the shared rule (ci/tools/iplit.py, beside this file in the gate copy) refuses in one line."""
    return iplit.refusals(text)


def hash_list(path):
    raw = Path(path).read_text(encoding="utf-8") if path and Path(path).is_file() else ""
    return frozenset(l.strip().lower() for l in raw.splitlines() if l.strip() and not l.startswith("#"))


LIST_NAMES = ("customer-tokens", "lane-names", "corpus-ids")
HASH_LISTS = ("customer-tokens", "lane-names")
HEX64 = re.compile(r"[0-9A-Fa-f]{64}")


def read_list(name, path):
    """(the report's entry for one list, its class: absent, unreadable, malformed (a hash list's count of lines not
    64 hex digits, or `bom`: a plain list that begins with a byte-order mark), empty or None). The entries are counted,
    never returned: the rules read each list through hash_list and id_list as before."""
    entry = {"state": "not_checked", "entries": None}
    if name in HASH_LISTS:
        entry["sha256"] = None
    if not (path and Path(path).is_file()):
        return entry, "absent"
    try:
        data = Path(path).read_bytes()
        text = data.decode("utf-8")
    except (OSError, UnicodeDecodeError):
        return entry, "unreadable"
    lines = [l.strip() for l in text.splitlines() if l.strip() and not l.startswith("#")]
    entry["entries"] = len(lines)
    if name in HASH_LISTS:
        entry["sha256"] = hashlib.sha256(data).hexdigest()
        bad = sum(1 for l in lines if not HEX64.fullmatch(l))
        if bad:
            return entry, "malformed %d" % bad
    elif text.startswith("\ufeff"):   # a plain list read as UTF-8: its first id would carry the mark and never match
        return entry, "malformed bom"
    if not lines:
        return entry, "empty"
    entry["state"] = "checked"
    return entry, None


LANE_TOKEN = re.compile(r"(?i:'s)(?![A-Za-z0-9-])|[:,#(_/.=\[]|[A-Za-z][A-Za-z0-9-]*|\d+|\s+|\S")
DIGIT56 = re.compile(r"\d{5,6}")
LANE_TAIL = re.compile(r"\d-*([^\d]*)$")
FILLER = frozenset({"verdict", "decision", "ask", "freeze", "record", "records", "passed", "holds", "refuted"})
LANE_MARKS = frozenset({"'s", ":", ",", "#", "(", "_", "/", ".", "=", "["})
LANE_RUN = re.compile(
    r"(?<![A-Za-z0-9])(?:[A-Za-z0-9]+(?:[-_][A-Za-z0-9]+){2,}|[A-Za-z]+[-_][A-Za-z0-9]*\d[A-Za-z0-9]*)(?![A-Za-z0-9])"
)
UNIT_TOKEN = re.compile(
    r"(?<![A-Za-z0-9])(?<![A-Z]-)([A-Z][A-Z0-9]*(?:-[A-Z0-9]+)+-\d+)(?![A-Za-z0-9])(?!-(?:[A-Z0-9]+-)*[A-Z])"
)
HOUSE_REV_PAT = re.compile(
    r"(?i)(?<![A-Za-z0-9])block" + r"(?:'s)?[\s_/-]+(?:rev\.?|revisions?)"
    r"(?!_exempt_(?:commits|tree)(?![A-Za-z0-9_]))(?![A-Za-z0-9])"
)


@functools.lru_cache(maxsize=65536)
def _sha256_hex(text):
    return hashlib.sha256(text.encode()).hexdigest()


def lane_refs(text, lane_hashes):
    """True when a pinned name from the `--lane-names` hash list precedes a record number. The record number is a run of five or six digits not
    followed by a digit or `.`; before it stand, in order: the name, one to three words (each a letter, then letters,
    digits and `-`) separated by whitespace or `_`, of which the last one, two or three are hashed (lower case,
    single-spaced, and hyphenated where joined by `_`); then at most two filler words (verdict, decision, ask, freeze,
    record, records, passed, holds, refuted, in any letter case); then the number. Whitespace or the marks `'s` (either
    case), `:`, `,`, `#`, `(`, `_`, `/`, `.`, `=` and `[` stand between the name, each filler word and the number: any
    number of marks, directly after the name, between filler words or directly before the number, none counting toward
    the two words; whitespace alone separates them as well, and a filler word or the number never stands directly
    against the word before it. Any other character between them (`-`, a digit, ...) breaks the reference.
    The mark `'s` is a mark only where it follows a word and is not followed by a letter, a digit or `-`; anywhere else
    its `'` is a character of its own and its `s` begins a word (so `'name` reads the word `name`).
    Beside each word, the reading of the older rule (a word of letters and `-` only) is hashed too: the tail of the
    word after its last digit, with leading `-` dropped, where that tail is not empty and differs from the word; it
    stands as the first of the one to three words hashed (so `x7name` and `x7-name` read as `name`, as they did).
    Where `'s` is taken as a mark and whitespace follows it, the older rule's reading of it is hashed too: its letter
    `s` stands as a word of its own, the first of the one to three words (so `xs's 41234` reads the name `s`, and
    `x's team 41234` the name `s team`, as they did)."""
    if not lane_hashes or not DIGIT56.search(text):
        return False
    toks = []
    for m in LANE_TOKEN.finditer(text):
        tok = m.group(0)
        if tok.lower() == "'s" and not (toks and LANE_WORD.fullmatch(toks[-1][0])):
            toks += [("'", False), (tok[1], False)]   # not after a word, so not the mark
        else:
            toks.append((tok, tok[0].isspace()))

    def is_mark_s(t):
        return t[0].lower() == "'s" and not t[1]

    def hit(seq, join_hyphen=False):
        tail = LANE_TAIL.search(seq[0])   # the older rule's reading of the first word
        reads = [seq] + ([[tail.group(1)] + seq[1:]] if tail and tail.group(1) else [])
        if any(_sha256_hex(" ".join(r)) in lane_hashes for r in reads):
            return True
        if join_hyphen and len(seq) >= 2:
            if any(_sha256_hex("-".join(r)) in lane_hashes for r in reads):
                return True
        return False

    for i, (tok, _sp) in enumerate(toks):
        if "-" in tok and LANE_WORD.fullmatch(tok):
            parts = tok.lower().split("-")
            for idx in range(1, len(parts)):
                if not (parts[idx].isdigit() and 5 <= len(parts[idx]) <= 6):
                    continue
                if (idx == len(parts) - 1 and i + 2 < len(toks)
                        and toks[i + 1][0] == "." and toks[i + 2][0].isdigit()):
                    continue
                end = idx
                for _ in range(3):   # 0, 1, or 2 hyphen-joined filler words before the record number
                    for n in range(1, min(3, end) + 1):
                        if hit(parts[end - n:end], join_hyphen=True):
                            return True
                    if end >= 2 and parts[end - 1] in FILLER:
                        end -= 1
                    else:
                        break
            continue
        if not (tok.isdigit() and 5 <= len(tok) <= 6):
            continue
        if i + 2 < len(toks) and toks[i + 1][0] == "." and toks[i + 2][0].isdigit():
            continue
        # walk back over the gap: whitespace, marks and at most two filler words, each split point tried
        j, fillers = i - 1, 0
        while True:
            # the gap from here to the number must be non-empty (base: whitespace; or a mark)
            k = j
            while k >= 0 and (toks[k][1] or toks[k][0].lower() in LANE_MARKS):
                k -= 1
            if k == j:   # nothing separates this point from what follows
                break
            # the older reading of a mark `'s` that ends the gap before whitespace: its `s` is the one word
            if j >= 1 and toks[j][1] and is_mark_s(toks[j - 1]) and j - 1 > k and hit(["s"]):
                return True
            if k >= 0 and LANE_WORD.fullmatch(toks[k][0]):
                words, w, used_us = [toks[k][0].lower()], k, False
                while len(words) < 3 and w >= 2 and (toks[w - 1][1] or toks[w - 1][0] == "_") and LANE_WORD.fullmatch(toks[w - 2][0]):
                    if toks[w - 1][0] == "_":
                        used_us = True
                    w -= 2
                    words.insert(0, toks[w][0].lower())
                for n in range(1, len(words) + 1):
                    if hit(words[-n:], join_hyphen=used_us):
                        return True
                # the older reading of a mark `'s` and whitespace before the words: its `s` stands first
                if len(words) < 3 and w >= 2 and toks[w - 1][1] and is_mark_s(toks[w - 2]) and hit(["s"] + words):
                    return True
                if fillers < 2 and toks[k][0].lower() in FILLER:
                    fillers += 1
                    j = k - 1
                    continue
            elif k >= 2 and toks[k][0].isdigit() and toks[k - 1][0] == "_" and LANE_WORD.fullmatch(toks[k - 2][0]):
                # underscore-joined numbered name before a record number (e.g., alpha_1_12345 or alpha_beta_1_12345)
                parts, w = [toks[k][0].lower()], k
                while len(parts) < 4 and w >= 2 and toks[w - 1][0] == "_" and LANE_WORD.fullmatch(toks[w - 2][0]):
                    w -= 2
                    parts.insert(0, toks[w][0].lower())
                for n in range(2, len(parts) + 1):
                    if _sha256_hex("-".join(parts[-n:])) in lane_hashes:
                        return True
            break
    return False


@functools.lru_cache(maxsize=262144)
def _run_has_standalone(run_lower, lane_hashes):
    parts = run_lower.replace("_", "-").split("-")
    n = len(parts)
    is_a = [p.isascii() and p.isalpha() for p in parts]
    is_d = [p.isascii() and p.isdigit() for p in parts]
    for j in range(1, n):
        if is_d[j]:
            i = j - 1
            while i >= 0 and is_a[i]:
                if _sha256_hex("-".join(parts[i:j + 1])) in lane_hashes:
                    return True
                i -= 1
        elif is_a[j]:
            if j >= 2 and is_a[j - 1] and is_a[j - 2]:
                if _sha256_hex("-".join(parts[j - 2:j + 1])) in lane_hashes:
                    return True
        else:
            if is_a[j - 1]:
                if _sha256_hex("-".join(parts[j - 1:j + 1])) in lane_hashes:
                    return True
                if j >= 2 and is_a[j - 2]:
                    if _sha256_hex("-".join(parts[j - 2:j + 1])) in lane_hashes:
                        return True
    return False


def lane_standalone(text, lane_hashes):
    """True when any hyphen/underscore-delimited sub-span of a standalone-refused shape (word-number, A-A-A, A-AN,
    A-A-AN, with `_` normalized to `-`) hashes to an entry of `--lane-names` (lower case). Ordinary single words and
    two-word alphabetic hyphenations (A-A) are never refused standing alone."""
    if not lane_hashes or ("-" not in text and "_" not in text):
        return False
    if not isinstance(lane_hashes, frozenset):
        lane_hashes = frozenset(lane_hashes)
    for m in LANE_RUN.finditer(text):
        if _run_has_standalone(m.group(0).lower(), lane_hashes):
            return True
    return False


def unit_token_in_tree(repo, parent_sha, tok, cache):
    """True when exact unit-shaped token `tok` stands anywhere in `parent_sha`'s tree (every file read as text,
    --no-textconv, --no-replace-objects). Root commits (`parent_sha` None) have an empty parent tree."""
    if not parent_sha:
        return False
    key = (parent_sha, tok)
    if key in cache:
        return cache[key]
    p = subprocess.run(
        ["git", "--no-replace-objects", "-C", repo, "grep", "-a", "-F", "--no-textconv", "-h", "-e", tok,
         parent_sha, "--", ":/"],
        capture_output=True,
    )
    if p.returncode == 1:
        cache[key] = False
        return False
    if p.returncode != 0:
        raise SetupError("git grep failed (exit %d) at parent %s" % (p.returncode, parent_sha))
    found = any(m.group(1) == tok for m in UNIT_TOKEN.finditer(p.stdout.decode("utf-8", errors="replace")))
    cache[key] = found
    return found


def has_novel_unit_token(text, repo, parent_sha, families, cache):
    """True when `text` holds a unit-shaped token matching none of `families` that does not stand in `parent_sha`'s tree."""
    if "-" not in text:
        return False
    for m in UNIT_TOKEN.finditer(text):
        tok = m.group(1)
        if any(rx.fullmatch(tok) for _pat, rx in families):
            continue
        if not unit_token_in_tree(repo, parent_sha, tok, cache):
            return True
    return False


def lists(repo, rev, token_file):
    """(allowed e-mail domains from the commit's own tree, customer token hashes from the host-pinned file)."""
    def show(path):
        try:
            return git(repo, "show", "--no-textconv", "%s:%s" % (rev, path))
        except subprocess.CalledProcessError:
            return ""
    domains = {l.strip().lower() for l in show("ci/clean-history/ALLOWED-EMAIL-DOMAINS.txt").splitlines()
               if l.strip() and not l.startswith("#")} or {"example.com", "example.org", "example.net"}
    raw = Path(token_file).read_text(encoding="utf-8") if token_file and Path(token_file).is_file() else ""
    hashes = {l.strip().lower() for l in raw.splitlines() if l.strip() and not l.startswith("#")}
    return domains, hashes


def domain_allowed(domain, allowed):
    d = domain.lower()
    return any(d == a or d.endswith("." + a) for a in allowed) or d.endswith((".invalid", ".test", ".example", ".localhost"))


def text_findings(text, domains, hashes, lane_hashes=frozenset()):
    """(rule, why) for one line of text under every content rule; the matched text is never returned."""
    out = []
    for name, rx in KEY_RULES:
        if rx.search(text):
            out.append(("key", name))
    for m in EMAIL.finditer(text):
        if not domain_allowed(m.group(1), domains):
            out.append(("customer", "e-mail address outside the allowed domains"))
    if hashes:
        for tok in set(re.findall(r"[A-Za-z][A-Za-z0-9&'\-]{3,}", text)):
            if hashlib.sha256(tok.lower().encode()).hexdigest() in hashes:
                out.append(("customer", "a listed customer token"))
    for name, rx in LANE_RULES:
        if rx.search(text):
            out.append(("lane", name))
    if lane_refs(text, lane_hashes):
        out.append(("lane", LANE_REF_WHY))
    elif lane_standalone(text, lane_hashes):
        out.append(("lane", LANE_STANDALONE_WHY))
    if HOUSE_REV_PAT.search(text):
        out.append(("lane", HOUSE_REV_WHY))
    if ip_literals(text):
        out.append(("host", "IP address literal outside the documentation ranges"))
    return out


def check_metadata(repo, sha, domains, hashes, lane_hashes=frozenset(), corpus_ids=frozenset(),
                   parent_sha=None, unit_families=(), check_unit_tokens=False, unit_cache=None):
    """The commit's author, committer and message (a restricted identity or a record reference stays in history)."""
    an, ae, cn, ce, msg = git(repo, "log", "-1", "--no-show-signature", "--encoding=UTF-8",
                                  "--format=%an%x00%ae%x00%cn%x00%ce%x00%B", sha).split("\x00", 4)
    cache = {} if unit_cache is None else unit_cache
    out = []
    for who, name, email in (("author", an, ae), ("committer", cn, ce)):
        dom = email.rsplit("@", 1)[-1] if "@" in email else ""
        if not dom or not domain_allowed(dom, domains):
            out.append(("metadata", "<commit>", 0, "%s e-mail outside the allowed domains" % who))
        if HOST_NAME.search(email) or HOST_NAME.search(name):
            out.append(("metadata", "<commit>", 0, "%s names a host" % who))
        if LANE_NAME.search(name):
            out.append(("metadata", "<commit>", 0, "%s name names a lane" % who))
        for rule, why in text_findings(name, domains, hashes, lane_hashes):
            out.append(("metadata", "<commit>", 0, "%s name: %s rule (%s)" % (who, rule, why)))
        if check_unit_tokens and has_novel_unit_token(name, repo, parent_sha, unit_families, cache):
            out.append(("metadata", "<commit>", 0, "%s name: lane rule (%s)" % (who, UNIT_TOKEN_WHY)))
        if corpus_hits(name, corpus_ids) or corpus_hits(email, corpus_ids):
            out.append(("corpus", "<commit>", 0, "%s names a corpus row" % who))
    for i, line in enumerate(msg.splitlines(), 1):
        for rule, why in text_findings(line, domains, hashes, lane_hashes):
            out.append(("metadata", "<commit>", i, "message: %s rule (%s)" % (rule, why)))
        if check_unit_tokens and has_novel_unit_token(line, repo, parent_sha, unit_families, cache):
            out.append(("metadata", "<commit>", i, "message: lane rule (%s)" % UNIT_TOKEN_WHY))
        if HOST_NAME.search(line):
            out.append(("metadata", "<commit>", i, "message names a host"))
        if message_number(line):
            out.append(("metadata", "<commit>", i, MESSAGE_NUMBER_WHY))
        if RECORD_REF.search(line):
            out.append(("metadata", "<commit>", i, "message cites a coordination record"))
        if corpus_hits(line, corpus_ids):
            out.append(("corpus", "<commit>", i, "message names a corpus row"))
    return out


def ip_exempt_paths(manifest):
    """The exact paths the gate's pinned boundary manifest exempts from the IP-literal rule (none when absent)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    if not isinstance(m, dict):
        return None
    ex = m.get("ip_literal_exempt", [])
    if not isinstance(ex, list) or not all(isinstance(p, str) and p and "*" not in p for p in ex):
        return None
    return frozenset(ex)


def ip_exempt_commits(manifest):
    """The (commit, path) pairs the gate's pinned boundary manifest exempts from the IP-literal rule, each one commit's
    added lines in one path (none when absent; None when the key is not a list of exactly {commit: 40 lower-case hex,
    path, reason}, a setup error: a prefix, a pattern or a missing reason is never widened to a match)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    ex = m.get("ip_literal_exempt_commits", []) if isinstance(m, dict) else None
    if not isinstance(ex, list):
        return None
    pairs = set()
    for e in ex:
        if not (isinstance(e, dict) and set(e) == {"commit", "path", "reason"}
                and all(isinstance(x, str) and x.strip() for x in e.values())):
            return None
        c, p = e["commit"], e["path"]
        if (not SHA40.fullmatch(c) or p.startswith("/") or p.endswith("/") or ".." in p.split("/")
                or any(ch in p for ch in "*?[<")):
            return None
        pairs.add((c, p))
    return frozenset(pairs)


LANE_EXEMPT_KEY = "lane_ref_exempt_commits"
LANE_TREE_EXEMPT_KEY = "lane_ref_exempt_tree"
LANE_REF_WHY = "coordination record reference"
LANE_STANDALONE_EXEMPT_KEY = "lane_standalone_exempt_commits"
LANE_STANDALONE_WHY = "standalone restricted coordination name"
UNIT_TOKEN_WHY = "undeclared unit-shaped name"
UNIT_FAMILIES_KEY = "unit_token_families"
UNIT_FLOOR_KEY = "unit_token_floor"
HOUSE_REV_EXEMPT_KEY = "block_revision_exempt_commits"
HOUSE_REV_TREE_EXEMPT_KEY = "block_revision_exempt_tree"
HOUSE_REV_WHY = "house revision phrase"


def counted_exempt_commits(manifest, key, allow_commit_path=False):
    """{(commit, path): count} the gate's pinned boundary manifest exempts under `key` (empty when absent; None when
    the key is not a list of exactly {commit: 40 lower-case hex, path, count: a positive whole number, reason}, a setup
    error: a prefix, a pattern, a duplicate (commit, path) or a missing or extra field is never widened). When
    `allow_commit_path` is True, the exact path `<commit>` is admitted for commit-message findings."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    ex = m.get(key, []) if isinstance(m, dict) else None
    if not isinstance(ex, list):
        return None
    pins = {}
    for e in ex:
        if not (isinstance(e, dict) and set(e) == {"commit", "path", "count", "reason"}
                and all(isinstance(e[x], str) and e[x].strip() for x in ("commit", "path", "reason"))
                and type(e["count"]) is int and e["count"] > 0):
            return None
        c, p = e["commit"], e["path"]
        ok_path = (allow_commit_path and p == "<commit>") or (
            not p.startswith("/") and not p.endswith("/") and ".." not in p.split("/")
            and not any(ch in p for ch in "*?[<")
        )
        if not SHA40.fullmatch(c) or not ok_path or (c, p) in pins:
            return None
        pins[(c, p)] = e["count"]
    return pins


def counted_exempt_tree(manifest, key):
    """{path: count} the gate's pinned boundary manifest exempts in `--tree` mode only under `key` (empty when absent;
    None when malformed: must be a list of exactly {path, count: a positive whole number, reason}, literal repo-relative
    paths with no duplicates or patterns)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    ex = m.get(key, []) if isinstance(m, dict) else None
    if not isinstance(ex, list):
        return None
    pins = {}
    for e in ex:
        if not (isinstance(e, dict) and set(e) == {"path", "count", "reason"}
                and all(isinstance(e[x], str) and e[x].strip() for x in ("path", "reason"))
                and type(e["count"]) is int and e["count"] > 0):
            return None
        p = e["path"]
        ok_path = (not p.startswith("/") and not p.endswith("/") and ".." not in p.split("/")
                   and not any(ch in p for ch in "*?[<"))
        if not ok_path or p in pins:
            return None
        pins[p] = e["count"]
    return pins


def lane_exempt_commits(manifest):
    """{(commit, path): count} the gate's pinned boundary manifest exempts from the lane rule's record-reference
    findings (none when absent; None when malformed, a setup error)."""
    return counted_exempt_commits(manifest, LANE_EXEMPT_KEY, allow_commit_path=False)


def unit_token_families(manifest):
    """Tuple of (pattern_str, compiled_regex) from the gate's pinned boundary manifest `unit_token_families` (empty
    tuple when absent; None when malformed, a setup error: must be a list of unique anchored full-match regex strings
    `^...$` compiling cleanly)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    if not isinstance(m, dict):
        return None
    if UNIT_FAMILIES_KEY not in m:
        return ()
    fam = m[UNIT_FAMILIES_KEY]
    if not isinstance(fam, list):
        return None
    seen = set()
    out = []
    for pat in fam:
        if not isinstance(pat, str) or len(pat) < 3 or not (pat.startswith("^") and pat.endswith("$")) or pat in seen:
            return None
        try:
            rx = re.compile(pat)
        except re.error:
            return None
        seen.add(pat)
        out.append((pat, rx))
    return tuple(out)


def unit_token_floor(manifest):
    """The pinned 40-hex lower-case floor commit for the unit-shaped name rule (None when absent; False when malformed,
    a setup error)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return False
    if not isinstance(m, dict):
        return False
    if UNIT_FLOOR_KEY not in m:
        return None
    val = m[UNIT_FLOOR_KEY]
    if not isinstance(val, str) or not SHA40.fullmatch(val):
        return False
    return val


META_EXEMPT_KEY = "metadata_exempt_commits"
META_EXEMPT_FINDING = ("metadata", "<commit>", 0, "committer e-mail outside the allowed domains")


def metadata_exempt_commits(manifest):
    """The commits the gate's pinned boundary manifest exempts from the metadata rule's one committer-address finding
    (none when absent; None when the key is not a list of exactly {commit: 40 lower-case hex, who: "committer",
    reason: a text with a letter in it}, or names a commit twice, a setup error: a prefix, another `who` or a missing
    or extra field is never widened)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    ex = m.get(META_EXEMPT_KEY, []) if isinstance(m, dict) else None
    if not isinstance(ex, list):
        return None
    commits = set()
    for e in ex:
        if not (isinstance(e, dict) and set(e) == {"commit", "who", "reason"}
                and all(isinstance(x, str) for x in e.values())):
            return None
        if (not SHA40.fullmatch(e["commit"]) or e["who"] != "committer" or not any(ch.isalpha() for ch in e["reason"])
                or e["commit"] in commits):
            return None
        commits.add(e["commit"])
    return frozenset(commits)


def public_roots(manifest):
    """The directories the gate's pinned boundary manifest exempts from the oracle-path rule, each `oracle/<name>/`
    (none when absent; None when the key is malformed, a setup error)."""
    try:
        m = json.loads(Path(manifest).read_text(encoding="utf-8")) if manifest else {}
    except (OSError, ValueError):
        return None
    if not isinstance(m, dict):
        return None
    roots = m.get("oracle_public_roots", [])
    if not isinstance(roots, list) or not all(isinstance(r, str) and PUBLIC_ROOT.fullmatch(r) and ".." not in r
                                              for r in roots):
        return None
    return frozenset(roots)


def id_list(path):
    """The corpus ids (lower case) from a plain list, one per line, `#` comments; empty when the file is absent."""
    raw = Path(path).read_text(encoding="utf-8") if path and Path(path).is_file() else ""
    return frozenset(l.strip().lower() for l in raw.splitlines() if l.strip() and not l.startswith("#"))


def corpus_hits(text, corpus_ids):
    """True when a word of `text`, or a part of one split at `/` or `:` (with and without its `.` suffixes), is a corpus
    id (lower case)."""
    if not corpus_ids:
        return False
    for m in CORPUS_WORD.finditer(text):
        w = m.group(0).lower()
        parts = [p for p in re.split(r"[/:]", w) if p]
        stems = [p.split(".")[0] for p in parts]
        pairs = {a + "/" + b for i in range(len(parts) - 1) for a in {parts[i], stems[i]}
                 for b in {parts[i + 1], stems[i + 1]}}
        if {w, *parts, *re.split(r"[/:.]", w), *pairs} & corpus_ids:
            return True
    return False


def _apply_counted_exempt(findings, sha, pins, why, applied):
    if not pins:
        return findings
    msg_why = "message: lane rule (%s)" % why
    for (c, p), count in sorted(pins.items()):
        if c != sha:
            continue
        if p == "<commit>":
            hits = [f for f in findings if f[0] == "metadata" and f[1] == "<commit>" and f[3] == msg_why]
            if len(hits) == count:   # exactly the pinned count, or every one of them stands
                findings = [f for f in findings if not (f[0] == "metadata" and f[1] == "<commit>" and f[3] == msg_why)]
                if applied is not None:
                    applied.append((c, p, count))
        else:
            hits = [f for f in findings if f[0] == "lane" and f[1] == p and f[3] == why]
            if len(hits) == count:   # exactly the pinned count, or every one of them stands
                findings = [f for f in findings if not (f[0] == "lane" and f[1] == p and f[3] == why)]
                if applied is not None:
                    applied.append((c, p, count))
    return findings


def _apply_counted_exempt_tree(findings, pins, why, applied):
    if not pins:
        return findings
    for p, count in sorted(pins.items()):
        hits = [f for f in findings if f[0] == "lane" and f[1] == p and f[3] == why]
        if len(hits) == count:   # exactly the pinned count, or every one of them stands
            findings = [f for f in findings if not (f[0] == "lane" and f[1] == p and f[3] == why)]
            if applied is not None:
                applied.append((p, count))
    return findings


def check_commit(repo, sha, token_file=None, ip_exempt=frozenset(), lane_hashes=frozenset(), public=frozenset(),
                 corpus_ids=frozenset(), whole_tree=False, ip_exempt_commits=frozenset(), lane_exempt=None, applied=None,
                 metadata_exempt=frozenset(), metadata_applied=None, unit_families=(), check_unit_tokens=True,
                 unit_cache=None, lane_standalone_exempt=None, lane_standalone_applied=None,
                 house_rev_exempt=None, house_rev_applied=None,
                 house_rev_tree_exempt=None, house_rev_tree_applied=None,
                 lane_tree_exempt=None, lane_tree_applied=None):
    """The findings for one commit's added paths and lines and its metadata; with whole_tree, the tree at `sha` as if
    one commit added every file (today's rules over every line and path), and no metadata (nor unit-shaped names).
    lane_exempt ({(commit, path): count}) drops the lane rule's record-reference findings of one pinned commit and path
    only when they number exactly the pinned count (never with whole_tree); each such drop is appended to `applied` as
    (commit, path, count). lane_standalone_exempt and house_rev_exempt apply the same exact-count drop for their rules
    in commit mode; lane_tree_exempt and house_rev_tree_exempt ({path: count}) apply the same exact-count drop in
    whole_tree mode only. metadata_exempt (commits; given only with --all and --apply-metadata-exempt) drops the one
    finding META_EXEMPT_FINDING of a named commit and nothing else of it (never with whole_tree); each such drop is
    appended to `metadata_applied` as the commit."""
    parents = git(repo, "rev-list", "--parents", "-n", "1", sha).split()[1:]
    parent_sha = parents[0] if parents else None
    base = EMPTY_TREE if whole_tree or not parents else parents[0]
    run_unit = check_unit_tokens and not whole_tree
    cache = {} if unit_cache is None else unit_cache
    findings = []
    # -z: each status, then its path or paths, NUL-separated and never quoted (a rename or copy carries two paths)
    fields = git(repo, "diff", "--name-status", "-z", "-M", *DIFF_PINS, base, sha).split("\x00")
    names, f = [], 0
    while f < len(fields) and fields[f]:
        status = fields[f]
        width = 2 if status[:1] in ("R", "C") else 1
        names.append((status, fields[f + width] if f + width < len(fields) else ""))
        f += 1 + width
    for status, path in names:
        if status.startswith("D"):
            continue
        if SEALED_SEG.search(path):
            findings.append(("sealed", path, 0, "held-out or sealed path"))
        if ORACLE_PATH.search(path) and not any(path.startswith(r) for r in public):
            findings.append(("oracle", path, 0, "oracle input or result path"))
        if corpus_hits(path, corpus_ids):
            findings.append(("corpus", path, 0, "a corpus row id in the path"))
        if status[:1] in ("A", "C", "R"):
            if lane_refs(path, lane_hashes):
                findings.append(("lane", path, 0, LANE_REF_WHY))
            elif lane_standalone(path, lane_hashes):
                findings.append(("lane", path, 0, LANE_STANDALONE_WHY))
            if run_unit and has_novel_unit_token(path, repo, parent_sha, unit_families, cache):
                findings.append(("lane", path, 0, UNIT_TOKEN_WHY))
            if HOUSE_REV_PAT.search(path):
                findings.append(("lane", path, 0, HOUSE_REV_WHY))
    domains, hashes = lists(repo, sha, token_file)
    if not whole_tree:
        findings += check_metadata(repo, sha, domains, hashes, lane_hashes, corpus_ids,
                                   parent_sha=parent_sha, unit_families=unit_families,
                                   check_unit_tokens=run_unit, unit_cache=cache)
    patch = git(repo, "diff", "-M", *DIFF_PINS, "--unified=0", "--inter-hunk-context=0", "--no-color", base, sha)
    try:
        added = added_lines(patch)
    except SetupError as e:
        raise SetupError("the patch of commit %s does not fit the diff's structure (%s)" % (sha, e)) from None
    for path, lineno, text in added:
        if path.lower().endswith(DATA_EXT) and SEALED_ROW.search(text):
            findings.append(("sealed", path, lineno, "held-out row marker"))
        findings += [(rule, path, lineno, why) for rule, why in text_findings(text, domains, hashes, lane_hashes)
                     if not (rule == "host" and (path in ip_exempt
                                                 or (not whole_tree and (sha, path) in ip_exempt_commits)))]
        if run_unit and has_novel_unit_token(text, repo, parent_sha, unit_families, cache):
            findings.append(("lane", path, lineno, UNIT_TOKEN_WHY))
        if corpus_hits(text, corpus_ids):
            findings.append(("corpus", path, lineno, "a corpus row id"))
    if whole_tree:
        findings = _apply_counted_exempt_tree(findings, lane_tree_exempt, LANE_REF_WHY, lane_tree_applied)
        findings = _apply_counted_exempt_tree(findings, house_rev_tree_exempt, HOUSE_REV_WHY, house_rev_tree_applied)
    else:
        findings = _apply_counted_exempt(findings, sha, lane_exempt, LANE_REF_WHY, applied)
        findings = _apply_counted_exempt(findings, sha, lane_standalone_exempt, LANE_STANDALONE_WHY,
                                         lane_standalone_applied)
        findings = _apply_counted_exempt(findings, sha, house_rev_exempt, HOUSE_REV_WHY, house_rev_applied)
    if not whole_tree and sha in metadata_exempt and META_EXEMPT_FINDING in findings:
        findings = [f for f in findings if f != META_EXEMPT_FINDING]   # the one finding; it is given once at most
        if metadata_applied is not None:
            metadata_applied.append(sha)
    # a path that itself carries a corpus row id is never printed or written, whichever rule names it
    return [(rule, "<a path carrying a corpus row id>" if corpus_hits(p, corpus_ids) else p, line, why)
            for rule, p, line, why in findings]


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="Clean-history gate over git commits and tree content.")
    ap.add_argument("--repo", default=".")
    ap.add_argument("--public-cut", action="store_true", help="apply the pinned text policy to every commit of an independent public history")
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--range", help="BASE..HEAD (a PR: merge base..head; a push: before..after)")
    g.add_argument("--all", action="store_true", help="every commit reachable from HEAD")
    g.add_argument("--tree", action="store_true",
                   help="the tree at HEAD as if one commit added every file: today's rules over every line (no metadata)")
    ap.add_argument("--out", default="clean-history.json")
    ap.add_argument("--customer-tokens", default="/etc/rebuild-gate/CUSTOMER-TOKENS.sha256",
                    help="external sha256 list of customer tokens (never a tree file; default "
                         "/etc/rebuild-gate/CUSTOMER-TOKENS.sha256, read when present)")
    ap.add_argument("--lane-names", default="/etc/rebuild-gate/LANE-NAMES.sha256",
                    help="external sha256 list of restricted coordination names (never a tree file; default "
                         "/etc/rebuild-gate/LANE-NAMES.sha256, read when present)")
    ap.add_argument("--corpus-ids", default="/etc/rebuild-gate/sealed/CORPUS-IDS.txt",
                    help="external list of corpus row ids, plain, one per line (never a tree file; default "
                         "/etc/rebuild-gate/sealed/CORPUS-IDS.txt, read when present)")
    ap.add_argument("--pinned-manifest", default=str(Path(__file__).resolve().parents[2] / "ci/boundary/BOUNDARY.json"),
                    help="the gate copy's boundary manifest (must exist on disk); only its ip_literal_exempt, "
                         "ip_literal_exempt_commits, lane_ref_exempt_commits, lane_ref_exempt_tree, "
                         "lane_standalone_exempt_commits, block_revision_exempt_commits, "
                         "block_revision_exempt_tree, unit_token_families, unit_token_floor, "
                         "metadata_exempt_commits and oracle_public_roots are read "
                         "(metadata_exempt_commits is applied only with --all and --apply-metadata-exempt)")
    ap.add_argument("--apply-metadata-exempt", action="store_true",
                    help="with --all only: apply the pinned manifest's metadata_exempt_commits (without it the key is "
                         "read and held to its form, and no entry is applied)")
    ap.add_argument("--require-lists", metavar="NAMES", action="append",
                    help="a comma list of list names (%s) that must be present, readable and not empty; given more "
                         "than once, every value counts (the lists any of them names are all required)"
                         % ", ".join(LIST_NAMES))
    a = ap.parse_args(argv)
    tool_sha = hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    print("clean_history: gate tool sha256 %s" % tool_sha, flush=True)   # before any refusal on stderr
    found, version = git_version()   # once, before any other git call
    if version is None:
        print("clean_history: setup error: the git version could not be read (git --version)", file=sys.stderr)
        return 2
    if version < GIT_FLOOR:
        print("clean_history: setup error: git %s is older than %s, the oldest this tool supports"
              % (found, ".".join(map(str, GIT_FLOOR))), file=sys.stderr)
        return 2
    if a.apply_metadata_exempt and not a.all:
        print("clean_history: setup error: --apply-metadata-exempt is admitted only with --all (never with --range or "
              "--tree)", file=sys.stderr)
        return 2
    required = set()
    for value in a.require_lists or []:   # every use counts: none is dropped
        names = value.split(",")
        if not value or not all(n in LIST_NAMES for n in names):
            print("clean_history: setup error: --require-lists takes a comma list of %s" % ", ".join(LIST_NAMES),
                  file=sys.stderr)
            return 2
        required |= set(names)
    paths = {"customer-tokens": a.customer_tokens, "lane-names": a.lane_names, "corpus-ids": a.corpus_ids}
    list_report = {}
    for name in LIST_NAMES:
        entry, cls = read_list(name, paths[name])
        list_report[name] = entry
        if cls and (cls.startswith(("unreadable", "malformed")) or name in required):
            if cls == "malformed bom":
                why = "malformed: it begins with a byte-order mark"
            elif cls.startswith("malformed"):
                why = "malformed: %s line(s) not exactly 64 hex digits" % cls.split()[1]
            else:
                why = cls
            print("clean_history: setup error: the --%s list is %s%s" % (
                name, why, " (--require-lists names it)" if name in required else ""), file=sys.stderr)
            return 2
    try:
        commits = (git(a.repo, "rev-parse", "HEAD").split() if a.tree
                   else git(a.repo, "rev-list", "--reverse", *(["HEAD"] if a.all else [a.range])).split())
    except subprocess.CalledProcessError as e:
        print("clean_history: cannot list commits: %s" % e.stderr.strip(), file=sys.stderr)
        return 2
    have_tokens = bool(a.customer_tokens) and Path(a.customer_tokens).is_file()
    lane_hashes = hash_list(a.lane_names)
    if not lane_hashes:
        print("clean_history: no lane-name list at %s: coordination record references in content, paths, and "
              "author/committer names, and standalone restricted names in content, paths, commit messages, and "
              "author/committer names are not checked (bare five- or six-digit numbers in commit messages are still "
              "checked by the message-number rule)" % a.lane_names)
    if not a.pinned_manifest or not Path(a.pinned_manifest).is_file():
        print("clean_history: setup error: pinned manifest %s does not exist" % a.pinned_manifest, file=sys.stderr)
        return 2
    ip_exempt = ip_exempt_paths(a.pinned_manifest)
    if ip_exempt is None:
        print("clean_history: setup error: %s has an unreadable or non-literal ip_literal_exempt" % a.pinned_manifest,
              file=sys.stderr)
        return 2
    ip_pairs = ip_exempt_commits(a.pinned_manifest)
    if ip_pairs is None:
        print("clean_history: setup error: %s has a malformed ip_literal_exempt_commits (each exactly {commit: "
              "the full 40-hex sha, path, reason})" % a.pinned_manifest, file=sys.stderr)
        return 2
    lane_pins = lane_exempt_commits(a.pinned_manifest)
    if lane_pins is None:
        print("clean_history: setup error: %s has a malformed %s (each exactly {commit: the full 40-hex sha, path, "
              "count: a positive whole number, reason})" % (a.pinned_manifest, LANE_EXEMPT_KEY), file=sys.stderr)
        return 2
    lane_tree_pins = counted_exempt_tree(a.pinned_manifest, LANE_TREE_EXEMPT_KEY)
    if lane_tree_pins is None:
        print("clean_history: setup error: %s has a malformed %s (each exactly {path, count: a positive whole number, "
              "reason}, literal paths, no duplicates)" % (a.pinned_manifest, LANE_TREE_EXEMPT_KEY), file=sys.stderr)
        return 2
    standalone_pins = counted_exempt_commits(a.pinned_manifest, LANE_STANDALONE_EXEMPT_KEY, allow_commit_path=True)
    if standalone_pins is None:
        print("clean_history: setup error: %s has a malformed %s (each exactly {commit: the full 40-hex sha, path, "
              "count: a positive whole number, reason})" % (a.pinned_manifest, LANE_STANDALONE_EXEMPT_KEY),
              file=sys.stderr)
        return 2
    house_rev_pins = counted_exempt_commits(a.pinned_manifest, HOUSE_REV_EXEMPT_KEY, allow_commit_path=True)
    if house_rev_pins is None:
        print("clean_history: setup error: %s has a malformed %s (each exactly {commit: the full 40-hex sha, path, "
              "count: a positive whole number, reason})" % (a.pinned_manifest, HOUSE_REV_EXEMPT_KEY), file=sys.stderr)
        return 2
    house_rev_tree_pins = counted_exempt_tree(a.pinned_manifest, HOUSE_REV_TREE_EXEMPT_KEY)
    if house_rev_tree_pins is None:
        print("clean_history: setup error: %s has a malformed %s (each exactly {path, count: a positive whole number, "
              "reason}, literal paths, no duplicates)" % (a.pinned_manifest, HOUSE_REV_TREE_EXEMPT_KEY),
              file=sys.stderr)
        return 2
    unit_families = unit_token_families(a.pinned_manifest)
    if unit_families is None:
        print("clean_history: setup error: %s has a malformed %s (must be a list of unique anchored ^...$ regex strings)"
              % (a.pinned_manifest, UNIT_FAMILIES_KEY), file=sys.stderr)
        return 2
    unit_floor = unit_token_floor(a.pinned_manifest)
    if unit_floor is False:
        print("clean_history: setup error: %s has a malformed %s (must be a full 40-hex lower-case commit sha)"
              % (a.pinned_manifest, UNIT_FLOOR_KEY), file=sys.stderr)
        return 2
    meta_pins = metadata_exempt_commits(a.pinned_manifest)
    if meta_pins is None:
        print("clean_history: setup error: %s has a malformed %s (each exactly {commit: the full 40-hex sha, who: "
              "committer, reason}, no commit twice)" % (a.pinned_manifest, META_EXEMPT_KEY), file=sys.stderr)
        return 2
    public = public_roots(a.pinned_manifest)
    if public is None:
        print("clean_history: setup error: %s has a malformed oracle_public_roots (each must be oracle/<name>/)"
              % a.pinned_manifest, file=sys.stderr)
        return 2
    floor_ancestors = frozenset()
    if a.public_cut:
        unit_floor = None  # A public root inherits no private ancestry exemption.
    floor_is_ancestor = None
    floor_head_sha = None
    if unit_floor:
        try:
            obj_type = git(a.repo, "cat-file", "-t", unit_floor).strip()
        except subprocess.CalledProcessError:
            obj_type = ""
        if obj_type != "commit":
            print("clean_history: setup error: pinned %s %s is not a commit in %s"
                  % (UNIT_FLOOR_KEY, unit_floor, a.repo), file=sys.stderr)
            return 2
        if not a.tree:
            try:
                floor_ancestors = frozenset(git(a.repo, "rev-list", unit_floor).split())
            except subprocess.CalledProcessError as e:
                print("clean_history: setup error: git rev-list failed for %s %s (exit %d)"
                      % (UNIT_FLOOR_KEY, unit_floor, e.returncode), file=sys.stderr)
                return 2
            head_ref = "HEAD" if a.all else ((a.range.split("..", 1)[1] or "HEAD") if ".." in a.range else a.range)
            try:
                floor_head_sha = git(a.repo, "rev-parse", "--verify", head_ref + "^{commit}").strip()
            except subprocess.CalledProcessError as e:
                print("clean_history: setup error: cannot resolve head %s (exit %d)" % (head_ref, e.returncode),
                      file=sys.stderr)
                return 2
            anc = subprocess.run(
                ["git", "--no-replace-objects", "-C", a.repo, "merge-base", "--is-ancestor", unit_floor, floor_head_sha],
                capture_output=True,
            )
            if anc.returncode == 0:
                floor_is_ancestor = True
            elif anc.returncode == 1:
                floor_is_ancestor = False
                print("clean_history: notice: pinned %s %s is not an ancestor of %s; passing over only ancestors of the floor"
                      % (UNIT_FLOOR_KEY, unit_floor[:12], floor_head_sha[:12]))
            else:
                print("clean_history: setup error: git merge-base failed for %s %s (exit %d)"
                      % (UNIT_FLOOR_KEY, unit_floor, anc.returncode), file=sys.stderr)
                return 2
    corpus_ids = id_list(a.corpus_ids)
    if not corpus_ids:
        print("clean_history: no corpus-id list: corpus row ids are not checked")
    report = {"schema": "rebuild.clean-history/v1", "mode": "tree" if a.tree else "commits", "commits": len(commits), "refused": [],
              "customer_token_list": a.customer_tokens if have_tokens else None, "ip_literal_exempt": sorted(ip_exempt),
              "ip_literal_exempt_commits": sorted([c, p] for c, p in ip_pairs),
              LANE_EXEMPT_KEY: sorted([c, p, n] for (c, p), n in lane_pins.items()),
              LANE_TREE_EXEMPT_KEY: sorted([p, n] for p, n in lane_tree_pins.items()),
              LANE_STANDALONE_EXEMPT_KEY: sorted([c, p, n] for (c, p), n in standalone_pins.items()),
              HOUSE_REV_EXEMPT_KEY: sorted([c, p, n] for (c, p), n in house_rev_pins.items()),
              HOUSE_REV_TREE_EXEMPT_KEY: sorted([p, n] for p, n in house_rev_tree_pins.items()),
              UNIT_FAMILIES_KEY: [p for p, _rx in unit_families],
              UNIT_FLOOR_KEY: unit_floor,
              "unit_token_floor_is_ancestor": floor_is_ancestor,
              "rules_not_run": ["unit-shaped names"] if a.tree else [],
              "oracle_public_roots": sorted(public), "corpus_id_list": "present, %d ids" % len(corpus_ids) if corpus_ids else None,
              "lists": list_report, "not_checked": sorted(n for n in LIST_NAMES if list_report[n]["state"] != "checked"),
              META_EXEMPT_KEY: sorted(meta_pins), "gate": {"tool_sha256": tool_sha}}
    if not have_tokens:
        print("clean_history: no customer-token list at %s: names are not checked (e-mail addresses still are)" % a.customer_tokens)
    applied, lane_tree_applied, standalone_applied, house_rev_applied, house_rev_tree_applied, meta_applied = [], [], [], [], [], []
    meta_apply = meta_pins if a.apply_metadata_exempt else frozenset()   # --all only, checked above
    unit_cache = {}
    floor_skipped = 0
    for sha in commits:
        below_floor = (not a.tree) and (sha in floor_ancestors)
        if below_floor:
            floor_skipped += 1
        try:
            commit_findings = check_commit(a.repo, sha, a.customer_tokens if have_tokens else None, ip_exempt, lane_hashes,
                                 public, corpus_ids, whole_tree=a.tree, ip_exempt_commits=ip_pairs,
                                 lane_exempt=lane_pins, applied=applied, metadata_exempt=meta_apply,
                                 metadata_applied=meta_applied, unit_families=unit_families,
                                 check_unit_tokens=(not a.tree and not below_floor), unit_cache=unit_cache,
                                 lane_standalone_exempt=standalone_pins, lane_standalone_applied=standalone_applied,
                                 house_rev_exempt=house_rev_pins, house_rev_applied=house_rev_applied,
                                 house_rev_tree_exempt=house_rev_tree_pins,
                                 house_rev_tree_applied=house_rev_tree_applied,
                                 lane_tree_exempt=lane_tree_pins, lane_tree_applied=lane_tree_applied)
        except SetupError as e:
            print("clean_history: setup error: %s" % e, file=sys.stderr)
            return 2
        except subprocess.CalledProcessError as e:   # never a traceback, never a line of the tree
            sub = e.cmd[4] if len(e.cmd) > 4 else "?"   # git --no-replace-objects -C <repo> <sub-command> ...
            print("clean_history: setup error: git %s failed (exit %d) at commit %s" % (sub, e.returncode, sha),
                  file=sys.stderr)
            return 2
        for kind, path, line, why in commit_findings:
            report["refused"].append({"commit": sha, "rule": kind, "path": path, "line": line, "why": why})
            print("REFUSED %s %s %s:%s (%s)" % (sha[:12], kind, path, line, why))
    refused_commits = sorted({r["commit"] for r in report["refused"]})
    report["refused_commits"] = len(refused_commits)
    exempt_findings, exempt_commits = sum(n for _c, _p, n in applied), len({c for c, _p, _n in applied})
    lane_tree_findings, lane_tree_paths = sum(n for _p, n in lane_tree_applied), len(lane_tree_applied)
    standalone_findings, standalone_commits = sum(n for _c, _p, n in standalone_applied), len({c for c, _p, _n in standalone_applied})
    house_rev_findings, house_rev_commits = sum(n for _c, _p, n in house_rev_applied), len({c for c, _p, _n in house_rev_applied})
    house_rev_tree_findings, house_rev_tree_paths = sum(n for _p, n in house_rev_tree_applied), len(house_rev_tree_applied)
    meta_exempt_count = len(meta_applied)
    report[LANE_EXEMPT_KEY + "_applied"] = [[c, p, n] for c, p, n in applied]
    report["lane_ref_exempt"] = {"findings": exempt_findings, "commits": exempt_commits}
    report[LANE_TREE_EXEMPT_KEY + "_applied"] = [[p, n] for p, n in lane_tree_applied]
    report[LANE_STANDALONE_EXEMPT_KEY + "_applied"] = [[c, p, n] for c, p, n in standalone_applied]
    report[HOUSE_REV_EXEMPT_KEY + "_applied"] = [[c, p, n] for c, p, n in house_rev_applied]
    report[HOUSE_REV_TREE_EXEMPT_KEY + "_applied"] = [[p, n] for p, n in house_rev_tree_applied]
    report["unit_token_floor_skipped"] = floor_skipped
    if not a.tree and commits and floor_skipped == len(commits):
        report["rules_not_run"] = ["unit-shaped names (all commits at or below unit_token_floor)"]
    report[META_EXEMPT_KEY + "_applied"] = sorted(meta_applied)
    Path(a.out).write_text(json.dumps(report, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    print("clean_history: lists: " + "; ".join("%s %s" % (n, "checked" if list_report[n]["state"] == "checked"
                                                         else "not checked") for n in LIST_NAMES))
    for c, p, n in applied:
        print("clean_history: exempt by the pinned %s: %s %s, %d lane record-reference finding(s)" % (
            LANE_EXEMPT_KEY, c[:12], p, n))
    for p, n in lane_tree_applied:
        print("clean_history: exempt by the pinned %s: %s, %d lane record-reference tree finding(s)" % (
            LANE_TREE_EXEMPT_KEY, p, n))
    for c, p, n in standalone_applied:
        print("clean_history: exempt by the pinned %s: %s %s, %d standalone lane finding(s)" % (
            LANE_STANDALONE_EXEMPT_KEY, c[:12], p, n))
    for c, p, n in house_rev_applied:
        print("clean_history: exempt by the pinned %s: %s %s, %d house revision finding(s)" % (
            HOUSE_REV_EXEMPT_KEY, c[:12], p, n))
    for p, n in house_rev_tree_applied:
        print("clean_history: exempt by the pinned %s: %s, %d house revision tree finding(s)" % (
            HOUSE_REV_TREE_EXEMPT_KEY, p, n))
    for c in sorted(meta_applied):
        print("clean_history: exempt by the pinned %s: %s committer e-mail" % (META_EXEMPT_KEY, c[:12]))
    if unit_floor and not a.tree:
        print("clean_history: unit-shaped name rule passed over %d commit(s) at or below pinned %s %s"
              % (floor_skipped, UNIT_FLOOR_KEY, unit_floor[:12]))
    extra_exempt = (
        "; %d lane record-reference tree finding(s) in %d path(s), %d standalone lane finding(s) in %d commit(s), "
        "%d house revision finding(s) in %d commit(s), %d house revision tree finding(s) in %d path(s), "
        "%d committer metadata finding(s) exempt"
        % (lane_tree_findings, lane_tree_paths, standalone_findings, standalone_commits,
           house_rev_findings, house_rev_commits, house_rev_tree_findings, house_rev_tree_paths, meta_exempt_count)
    )
    tail_note = ("; unit-shaped names not checked in --tree mode" if a.tree
                 else "; %d commit(s) passed over by %s" % (floor_skipped, UNIT_FLOOR_KEY))
    print("clean_history: %d commit(s) checked, %d refused; %d lane record-reference finding(s) in %d commit(s) exempt "
          "by the pinned manifest%s%s"
          % (len(commits), len(refused_commits), exempt_findings, exempt_commits, extra_exempt, tail_note))
    return 1 if refused_commits else 0


if __name__ == "__main__":
    sys.exit(main())
