"""Replay both Django chain and optional-route claims on the general and strict floors."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def read(path):
    return json.loads(path.read_bytes())


def run(command):
    subprocess.run(command, check=True, env={}, capture_output=True, text=True)


def check_claim(row, claim, obligation, floor):
    key = 'expected_ident' + obligation.removeprefix('IDENT-')
    want = row[key]
    if floor == 'strict':
        if key + '_strict' in row:
            want = row[key + '_strict']
        elif want['word'] in ('holds', 'disproven'):
            # Both directions in this suite rest on a one-hand genesis footing.
            want = {'word': 'not_established', 'detail': 'premise_unfooted'}
    if claim.get('word') != want['word']:
        raise ValueError(f"{obligation} expected {want}, got {claim.get('word')}/{claim.get('reason')}")
    if want['detail'] and want['detail'] not in (claim.get('reason'), claim.get('answer_word')):
        raise ValueError(f"{obligation} expected {want['detail']}, got {claim.get('reason')}/{claim.get('answer_word')}")
    if obligation == 'IDENT-10' and floor == 'general' and 'assumed_site' in row:
        site = row['assumed_site']
        items = claim.get('assumed_code', [])
        if len(items) != 1 or items[0].get('class') != site['class']:
            raise ValueError('missing unique external middleware assumption')
        places = items[0].get('places', [])
        if len(places) != 1 or (places[0].get('path'), places[0].get('line')) != (site['path'], site['line']):
            raise ValueError('assumption is missing its settings entry')
        if not items[0].get('closer', '').startswith('On Enterprise: '):
            raise ValueError('assumption is missing the Enterprise action')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--kernel', required=True, type=Path)
    parser.add_argument('--work', required=True, type=Path)
    parser.add_argument('--pinned', type=Path, help='use an existing served profile lay')
    parser.add_argument('--floor', choices=['general', 'strict'])
    parser.add_argument('cases', nargs='*')
    args = parser.parse_args()
    suite = Path(__file__).resolve().parent
    repo = suite.parents[2]
    rows = read(suite / 'MANIFEST.json')['cases']
    selected = set(args.cases)
    missing = selected - {row['id'] for row in rows}
    if missing:
        parser.error(f'unknown cases: {sorted(missing)}')
    args.work.mkdir(parents=True, exist_ok=True)
    failures = checks = 0
    with TemporaryDirectory(dir=args.work.resolve(), prefix='django-chain-opt-') as scratch:
        work = Path(scratch)
        pinned = args.pinned.resolve() if args.pinned else work / 'pinned'
        if not args.pinned:
            run([sys.executable, '-I', '-B', repo / 'tools/profile_folder.py', 'lay', '--repo', repo,
                 '--profile', 'python/django', '--served', 'yes', '--out', pinned])
        for row in rows:
            case = row['id']
            if selected and case not in selected:
                continue
            src = suite / 'apps' / case
            dest = work / case
            root = dest / 'input'
            for rel, lines in read(src / 'SOURCES.json').items():
                path = root / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(''.join(lines).encode('utf-8'))
            snap = dest / 'snapshot.json'
            run([sys.executable, '-I', '-B', repo / 'tools/py_ast_snapshot.py', '--input', root,
                 '--scope-declaration', src / 'declaration.json', '--out', snap])
            for floor in ([args.floor] if args.floor else ['general', 'strict']):
                checks += 1
                out = dest / floor / 'claims.json'
                out.parent.mkdir()
                try:
                    run([args.kernel.resolve(), 'check', '--profile', 'python/django', '--pinned', pinned,
                         '--snapshot', snap, '--declaration', src / 'declaration.json', '--premise-floor', floor,
                         '--out', out])
                    claims = {c['obligation_id']: c for c in read(out)['claims']}
                    for oid in ('IDENT-10', 'IDENT-11'):
                        check_claim(row, claims[oid], oid, floor)
                except subprocess.CalledProcessError as err:
                    print(f'{case} {floor}: kernel exited {err.returncode}: {err.stderr}', file=sys.stderr)
                    failures += 1
                except (ValueError, KeyError) as err:
                    print(f'{case} {floor}: {err}', file=sys.stderr)
                    failures += 1
    print(f'{checks - failures}/{checks} case/floor pairs matched')
    return int(failures != 0)


if __name__ == '__main__':
    raise SystemExit(main())
