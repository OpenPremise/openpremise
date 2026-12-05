# Contribute a finite route-access certificate

The registered route-access premise covers two Boolean inputs. In order, the four cases are: a public route with an unsigned caller, a public route with a signed caller, a protected route with an unsigned caller, and a protected route with a signed caller. The reference model grants access in the first, second, and fourth cases. The [slot](/ci/open-entry/slots/route-access.json) pins the exact [reference model](/profiles/OpenRouteAccess.lean).

From a checkout of public `main`, prepare the four outputs and inspect the generated files:

```sh
python3 -I -B ci/tools/open_entry_decider.py prepare --root . --unit route-access --outputs true,true,false,true
git status --short -- contributed/
```

Open a pull request containing only the new folder under `contributed/`. The folder name is the full premise ID from the slot and holds four files: `ROW.json`, `RECORD.json`, `CITES.json`, and `READ.txt`. The admission tool validates the certificate, replays all four inputs against the enrolled rule, and runs both positive and contradiction witnesses (for example, a proposal granting all four cases fails on an unsigned caller reaching a protected route). The accepted files determine both the Lean statement and the content-addressed specification rows.

The publisher carries those public files byte for byte. To inspect the current finite status, run `python3 -I -B ci/tools/open_entry_views.py catalog --root .` (replace `catalog` with `shards` to inspect derived witness rows). The [Premise Blueprint](PREMISE-BLUEPRINT.md) records the statement's exact scope; tying a real framework endpoint to this model requires separate evidence.
