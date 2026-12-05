# Django token acceptance cases

The host runner checks IDENT-7 expiry and IDENT-9 verifier uniqueness at both explicit premise floors. Use `python3 kernel/cases/django-tokens/run_cases.py TREE KERNEL WORK` with the host-built kernel. Pass case IDs after the work directory to select individual pairs.

The `flow-` cases exercise direct issuance and consumption in Django signing, the default Django reset generator, PyJWT and Authlib JOSE. The cases vary the verifier input, the decoded result that reaches the caller, the signed expiry, the permitted age and the identity of two verifier functions. The runner checks returned words and searches token evidence for the fixture signing value.

The earlier cases include independent issuer and verifier functions, computed deadlines, instance methods and configured authentication classes. Where the source does not establish how a credential flows to an enforcing verifier, the fixture expects `outside_form`. The conditional library rows at the general floor require a selected release. Their strict counterparts require evidence discharging that release footing.

The request cases pair an uncalled selector, one selected arm and two configured routes that invoke opposite arms with matching credential inputs. The startup pair runs the consumer from a configured Django AppConfig.ready method and removes that registration in its twin. A test-module exclusion or externally supplied signing setting can qualify an otherwise grounded result on general. The public claim carries the source assumption and its Enterprise action.
