"""Regression cases for the landing, forge evidence and the public workflow cut."""
import copy
import hashlib
import os
from pathlib import Path
import subprocess
import textwrap
import tempfile
import unittest
from unittest import mock


from ci.tools import open_entry_activate as activate
from ci.tools import open_entry_attest as attest
from ci.tools import open_entry_release as release
from ci.tools import open_entry_transport as transport


ROOT = Path(__file__).resolve().parents[3]


class RunEvidence(unittest.TestCase):
    def setUp(self):
        self.repo = 'org/public'
        self.head = '1' * 40
        self.path = '.github/workflows/contributed-authored.yml'
        self.when = '2026-11-26T00:00:00Z'
        source = {'full_name': self.repo}
        actor = {'login': 'merge-app[bot]'}
        self.run = {'id': 29, 'repository': source, 'head_repository': source, 'path': self.path,
                    'head_sha': self.head, 'head_branch': 'main', 'event': 'push', 'run_attempt': 1,
                    'status': 'completed', 'conclusion': 'success', 'actor': actor, 'triggering_actor': actor,
                    'updated_at': self.when}
        runroot = f'repos/{self.repo}/actions/runs'
        self.run_url = runroot + '/29'
        self.job_url = self.run_url + '/attempts/1/jobs?per_page=100'
        mark = {'app': {'id': 38, 'slug': 'merge-app'}, 'name': 'contributed-pushed', 'head_sha': self.head,
                'status': 'completed', 'conclusion': 'neutral', 'completed_at': self.when}
        job = {'id': 33, 'run_id': 29, 'name': 'authored', 'head_sha': self.head, 'status': 'completed',
               'conclusion': 'success', 'completed_at': self.when}
        self.data = {f'repos/{self.repo}/commits/{self.head}/check-runs?app_id=38&filter=all&per_page=100':
                     {'total_count': 1, 'check_runs': [mark]},
                     runroot + f'?event=push&branch=main&head_sha={self.head}&per_page=100':
                     {'total_count': 1, 'workflow_runs': [copy.deepcopy(self.run)]},
                     self.run_url: self.run, self.job_url: {'total_count': 1, 'jobs': [job]}}

    def observe(self):
        return attest.observe(self.data.__getitem__, self.repo, self.head, 38, {self.path: ['authored']})

    def test_own_run_and_job_ids(self):
        self.assertEqual(self.observe()['runs'][self.path], {'run_id': 29, 'attempt': 1, 'jobs': {'authored': 33}})

    def test_thirty_five_minute_run_within_observation_budget(self):
        self.run['updated_at'] = '2026-11-26T00:35:00Z'
        self.data[self.job_url]['jobs'][0]['completed_at'] = self.run['updated_at']
        self.assertEqual(self.observe()['runs'][self.path]['jobs'], {'authored': 33})
        with self.assertRaises(ValueError):
            attest.observe(self.data.__getitem__, self.repo, self.head, 38, {self.path: ['authored']},
                           timeout_seconds=2099)

    def test_scopes_and_bound(self):
        for key, alternate in [('actor', {'login': 'other'}), ('run_attempt', 2), ('head_sha', '2'*40),
                               ('event', 'pull_request'), ('head_branch', 'other'), ('conclusion', 'cancelled'),
                               ('updated_at', '2026-11-26T00:53:01Z')]:
            with self.subTest(key=key), mock.patch.dict(self.run, {key: alternate}), self.assertRaises(ValueError):
                self.observe()

    def test_missing_skipped_and_ambiguous_job(self):
        original = self.data[self.job_url]['jobs'][0]
        for jobs in ([], [dict(original, conclusion='skipped')], [original, original], [dict(original, run_id=30)]):
            with self.subTest(jobs=jobs), mock.patch.dict(self.data[self.job_url], {'total_count': len(jobs), 'jobs': jobs}), self.assertRaises(ValueError):
                self.observe()


