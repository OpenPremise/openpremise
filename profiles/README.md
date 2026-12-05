# profiles: the Lean side of each profile

Each profile's machine, its rules in Lean, and the proofs about them: for example `HttpObservedNosniffRules.lean` for
the observed HTTP profile, `JavascriptExpressGuardProof.lean` for Express, and the `ModelWordEntry*.lean` entry files,
one or more per profile.

The runtime profile files the checker reads (rules, kinds, words and claims table) live in
[kernel/profiles/](/kernel/profiles/). The definition of a verdict is in [claims/Verdict.lean](/claims/Verdict.lean).
