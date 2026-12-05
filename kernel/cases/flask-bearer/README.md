# Flask bearer-token acceptance cases (AUTH-6)

Each input names an application, its package releases and the expected answer and claim. The HTTPTokenAuth map, PyJWT rejection handler and timed serializer cases remain positive controls. The session-only route exercises closed non-bearer scope. The direct inbound-header case exercises a witnessed response.

## Foundation 1 twins

The HTTPTokenAuth twin changes its callback to return None for every input. The PyJWT twin passes an empty string to the verifier while keeping the inbound extraction and rejection handler intact. Each changes one statement and retains its control’s imports, registration and package locks. Both expect an unread guard.

## Changed expectations from Wave 1

These are source expectations for the Linux suite. A complete route inventory with an unclassified guard gives `guard_form_outside_subset`. An incomplete inventory gives `route_form_unread`. Both produce `not_established`.

| Case | Previous answer / claim | New answer | Reason |
|---|---|---|---|
| `h1a-authlib-require-oauth` | `holds` / `holds` | `guard_form_outside_subset` | The checker has no application validator binding for this ResourceProtector. |
| `h1c-jwt-extended-unfooted` | `holds` / `not_established` | `guard_form_outside_subset` | The installed decorator implementation and callback have no selected release footing. |
| `h2c-custom-hmac-decorator` | `holds` / `holds` | `guard_form_outside_subset` | The custom wrapper can replace the protected view and its forwarding behavior is outside the supported subset. |
| `h3b-outbound-auth-header-only` | `no_case` / `not_established` | `guard_form_outside_subset` | The route calls an external client. The checker cannot certify the whole call as a closed non-bearer response. |
| `b2-pyjwt-verify-sig-false` | `fails` / `disproven` | `guard_form_outside_subset` | The altered decode options do not establish a protected response on the missing or invalid token path. |
| `b2b-pyjwt-alg-none` | `fails` / `disproven` | `guard_form_outside_subset` | The altered algorithm list does not establish a protected response on the missing or invalid token path. |
| `b2c-pyjwt-swallowed-except` | `fails` / `disproven` | `guard_form_outside_subset` | The exception branch and its result fall outside the witnessed response forms. |
| `b3a-authlib-optional-no-refusal` | `fails` / `disproven` | `guard_form_outside_subset` | The optional wrapper has no bound, read validator and dispatch path. |
| `b3a-twin-authlib-optional-refusal` | `holds` / `holds` | `guard_form_outside_subset` | The optional wrapper must invoke the specific guarded body for its in-body refusal to count. |
| `b3b-jwt-optional-no-refusal` | `fails` / `not_established` | `guard_form_outside_subset` | The installed optional wrapper has no selected release footing or read dispatch path. |
| `b4-dynamic-helper` | `guard_form_outside_subset` / `not_established` | `route_form_unread` | A dynamic lookup receives the application object and leaves the route inventory open. |
| `b5-custom-decorator-fallthrough` | `fails` / `disproven` | `guard_form_outside_subset` | The local wrapper has no complete forwarding and protected-response certificate. |

## Linux floor checks

Run `run_cases.py --premise-floor general TREE KERNEL_BIN WORK_DIR` and repeat with `--premise-floor strict` and a separate work directory. The runner checks the declared floor on the claims document. Each binding or rejection twin expects an unread answer on both floors. The strict expectations for the three positive controls and the direct inbound-header finding reflect their release premises’ genesis status. Account-tier rendering belongs to the downstream Free, Pro and Enterprise consumers. The five AUTH-6 claim-table selections include the Enterprise actions for package, middleware and callback review.
