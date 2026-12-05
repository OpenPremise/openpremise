# Python/Flask Declaration Format (`kernel/declarations/python-flask`)

This folder holds the declaration rules and made-form table for the `python/flask` profile (`schema: "assure.python-auth.declaration/v1"`, `language: "python"`, `idiom: "flask-session-decorator"`).

## Files in this folder

- `ROWS.json`: Complete declaration schema rows enforced before facts are made (`json_type`, `keys_within`, `has_key`, patterns, item caps, closed value lists, and `differences_recorded`).
- `LISTING.json`: Listing-stage declaration closure (`public_routes` and top-level `keys_within`).
- `DECLARED-FORM-TABLE.json`: Table translating a handed `assure.python-auth.declaration/v1` document into the profile's made form (`assure.identity.declaration/v1`).
- `README.md`: Summary of the folder's files, admitted top-level declaration members, and the full condition text for `factory_external_call_conditions`.

## Admitted top-level declaration members

Every top-level member admitted by `ROWS.json` (`keys_within`, 34 members):

- Identity and profile header: `schema`, `id`, `language`, `idiom`, `interpreter_release`.
- Application layout and roots: `app_roots`, `import_roots`, `app_objects` (each item names `module`, `name`, optional `factory`, and optional `factory_args` — a list of at most 16 literal arguments matching a declared factory's parameters).
- Session credentials and guards: `credentials`, `session_identity_key`, `session_state_keys`, `session_elevation_keys`, `second_factor_keys`, `guards`, `identity_writers`, `elevation_writers`, `signout_views`.
- Libraries and routes: `libraries`, `unconfirmed_libraries`, `public_routes`, `registrations_complete`, `requirements_file`.
- Configuration and outside-code statements: `instance_config`, `config_surfaces`, `declared_handoffs`, `machinery`, `factory_external_call_conditions`.
- Standing release-gate flags (admitted and not read): `execution_authorized`, `hardware_authorized`, `industrial_release_authorized`, `release_allowed`, `physical_validation`, `simulation`, `self_approved`.

## factory_external_call_conditions

Optional list (at most 12 items) of standalone outside calls in your Flask factory or a helper it calls for which you state that it adds no URL rule or blueprint, registers no before/after-request, teardown or error handler, context processor, URL preprocessor or signal receiver, alters no registered route, blueprint or view function, alters no built-in Flask or guard-library attribute (WSGI callable, session interface, request/response class, dispatch methods, login manager, view table, URL map or others), writes, deletes or clears no routing, host, automatic-OPTIONS, session/remember cookie, signing-key, debug, testing, exception/error-trapping, user-ID or login-disable config key, patches no Flask, Werkzeug or guard-library module or class, and does not retain the application object to do so later. Items name call (path:line), callee, and effect (no_routing_hook_or_guard_effect). Known-active and inert-table extensions (unpinned or unlisted version) are never discharged here.
