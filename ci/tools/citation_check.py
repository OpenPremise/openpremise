#!/usr/bin/env python3
"""Gate the requirements citation sidecars at HEAD, using only the standard library.

Run the base gate's copy: python3 -I -B GATE/ci/tools/citation_check.py
    --repo TREE --out REPORT [--report-stale]

Every tracked requirements.citations.json outside ci/spec/ (text fixtures) is
checked, INCLUDING public roots and uppercase owners. All inputs come from one
resolved HEAD commit, never the working tree or historical citation base. Symlinks
and non-blob inputs are setup errors. No cited URL is fetched.
Every git command runs with replace objects off (--no-replace-objects), so the
bytes read for a path are those of the object id HEAD's tree holds for it.

The sha256/source_sha256 and git_blob pins bind the WHOLE cited file, not the
slice. Preserve that wire format: verify both digests over HEAD's complete bytes,
then validate the inclusive 1-based line range and report its SHA-256. A matching
whole-file digest also binds every byte of that range. No range digest is invented
as an expected input.

A sidecar is of one of two schemas, and sidecars of one tree may differ in schema.
A v1 sidecar (assure-core.requirements-citations/v1) holds `base` in each cited
artefact and `base` and `url` in each reference; in a v1 sidecar the historical
base and URL remain documentary provenance. A v2 sidecar (.../v2) is v1 with
those members taken out and nothing put in: it names no commit and no address.
A v2 sidecar that holds `base` or `url`, like a v1 sidecar that lacks one, is a
shape fault (exit 2). The form of `base` (40 hex digits) and of `url` (a nonempty
string) is checked where the member is, in v1; every other check is the same for
both schemas.

Exit 0: no refusals; 1: refusals; 2: malformed input/setup, no report. Stale hashes,
blob pins, line counts and ranges past EOF are refusals by default. The lean job's
single --report-stale flag instead counts/reports these as stale; missing files,
unknown requirement IDs and orphan sidecars ALWAYS refuse. Schema/shape/path
faults ALWAYS exit 2. Next release removes the flag from the lean job to refuse
staleness; it does not re-pin evidence or change the checker default.

The optional manifest requirements array is documentary, not claims. Its IDs
share the sidecar namespace with claims. Every requirement needs a sidecar
citation with at least one reference; omission always refuses in either mode.
"""
import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

SCHEMA = 'assure-core.requirements-citations/v1'
SCHEMA_V2 = 'assure-core.requirements-citations/v2'
REPORT_SCHEMA = 'assure-core.citation-check/v1'
SIDECAR = 'requirements.citations.json'
HEX64 = re.compile(r'[0-9a-f]{64}')
HEX40 = re.compile(r'[0-9a-f]{40}')


class SetupError(ValueError):
    pass


def need(ok, message):
    if not ok:
        raise SetupError(message)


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
    need(isinstance(obj, dict) and set(obj) == set(keys),
         f'{where}: exact keys required: {sorted(keys)}')


def string(value, where, nullable=False):
    need((nullable and value is None) or (isinstance(value, str) and bool(value)),
         where + ': expected nonempty string' + (' or null' if nullable else ''))


def digest(value, pattern, where):
    need(isinstance(value, str) and pattern.fullmatch(value) is not None,
         where + ': malformed digest')


def positive(value, where):
    need(type(value) is int and value > 0, where + ': expected positive integer')


def path(value):
    string(value, 'path')
    need(not value.startswith('/') and all(p not in ('', '.', '..', '.git') for p in value.split('/'))
         and '\\' not in value and '\0' not in value, f'{value!r}: not a canonical repository path')
    return value


def git(repo, *args):
    cp = subprocess.run(['git', '--no-replace-objects', '-C', str(repo), *args], capture_output=True)
    if cp.returncode:
        raise SetupError('git ' + args[0] + ': ' + cp.stderr.decode('utf-8', errors='replace').strip())
    return cp.stdout


class Head:
    def __init__(self, repo):
        self.repo = repo
        self.commit = git(repo, 'rev-parse', '--verify', 'HEAD^{commit}').decode().strip()
        self.entries = {}
        for entry in git(repo, 'ls-tree', '-r', '-z', self.commit).split(b'\0'):
            if not entry:
                continue
            meta, name = entry.split(b'\t', 1)
            mode, kind, oid = meta.decode('ascii').split()
            self.entries[name.decode('utf-8')] = (mode, kind, oid)
        self.cache = {}

    def read(self, relative):
        path(relative)
        if relative not in self.entries:
            return None
        mode, kind, oid = self.entries[relative]
        need(mode in ('100644', '100755') and kind == 'blob', relative + ': not a regular file at HEAD')
        if oid not in self.cache:
            self.cache[oid] = git(self.repo, 'cat-file', 'blob', oid)
        return self.cache[oid]


