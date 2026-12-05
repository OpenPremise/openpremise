"""Job observation budgets can be exercised without a forge or a real wait."""
from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
import json
import os
import subprocess
import unittest
from unittest.mock import patch

from ci.tools import open_entry_attest as attest
from ci.tools import open_entry_release as release


class ObservationBudget(unittest.TestCase):
    public_head = '3' * 40
    required = '.github/workflows/contributed-authored.yml authored'

    def assert_pending_timeout(self, module, args, environ, poll, pending, budget):
        ticks = [0]
        def sleep(seconds):
            self.assertGreater(seconds, 0)
            ticks[0] += seconds

        error = StringIO()
        with (patch.dict(os.environ, environ), patch.object(module, poll, **pending) as observe,
              patch.object(module.time, 'monotonic', side_effect=lambda: ticks[0]),
              patch.object(module.time, 'sleep', side_effect=sleep), redirect_stderr(error),
              redirect_stdout(StringIO())):
            self.assertEqual(module.main(args), 1)
        self.assertEqual(ticks[0], budget)
        self.assertTrue(observe.called)
        self.assertIn(f'timed out (budget {budget}s)', error.getvalue())

    def test_release_waits_until_default_or_explicit_deadline(self):
        env = dict(REPOSITORY='sample/public', PRIVATE_REPOSITORY='sample/build', HEAD=self.public_head,
                   REPORTER_ID='7', REQUIRED_RESULTS='release/build/lake')
        for args, budget in (([], 2700), (['--timeout-seconds', '2'], 2)):
            with self.subTest(args=args):
                self.assert_pending_timeout(release, args, env, 'release_results', {'return_value': None}, budget)

    def test_push_waits_until_default_or_explicit_deadline(self):
        args = ['--repo', 'sample/public', '--app', '7', '--head', self.public_head]
        for options, budget in (([], 3180), (['--timeout-seconds', '2'], 2), (['--wait', '2'], 2)):
            with self.subTest(options=options):
                self.assert_pending_timeout(attest, args + options, {'LISTED': self.required}, 'observe',
                                            {'side_effect': attest.Pending('CI in progress')}, budget)

    def test_nonpositive_timeout_rejected_before_poll(self):
        args = ['--repo', 'sample/public', '--app', '7', '--head', self.public_head]
        for mod, prefix in ((attest, args), (release, [])):
            with self.subTest(mod=mod.__name__), redirect_stderr(StringIO()), self.assertRaises(SystemExit) as fail:
                mod.main(prefix + ['--timeout-seconds', '0'])
            self.assertEqual(fail.exception.code, 2)


    def test_transient_api_errors_retried_to_success(self):
        ticks = [0]
        def sleep(seconds):
            self.assertGreater(seconds, 0)
            ticks[0] += seconds

        # Attest: CalledProcessError + TimeoutExpired + JSONDecodeError -> success
        attest_args = ['--repo', 'sample/public', '--app', '7', '--head', self.public_head, '--timeout-seconds', '60']
        attest_seq = [
            subprocess.CalledProcessError(1, ['gh', 'api']),
            subprocess.TimeoutExpired(['gh', 'api'], 20),
            json.JSONDecodeError('bad', '', 0),
            {'repository': 'sample/public', 'actor': 'bot[bot]', 'head': self.public_head, 'runs': {}},
        ]
        out = StringIO()
        with (patch.dict(os.environ, {'LISTED': self.required}),
              patch.object(attest, 'observe', side_effect=attest_seq) as obs,
              patch.object(attest.time, 'monotonic', side_effect=lambda: ticks[0]),
              patch.object(attest.time, 'sleep', side_effect=sleep),
              redirect_stderr(StringIO()), redirect_stdout(out)):
            self.assertEqual(attest.main(attest_args), 0)
        self.assertEqual(obs.call_count, 4)
        self.assertEqual(ticks[0], 45)
        self.assertIn(self.public_head, out.getvalue())

        # Release: CalledProcessError + TimeoutExpired -> success
        ticks[0] = 0
        env = dict(REPOSITORY='sample/public', PRIVATE_REPOSITORY='sample/build', HEAD=self.public_head,
                   REPORTER_ID='7', REQUIRED_RESULTS='release/build/lake')
        rel_seq = [
            subprocess.CalledProcessError(1, ['gh', 'api']),
            subprocess.TimeoutExpired(['gh', 'api'], 20),
            {'release/build/lake': {'run': 1, 'job': 2}},
        ]
        out2 = StringIO()
        with (patch.dict(os.environ, env),
              patch.object(release, 'release_results', side_effect=rel_seq) as rel,
              patch.object(release.time, 'monotonic', side_effect=lambda: ticks[0]),
              patch.object(release.time, 'sleep', side_effect=sleep),
              redirect_stderr(StringIO()), redirect_stdout(out2)):
            self.assertEqual(release.main(['--timeout-seconds', '60']), 0)
        self.assertEqual(rel.call_count, 3)
        self.assertEqual(ticks[0], 20)
        self.assertIn(self.public_head, out2.getvalue())

    def test_exhausted_transport_errors_return_no_answer(self):
        ticks = [0]
        def sleep(seconds):
            self.assertGreater(seconds, 0)
            ticks[0] += seconds

        attest_args = ['--repo', 'sample/public', '--app', '7', '--head', self.public_head, '--timeout-seconds', '30']
        err = StringIO()
        with (patch.dict(os.environ, {'LISTED': self.required}),
              patch.object(attest, 'observe', side_effect=subprocess.TimeoutExpired(['gh', 'api'], 20)),
              patch.object(attest.time, 'monotonic', side_effect=lambda: ticks[0]),
              patch.object(attest.time, 'sleep', side_effect=sleep),
              redirect_stderr(err), redirect_stdout(StringIO())):
            self.assertEqual(attest.main(attest_args), 2)
        self.assertEqual(ticks[0], 30)
        self.assertIn('unavailable', err.getvalue())

        # Definite ValueError still returns 1 immediately without retrying
        ticks[0] = 0
        err2 = StringIO()
        with (patch.dict(os.environ, {'LISTED': self.required}),
              patch.object(attest, 'observe', side_effect=ValueError('push run did not succeed')),
              patch.object(attest.time, 'monotonic', side_effect=lambda: ticks[0]),
              patch.object(attest.time, 'sleep', side_effect=sleep),
              redirect_stderr(err2), redirect_stdout(StringIO())):
            self.assertEqual(attest.main(attest_args), 1)
        self.assertEqual(ticks[0], 0)

        # Release exhausted transport errors also return 2
        ticks[0] = 0
        env = dict(REPOSITORY='sample/public', PRIVATE_REPOSITORY='sample/build', HEAD=self.public_head,
                   REPORTER_ID='7', REQUIRED_RESULTS='release/build/lake')
        err3 = StringIO()
        with (patch.dict(os.environ, env),
              patch.object(release, 'release_results', side_effect=subprocess.CalledProcessError(1, ['gh', 'api'])),
              patch.object(release.time, 'monotonic', side_effect=lambda: ticks[0]),
              patch.object(release.time, 'sleep', side_effect=sleep),
              redirect_stderr(err3), redirect_stdout(StringIO())):
            self.assertEqual(release.main(['--timeout-seconds', '20']), 2)
        self.assertEqual(ticks[0], 20)
        self.assertIn('unavailable', err3.getvalue())


if __name__ == '__main__':
    unittest.main()
