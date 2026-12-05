# Cases: the Django profile's first group

Small Django applications written as text, for one requirement, `IDENT-1`: a route not declared public
is reached only by a caller with an identity proof. The first group decides it for one form: the settings module
the declaration names read whole, its `ROOT_URLCONF` bound once to a text, its `MIDDLEWARE` one literal list every
entry of which is a row of the stock table, the URL list of plain `path` entries, and each view a function under the
release's bare sign-in decorator, beside it only the release's method decorators of the method decorators'
table, each by import identity at its row's site form (holds), or under none, its body of a form that holds no test (fails). Every other
shape reads not established, the reason named by the word.

THE PROJECT's OWN IN-BODY TEST (D-d, cases f and dd-*): a view under no sign-in decorator, every decorator of its
chain a row of the method decorators' table, holds where its first statement (after at most one docstring) is an
`if` with no `else` or `elif` whose test is `not request.user.is_authenticated` or `request.user.is_anonymous`
over its first positional parameter `request`, and whose body is logging lines and then one answering form of
the in-body table (`kernel/tables/django/T-DJ-INBODY-ANSWERS.json`), each by import identity, its arguments read
from the table. The table states 5.2.7 and 5.2.17 only: the releases at which every premise row of the credit
stands. Every other shape of the page's section (D) reads not established.
A logging line whose `getLogger` argument is the text `django` or begins `django.` names the library's own
logger and is no logging line (case dd-ne-logger-django-request: not established; its control
dd-h-logger-djangoapp holds).

A settings name is read only where it stands in the settings module at its one binding alone: a list method
called on it, an item or a slice of it stored to or deleted, an augmented assignment, or any later read of it
withholds the binding (cases s to x), and every line reading that name reads not established.

A NAMESPACE-WRITING SITE (cases ns-*): a `syn.dynamic_site` of a form the kinds file's words place as writing a
module's namespace (every form but getattr_call, compile_call, sys_path_use, finder_list_use, dunder_path_use and
dunder_all_use, a form not placed among them) anywhere in the settings file withholds every setting read from it;
in a URL file it withholds that file's urlpatterns.