class LocalGit(unittest.TestCase):
    def setUp(self):
        self.cleanup = tempfile.TemporaryDirectory()
        self.addCleanup(self.cleanup.cleanup)
        self.tmp = Path(self.cleanup.name)
        self.repo = self.tmp / 'repo'
        subprocess.run(['git', 'init', '-q', '--bare', str(self.repo)], check=True)
        self.env = transport.environment()
        for role in ('AUTHOR', 'COMMITTER'):
            self.env[f'GIT_{role}_NAME'] = transport.DEFAULT_NAME
            self.env[f'GIT_{role}_EMAIL'] = transport.DEFAULT_EMAIL
        tree = transport.oid(self.repo, 'mktree', data=b'')
        self.base = transport.oid(self.repo, 'commit-tree', tree, '-m', 'base', env=self.env)
        rule = self.tmp / 'ci/tools/contributed_admit.py'
        rule.parent.mkdir(parents=True)
        rule.write_bytes(b'# same trusted program\n')
        blob = transport.oid(self.repo, 'hash-object', '-w', '--stdin', data=rule.read_bytes())
        self.base = self.build(self.base, {'ci/tools/contributed_admit.py': blob}, 'policy')
        self.ref = 'refs/heads/main'
        transport.git(self.repo, 'update-ref', self.ref, self.base)
        self.path = 'contributed/' + '3'*64 + '/READ.txt'
        self.file = transport.oid(self.repo, 'hash-object', '-w', '--stdin', data=b'public text\n')
        self.files = {self.path: self.file}
        self.head = self.build(self.base, self.files, 'candidate')

    def build(self, parent, files, tag, remove=False):
        d = self.tmp / tag
        d.mkdir()
        return transport.built(self.repo, parent, files, tag, d, transport.DEFAULT_NAME,
                               transport.DEFAULT_EMAIL, 1720000000, remove=remove)

    def test_atomic_undo_preserves_later_files_and_stale_tip(self):
        later = {'README.md': self.file}
        current = self.build(self.head, later, 'unrelated')
        transport.git(self.repo, 'update-ref', self.ref, current, self.base)
        undo = self.build(current, self.files, 'undo', remove=True)
        self.assertEqual(transport.added(self.repo, undo, current), self.files)
        self.assertEqual(transport.regular(self.repo, undo, 'README.md'), b'public text\n')
        with self.assertRaises(transport.Refusal):
            transport.git(self.repo, 'update-ref', self.ref, undo, self.head)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), current)

    def finish_public_push(self, *, mark=True, attested=True, moved_tip='', judgment='NONE',
                           mark_result='accepted', undo_at='', undo=''):
        # Run the actual shell owner, lease push and recovery against a local bare forge.
        # Only the API, signing identity and independent gate suite are replaced.
        workflow = (ROOT / 'ci/workflows-closed/contributed-merge.yml').read_text()
        self.assertIn('finish_landing "$BUILT" || exit $?', workflow)
        def function(name):
            start = workflow.index('          ' + name + '() {')
            end = workflow.index('\n          }\n', start) + len('\n          }\n')
            return textwrap.dedent(workflow[start:end])
        launcher = self.tmp / 'protected-policy/ci/tools/open_entry_transport.py'
        launcher.parent.mkdir(parents=True, exist_ok=True)
        rule = 'ci/tools/contributed_admit.py'
        (self.tmp / 'protected-policy' / rule).write_bytes((self.tmp / rule).read_bytes())
        subject = launcher.with_name("transport_test_subject.py")
        subject.write_bytes((ROOT / "ci/tools/open_entry_transport.py").read_bytes())
        launcher.with_name("__main__.py").write_text(
            "from unittest.mock import patch\nimport transport_test_subject as subject\n"
            "with patch.object(subject, 'gates_at', lambda *a, **k: {}):\n"
            "    raise SystemExit(subject.main())\n")
        launcher.write_text(
            "import os, sys\nfrom pathlib import Path\n"
            "os.execv(sys.executable, [sys.executable, '-I', '-B', "
            "str(Path(__file__).resolve().parent), *sys.argv[1:]])\n")
        with tempfile.TemporaryDirectory(dir=self.tmp) as work:
            env = dict(os.environ, GIT_ALLOW_PROTOCOL='file', GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM='1',
                       FORGE_GIT=str(self.repo), GITHUB_WORKSPACE=str(self.tmp), W=work,
                       MERGE_NAME=transport.DEFAULT_NAME, MERGE_EMAIL=transport.DEFAULT_EMAIL,
                       ATTEMPTS='3', LANDING=self.head, MARK=str(int(mark)), ATTESTED=str(int(attested)),
                       MOVED=moved_tip, JUDGMENT=judgment, MARK_RESULT=mark_result,
                       UNDO_AT=undo_at, UNDO=undo, RECOVERY=str(ROOT / 'ci/tools/open_entry_recovery.sh'))
            script = '\n'.join(function(n) for n in ('push_main', 'finish_landing', 'new_store', 'no_pack'))
            script += """
source "$RECOVERY"
say() { echo "$*"; }
mint() { return 0; }
git_as() { shift; git "$@"; }
push_mark() { [ "$MARK" = 1 ] || exit 2; }
bounded_landing() { [ "$ATTESTED" = 1 ]; }
walk_now() {
  if [ "$UNDO_AT" = "$1" ]; then
    git -C "$FORGE_GIT" update-ref refs/heads/main "$UNDO" "$LANDING" || exit 2
  fi
  NEAR=$(git -C "$FORGE_GIT" rev-parse refs/heads/main) || exit 2
  OPENED_BY=""; NEARKIND=landing; JUDG="$JUDGMENT"; NMK="current-marks"
  if [ "$NEAR" = "$UNDO" ]; then NEARKIND=undo; fi
}
red_words() { [ "$1" = current-marks ] && printf '%s' 'earlier red judgment'; }
mark_unjudged() {
  case "$JUDGMENT" in GREEN) return 3 ;; RED) return 4 ;; NONE) return 0 ;; *) return 2 ;; esac
}
judge_mark() {
  [ "$1" = "$LANDING" ] && [ "$2" = success ] || return 2
  say "positive mark submitted"
  case "$MARK_RESULT" in
    rejected) return 1 ;;
    lost) JUDGMENT=GREEN; return 1 ;;
    earlier-red) JUDGMENT=RED ;;
    accepted) JUDGMENT=GREEN ;;
  esac
}
fetch_loose() {
  git -C "$1" -c fetch.unpackLimit=9999 fetch -q --no-tags "$FORGE_GIT" "$2" || return 1
  if [ -n "$MOVED" ]; then
    git -C "$FORGE_GIT" update-ref refs/heads/main "$MOVED" "$LANDING" || return 1
    MOVED=""
  fi
}
finish_landing "$LANDING"
"""
            return subprocess.run(['bash', '-c', script], env=env, capture_output=True, text=True)

    def test_mark_failure_rolls_back_after_concurrent_advance(self):
        transport.git(self.repo, 'update-ref', self.ref, self.head, self.base)
        later = self.build(self.head, {'README.md': self.file}, 'concurrent')
        result = self.finish_public_push(mark=False, moved_tip=later)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        undo = transport.oid(self.repo, 'rev-parse', self.ref)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', undo+'^'), later)
        self.assertEqual(transport.added(self.repo, undo, later), self.files)
        self.assertEqual(transport.regular(self.repo, undo, 'README.md'), b'public text\n')
        # A later reintroduction is a new change. Replaying the previous recovery leaves it alone.
        reintroduced = self.build(undo, self.files, 'reintroduced')
        transport.git(self.repo, 'update-ref', self.ref, reintroduced, undo)
        retry = self.finish_public_push(mark=False)
        self.assertEqual(retry.returncode, 1, retry.stdout + retry.stderr)
        self.assertIn('already stands', retry.stdout)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), reintroduced)

    def test_bounded_gate_and_success_controls(self):
        transport.git(self.repo, 'update-ref', self.ref, self.head, self.base)
        success = self.finish_public_push()
        self.assertEqual(success.returncode, 0, success.stdout + success.stderr)
        self.assertIn('positive mark submitted', success.stdout)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), self.head)
        missing = self.finish_public_push(attested=False)
        self.assertEqual(missing.returncode, 1, missing.stdout + missing.stderr)
        tip = transport.oid(self.repo, 'rev-parse', self.ref)
        self.assertEqual(transport.added(self.repo, tip, self.head), self.files)

    def test_confirmed_green_and_ambiguous_mark_response(self):
        transport.git(self.repo, 'update-ref', self.ref, self.head, self.base)
        for judgment, response, expected in [('GREEN', 'accepted', 0), ('NONE', 'lost', 0), ('NONE', 'rejected', 2)]:
            with self.subTest(judgment=judgment, response=response):
                result = self.finish_public_push(judgment=judgment, mark_result=response)
                self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
                self.assertEqual('positive mark submitted' in result.stdout, judgment == 'NONE')
                self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), self.head)

    def test_earlier_red_defeats_merge_success(self):
        for judgment, response in [('RED', 'accepted'), ('NONE', 'earlier-red')]:
            with self.subTest(judgment=judgment):
                transport.git(self.repo, 'update-ref', self.ref, self.head)
                result = self.finish_public_push(judgment=judgment, mark_result=response)
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertEqual('positive mark submitted' in result.stdout, judgment == 'NONE')
                tip = transport.oid(self.repo, 'rev-parse', self.ref)
                self.assertEqual(transport.added(self.repo, tip, self.head), self.files)

    def test_completed_undo_supersedes_landing(self):
        undo = self.build(self.head, self.files, 'concurrent-undo', remove=True)
        for walk in ('attest-before', 'attest-after'):
            with self.subTest(walk=walk):
                transport.git(self.repo, 'update-ref', self.ref, self.head)
                result = self.finish_public_push(undo_at=walk, undo=undo)
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertEqual('positive mark submitted' in result.stdout, walk == 'attest-after')
                self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), undo)

    def test_recovery_refuses_to_remove_a_later_edit(self):
        removed = self.build(self.head, self.files, 'remove', remove=True)
        replacement = transport.oid(self.repo, 'hash-object', '-w', '--stdin', data=b'later edit')
        edited = self.build(removed, {self.path: replacement}, 'edit')
        transport.git(self.repo, 'update-ref', self.ref, edited, self.base)
        result = self.finish_public_push(mark=False)
        self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), edited)
        self.assertEqual(transport.regular(self.repo, edited, self.path), b'later edit')

    def test_second_parent_cannot_authorize_recovery(self):
        side = self.build(self.base, {'README.md': self.file}, 'side')
        tree = transport.oid(self.repo, 'rev-parse', self.head+'^{tree}')
        merge = transport.oid(self.repo, 'commit-tree', tree, '-p', side, '-p', self.head, '-m', 'merge', env=self.env)
        transport.git(self.repo, 'update-ref', self.ref, merge, self.base)
        result = self.finish_public_push(mark=False)
        self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), merge)

    def test_wrong_undo_blob_stops(self):
        with self.assertRaisesRegex(transport.Refusal, 'changed'):
            self.build(self.head, {self.path: '2'*40}, 'mismatch', remove=True)

    def test_gate_refusal_keeps_main(self):
        with mock.patch.object(transport, 'decide', return_value=['3'*64]), mock.patch.object(
                transport, 'gates_at', side_effect=transport.Refusal('boundary refused')):
            with self.assertRaisesRegex(transport.Refusal, 'boundary'):
                transport.land(self.repo, self.head, timestamp=1720000001, gates_root=self.tmp)
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), self.base)

    def test_second_admission_stops_before_gates(self):
        with mock.patch.object(transport, 'decide', side_effect=[['3'*64], transport.Refusal('current ledger')]), mock.patch.object(transport, 'gates_at') as gates:
            with self.assertRaisesRegex(transport.Refusal, 'current ledger'):
                transport.land(self.repo, self.head, timestamp=1720000001, gates_root=self.tmp)
            gates.assert_not_called()
        self.assertEqual(transport.oid(self.repo, 'rev-parse', self.ref), self.base)


