# Django Assumed-Shape Cases

Planted Django 5.2.7 applications proving assumed-code decision behaviour for the
`python/django` profile across all thirteen active assumption classes:

- Subject classes: `decorator_form`, `view_default_expr`
- Surroundings classes: `non_local_store`, `dynamic_site`, `name_handed_on`,
  `settings_toplevel_call`, `settings_not_declared`, `middleware_custom`,
  `session_engine_custom`, `auth_backends_custom`, `auxiliary_file_unread`,
  `import_unread`, `local_package_shadow_unreached`

Each active class carries five outcomes: (a) shape met decides under `holds_on_assumed_code`
on `--premise-floor general` with exact class, kind, places, and `decider` bearing;
(b) plain twin decides plain `holds` on every floor; (c) same site resolved to a direct
contradiction stays withheld with zero `assumed_code`; (d) case (a) under `--premise-floor strict`
and with no floor flag reads `not_established` (`assumed_code_not_read`) with the class closer as
`work`; (e) shape met beside a resolved contradiction stays withheld with zero `assumed_code`.
Additional cases verify subject-first multi-class ordering, `disproven_on_assumed_code` versus
plain `disproven`, and the two withheld boundary forms (`error-handler-unread` and `env-mutation`).

Run against a built kernel binary:

    python3.14 -I -B kernel/cases/django-assumed-shapes/run_cases.py --kernel BIN --work DIR
