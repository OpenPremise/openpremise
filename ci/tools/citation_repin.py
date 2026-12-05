#!/usr/bin/env python3
"""Re-pin the requirements citations whose cited lines still stand at HEAD, using only the standard library.

Run by hand: python3 -I -B ci/tools/citation_repin.py --repo TREE --out REPORT [--sidecar PATH]...
It makes no commit.

Every sentence of this text is about a run made as the lines above give it: this file, under its own name, by `python3
-I -B`. Of a run made any other way this text says nothing. The first line that `--help` prints is the argument parser's
own and shows `--sidecar` once; the option may be given more than once, as the lines above give it.

What it reads. Every tracked requirements.citations.json outside ci/spec/, as the citation gate walks them (a directory
of that name is not one); each is read and tested as below even when --sidecar names only some, and only the sidecars
named by --sidecar (each must be one of those) are looked at for entries. Every sidecar, every cited file and every old
blob is read from git's objects: the sidecars and the cited files from the tree of HEAD's commit, an old blob by the id
an entry pins. Every git command runs with replace objects off (--no-replace-objects), and with the caller's
environment less every variable whose name begins GIT_, to which the tool adds GIT_CONFIG_NOSYSTEM=1,
GIT_CONFIG_GLOBAL set to the null device and GIT_NO_REPLACE_OBJECTS=1: no caller's git setting, git directory, work
tree, index or replace ref reaches it. The working tree is read only to compare each sidecar's bytes with its blob
at HEAD. A range entry is a member of a citation's references or discharge_evidence list; a file entry is a member of
cited_artefacts.

The line model is the gate's: a file's bytes are split on the line feed only; each line keeps its line feed; a last
line with no line feed is a line; an empty file has no lines.

Which entries it looks at. A range entry whose sha256 or git_blob is not the head file's, or whose end_line is past
the head file's last line; a file entry whose source_sha256, git_blob or lines is not the head file's: the gate's own
stale test, stated here, not imported. Also every entry whose file is absent from HEAD's tree or is there as anything
but a regular file (mode 100644 or 100755): the gate refuses an absent path or a directory as missing-file, and stops
with exit 2 on a link or a submodule entry, so its stale figure holds none of these. HEAD's tree is listed with its
directories as entries. Every other entry is fresh and is left as it is.

When a range entry is rewritten. Its old lines are lines line to end_line of the object its git_blob names. They are
searched for in the head file as a run of whole lines whose bytes equal the old lines' bytes, line for line; every
start line counts, so runs that overlap count separately. Nothing is normalised: a changed indent, a changed line end,
a last line that gained or lost its line feed do not match. Found exactly once, the entry's line becomes the run's
first line, its end_line the first line plus the count of old lines less one, and its sha256 and git_blob the head
file's. Its base, url and every other value are left as they are.
When a file entry is rewritten. Its source_sha256, git_blob and lines become the head file's, its path and base are
kept, when after the run at least one range entry of the same sidecar citing that path is fresh.

Every other entry it looks at is listed with one reason and left as it is. The reasons, a closed list:
  old-blob-absent        the pinned git_blob names no object of the repository
  old-object-not-a-blob  it names an object that is not a blob
  old-pins-disagree      the old blob's sha256 is not the entry's sha256
  old-range-past-end     end_line is past the old blob's last line
  file-gone              HEAD's tree holds no entry of the cited path's name
  not-a-regular-file     it holds one of another mode than 100644 or 100755: a link, a directory or a submodule entry
  not-found              the old lines are not found in the head file
  found-more-than-once   they are found at two or more start lines
  no-range-re-pinned     (a file entry) no range entry of its sidecar citing its path is fresh after the run
The tests run in that order; the first that holds is the reason.

How it writes. Before any write, and with nothing written, it stops as a setup error, with one line on stderr where
stderr can be written, when: the options are not ones it takes (the parser's message, in the one form); --repo is empty,
or does not resolve to a directory that git names as the top of its work tree; a --sidecar value is not a canonical
repository path or not a sidecar the gate walks at HEAD; --out is empty, ends in a slash, has no existing directory as
its parent, exists as anything but a regular file (a directory, a link of any kind, a device, a pipe, a socket), or lies
in or under the repository, as given or as resolved; a sidecar the gate walks (every one, whatever --sidecar names) is
not a regular file at HEAD, or its working copy is not a regular file, or is malformed by the gate's shape tests, a
repeated key included; its bytes in the working tree differ from its blob at HEAD; its bytes are not json.dumps(value,
indent=2, ensure_ascii=False) and a line feed of its own parsed value; an entry of a sidecar the gate walks (every one,
the citing sidecar itself included) cites a sidecar whose bytes this run would change, whatever the entry pins (the gate
would read such an entry stale unless it already pins the bytes the run will write, and the tool does not test which);
or a range it is about to write does not hold the old lines' bytes in the head file. A sidecar with no change is not
written. The writes, in order: the report is written whole to a new file beside --out (in its directory, made by
exclusive creation) and closed; then each changed sidecar is written whole, in the same form, with only the values above
changed: a new file is made beside it in the same directory under a name that cannot be an existing one (exclusive
creation), written and closed, then renamed once onto the sidecar's path; last, the report's new file is renamed onto
--out. Neither the sidecar's own path nor --out is ever opened for writing. On an error before the first sidecar is
renamed, every new file is removed and nothing has changed (exit 2). On an error after it, every new file is removed,
each sidecar renamed before the error stays written, --out is as it was, and the run prints, where stdout can be
written, for each sidecar written, in order, its REPINNED lines and a line WRITTEN with its path, then one write-fault
line on stderr, and an output-fault line after it when stdout could not be written (exit 3).

What it prints, on a run that ends with exit 0 or 1. One line per entry rewritten (REPINNED) and one per entry listed
(LISTED, with its reason), each naming the sidecar, the entry's place in it, the cited file, the old lines (for a file
entry, its line count) and, where rewritten, the new lines; then one last line with both counts, each split by kind.
Every text taken from a file is printed through one function, on one line: printable ASCII as it is, a backslash
doubled, every other character as a backslash, u or U and its hex digits. The report (--out) holds the same entries as
the JSON lists repinned and listed, and the counts. This tool states no figure for what the gate counts as stale after
its run: that count is the gate's own and is read from the gate's run. Where the gate stops as a setup error it gives no
figure at all; two causes of such a stop, as examples: a cited path that is a link or a submodule entry, and a sibling
requirements.json the gate cannot read or whose shape it refuses.

Exit 0: it ran, wrote what it changed and listed nothing; 1: it ran, wrote what it changed and listed at least one
entry; 2: it stopped before any sidecar's bytes changed (a setup error: options, --repo, --out, malformed input, a
working copy that differs, a sidecar not in its written form, a sidecar that cites one this run rewrites, a fault of
git, or a fault of a write before the first sidecar is renamed, or any other error of class Exception before then):
every sidecar is as it was, no new file is left, --out is as it was and nothing is printed on stdout; 3: a fault after
at least one sidecar was renamed, as above; 4: it did everything a run that ends 0 or 1 does (every changed sidecar
renamed, the report renamed onto --out), or everything --help does, and then its stdout could not be written whole:
stdout holds at most a leading part of its lines, and stderr one line citation_repin: output fault: and the fault. A
stderr that cannot be written never changes an exit: its line is lost. A descriptor 1 or 2 closed at the start takes no
line and is no fault; nothing meant for it is written to the other or anywhere else. The tool writes every line itself
and leaves without a buffered stream, so the interpreter's own flush gives no exit. The exits of every call are exactly
0, 1, 2, 3 and 4, but for one stopped by an exception not of class Exception (an interrupt, SystemExit), which is not
caught: what such a stop between two writes leaves is not established here. --help prints a usage line, this text as the
argument parser re-flows it, and the list of options, with the argument parser's own colour codes where it adds them,
and leaves with 0 (exit 4 when stdout cannot be written), writing nothing.

Not established: that an unchanged range still supports the requirement that cites it when the lines around it
changed. Work that would establish it: a read of each citation whose file changed, by someone other than its author.

Not established: how the gate's count of stale after a run relates to the number this tool lists. Work that would
establish it: one definition of stale that both programs call. What two runs showed, and no more: after a run over every
sidecar, with the rewritten sidecars committed and nothing else changed, the gate's count was the number listed where
the gate refused nothing, and was that number less the entries whose cited path was gone where the gate refused those
entries alone.
"""
import argparse
import hashlib
import json
import os
import re
import stat
import subprocess
import tempfile
from pathlib import Path

