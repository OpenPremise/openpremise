"""Tests for evidence attribution, priority and the public work-unit boundary."""
from contextlib import redirect_stdout
import io
import json
from pathlib import Path
import os
from tempfile import TemporaryDirectory
import unittest

import blueprint_demand_ranker as ranker


class RankerTests(unittest.TestCase):
    def setUp(self):
        self.temp = TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.pid = "a" * 64
        self.premise = "premise:" + self.pid
        self.rule = "rule:python/flask:AUTH-2:role_guard"
        self.bp = self.root / "INDEX.json"
        self.data = {"schema": "premise-blueprint/v1", "ledger_rows": 2, "targets": [{
            "id": self.pid, "alias": "Public role semantics", "grade": "genesis", "scope": "model", "used_by": [
                "python/flask · one variant", "python/flask · another", "python/django · the shared rule"],
            "not_established": [{"what": "Source semantics", "work": "Pin the exact release."}]}], "profiles": [
                {"profile": "python/flask", "table": "flask/CLAIMS-TABLE.json", "rules": {
                    "role_guard": [{"theorem": None, "obligation": "AUTH-2", "line": 1},
                                   {"theorem": None, "obligation": "AUTH-2", "line": 2}],
                    "settled": [{"theorem": {"name": "already"}, "obligation": "AUTH-6", "line": 3}]}},
                {"profile": "python/django", "table": "django/CLAIMS-TABLE.json", "rules": {}}]}
        self.bp.write_text(json.dumps(self.data))
        self.sha = ranker.digest(self.bp.read_bytes())

    def jsonl(self, name, *rows):
        path = self.root / name
        path.write_text("".join(json.dumps(r) + "\n" for r in rows))
        return path

    def signal(self, **kw):
        r = dict(schema="blueprint-blockers/v1", repo="Example/App", blueprint_sha256=self.sha, profile="python/flask",
                 obligation="AUTH-2", floor="strict", word="not_established", target_word="holds",
                 complete=True, input_sha256="1" * 64, claim_sha256="2" * 64, blocker_sets=[[self.rule]])
        return dict(r, **kw)

    def pair(self, **kw):
        arm = dict(usable=True, input_sha256="1" * 64, controls_sha256="2" * 64, app_commit="3" * 40,
                   engine_commit="4" * 40, claim_sha256="5" * 64, word="not_established")
        return dict(dict(schema="blueprint-proof-pair/v1", repo="Example/App", blueprint_sha256=self.sha,
                         profile="python/flask", obligation="AUTH-2", floor="strict", changed_targets=[self.rule],
                         before=arm, after=dict(arm, engine_commit="6" * 40, claim_sha256="7" * 64, word="holds")), **kw)

    def jobs(self, **inputs):
        return {j["id"]: j for j in ranker.build(self.bp, **inputs)["jobs"]}

    def test_index_contains_every_unbound_variant_and_unused_genesis(self):
        self.data["targets"].append(dict(self.data["targets"][0], id="b" * 64, used_by=[], not_established=[]))
        self.bp.write_text(json.dumps(self.data))
        jobs = self.jobs()
        self.assertEqual(jobs[self.rule]["lines"], [1, 2])
        self.assertEqual(jobs[self.premise]["profile_fanout"], 2)
        self.assertEqual(jobs["premise:" + "b" * 64]["profile_fanout"], 0)
        self.assertEqual(len(jobs), 4)
        self.assertFalse(any("settled" in k for k in jobs))

    def test_only_declared_singleton_in_complete_alternatives_is_addressable(self):
        obs = self.signal(blocker_sets=[[self.premise, self.rule], [self.rule]])
        jobs = self.jobs(feeds=[self.jsonl("one", obs, obs, self.signal(repo="B/Other", complete=False))])
        self.assertEqual(jobs[self.rule]["conditional_strict_repos"], ["example/app"])
        self.assertEqual(jobs[self.rule]["marginal_strict_repos"], 0)
        self.assertEqual(jobs[self.premise]["conditional_strict_repos"], [])
        self.assertEqual(jobs[self.rule]["priority_vector"], [0, 1, 1])
        self.assertEqual(jobs[self.premise]["pareto_front"], jobs[self.rule]["pareto_front"])

    def test_matched_singleton_and_request_dedup_across_files(self):
        a = self.jsonl("a", self.pair(), self.pair(floor="general"))
        b = self.jsonl("b", self.pair(repo="example/APP"))
        jobs = self.jobs(comparisons=[a, b, a], feeds=[self.jsonl("c", self.signal())])
        self.assertEqual(jobs[self.rule]["priority_vector"], [1, 1, 1])
        self.assertEqual(jobs[self.rule]["marginal_strict_repos"], 1)
        self.assertEqual(jobs[self.rule]["marginal_general_repos"], 1)
        self.assertEqual(self.jobs(comparisons=[a, b]), self.jobs(comparisons=[b, a, b]))

    def test_combined_intervention_has_no_individual_gain(self):
        jobs = self.jobs(comparisons=[self.jsonl("pair", self.pair(changed_targets=[self.rule, self.premise]))])
        for k in (self.rule, self.premise):
            self.assertEqual(jobs[k]["joint_intervention_repos"], ["example/app"])
            self.assertEqual(jobs[k]["marginal_strict_repos"], 0)

    def test_mismatch_raises_and_unusable_or_wrong_polarity_never_counts(self):
        for delta in ({"controls_sha256": "c" * 64}, {"input_sha256": "d" * 64}, {"app_commit": "8" * 40}):
            row = self.pair()
            row["after"].update(delta)
            with self.assertRaisesRegex(ValueError, "mismatched"):
                self.jobs(comparisons=[self.jsonl("pair", row)])
        for delta in ({"usable": False}, {"word": "disproven"}, {"word": "holds_on_assumed_code", "premise_ids": [self.pid]}):
            row = self.pair()
            row["after"].update(delta)
            self.assertEqual(self.jobs(comparisons=[self.jsonl("pair", row)])[self.rule]["marginal_strict_repos"], 0)

    def test_general_conditional_requires_named_premises(self):
        row = self.pair(floor="general")
        row["after"]["word"] = "holds_on_assumed_code"
        self.assertEqual(self.jobs(comparisons=[self.jsonl("pair", row)])[self.rule]["marginal_general_repos"], 0)
        row["after"]["premise_ids"] = [self.pid]
        self.assertEqual(self.jobs(comparisons=[self.jsonl("pair", row)])[self.rule]["marginal_general_repos"], 1)
        row["after"]["word"] = "holds_on_assumed_undefined"
        self.assertEqual(self.jobs(comparisons=[self.jsonl("pair", row)])[self.rule]["marginal_general_repos"], 0)

    def test_removing_general_assumption_is_no_new_general_reach(self):
        row = self.pair(floor="general")
        row["before"]["word"] = "holds_on_assumed_code"
        signal = self.signal(floor="general", word="holds_on_assumed_code")
        job = self.jobs(comparisons=[self.jsonl("pair", row)], feeds=[self.jsonl("block", signal)])[self.rule]
        self.assertEqual(job["priority_vector"], [0, 0, 1])
        self.assertEqual(job["demand_by_floor"], {"general": ["example/app"]})
        row["floor"] = "strict"
        self.assertEqual(self.jobs(comparisons=[self.jsonl("pair", row)])[self.rule]["marginal_strict_repos"], 1)

    def test_source_bindings_and_scope_are_required(self):
        for change in ({"blueprint_sha256": "9"*64}, {"profile": "python/django"}, {"obligation": "AUTH-4"},
                       {"blocker_sets": [["missing"]]}, {"complete": 1}):
            with self.assertRaises(ValueError):
                self.jobs(feeds=[self.jsonl("s", self.signal(**change))])

    def test_historical_demand_does_not_imply_causal_gain(self):
        raw = dict(repo="example/test", reading="not_established", stack="python/flask", item="first_run:AUTH-2",
                   evidence="permitted.json#/rows/1", reason="route census unavailable")
        # The evidence reference is data. The named target is intentionally absent from disk.
        report = ranker.build(self.bp, feeds=[self.jsonl("feed", raw, dict(raw, evidence="example/secrets.local"))])
        jobs = {j["id"]: j for j in report["jobs"]}
        self.assertEqual(jobs[self.rule]["historical_obligation_repos"], ["example/test"])
        self.assertEqual(jobs[self.rule]["marginal_general_repos"], 0)
        self.assertEqual(report["inputs"][0]["excluded_evidence_rows"], 1)
        gap = next(j for j in jobs.values() if j["kind"] == "reader_gap")
        self.assertEqual(gap["demand_by_floor"], {"unspecified": ["example/test"]})
        self.assertNotIn("example/test", ranker.brief(gap, "external"))

    def test_real19_status_is_filtered_and_floor_known(self):
        one = dict(repo="sample/web", stack="flask", app="A-a", artifacts="A-a/strict", floor="strict",
                   obligation="AUTH-2", status="claim", word="not_established", reason="reader gap", gaps={"site_unread": 1})
        path = self.root / "replay.json"
        path.write_text(json.dumps({"rows": [one, dict(one, repo="another/app", status="input_changed")]}))
        jobs = self.jobs(replays=[path])
        gaps = [j for j in jobs.values() if j["kind"] == "reader_gap"]
        self.assertEqual(len(gaps), 2)
        self.assertTrue(all(j["demand_by_floor"] == {"strict": ["sample/web"]} for j in gaps))

    def test_filesystem_fence_requires_regular_files_and_excludes_synonyms_via_links(self):
        relative = self.root / "through-link"
        relative.symlink_to(self.root, target_is_directory=True)
        with self.assertRaises(OSError):
            ranker.read_file(relative / "INDEX.json")
        for path in (".git/config", "deploy/example.key", "secrets.local",
                     Path("child") / os.pardir / "INDEX.json"):
            with self.assertRaisesRegex(ValueError, "excluded"):
                ranker.read_file(self.root / path)
        with self.assertRaises(OSError):
            ranker.directory(relative / "new", create=True)
        self.assertFalse((self.root / "new").exists())

    def test_native_verdict_refusal_takes_priority_over_displayed_word(self):
        envelope = {"schema": "assure.serve.verdict/v1", "stack": "python/flask",
                    "machines": {"read": ["M2"], "refused": [{"machine": "M1"}]},
                    "rows": [{"id": "AUTH-2", "machine": "M1", "status": "holds"},
                             {"id": "AUTH-2", "machine": "M2", "status": "holds"}]}
        doc = {"schema": "symbolia.experiment.corpus-scale-result/v1", "repo": "example/app",
               "commit": "9"*40, "legs": {"first_run": {"envelope": envelope}}}
        path = self.root / "verdict.json"
        path.write_text(json.dumps(doc))
        out = ranker.build(self.bp, verdicts=[path])
        self.assertEqual(out["inputs"][0]["rows_without_machine_read"], 1)
        self.assertEqual(out["inputs"][0]["other_machine_rows"], 1)
        job = next(j for j in out["jobs"] if j["kind"] == "reader_gap")
        self.assertEqual(job["title"], "machine refused")
        self.assertEqual(job["demand_by_floor"], {"unspecified": ["example/app"]})
        self.assertEqual(job["marginal_strict_repos"], 0)
        envelope["machines"]["read"].append("M1")
        path.write_text(json.dumps(doc))
        with self.assertRaisesRegex(ValueError, "conflicting"):
            ranker.build(self.bp, verdicts=[path])

    def test_deterministic_files_and_available_briefs(self):
        out = self.root / "output"
        args = ["--blueprint", str(self.bp), "--out", str(out)]
        ranker.main(args)
        first = {p.name: p.read_bytes() for p in out.iterdir()}
        ranker.main(args)
        self.assertEqual(first, {p.name: p.read_bytes() for p in out.iterdir()})
        self.assertEqual(set(first), set(ranker.FILES))
        text = io.StringIO()
        with redirect_stdout(text):
            ranker.main(["--blueprint", str(self.bp), "--brief", self.rule, "--audience", "external"])
        self.assertIn("contributed/<id>/", text.getvalue())
        for filename in ("ROW.json", "CITES.json", "RECORD.json", "READ.txt", "SECOND.txt"):
            self.assertIn(filename, text.getvalue())
        self.assertIn("positive", text.getvalue())


if __name__ == "__main__":
    unittest.main()
