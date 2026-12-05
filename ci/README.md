# ci: the gates

On pull requests, the boundary, clean-history, Lean and specification workflows take their validation scripts from the base revision and apply them to the proposed tree. The [build workflow](/.github/workflows/build.yml) compiles the head checkout offline using its own Rust pin. The [public comparator](/.github/workflows/comparator-public.yml) also builds the head's release kernel with that pin. The [published workflows](/.github/workflows/) show the jobs and inputs for each event.

To reproduce a check, start with the row runner [tools/spec_run.py](tools/spec_run.py) and one named suite in
[spec/](spec/): each suite folder holds a `ROWS.json` of inputs and expected outputs (for example `spec/kernel_pd_rls/`,
the declared PostgreSQL row-level security cases). The other folders:

- [boundary/](boundary/): which paths are open and which are refused, checked by `ci/tools/boundary.py`.
- [clean-history/](clean-history/): the e-mail domains a commit may be authored from; the rules every commit's
  message and tree are held to are in `ci/tools/clean_history.py`.
- [tools/](tools/): the gate programs; [tools/REQUIREMENT-MANIFEST-INDEX.md](tools/REQUIREMENT-MANIFEST-INDEX.md)
  lists every requirements manifest.
- The [contributor admission specification](tools/contributed_admit.requirements.md) describes the local add-only check. The public cut ships the validator without an automatic contribution merge workflow.