SCHEMA = 'assure-core.requirements-citations/v1'
REPORT_SCHEMA = 'assure-core.citation-repin/v1'
SIDECAR = 'requirements.citations.json'
HEX64 = re.compile(r'[0-9a-f]{64}')
HEX40 = re.compile(r'[0-9a-f]{40}')
RANGE_KINDS = ('references', 'discharge_evidence')
KINDS = RANGE_KINDS + ('cited_artefacts',)
REASONS = ('old-blob-absent', 'old-object-not-a-blob', 'old-pins-disagree', 'old-range-past-end', 'file-gone',
           'not-a-regular-file', 'not-found', 'found-more-than-once', 'no-range-re-pinned')


class SetupError(ValueError):
    pass


def need(ok, message):
    if not ok:
        raise SetupError(message)


def show(text):
    """The one form every text from a file is printed in: one line, printable ASCII as it is, a backslash doubled,
    every other character as \\uXXXX or \\UXXXXXXXX."""
    out = []
    for ch in str(text):
        o = ord(ch)
        if ch == '\\':
            out.append('\\\\')
        elif 0x20 <= o < 0x7f:
            out.append(ch)
        elif o <= 0xffff:
            out.append('\\u%04x' % o)
        else:
            out.append('\\U%08x' % o)
    return ''.join(out)


