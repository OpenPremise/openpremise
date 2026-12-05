"""Read a merging app's first push runs and their jobs by ID on the same repository."""
import argparse
from datetime import datetime, timezone
import json
import os
import re
import subprocess
import sys
import time


DEFAULT_TIMEOUT_SECONDS = 3180


class Pending(ValueError):
    pass


def members(doc, key):
    values = doc.get(key)
    if (not isinstance(values, list) or type(doc.get('total_count')) is not int
            or doc['total_count'] != len(values) or len(values) > 100 or not all(isinstance(x, dict) for x in values)):
        raise ValueError('incomplete forge listing')
    return values


def observe(read, repository, head, app, required, timeout_seconds=DEFAULT_TIMEOUT_SECONDS):
    prefix = 'repos/' + repository
    checks = members(read(f'{prefix}/commits/{head}/check-runs?app_id={app}&filter=all&per_page=100'), 'check_runs')
    slugs = {c['app']['slug'] for c in checks if c.get('name') == 'contributed-pushed' and c.get('head_sha') == head
             and c.get('status') == 'completed' and c.get('conclusion') == 'neutral' and c.get('app', {}).get('id') == app}
    if not slugs:
        raise Pending('missing merging app push mark')
    if len(slugs) != 1 or not re.fullmatch('[a-zA-Z0-9-]+', next(iter(slugs))):
        raise ValueError('ambiguous merging app identity')
    actor = slugs.pop() + '[bot]'
    marks = [c for c in checks if c.get('name') == 'contributed-pushed' and c.get('head_sha') == head
             and c.get('status') == 'completed' and c.get('conclusion') == 'neutral' and c.get('app', {}).get('id') == app]
    def moment(value):
        parsed = datetime.fromisoformat(value)
        if parsed.tzinfo != timezone.utc:
            raise ValueError('unbound forge timestamp')
        return parsed.timestamp()
    last = min(moment(c['completed_at']) for c in marks) + timeout_seconds
    runs = members(read(f'{prefix}/actions/runs?event=push&branch=main&head_sha={head}&per_page=100'), 'workflow_runs')
    receipt = {}
    for path, jobs in required.items():
        matches = [r for r in runs if r.get('path') == path]
        if not matches:
            raise Pending('missing push run for ' + path)
        if len(matches) != 1 or type(matches[0].get('id')) is not int or matches[0]['id'] <= 0:
            raise ValueError('ambiguous push run for ' + path)
        run_id = matches[0]['id']
        run = read(f'{prefix}/actions/runs/{run_id}')
        for record in (matches[0], run):
            if (record.get('id'), record.get('path'), record.get('head_sha'), record.get('head_branch'), record.get('event'),
                record.get('run_attempt'), record.get('repository', {}).get('full_name'),
                record.get('head_repository', {}).get('full_name'), record.get('actor', {}).get('login'),
                record.get('triggering_actor', {}).get('login')) != (
                    run_id, path, head, 'main', 'push', 1, repository, repository, actor, actor):
                raise ValueError('run does not bind the original app push: ' + path)
        if run.get('status') != 'completed':
            raise Pending('incomplete run: ' + path)
        if run.get('conclusion') != 'success' or moment(run['updated_at']) > last:
            raise ValueError('push run did not succeed: ' + path)
        observed = members(read(f'{prefix}/actions/runs/{run_id}/attempts/1/jobs?per_page=100'), 'jobs')
        job_ids = {}
        for name in jobs:
            selected = [j for j in observed if j.get('name') == name]
            if len(selected) != 1:
                raise ValueError('missing or ambiguous required job: ' + name)
            job = selected[0]
            if ((job.get('run_id'), job.get('head_sha'), job.get('status'), job.get('conclusion')) !=
                    (run_id, head, 'completed', 'success') or type(job.get('id')) is not int or job['id'] <= 0
                    or moment(job['completed_at']) > last):
                raise ValueError('required job did not succeed on this run: ' + name)
            job_ids[name] = job['id']
        receipt[path] = {'run_id': run_id, 'attempt': 1, 'jobs': job_ids}
    return {'repository': repository, 'actor': actor, 'head': head, 'runs': receipt}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', required=True)
    parser.add_argument('--head', required=True)
    parser.add_argument('--app', required=True, type=int)
    timing = parser.add_mutually_exclusive_group()
    timing.add_argument('--timeout-seconds', type=int, default=DEFAULT_TIMEOUT_SECONDS,
                        help='push-job completion and polling budget in seconds (default: %(default)s)')
    timing.add_argument('--wait', type=int, help='legacy polling budget; 0 requests a single observation')
    args = parser.parse_args(argv)
    if args.timeout_seconds <= 0 or (args.wait is not None and args.wait < 0):
        parser.error('--timeout-seconds must be positive and --wait must be nonnegative')
    one_shot = args.wait == 0
    budget = args.wait or args.timeout_seconds
    if not re.fullmatch(r'[\w.-]+/[\w.-]+', args.repo) or not re.fullmatch(r'(?:[a-f0-9]{40}|[a-f0-9]{64})', args.head) or args.app <= 0:
        parser.error('invalid push binding')
    required = {}
    for line in os.environ.get('LISTED', '').splitlines():
        words = line.split()
        if not words:
            continue
        if (len(words) < 2 or not re.fullmatch(r'\.github/workflows/[\w-]+\.yml', words[0]) or words[0] in required
                or len(set(words[1:])) != len(words[1:])):
            parser.error('invalid required workflow list')
        required[words[0]] = words[1:]
    if not required.get('.github/workflows/contributed-authored.yml'):
        parser.error('required post-push gate is missing')
    deadline = time.monotonic() + (120 if one_shot else budget)

    def read(route):
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            raise TimeoutError('push observation timed out')
        proc = subprocess.run(['gh', 'api', route], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                              timeout=min(remaining, 20), check=True)
        return json.loads(proc.stdout)

    last_transport = None
    try:
        while True:
            try:
                result = observe(read, args.repo, args.head, args.app, required, budget)
                if time.monotonic() > deadline:
                    raise TimeoutError('push observation timed out')
                print(json.dumps(result, sort_keys=True))
                return 0
            except Pending as exc:
                last_transport = None
                if one_shot:
                    print('Push attestation pending (' + str(exc) + ')', file=sys.stderr)
                    return 2
                if time.monotonic() >= deadline:
                    raise TimeoutError('push observation timed out')
                time.sleep(min(15, max(0, deadline - time.monotonic())))
            except TimeoutError:
                raise
            except (OSError, subprocess.SubprocessError, json.JSONDecodeError) as exc:
                last_transport = exc
                if one_shot or time.monotonic() >= deadline:
                    print('Push attestation unavailable (' + type(exc).__name__ + ')', file=sys.stderr)
                    return 2
                time.sleep(min(15, max(0, deadline - time.monotonic())))
    except TimeoutError:
        if last_transport is not None:
            print('Push attestation unavailable (' + type(last_transport).__name__ + ')', file=sys.stderr)
            return 2
        print(f'Push attestation timed out (budget {120 if one_shot else budget}s)', file=sys.stderr)
        return 1
    except (ValueError, AttributeError, KeyError, TypeError) as exc:
        print('No successful original push observation (' + type(exc).__name__ + ')', file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