A MODULE LEFT OUT OF THE FILES SENT (case sent-module-left-out): where a read file imports a module of the
application that the input does not hold (the Python half's gap pysyn.import_of_module_of_input_not_in_folder), the
listing counts it among the files not read, and no entry holds. Its twin (case sent-module-sent), the same files with
`webapp/helpers.py` sent, holds: the line answers a whole upload.

THE APPLICATION's OWN MODULES THAT NOBODY READ (cases ig-*): the same for every other construct the Python half
writes for a module of the application that was not read (pysyn/imports.rs): a helper sent only as a compiled file
and an import through an initialiser outside the declared roots (pysyn.import_of_unread_file_of_input), a folder
with no initialiser (pysyn.import_of_bare_folder), and a read file reached under another name with import roots
stated (pysyn.import_by_other_spelling). Where a file sent mends it (the unread file of the input, as for the left
out module) the place counts among the files not read, word `file_not_read`; where the files were sent and read and
the half does not model the import (the bare folder, the other spelling) it counts among the imports not modelled,
word `import_not_modelled`: not established either way. Where both stand (case ig-left-out-and-other-spelling) the
listing reads the earlier word of the order, `file_not_read`.

PROJECT MIDDLEWARE SET (apps/5-2-7-* and apps/5-2-17-*, INPUTS-project-middleware.json): a separate set of 46 made
projects (23 scenarios at Django 5.2.7 and 23 at 5.2.17, covering project middleware, session/key reads and controls,
each with its files as they stand and its own declaration; their source is not in this tree, and they are distinct
from the two `make_cases.py` entries `c-project-middleware` and `dd-ne-24-project-middleware` in `INPUTS.json`, which
each have an expected document under `documents/`). Run with no expected document; the command prints each case's
answer directly.

The two tables state a list of releases, the twenty final 5.2 releases; a table counts only where the release the
application pins is one of them (case y, at 5.2.1, holds; case z, at 5.1.4, reads not established, not known). The
claims table carries one line of IDENT-1 a release, each naming that release's premise rows, and one line
for each of IDENT-2 to IDENT-11 with no rule (not established, `unit_not_built`).

THE SIGN-IN SETTINGS (cases ss-*): SESSION_ENGINE and the sign-in backends setting are each read against the
release's default, as the signin settings table states it at the pin's release. A form written off the default
reads `session_engine_not_default` or `signin_backends_not_default`, and so does every form the settings reader
does not take whole: a value built at import, a name imported from another module, an environment read, a second
assignment, an assignment under an `if` or a `try`, and a gap of the settings group that withholds the name. A star
import or a write by a computed name in the settings module withholds every name the module binds, ROOT_URLCONF
among them, so there the walk is not read (cases ss-m, ss-n).

THE MODULE'S OWN DUNDERS (cases dn-*): a settings module that binds `__getattr__` or `__dir__` at its top level, by
a def, an assignment or an import, may answer a name it binds nowhere, so no setting is read as absent and none as
read from its own bindings: every name it binds is withheld, ROOT_URLCONF among them, and the walk is not read. The
two names defined inside a class or a function of the module are not its top level and read as the base (cases
dn-g-in-class, dn-g-in-function: holds).

## The files

| file | what it is | written by |
|---|---|---|
| `apps/<case>/SOURCES.json`, `apps/<case>/declaration.json` | one application: its files as lines, and its declaration | `make_cases.py` |
| `documents/<case>.json` | the case's expected words: each entry's word by its route, the listing's word, each part's word and the requirement's word and its reading | `make_cases.py` |
| `EXPECTED.txt` | the expected lines, one a word | `make_cases.py` |
| `INPUTS.json` | the cases, and the profile folder each is run with | `make_cases.py` |
| `kernel/tables/django/T-DJ-STOCK-MIDDLEWARE.json` | the stock middleware table the profile's head names, for the releases it lists: the seven classes this group reads, one row a class, the sign-in middleware's row marked | `make_profile.py` |
| `kernel/tables/django/T-DJ-INBODY-ANSWERS.json` | the in-body table: the six answering forms of D-d by import identity, the arguments each is read with, the statuses, the request paths and the logger form | `make_profile.py` |
| `kernel/tables/django/T-DJ-METHOD-DECORATORS.json` | the method decorators' table the profile's head names: the release's four method decorators credited as calling the view through, one row a decorator, each with its one site form (`bare`, or `one_literal_list` for `require_http_methods`) | `make_profile.py` |
| the profile's folder `kernel/profiles/python/django/` but its manifest | the head, the words, the claims table and the group `identity` | `make_profile.py` |

The documents hold words, not facts: no facts document is written first for these cases. Each case is run from its
source, by the tree's snapshot tool and the check word over the profile's laid folder.

## Signing key provenance

The `k8-r3-*` cases pair a callable alias and a repository re-export with unused controls. They also cover a dead
call, an escaped callable, independently supplied keys, and the difference between an explicit fallback list and
the settings default. The result records a source location for a literal without copying its value.

Constructor findings require a directly evaluated call in a reached module body. The local-function and nested
argument cases preserve uncertainty about entry into the constructor. The option cases pair a supported literal
with a rejected separator or an unread argument. The independent issuer cases preserve a separate literal finding.

The missing settings module case has a separate expectation for the subject assumption. Run `check` with both
`--premise-floor general` and `--premise-floor strict` for this case. Its general word requires the other premises
to stand first. The twin with unread fallback settings cannot use that subject assumption.

## To make it again

    python3.14 -I -B kernel/cases/django-guard/make_profile.py .
    python3.14 -I -B tools/profile_folder.py manifest --repo . --profile python/django --out kernel/profiles/python/django/PROFILE.json
    python3.14 -I -B kernel/cases/django-guard/make_cases.py kernel/cases/django-guard

The first writes the profile's files and the two tables; `--check` in its place writes nothing and ends 1 where a file
differs. The manifest is the folder tool's (its out file must not exist).