# -- the gate's shape tests for a sidecar, stated here

def no_repeats(pairs):
    result = {}
    for key, value in pairs:
        need(key not in result, 'duplicate JSON key: ' + key)
        result[key] = value
    return result


def decode(data, where):
    try:
        return json.loads(data.decode('utf-8'), object_pairs_hook=no_repeats)
    except (ValueError, UnicodeError) as exc:
        raise SetupError(f'{where}: {exc}') from exc


def exact(obj, keys, where):
    need(isinstance(obj, dict) and set(obj) == set(keys), f'{where}: exact keys required: {sorted(keys)}')


def string(value, where, nullable=False):
    need((nullable and value is None) or (isinstance(value, str) and bool(value)),
         where + ': expected nonempty string' + (' or null' if nullable else ''))


def digest(value, pattern, where):
    need(isinstance(value, str) and pattern.fullmatch(value) is not None, where + ': malformed digest')


def positive(value, where):
    need(type(value) is int and value > 0, where + ': expected positive integer')


def path(value):
    string(value, 'path')
    need(not value.startswith('/') and all(p not in ('', '.', '..', '.git') for p in value.split('/'))
         and '\\' not in value and '\0' not in value, f'{value!r}: not a canonical repository path')
    return value


def shape(doc, sp):
    """The sidecar's shape, as the gate tests it (the sibling manifest is the gate's business, not read here)."""
    exact(doc, ('schema', 'cited_artefacts', 'citations'), sp)
    need(doc['schema'] == SCHEMA, sp + ': wrong schema')
    need(isinstance(doc['cited_artefacts'], list) and isinstance(doc['citations'], list), sp + ': expected arrays')
    seen_files = set()
    for i, a in enumerate(doc['cited_artefacts']):
        where = f'cited_artefacts[{i}]'
        exact(a, ('path', 'base', 'source_sha256', 'git_blob', 'lines'), sp + ':' + where)
        file = path(a['path'])
        need(file not in seen_files, sp + ': duplicate cited artefact ' + file)
        seen_files.add(file)
        digest(a['base'], HEX40, where + ':base')
        digest(a['source_sha256'], HEX64, where + ':source_sha256')
        digest(a['git_blob'], HEX40, where + ':git_blob')
        need(type(a['lines']) is int and a['lines'] >= 0, where + ': lines must be a nonnegative integer')
    seen_ids = set()
    for i, citation in enumerate(doc['citations']):
        where = f'citations[{i}]'
        exact(citation, ('id', 'draft_id', 'landed_claim', 'references', 'discharge_evidence'), sp + ':' + where)
        for key in ('id', 'draft_id', 'landed_claim'):
            string(citation[key], where + ':' + key, nullable=key == 'landed_claim')
        need(citation['id'] not in seen_ids, sp + ': duplicate citation id ' + citation['id'])
        seen_ids.add(citation['id'])
        for kind in RANGE_KINDS:
            need(isinstance(citation[kind], list), sp + ':' + where + ':' + kind + ': expected array')
            for j, ref in enumerate(citation[kind]):
                loc = where + f'.{kind}[{j}]'
                exact(ref, ('re_cite_id', 'file', 'line', 'end_line', 'symbol', 'sha256', 'git_blob', 'base', 'url'),
                      sp + ':' + loc)
                for key in ('re_cite_id', 'symbol', 'url'):
                    string(ref[key], loc + ':' + key, nullable=key == 'symbol')
                path(ref['file'])
                positive(ref['line'], loc + ':line')
                positive(ref['end_line'], loc + ':end_line')
                need(ref['line'] <= ref['end_line'], loc + ': reversed range')
                digest(ref['sha256'], HEX64, loc + ':sha256')
                digest(ref['git_blob'], HEX40, loc + ':git_blob')
                digest(ref['base'], HEX40, loc + ':base')


