# Cases: Flask application factories

Planted acceptance cases for Flask application factories under `AUTH-1` (`python/flask`), covering 55 active `WF` case groups (`WF-01`–`WF-13`, `WF-14b`, `WF-14c`, `WF-15`–`WF-54`):

- **Group 1 (`WF-01`–`WF-14c`):** Admitted factory forms, direct routes and `add_url_rule`, blueprints and prefixes, depth-2 repository helpers including `app.teardown_appcontext`, audited inert-extension table matching (with case-local fixture row), and customer-stated external call conditions (`factory_external_call_not_stated`, `holds_on_stated_factory_calls`, `holds_on_stated_machinery_and_factory_calls`).
- **Group 2 (`WF-15`–`WF-53`):** Soundness and boundary refusals emitting exact module/input-extent gaps withholding `flask.route`, including `B.add_url_rule` (`WF-40g`), multi-file blueprints both ways (`WF-46a`/`WF-46b`), non-override of known-active and inert-table extensions (`WF-47a`/`WF-47b`), partial/unguarded/declaration-refusal cases (`WF-48a`/`WF-48b`/`WF-48c`), the 12-item 3,982-byte `stated_calls` boundary case (`WF-48d`), and Row 5 Cut 19 soundness cases (`WF-49`–`WF-53`: view-attribute refusal, non-direct extension receiver RHS, unfooted LoginManager refusal, attribute-chain default refusal, `fails` footing closure, and local vs app-escaping named expressions).

- **WF-54** checks startup source identity, Python argument binding and effects during module import. The R2 sort gives the Linux replay expectations.

## Regeneration

    python3.14 -I -B kernel/cases/flask-factory/make_cases.py kernel/cases/flask-factory

## Selected startup controls

With the Linux kernel and served Flask pin, run the two literal-default controls at each floor. Use a fresh work directory for each run.

```sh
python3.14 -I -B kernel/cases/flask-factory/run_startup_cases.py --kernel "$KERNEL" --pinned "$FLASK_PIN" --premise-floor general --work "$RUN/wf54-general"
python3.14 -I -B kernel/cases/flask-factory/run_startup_cases.py --kernel "$KERNEL" --pinned "$FLASK_PIN" --premise-floor strict --work "$RUN/wf54-strict"
```
