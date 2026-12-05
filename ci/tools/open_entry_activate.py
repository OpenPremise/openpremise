"""Prepare the protected private release source passed to open_cut.py and publish_carry.py.

Create a single child commit with the executable, hosted-runner workflows. Its
other paths, including the private templates, keep their exact source objects.
The caller supplies the same pinned exclusion list to preparation and publication.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile


ROOT = '.github/workflows/'
TEMPLATES = ('contributed-authored', 'contributed-landed', 'contributed-merge', 'contributed-private-results')
POLICY = 'ci/boundary/HOUSE.json'
RUNNER = re.compile(r'ubuntu-(?:22\.04|24\.04|26\.04|latest)')


def git(repo, *args, data=None, env=None):
    return subprocess.run(['git', '-c', 'core.hooksPath=' + os.devnull, '-C', str(repo), *args],
                          input=data, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True, env=env).stdout


def pinned_list(raw, digest):
    if hashlib.sha256(raw).hexdigest() != digest:
        raise ValueError('exclusion list digest mismatch')
    lines = raw.decode().splitlines(keepends=True)
    paths = [line[:-1] for line in lines]
    if (any(not line.endswith('\n') or '\r' in line or '\0' in line for line in lines) or paths != sorted(set(paths))
            or any(not p or any(x in ('', '.', '..') for x in p.removesuffix('/').split('/')) for p in paths)):
        raise ValueError('invalid native exclusion list')
    return paths


def omitted(path, listing):
    return any(path == x or (x.endswith('/') and path.startswith(x)) for x in listing)


def workflow_jobs(source, require_hosted):
    # Accept only the block forms covered by this release. Quoted mapping keys,
    # YAML aliases, flow maps and merge keys cannot hide an extra job or runner.
    jobs, job, in_jobs = {}, None, False
    top_seen = set()
    properties = set()
    for line in source.splitlines():
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        if line.startswith('\t'):
            raise ValueError('ambiguous workflow indentation')
        if not line.startswith(' '):
            entry = re.fullmatch(r'(name|on|permissions|concurrency|env|defaults|jobs):(?:\s+.*)?', line)
            if not entry or entry[1] in top_seen:
                raise ValueError('unrecognized or duplicate top-level workflow key')
            top_seen.add(entry[1])
            in_jobs = entry[1] == 'jobs'
            if in_jobs and line != 'jobs:':
                raise ValueError('expected a block workflow job map')
            continue
        if not in_jobs:
            continue
        depth = len(line) - len(line.lstrip(' '))
        if depth <= 2:
            found = re.fullmatch(r'  ([\w-]+):\s*(?:#.*)?', line)
            if not found or found[1] in jobs:
                raise ValueError('unrecognized or duplicate workflow job')
            job, properties = found[1], set()
            jobs[job] = 0
        elif depth <= 4:
            field = re.fullmatch(r'    ([\w-]+):(.*)', line)
            if job is None or not field or field[1] in properties:
                raise ValueError('unrecognized or duplicate job property')
            key, value = field[1], field[2].split('#', 1)[0].strip()
            properties.add(key)
            if key == 'runs-on':
                if require_hosted and not RUNNER.fullmatch(value):
                    raise ValueError('public workflow requires a literal GitHub-hosted Ubuntu runner')
                jobs[job] += 1
            elif require_hosted and key not in {'permissions', 'timeout-minutes', 'steps', 'if', 'needs', 'env', 'concurrency'}:
                raise ValueError('unmapped property in a public workflow job')
        elif job is None:
            raise ValueError('unrecognized workflow job indentation')
    if not jobs or (require_hosted and set(jobs.values()) != {1}):
        raise ValueError('public workflow job has no single hosted runner')
    return list(jobs)


def hosted(source):
    return workflow_jobs(source, True)


def seat_jobs(source):
    # Native row workflows pass one need=seat:JOB mapping per delegated suite to their checker.
    return {job for line in source.splitlines() if line.lstrip().startswith('python3 ')
            for job in re.findall(r'(?<!\S)[a-z][a-z0-9_-]*=seat:([a-z][a-z0-9_-]*)(?=\s|$)', line)}


def prepare(repo, base, raw, digest, timestamp, name, email):
    if not re.fullmatch('[0-9a-f]{40}', base) or git(repo, 'rev-parse', base + '^{commit}').decode().strip() != base:
        raise ValueError('expected an exact protected release commit')
    listing = pinned_list(raw, digest)
    if not omitted(POLICY, listing) or not omitted('ci/workflows-closed/', listing):
        raise ValueError('exclude the private policy and closed templates from the public cut')
    outputs = {ROOT + t + '.yml': git(repo, 'show', f'{base}:ci/workflows-closed/{t}.yml').decode() for t in TEMPLATES}
    native = sorted(p.decode() for p in git(repo, 'ls-tree', '-rz', '--name-only', base, '--', ROOT).split(b'\0') if p)
    inventory = re.search(r'(?m)^  LISTED: \|\n((?:    \.github/workflows/[^\n]+\n)+)', outputs[ROOT + 'contributed-merge.yml'])
    if not inventory:
        raise ValueError('protected release job inventory missing')
    protected_jobs = {words[0]: set(words[1:]) for words in (line.split() for line in inventory[1].splitlines())}
    moved = {'release/' + path.split('/')[-1][:-4] + '/' + job
             for path, jobs in protected_jobs.items() if path not in native and path not in outputs for job in jobs}
    wanted = {}
    events = []
    for path in [*native, *outputs]:
        if path in native and path in outputs:
            raise ValueError('a prepared release must start at its protected source')
        if omitted(path, listing):
            if path in outputs:
                raise ValueError('exclusion list drops a required entry workflow')
            source = git(repo, 'show', f'{base}:{path}').decode()
            if path not in protected_jobs:
                raise ValueError('unmapped original workflow would be dropped')
            keys = set(workflow_jobs(source, False))
            # A job moved from the source since the registered policy still needs its private result.
            moved.update('release/' + path.split('/')[-1][:-4] + '/' + name for name in keys | protected_jobs[path] | seat_jobs(source))
            continue
        if not re.fullmatch(r'\.github/workflows/[\w-]+\.yml', path):
            raise ValueError('unrecognized public workflow path')
        source = outputs.get(path) or git(repo, 'show', f'{base}:{path}').decode()
        jobs = hosted(source)
        if path in (ROOT + 'contributed-merge.yml', ROOT + 'contributed-landed.yml'):
            continue
        if not re.search(r'^  push:\s*(?:#.*)?$', source, re.M):
            raise ValueError('retained workflow has no explicit push trigger')
        names = re.findall(r'^name: ([\w-]+)\s*$', source, re.M)
        if len(names) != 1 or names[0] in events:
            raise ValueError('workflow name absent or ambiguous')
        events.append(names[0])
        wanted[path] = jobs
        moved.update('release/' + path.split('/')[-1][:-4] + '/' + job for job in (protected_jobs.get(path, set()) - set(jobs)) | seat_jobs(source))
    if wanted.get(ROOT + 'contributed-authored.yml') != ['authored']:
        raise ValueError('required post-push gate missing')
    recovery = git(repo, 'show', f'{base}:ci/tools/open_entry_recovery.sh').decode()
    recovery_source = '          source "$GITHUB_WORKSPACE/protected-policy/ci/tools/open_entry_recovery.sh" || exit 2'
    block = ''.join('    ' + p + ' ' + ' '.join(j) + '\n' for p, j in sorted(wanted.items()))
    for path, source in list(outputs.items()):
        if path.endswith(('merge.yml','landed.yml')):
            if source.count(recovery_source) != 1:
                raise ValueError('missing protected post-push recovery')
            source = source.replace(recovery_source, '\n'.join('          ' + line for line in recovery.splitlines()))
            source, count = re.subn(r'(?m)(^  LISTED: \|\n)(?:    \.github/workflows/[^\n]+\n)+',lambda m:m[1]+block,source)
            if count != 1:
                raise ValueError('missing workflow inventory')
        if path.endswith('landed.yml'):
            replacement = ''.join('      - ' + event + '\n' for event in sorted(events))
            source, count = re.subn(r'(?m)(^    workflows:\n)(?:      - [^\n]+\n)+',lambda m:m[1]+replacement,source)
            if count != 1:
                raise ValueError('missing completion trigger')
        if path.endswith('contributed-private-results.yml'):
            reader = git(repo, 'show', f'{base}:ci/tools/open_entry_release.py').decode()
            if '\nPY\n' in reader or source.count('__PRIVATE_RELEASE_READER__') != 1:
                raise ValueError('invalid protected release reader template')
            source = source.replace('          __PRIVATE_RELEASE_READER__', '\n'.join('          ' + line for line in reader.splitlines()))
            source = source.replace('            __PRIVATE_RELEASE_JOBS__', '\n'.join('            ' + item for item in sorted(moved or {'none'})))
        outputs[path] = source
    env = dict(PATH=os.defpath, LC_ALL='C', GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL=os.devnull,
               GIT_NO_REPLACE_OBJECTS='1', GIT_ALLOW_PROTOCOL='', GIT_NO_LAZY_FETCH='1')
    for kind in ('AUTHOR', 'COMMITTER'):
        env.update({f'GIT_{kind}_NAME': name, f'GIT_{kind}_EMAIL': email, f'GIT_{kind}_DATE': f'@{timestamp} +0000'})
    with tempfile.TemporaryDirectory() as tmp:
        env['GIT_INDEX_FILE'] = str(Path(tmp) / 'index')
        git(repo, 'read-tree', base, env=env)
        for path, source in sorted(outputs.items()):
            blob = git(repo, 'hash-object', '-w', '--stdin', data=source.encode(), env=env).decode().strip()
            git(repo, 'update-index', '--add', '--cacheinfo', '100644,'+blob+','+path, env=env)
        tree = git(repo, 'write-tree', env=env).decode().strip()
        commit = git(repo, 'commit-tree', tree, '-p', base, '-m', 'Prepare public contribution workflows', env=env).decode().strip()
    return {'source': base, 'private_release_commit': commit, 'list_sha256': digest, 'required_jobs': wanted, 'required_private_results': sorted(moved)}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--repo', type=Path, required=True)
    ap.add_argument('--commit', required=True)
    ap.add_argument('--list', required=True, type=Path)
    ap.add_argument('--list-sha256', required=True)
    ap.add_argument('--timestamp', required=True, type=int)
    ap.add_argument('--name', required=True)
    ap.add_argument('--email', required=True)
    args = ap.parse_args()
    try:
        print(json.dumps(prepare(args.repo, args.commit, args.list.read_bytes(), args.list_sha256,
                                 args.timestamp, args.name, args.email), sort_keys=True))
        return 0
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        print(str(exc), file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