def written_form(doc):
    return (json.dumps(doc, indent=2, ensure_ascii=False) + '\n').encode('utf-8')


# -- git's objects

def git_env():
    """The environment of every git child: the caller's less every name that begins GIT_, then the two settings
    variables and GIT_NO_REPLACE_OBJECTS at fixed values, so that no caller's git setting reaches git."""
    env = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
    env.update(GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL=os.devnull, GIT_NO_REPLACE_OBJECTS='1')
    return env


def git(repo, *args):
    """git's stdout for one command over the repository, run with git_env(); a setup error when it fails."""
    cp = subprocess.run(['git', '--no-replace-objects', '-C', str(repo), *args], capture_output=True, env=git_env())
    if cp.returncode:
        raise SetupError('git ' + args[0] + ': ' + cp.stderr.decode('utf-8', errors='replace').strip())
    return cp.stdout


def lines_of(data):
    """The gate's line model: split on the line feed only, each line keeps it, a last line without one is a line,
    an empty file has no lines."""
    if not data:
        return []
    parts = [v + b'\n' for v in data.split(b'\n')[:-1]]
    if not data.endswith(b'\n'):
        parts.append(data.split(b'\n')[-1])
    return parts


def blob_id(data):
    return hashlib.sha1(b'blob ' + str(len(data)).encode('ascii') + b'\0' + data).hexdigest()


