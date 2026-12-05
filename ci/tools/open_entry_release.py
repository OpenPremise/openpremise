"""Bind the private release reporter's checks to the private Actions jobs that produced them."""
import argparse
import json
import os
import re
import subprocess
import sys
import time


def release_results(public_read, repo, private, head, reporter, expected):
    if (reporter <= 0 or not all(re.fullmatch(r'[\w.-]+/[\w.-]+', r) for r in (repo, private))
            or not re.fullmatch(r'[a-f0-9]{40}', head) or not expected or len(set(expected)) != len(expected)
            or any(not re.fullmatch(r'release/[\w-]+/[\w-]+', key) for key in expected)):
        raise ValueError('incomplete release reporting policy')
    page = public_read(f'repos/{repo}/commits/{head}/check-runs?app_id={reporter}&filter=all&per_page=100')
    checks = page['check_runs']
    if page['total_count'] != len(checks) or len(checks) > 100:
        raise ValueError('incomplete release report page')
    seen = {}
    for check in checks:
        key = check.get('name')
        if key not in expected:
            continue
        if key in seen or check['app']['id'] != reporter or check['head_sha'] != head:
            raise ValueError('ambiguous release report')
        seen[key] = None
        if check.get('status') != 'completed':
            continue
        match = re.fullmatch('release-v1:' + head + r':([1-9][0-9]*):([1-9][0-9]*)', check.get('external_id') or '')
        if (not match or check.get('conclusion') != 'success' or check.get('details_url') !=
                f'https://github.com/{private}/actions/runs/{match[1]}/job/{match[2]}'):
            raise ValueError('release report lacks a successful private job binding')
        ri, ji = int(match[1]), int(match[2])
        # The protected release reporter is the issuer of this binding. The public
        # workflow has no read capability on the private run or its logs.
        seen[key] = {'run': ri, 'job': ji}
    if not all(seen.get(key) for key in expected):
        return None
    return seen


DEFAULT_TIMEOUT_SECONDS = 2700


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--timeout-seconds', type=int, default=DEFAULT_TIMEOUT_SECONDS,
                        help='total release-job observation budget in seconds (default: %(default)s)')
    args = parser.parse_args(argv)
    if args.timeout_seconds <= 0:
        parser.error('--timeout-seconds must be positive')
    repo, private, head, reporter = (os.environ[k] for k in ('REPOSITORY', 'PRIVATE_REPOSITORY', 'HEAD', 'REPORTER_ID'))
    expected = os.environ['REQUIRED_RESULTS'].split()
    if expected == ['none']:
        return 0
    deadline = time.monotonic() + args.timeout_seconds

    def read(route):
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            raise TimeoutError('release reports timed out')
        raw = subprocess.check_output(['gh', 'api', route], timeout=min(remaining, 20), stderr=subprocess.DEVNULL)
        return json.loads(raw)

    last_transport = None
    try:
        while True:
            try:
                results = release_results(read, repo, private, head, int(reporter), expected)
                if results and time.monotonic() <= deadline:
                    print(json.dumps({'public_head': head, 'results': results}, sort_keys=True))
                    return 0
                last_transport = None
                if time.monotonic() >= deadline:
                    raise TimeoutError('release results pending at deadline')
                time.sleep(min(10, max(0, deadline - time.monotonic())))
            except TimeoutError:
                raise
            except (OSError, subprocess.SubprocessError, json.JSONDecodeError) as exc:
                last_transport = exc
                if time.monotonic() >= deadline:
                    print('Private release attestation unavailable (' + type(exc).__name__ + ')', file=sys.stderr)
                    return 2
                time.sleep(min(10, max(0, deadline - time.monotonic())))
    except TimeoutError:
        if last_transport is not None:
            print('Private release attestation unavailable (' + type(last_transport).__name__ + ')', file=sys.stderr)
            return 2
        print(f'Private release attestation timed out (budget {args.timeout_seconds}s)', file=sys.stderr)
    except (KeyError, TypeError, ValueError, AttributeError) as exc:
        print('Private release attestation unavailable (' + type(exc).__name__ + ')', file=sys.stderr)
    return 1


if __name__ == '__main__':
    sys.exit(main())