def check(repo, report_stale):
    head = Head(repo)
    refused, stale, ranges = [], [], []
    sidecars = sorted(p for p in head.entries if p.split('/')[-1] == SIDECAR and not p.startswith('ci/spec/'))
    citations = artefacts = 0

    def refusal(rule, sidecar, location, file=None):
        refused.append({'rule': rule, 'path': sidecar, 'location': location, 'file': file})

    def manifest_ids(manifest, sibling):
        need(isinstance(manifest, dict), sibling + ': expected object')
        exact(manifest, ('schema', 'source_sha256', 'claims', 'requirements')
              if 'requirements' in manifest else ('schema', 'source_sha256', 'claims'), sibling)
        need(manifest['schema'] == 'assure-core.req.manifest/v1', sibling + ': wrong schema')
        digest(manifest['source_sha256'], HEX64, sibling + ': source_sha256')
        ids, requirements = set(), set()
        for kind in ('claims', 'requirements'):
            need(isinstance(manifest.get(kind, []), list), sibling + ':' + kind + ': expected array')
            for entry in manifest.get(kind, []):
                need(isinstance(entry, dict) and isinstance(entry.get('id'), str), sibling + ': malformed id')
                need(entry['id'] not in ids, sibling + ': duplicate id')
                ids.add(entry['id'])
                if kind == 'requirements':
                    requirements.add(entry['id'])
        return ids, requirements

    # A sidecar-only walk must not silently drop an uncited requirements array.
    for mp in sorted(p for p in head.entries if p.split('/')[-1] == 'requirements.json'
                     and not p.startswith('ci/spec/')):
        manifest = decode(head.read(mp), mp)
        if isinstance(manifest, dict) and 'requirements' in manifest:
            _, required = manifest_ids(manifest, mp)
            sp = mp[:-len('requirements.json')] + SIDECAR
            if required and sp not in head.entries:
                refusal('missing-sidecar', sp, 'requirements', mp)

    def verify(file, sha, blob, sidecar, location, start=None, end=None, lines=None):
        data = head.read(file)
        if data is None:
            refusal('missing-file', sidecar, location, file)
            return
        actual_sha = hashlib.sha256(data).hexdigest()
        actual_blob = hashlib.sha1(b'blob ' + str(len(data)).encode('ascii') + b'\0' + data).hexdigest()
        # split on LF only, preserving exact bytes and CRLF; an empty file has zero lines.
        parts = data.split(b'\n')
        if parts[-1] == b'':
            parts.pop()
        count = len(parts)
        reasons = []
        if sha != actual_sha:
            reasons.append('sha256')
        if blob != actual_blob:
            reasons.append('git_blob')
        if lines is not None and lines != count:
            reasons.append('lines')
        if start is not None:
            if end > count:
                reasons.append('range-past-end')
            else:
                # keep each original line terminator, including the final one when present
                # bytes.splitlines also recognizes CR; LF is the sole delimiter here.
                raw_lines = [v + b'\n' for v in data.split(b'\n')[:-1]]
                if not data.endswith(b'\n'):
                    raw_lines.append(data.split(b'\n')[-1])
                chunk = b''.join(raw_lines[start - 1:end])
                ranges.append({'path': sidecar, 'location': location, 'file': file,
                               'line': start, 'end_line': end, 'head_range_sha256': hashlib.sha256(chunk).hexdigest()})
        if reasons:
            entry = {'rule': 'stale-citation', 'path': sidecar, 'location': location, 'file': file,
                     'reasons': reasons, 'expected_sha256': sha, 'head_sha256': actual_sha,
                     'expected_git_blob': blob, 'head_git_blob': actual_blob, 'head_lines': count}
            stale.append(entry)
            if not report_stale:
                refused.append(entry.copy())

    for sp in sidecars:
        doc = decode(head.read(sp), sp)
        exact(doc, ('schema', 'cited_artefacts', 'citations'), sp)
        need(doc['schema'] == SCHEMA or doc['schema'] == SCHEMA_V2, sp + ': wrong schema')
        v2 = doc['schema'] == SCHEMA_V2  # one sidecar, one schema: v2 has no base and no url member
        artefact_keys = (('path', 'source_sha256', 'git_blob', 'lines') if v2
                         else ('path', 'base', 'source_sha256', 'git_blob', 'lines'))
        reference_keys = (('re_cite_id', 'file', 'line', 'end_line', 'symbol', 'sha256', 'git_blob') if v2
                          else ('re_cite_id', 'file', 'line', 'end_line', 'symbol', 'sha256', 'git_blob', 'base', 'url'))
        need(isinstance(doc['cited_artefacts'], list) and isinstance(doc['citations'], list), sp + ': expected arrays')
        sibling = sp[:-len(SIDECAR)] + 'requirements.json'
        raw = head.read(sibling)
        ids, required = set(), set()
        if raw is None:
            refusal('orphan-sidecar', sp, 'sibling', sibling)
        else:
            manifest = decode(raw, sibling)
            ids, required = manifest_ids(manifest, sibling)
        seen_files = set()
        for i, a in enumerate(doc['cited_artefacts']):
            where = f'cited_artefacts[{i}]'
            exact(a, artefact_keys, sp + ':' + where)
            file = path(a['path'])
            need(file not in seen_files, sp + ': duplicate cited artefact ' + file)
            seen_files.add(file)
            if not v2:
                digest(a['base'], HEX40, where + ':base')
            digest(a['source_sha256'], HEX64, where + ':source_sha256')
            digest(a['git_blob'], HEX40, where + ':git_blob')
            need(type(a['lines']) is int and a['lines'] >= 0, where + ': lines must be a nonnegative integer')
            artefacts += 1
            verify(file, a['source_sha256'], a['git_blob'], sp, where, lines=a['lines'])
        seen_ids = set()
        for i, citation in enumerate(doc['citations']):
            where = f'citations[{i}]'
            exact(citation, ('id', 'draft_id', 'landed_claim', 'references', 'discharge_evidence'), sp + ':' + where)
            for key in ('id', 'draft_id', 'landed_claim'):
                string(citation[key], where + ':' + key, nullable=key == 'landed_claim')
            need(citation['id'] not in seen_ids, sp + ': duplicate citation id ' + citation['id'])
            seen_ids.add(citation['id'])
            if raw is not None and citation['id'] not in ids:
                refusal('unknown-requirement', sp, where, citation['id'])
            citations += 1
            for kind in ('references', 'discharge_evidence'):
                need(isinstance(citation[kind], list), sp + ':' + where + ':' + kind + ': expected array')
                if kind == 'references' and citation['id'] in required and not citation[kind]:
                    refusal('missing-citation', sp, where, citation['id'])
                for j, ref in enumerate(citation[kind]):
                    loc = where + f'.{kind}[{j}]'
                    exact(ref, reference_keys, sp + ':' + loc)
                    for key in ('re_cite_id', 'symbol') if v2 else ('re_cite_id', 'symbol', 'url'):
                        string(ref[key], loc + ':' + key, nullable=key == 'symbol')
                    file = path(ref['file'])
                    positive(ref['line'], loc + ':line')
                    positive(ref['end_line'], loc + ':end_line')
                    need(ref['line'] <= ref['end_line'], loc + ': reversed range')
                    digest(ref['sha256'], HEX64, loc + ':sha256')
                    digest(ref['git_blob'], HEX40, loc + ':git_blob')
                    if not v2:
                        digest(ref['base'], HEX40, loc + ':base')
                    verify(file, ref['sha256'], ref['git_blob'], sp, loc, ref['line'], ref['end_line'])
        for rid in sorted(required - seen_ids):
            refusal('missing-citation', sp, 'requirements', rid)
    return {'schema': REPORT_SCHEMA, 'head': head.commit, 'report_stale': report_stale,
            'sidecars': len(sidecars), 'citations': citations, 'artefacts': artefacts,
            'stale_count': len(stale), 'count': len(refused), 'refused': refused,
            'stale': stale, 'ranges': ranges}


def main(argv=None):
    parser = argparse.ArgumentParser(allow_abbrev=False, description=__doc__)
    parser.add_argument('--repo', required=True)
    parser.add_argument('--out', required=True)
    parser.add_argument('--report-stale', action='store_true')
    args = parser.parse_args(argv)
    try:
        result = check(Path(args.repo).resolve(strict=True), args.report_stale)
        Path(args.out).write_text(json.dumps(result, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    except (SetupError, OSError, ValueError, TypeError, RecursionError) as exc:
        print('citation_check: setup error: ' + str(exc), file=sys.stderr)
        return 2
    for item in result['stale']:
        print('STALE', item['path'], item['location'], item['file'], ','.join(item['reasons']))
    for item in result['refused']:
        print('REFUSED', item['rule'], item['path'], item['location'])
    print(f"citation_check: sidecars={result['sidecars']} citations={result['citations']} "
          f"artefacts={result['artefacts']} stale={result['stale_count']} refused={result['count']} "
          f"mode={'report-stale' if args.report_stale else 'refuse-stale'}")
    return 1 if result['refused'] else 0


if __name__ == '__main__':
    sys.exit(main())