class Head:
    def __init__(self, repo):
        self.repo = repo
        self.commit = git(repo, 'rev-parse', '--verify', 'HEAD^{commit}').decode().strip()
        self.entries = {}
        for entry in git(repo, 'ls-tree', '-r', '-t', '-z', self.commit).split(b'\0'):   # directories are entries
            if not entry:
                continue
            meta, name = entry.split(b'\t', 1)
            mode, kind, oid = meta.decode('ascii').split()
            self.entries[name.decode('utf-8')] = (mode, kind, oid)
        self.cache = {}
        self.kinds = {}

    def blob(self, oid):
        if oid not in self.cache:
            self.cache[oid] = git(self.repo, 'cat-file', 'blob', oid)
        return self.cache[oid]

    def file(self, relative):
        """(None, None) when HEAD's tree holds no entry of that name; (mode, None) when it holds one that is not a
        regular file (a link, a submodule entry or a directory); else (mode, bytes)."""
        if relative not in self.entries:
            return None, None
        mode, kind, oid = self.entries[relative]
        if mode not in ('100644', '100755') or kind != 'blob':
            return mode, None
        return mode, self.blob(oid)

    def kind(self, oid):
        """The object's kind by its id, or None when git cat-file -t fails on it, as it does when the repository holds
        no such object."""
        if oid not in self.kinds:
            cp = subprocess.run(['git', '--no-replace-objects', '-C', str(self.repo), 'cat-file', '-t', oid],
                                capture_output=True, env=git_env())
            self.kinds[oid] = cp.stdout.decode('ascii').strip() if cp.returncode == 0 else None
        return self.kinds[oid]


def count_runs(hay, needle):
    """The start lines at which the run of lines `needle` stands in `hay`, overlapping runs counted separately."""
    n = len(needle)
    return [i for i in range(len(hay) - n + 1) if hay[i:i + n] == needle]


# -- one run

def stale_range(ref, data):
    if data is None:
        return True
    return (ref['sha256'] != hashlib.sha256(data).hexdigest() or ref['git_blob'] != blob_id(data)
            or ref['end_line'] > len(lines_of(data)))


def stale_file(a, data):
    if data is None:
        return True
    return (a['source_sha256'] != hashlib.sha256(data).hexdigest() or a['git_blob'] != blob_id(data)
            or a['lines'] != len(lines_of(data)))


def old_lines(head, ref):
    """(reason, None) or (None, the old lines), by the tests on the old blob."""
    k = head.kind(ref['git_blob'])
    if k is None:
        return 'old-blob-absent', None
    if k != 'blob':
        return 'old-object-not-a-blob', None
    data = head.blob(ref['git_blob'])
    if hashlib.sha256(data).hexdigest() != ref['sha256']:
        return 'old-pins-disagree', None
    lines = lines_of(data)
    if ref['end_line'] > len(lines):
        return 'old-range-past-end', None
    return None, lines[ref['line'] - 1:ref['end_line']]


def plan(head, sp, doc, repinned, listed):
    """Rewrite the entries of one parsed sidecar in place; append what was done; give the checks to make."""
    checks = []
    for i, citation in enumerate(doc['citations']):
        for kind in RANGE_KINDS:
            for j, ref in enumerate(citation[kind]):
                loc = f'citations[{i}].{kind}[{j}]'
                mode, data = head.file(ref['file'])
                if not stale_range(ref, data):
                    continue
                base = {'place': sp + ':' + loc, 'sidecar': sp, 'location': loc, 'kind': kind, 'file': ref['file']}
                reason, old = old_lines(head, ref)
                if reason is None and mode is None:
                    reason = 'file-gone'
                elif reason is None and data is None:
                    reason = 'not-a-regular-file'
                if reason is None:
                    starts = count_runs(lines_of(data), old)
                    reason = 'not-found' if not starts else 'found-more-than-once' if len(starts) > 1 else None
                if reason is not None:
                    listed.append(dict(base, reason=reason, line=ref['line'], end_line=ref['end_line']))
                    continue
                start = starts[0] + 1
                entry = dict(base, old_line=ref['line'], old_end_line=ref['end_line'], old_git_blob=ref['git_blob'])
                ref['line'], ref['end_line'] = start, start + len(old) - 1
                ref['sha256'], ref['git_blob'] = hashlib.sha256(data).hexdigest(), blob_id(data)
                repinned.append(dict(entry, line=ref['line'], end_line=ref['end_line'], git_blob=ref['git_blob'],
                                     sha256=ref['sha256']))
                checks.append((loc, ref['file'], ref['line'], ref['end_line'], b''.join(old)))
    for i, a in enumerate(doc['cited_artefacts']):
        loc = f'cited_artefacts[{i}]'
        mode, data = head.file(a['path'])
        if not stale_file(a, data):
            continue
        base = {'place': sp + ':' + loc, 'sidecar': sp, 'location': loc, 'kind': 'cited_artefacts', 'file': a['path']}
        if mode is None or data is None:
            listed.append(dict(base, reason='file-gone' if mode is None else 'not-a-regular-file', lines=a['lines']))
            continue
        fresh = any(ref['file'] == a['path'] and not stale_range(ref, data)
                    for citation in doc['citations'] for kind in RANGE_KINDS for ref in citation[kind])
        if not fresh:
            listed.append(dict(base, reason='no-range-re-pinned', lines=a['lines']))
            continue
        entry = dict(base, old_lines=a['lines'], old_git_blob=a['git_blob'])
        a['source_sha256'], a['git_blob'], a['lines'] = hashlib.sha256(data).hexdigest(), blob_id(data), len(lines_of(data))
        repinned.append(dict(entry, lines=a['lines'], git_blob=a['git_blob'], source_sha256=a['source_sha256']))
    return checks