class ReleaseIssuer(unittest.TestCase):
    def test_issuer_job_and_public_commit_binding(self):
        oid = 'a' * 40
        key = 'release/spec/spec-kernel-rows'
        check = {'name': key, 'status': 'completed', 'conclusion': 'success', 'app': {'id': 13},
                 'head_sha': oid, 'external_id': f'release-v1:{oid}:71:87',
                 'details_url': 'https://github.com/org/private/actions/runs/71/job/87'}
        def read(route):
            self.assertIn('/' + oid + '/', route)
            return {'total_count': 1, 'check_runs': [check]}
        args = (read, 'org/public', 'org/private', oid, 13, [key])
        self.assertEqual(release.release_results(*args), {key: {'run': 71, 'job': 87}})
        for change in ({'head_sha': 'b' * 40}, {'app': {'id': 14}}, {'details_url': ''},
                       {'external_id': f'release-v1:{oid}:72:87'}, {'conclusion': 'skipped'}):
            with self.subTest(change=change), mock.patch.dict(check, change), self.assertRaises(ValueError):
                release.release_results(*args)


class ActiveWorkflows(unittest.TestCase):
    def test_templates_run_hosted(self):
        for name in activate.TEMPLATES:
            with self.subTest(workflow=name):
                text = (ROOT / 'ci/workflows-closed' / (name + '.yml')).read_text()
                self.assertTrue(activate.hosted(text))

    def test_delegated_release_obligations(self):
        for filename, wanted in [('spec.yml', 'spec-kernel-rows'), ('spec-house.yml', 'spec-root-rows')]:
            source = (ROOT / '.github/workflows' / filename).read_text()
            self.assertIn(wanted, activate.seat_jobs(source))

    def test_mixed_job_forms_refused(self):
        known = 'jobs:\n  ordinary:\n    runs-on: ubuntu-24.04\n'
        for extra in ["  'additional':\n    runs-on: ubuntu-latest", "  extra: {runs-on: ubuntu-latest}",
                      "  <<: *job_map", "  other:\n    'runs-on': ubuntu-24.04"]:
            with self.subTest(extra=extra), self.assertRaises(ValueError):
                activate.hosted(known + extra)

    def test_private_runner_and_cut_digest(self):
        with self.assertRaisesRegex(ValueError, 'literal'):
            activate.hosted('jobs:\n  tests:\n    runs-on: [self-hosted, linux]\n')
        raw = b'ci/boundary/HOUSE.json\nci/workflows-closed/\n'
        self.assertEqual(len(activate.pinned_list(raw, hashlib.sha256(raw).hexdigest())), 2)
        with self.assertRaisesRegex(ValueError, 'digest'):
            activate.pinned_list(raw, '0'*64)


if __name__ == '__main__':
    unittest.main()