def new_beside(target, data, mode):
    """A new file in the target's directory, made by exclusive creation, written whole and closed, then given
    `mode`; its name. On an error it is removed."""
    fd, tmp = tempfile.mkstemp(dir=str(target.parent), prefix='.' + target.name + '.', suffix='.new')
    try:
        with os.fdopen(fd, 'wb') as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        os.chmod(tmp, mode)
    except BaseException:
        remove(tmp)
        raise
    return tmp


def remove(tmp):
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass


def write_whole(target, data):
    """A new file beside the target, made by exclusive creation, written and closed, then one rename onto it."""
    tmp = new_beside(target, data, stat.S_IMODE(os.lstat(target).st_mode))
    try:
        os.rename(tmp, target)
    except BaseException:
        remove(tmp)
        raise


def walked_sidecars(head):
    """The sidecars the citation gate walks: entries of `ls-tree -r` (no directory) named so, outside ci/spec/."""
    return sorted(p for p, (mode, kind, oid) in head.entries.items()
                  if kind != 'tree' and p.split('/')[-1] == SIDECAR and not p.startswith('ci/spec/'))


def cited_places(doc):
    """(place, cited path) of every range entry and file entry, in the order plan reads them."""
    for i, citation in enumerate(doc['citations']):
        for kind in RANGE_KINDS:
            for j, ref in enumerate(citation[kind]):
                yield f'citations[{i}].{kind}[{j}]', ref['file']
    for i, a in enumerate(doc['cited_artefacts']):
        yield f'cited_artefacts[{i}]', a['path']


def run(repo, chosen):
    """Every read and every setup test; the result and the sidecar writes to make. Nothing is written here."""
    head = Head(repo)
    walked = walked_sidecars(head)
    for c in chosen:
        need(c in walked, c + ': not a sidecar the citation gate walks at HEAD')
    picked = set(chosen) if chosen else set(walked)
    repinned, listed, writes, docs = [], [], [], []
    for sp in walked:   # every walked sidecar is read and tested, whatever --sidecar names
        mode, raw = head.file(sp)
        need(raw is not None, sp + ': not a regular file at HEAD')
        wt = repo / sp
        st = os.lstat(wt) if os.path.lexists(wt) else None
        need(st is not None and stat.S_ISREG(st.st_mode), sp + ': the working copy is not a regular file')
        need(wt.read_bytes() == raw, sp + ': the working copy differs from its blob at HEAD')
        doc = decode(raw, sp)
        shape(doc, sp)
        need(written_form(doc) == raw,
             sp + ': not in the written form json.dumps(value, indent=2, ensure_ascii=False) and a line feed')
        docs.append((sp, doc))
        if sp not in picked:
            continue
        checks = plan(head, sp, doc, repinned, listed)
        for loc, file, start, end, old in checks:   # a range about to be written holds the old lines' bytes at HEAD
            _, data = head.file(file)
            need(b''.join(lines_of(data)[start - 1:end]) == old, sp + ':' + loc + ': the new range does not hold the old lines')
        new = written_form(doc)
        if new != raw:
            shape(decode(new, sp), sp)
            writes.append((sp, wt, new))
    rewritten = {sp for sp, _, _ in writes}
    # An entry that cites a sidecar this run rewrites stops the run whatever the entry pins; the gate would read such an
    # entry stale unless it already pins the bytes the run will write, and the tool does not test which.
    for sp, doc in docs:
        for loc, file in cited_places(doc):
            need(file not in rewritten, f'{sp}:{loc}: cites {file}, which this run rewrites')
    counts = {'repinned': {k: sum(e['kind'] == k for e in repinned) for k in KINDS},
              'listed': {k: sum(e['kind'] == k for e in listed) for k in KINDS},
              'listed_by_reason': {r: sum(e['reason'] == r for e in listed) for r in REASONS}}
    return {'schema': REPORT_SCHEMA, 'head': head.commit, 'sidecars': len(picked & set(walked)),
            'sidecars_written': len(writes), 'repinned_count': len(repinned), 'listed_count': len(listed),
            'counts': counts, 'repinned': repinned, 'listed': listed}, writes


def span(e, prefix=''):
    if e['kind'] == 'cited_artefacts':
        return 'lines=%d' % e[prefix + 'lines']
    return 'lines %d-%d' % (e[prefix + 'line'], e[prefix + 'end_line'])


def repinned_line(e):
    return ' '.join(('REPINNED', show(e['sidecar']), show(e['location']), show(e['file']), span(e, 'old_'), '->',
                     span(e)))


class OptionError(Exception):
    pass


class HelpDone(Exception):
    pass


class Parser(argparse.ArgumentParser):
    """The argument parser; its help text is kept for the caller to write, never printed by the parser itself."""
    help_text = ''

    def error(self, message):   # an option the parser refuses: one stderr line, exit 2, never the parser's own exit
        raise OptionError(message)

    def _print_message(self, message, file=None):   # --help's text is kept, not printed
        if message:
            self.help_text += message

    def exit(self, status=0, message=None):   # only --help reaches here: it ends the parse, never the process
        if message:
            self.help_text += message
        raise HelpDone(status)


def streams_present():
    """For descriptors 1 and 2, whether each was open at the start. A closed one is given the null device, so that no
    file the run opens takes its number; nothing meant for it is written anywhere."""
    present = {}
    for fd in (1, 2):
        try:
            os.fstat(fd)
            present[fd] = True
        except OSError:
            present[fd] = False
            null = os.open(os.devnull, os.O_WRONLY)
            if null != fd:
                os.dup2(null, fd)
                os.close(null)
    return present


def put(fd, text):
    """Write the text whole to the descriptor; None, or the OSError that stopped the write."""
    data = text.encode('utf-8')
    try:
        while data:
            data = data[os.write(fd, data):]
    except OSError as exc:
        return exc
    return None


def finish(present, out_lines, err_lines, code):
    """Write stdout's lines, then stderr's, each stream only where it was open at the start; the exit. A fault of
    stdout turns an exit 0 or 1 into 4 and adds one output-fault line to stderr; a fault of stderr changes nothing."""
    fault = put(1, ''.join(t + '\n' for t in out_lines)) if present[1] and out_lines else None
    if fault is not None:
        err_lines = err_lines + ['citation_repin: output fault: ' + show(fault)]
        if code in (0, 1):
            code = 4
    if present[2] and err_lines:
        put(2, ''.join(t + '\n' for t in err_lines))
    return code


def repo_top(d):
    """The resolved top of the git work tree --repo names; a setup error unless d names exactly that top."""
    bad = '--repo ' + d + ': not the top of a git work tree'
    need(d != '', bad)
    try:
        top = Path(d).resolve(strict=True)
    except (OSError, RuntimeError):
        raise SetupError(bad) from None
    need(top.is_dir(), bad)
    cp = subprocess.run(['git', '--no-replace-objects', '-C', str(top), 'rev-parse', '--show-toplevel'],
                        capture_output=True, env=git_env())
    need(cp.returncode == 0 and cp.stdout == os.fsencode(str(top)) + b'\n', bad)
    return top


def out_path(p, repo):
    """The tests on --out, in order; the first that fails is a setup error naming its reason."""
    def test(ok, reason):
        need(ok, '--out ' + p + ': ' + reason)
    try:
        parent = Path(os.path.dirname(p) or '.').resolve(strict=True)
    except (OSError, RuntimeError):
        parent = None
    out = None if parent is None else parent / os.path.basename(p)
    test(p != '', 'empty')
    test(not p.endswith('/'), 'ends in a slash')
    test(parent is not None and parent.is_dir(), 'parent is not a directory')
    test(not os.path.lexists(out) or stat.S_ISREG(os.lstat(out).st_mode), 'exists and is not a regular file')
    given = Path(os.path.abspath(p))
    test(not any(q == repo or q.is_relative_to(repo) for q in (given, out)), 'inside the repository')
    return out


def file_mode(target):
    """The mode a report written to `target` gets: the existing file's, else a new file's under the umask."""
    if os.path.lexists(target):
        return stat.S_IMODE(os.lstat(target).st_mode)
    mask = os.umask(0o022)
    os.umask(mask)
    return 0o666 & ~mask


def main(argv=None):
    """The run; its exit. Every line it prints is written by finish, never through sys.stdout or sys.stderr."""
    present = streams_present()
    parser = Parser(allow_abbrev=False, description=__doc__)
    parser.add_argument('--repo', required=True)
    parser.add_argument('--out', required=True)
    parser.add_argument('--sidecar', action='append', default=[])
    try:
        args = parser.parse_args(argv)
    except OptionError as exc:
        return finish(present, [], ['citation_repin: setup error: ' + show(exc)], 2)
    except HelpDone:
        text = parser.help_text[:-1] if parser.help_text.endswith('\n') else parser.help_text
        return finish(present, [text] if parser.help_text else [], [], 0)
    report_tmp, written = None, []
    try:
        chosen = [path(p) for p in args.sidecar]
        repo = repo_top(args.repo)
        out = out_path(args.out, repo)
        result, writes = run(repo, chosen)
        report = (json.dumps(result, indent=2, ensure_ascii=False) + '\n').encode('utf-8')
        report_tmp = new_beside(out, report, file_mode(out))
        for sp, wt, new in writes:
            write_whole(wt, new)
            written.append(sp)
        os.rename(report_tmp, out)
        report_tmp = None
    except Exception as exc:   # an exception not of class Exception (an interrupt, SystemExit) is not caught
        if report_tmp is not None:
            remove(report_tmp)
        if not written:
            return finish(present, [], ['citation_repin: setup error: ' + show(exc)], 2)
        lines = []
        for sp in written:
            for e in result['repinned']:
                if e['sidecar'] == sp:
                    lines.append(repinned_line(e))
            lines.append('WRITTEN ' + show(sp))
        return finish(present, lines, ['citation_repin: write fault: ' + show(exc)], 3)
    lines = [repinned_line(e) for e in result['repinned']]
    for e in result['listed']:
        lines.append(' '.join(('LISTED', e['reason'], show(e['sidecar']), show(e['location']), show(e['file']),
                               span(e))))
    c = result['counts']
    lines.append('citation_repin: repinned=%d (%s) listed=%d (%s) sidecars_written=%d' % (
        result['repinned_count'], ' '.join('%s=%d' % (k, c['repinned'][k]) for k in KINDS),
        result['listed_count'], ' '.join('%s=%d' % (k, c['listed'][k]) for k in KINDS), result['sidecars_written']))
    return finish(present, lines, [], 1 if result['listed'] else 0)


if __name__ == '__main__':
    # Every line was written by finish; leaving by os._exit leaves no buffered stream for a later flush to fail on.
    os._exit(main())
