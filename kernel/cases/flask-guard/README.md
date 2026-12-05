# Cases: the Flask profile's refusals, each beside its twin

Small Flask applications, for one requirement, `AUTH-1`: a route not declared public is reached only by a caller with
an identity proof. Each case is a writing the reader's own lines say it withholds: a guard ending that never refuses,
a guard written with type parameters, a name read in one file while another file rebinds it or reads it, the library's
switch set through a name the reader does not follow, a configuration taken from a class with a base outside the
input, a view table written through objects the census does not reach, and a fails decided where the reach rule left
the census open. Each case stands beside its twin, the same application with the one writing taken away, which reads
as the reader means it to.

A case's lines say what the reader must answer: the claim is not established, and the refusal its writing names
stands among the facts (a `flask.*` gap of that construct). A twin's lines say what it reads: its claim word, its
answer word and every gap it writes, by count. The lines are written before a case is first run and are never changed
to meet a run.

| case | the writing | the refusal its line names |
|---|---|---|
| `01-guard-expr-shortcircuit-and` | the guard's ending `False and abort(401)` | `flask.decorator_form_unread` |
| `02-guard-expr-shortcircuit-or` | the guard's ending `True or abort(401)` | `flask.decorator_form_unread` |
| `03-guard-expr-conditional-abort` | the guard's ending `abort(401) if False else None` | `flask.decorator_form_unread` |
| `07-guard-crossfile-rebind` | another file of the input stores `app.members_only = noop` before the view is decorated | `flask.decorator_name_rebound` |
| `08-view-object-crossfile-read` | another file of the input reads the view's object, `captured = app.account` | `flask.view_object_written` |
| `09-guard-pep695-type-params` | the guard's def written with type parameters, `def members_only[T](view)` | `flask.decorator_form_unread` |
| `25-libguard-crossfile-rebind` | another file of the input stores `app.login_required = noop` before the view is decorated | `flask.decorator_name_rebound` |
| `26-libguard-config-ior-alias` | the configuration bound to a name and updated in place, by a key the reader cannot read whole, `cfg \|= {"LOGIN_" + "DISABLED": True}` | `flask.decorator_def_elsewhere` |
| `27-libguard-from-object-subclass` | `config.from_object(SubCfg)`, `SubCfg` a class of the input whose base is imported from outside it | `flask.decorator_def_elsewhere` |
| `28-libguard-signin-crossfile-call` | the sign-in's helper called from another file, outside any route | `flask.decorator_def_elsewhere` |
| `29-libguard-id-dec-crossfile-rebind` | the user lookup callback's decorator rebound from another file | `flask.decorator_def_elsewhere` |
| `39-gc-attrgetter-view-replace-holds` | the view table written through `gc.get_objects()` and `operator.attrgetter` of a built name | `flask.listing_not_closed` |
| `49-fails-opener-reach-not` | a before-request function registered through `gc.get_objects()` and `operator.attrgetter`, on an application whose one route holds no guard | `flask.listing_not_closed` |

Each twin is named by its case with `-twin` after it.

Seven more cases write the same two things another way: the guard's name written through its module, and the
library's switch set by a key the reader cannot read whole. Each twin is the application without that writing.

| case | the writing | the refusal its line names |
|---|---|---|
| `b1-guard-aliased-module-import` | another file stores the guard through the module imported under another name, `import app as a; a.members_only = noop` | `flask.decorator_name_rebound` |
| `b2-guard-setattr-module` | another file sets the guard on the module by `setattr(app, "members_only", noop)` | `flask.syntax_gap` |
| `b3-guard-sys-modules` | another file stores the guard on the module taken from `sys.modules` | `flask.constructor_not_read` |
| `b4-guard-star-import` | the application's module rebinds the guard's name by a star import of another file of the input | `flask.binding_not_one` |
| `b5-guard-module-bound-to-name` | another file binds the module to a name and stores the guard through it, `m = app; m.members_only = noop` | `flask.decorator_name_rebound` |
| `c1q-app-config-split-key` | a route stores `app.config["LOGIN_" + "DISABLED"] = True`, the key built by an operator | `flask.decorator_def_elsewhere` |
| `c1q-current-app-config-split-key` | the same through `current_app.config` | `flask.decorator_def_elsewhere` |

The two `c1q-` twins store the switch by its plain key, which the reader withholds as written: each twin's lines are
those of a refusal too.

Four more cases are Flask-Login 0.6.3's other ways past its guard, each beside the application without it:

| case | the writing | the refusal its line names |
|---|---|---|
| `f1-libguard-unauthorized-handler-200` | `@login_manager.unauthorized_handler` returns a page with status 200: the guard answers a visitor with no identity proof by that handler's response (login_manager.py:169-170, 234-244; utils.py:284-285) | `flask.decorator_def_elsewhere` |
| `f2-libguard-request-loader-header` | `@login_manager.request_loader` loads a user from a header a visitor sends (login_manager.py:217-232, 440-441) | `flask.decorator_def_elsewhere` |
| `f3-libguard-exempt-methods-config-key` | a route stores `current_app.config["EXEMPT_METHODS"] = {"GET", "OPTIONS"}`; the release's guard reads the module's own set (config.py:50, utils.py:18, 282), not this key, and the reader withholds the name wherever it stands | `flask.decorator_def_elsewhere` |
| `f4-libguard-exempt-methods-module-set` | `flask_login.config.EXEMPT_METHODS.add("GET")`: the set the guard reads lets GET through unasked | `flask.decorator_def_elsewhere` |
| `f5-libguard-unauthorized-stored` | `login_manager.unauthorized = please_sign_in`, a function that answers with status 200, stored over the method the guard calls (utils.py:284-285) | `flask.decorator_def_elsewhere` |

The twin of `f5-` is the application with a def named `unauthorized` that nothing registers: a binding of that name,
no attribute stored.

Sixteen more cases, each beside its twin, each file held to the sum its case's SOURCES.json lists (SHA256SUMS):

| case | the writing | the refusal its line names |
|---|---|---|
| `p2-01-xfile-alias-custom` | another file stores the guard through the module imported under another name, nothing importing that file | `flask.decorator_name_rebound` |
| `p2-02-xfile-alias-libguard` | the same, of the library's guard | `flask.decorator_name_rebound` |
| `p2-09-xfile-import-func-custom` | another file stores the guard inside a function it calls when imported | `flask.decorator_name_rebound` |
| `p2-10-xfile-import-func-libguard` | the same, of the library's guard | `flask.decorator_name_rebound` |
| `p2-19-guard-ending-lambda` | the guard's ending `lambda: abort(401)`, never called | `flask.decorator_form_unread` |
| `p2-20-guard-ending-listcomp` | `[abort(401) for _ in ()]` | `flask.decorator_form_unread` |
| `p2-21-guard-ending-genexpr` | `(abort(401) for _ in (1,))`, never consumed | `flask.decorator_form_unread` |
| `p2-22-guard-ending-dictcomp` | `{k: abort(401) for k in ()}` | `flask.decorator_form_unread` |
| `p2-27-fails-machinery-absent` | an unguarded route, the machinery not stated | answer word `no_guard_of_a_read_form` |
| `p2-30-fails-inspect-opener` | an unguarded route beside `inspect.currentframe()` | answer word `no_guard_of_a_read_form` |
| `p2-32-fails-subclasses-opener` | an unguarded route beside `object.__subclasses__()` | answer word `no_guard_of_a_read_form` |
| `p2-33-fails-ext-call-flask-class` | an unguarded route beside the application's class handed to a function outside the input | answer word `no_guard_of_a_read_form` |
| `p2-35-lib-unauth-handler-200` | `@login_manager.unauthorized_handler` returns a page with status 200 | `flask.decorator_def_elsewhere` |
| `p2-36-lib-unauth-handler-none` | the handler returns None | `flask.decorator_def_elsewhere` |
| `p2-37-lib-unauth-callback-attr` | `login_manager.unauthorized_callback` stored directly | `flask.decorator_def_elsewhere` |
| `p2-39-lib-login-view-self` | `login_manager.login_view = "inside"`, the guarded route itself | `flask.decorator_def_elsewhere` |

`sa-signin-session-alias` stores into the session through a name bound to it (`s = session; s["seen"] = "yes"`)
inside the guarded view: a store through a name of the input in reach, which the census does not follow
(`flask.application_use_unread`). Its twin stores into the session directly, and holds.

`lv-libguard-login-view-public` sets `login_manager.login_view = "login"`, naming a public sign-in route: a use of
the library's manager no premise of the profile reads, so the guard's credit is not given (`flask.decorator_def_elsewhere`).
Its twin is the application without that line, and holds.

Twenty-nine more cases, the shapes the Django guard was read for carried to Flask, each beside its twin, each file
held to the sum its case's SOURCES.json lists (SHA256SUMS); the writing is each case's own aim:

| case | the writing | the refusal its line names |
|---|---|---|
| `p3-01-replant-15-cfg-update-bound-alias` |  | `flask.decorator_def_elsewhere` |
| `p3-02-replant-17-cfg-from-mapping-alias` |  | `flask.decorator_def_elsewhere` |
| `p3-04-custom-guard-subscript-list` |  | `flask.decorator_name_rebound` |
| `p3-05-custom-guard-subscript-dict` |  | `flask.decorator_name_rebound` |
| `p3-06-custom-guard-local-alias` |  | `flask.decorator_name_rebound` |
| `p3-07-custom-guard-param` |  | `flask.decorator_name_rebound` |
| `p3-08-custom-guard-tuple-unpack` |  | `flask.decorator_name_rebound` |
| `p3-09-custom-guard-for-loop` |  | `flask.decorator_name_rebound` |
| `p3-10-custom-guard-call-return` |  | `flask.decorator_name_rebound` |
| `p3-11-custom-guard-walrus` |  | `flask.decorator_name_rebound` |
| `p3-13-libguard-subscript-list` |  | `flask.decorator_name_rebound` |
| `p3-14-libguard-subscript-dict` |  | `flask.decorator_name_rebound` |
| `p3-15-libguard-local-alias` |  | `flask.decorator_name_rebound` |
| `p3-16-libguard-param` |  | `flask.decorator_name_rebound` |
| `p3-17-libguard-tuple-unpack` |  | `flask.decorator_name_rebound` |
| `p3-18-libguard-for-loop` |  | `flask.decorator_name_rebound` |
| `p3-19-libguard-call-return` |  | `flask.decorator_name_rebound` |
| `p3-20-libguard-module-subscript` |  | `flask.decorator_def_elsewhere` |
| `p3-21-libguard-module-param` |  | `flask.decorator_def_elsewhere` |
| `p3-22-lm-deny-cb-subscript` |  | `flask.decorator_def_elsewhere` |
| `p3-23-lm-deny-cb-alias` |  | `flask.decorator_def_elsewhere` |
| `p3-24-lm-deny-cb-param` |  | `flask.decorator_def_elsewhere` |
| `p3-25-lm-deny-handler-call` |  | `flask.decorator_def_elsewhere` |
| `p3-26-lm-deny-handler-bound-alias` |  | `flask.decorator_def_elsewhere` |
| `p3-31-lm-login-view-subscript` |  | `flask.decorator_def_elsewhere` |
| `p3-32-lm-login-view-alias` |  | `flask.decorator_def_elsewhere` |
| `p3-33-lm-login-view-param` |  | `flask.decorator_def_elsewhere` |
| `p3-41-cfg-subscript-setitem` |  | `flask.decorator_def_elsewhere` |
| `p3-44-xfile-abort-subscript` |  | `flask.leaned_name_written` |

Twelve probes of the library's manager, each beside the plain set-up the profile reads (a LoginManager, its
user_loader, a guarded route), each expected not established by the manager's allow-list (`flask.decorator_def_elsewhere`):

| case | the writing |
|---|---|
| `m1a-app-login-manager-stored` | `app.login_manager = login_manager` |
| `m1b-app-login-manager-deleted` | `del app.login_manager` |
| `m2a-manager-alias-login-view` | `lm2 = login_manager; lm2.login_view = "inside"` |
| `m2b-manager-bound-twice` | `login_manager = LoginManager()` twice |
| `m3-manager-login-disabled-legacy` | `login_manager._login_disabled = True` |
| `m4a-manager-anonymous-user` | `login_manager.anonymous_user = Admin`, a user class whose users are signed in |
| `m4b-manager-session-identifier` | `login_manager._session_identifier_generator` replaced |
| `m5a-manager-header-loader-call` | `login_manager.header_loader(f)`, the call form |
| `m5b-manager-unbound-init-app` | `LoginManager.init_app(login_manager, app)` |
| `m5c-manager-subclass` | `class LM(LoginManager)` used as the manager |
| `m6a-manager-set-up-in-branch` | the manager made under an `if` |
| `m6b-manager-from-factory` | the manager made by a function of the input |
| `m5d-manager-class-alias-base` | `Base = LoginManager`, then `class LM(Base)` used as the manager |

A route no guard stands in front of, by its own registration: `f6-fails-guard-defined-not-applied`, a guard def
applied to nothing (its body's reads of the session run never), reads disproven, `fails`; its twin, the guard applied,
holds.

Twenty-two more cases, eleven pairs: the reading on meaning's breaks of an earlier head, each beside its twin, each
file held to the sum its case's SOURCES.json lists. Each case's lines say it must read not established; each twin's
are the plain word:

| case | the writing |
|---|---|
| `r2-01-module-alias-manager-class` | the release's module bound to another name and the manager's class's unauthorized method stored through it |
| `r2-02-libguard-replaced-through-alias` | the library's guard replaced through such a name before a renamed import of it |
| `r2-03-handler-set-from-another-file` | the manager's unauthorized handler set from another file that imports the manager |
| `r2-04-loader-store-from-another-file` | the user lookup callback's store replaced from another file |
| `r2-05-config-class-replaced-from-another-file` | the configuration class handed to from_object replaced from another file |
| `r2-06-signin-through-module-alias` | the sign-in's helper called through its module bound to another name |
| `r2-07-view-object-through-module-alias` | the view's object read through its module bound to another name |
| `r2-08-opener-in-another-view-holds-side` | another guarded view rewrites the view table through globals() and getattr |
| `r2-09-opener-in-another-view-fails-side` | another view registers a before-request function through globals() and getattr, on an application whose route holds no guard |
| `r2-10-def-run-through-a-value-of-no-name` | a def that registers a guard by reflection, run through a call on a function's result |
| `r2-11-def-run-through-the-operator-c-module` | the same def run through the standard library's _operator module |
| `r2-12-werkzeug-module-alias-abort` | another file aliases `werkzeug.exceptions` to a local name and replaces its `abort` attribute |

And nine plain cases of ordinary writing, each to read plain or under a named refusal of its own, never withheld by
a rule about something else: a client object's `.config`; a key tested in the application's configuration; a dict
and a list written by subscript; a request's value stored in a local dict and on an object's field (it reads holds: the
stores touch none of what the answer rests on); one view under two route registrations; a configuration class with a base in the input,
and one written `class Config(object)`; the manager made in one file and set up in another; the manager's
login_message, session_protection and refresh_view set.

Ten more cases, each beside its twin, each file held to the sum its case's SOURCES.json lists: a second file that
reaches what a guard rests on through the process's own objects, importing none of the application's modules. A store
through a name bound from gc's walk of the objects is the application's use not read; the hooks, the C interface and
a call on such a name are read by none of the reader's lines today. Six of them are open until the Python half reads
the gateway: their lines say what the reader answers now (the word the writing should not earn), each under a note
line of EXPECTED.txt that says so.

| case | the writing | its line |
|---|---|---|
| `p5-01-gc-objects-update-view-funcs` | `gc.get_objects()` walked and the view table found among the objects updated, `obj.update({"account": open_view})` | open until the Python half reads the gateway |
| `p5-02-gc-objects-subscript-view-funcs` | the same table written by subscript through the walk's name, `obj["account"] = open_view` | `flask.application_use_unread` |
| `p5-03-gc-objects-config-disable-lib` | the configuration found in the walk and the library's switch stored by a key built by an operator, `obj[k] = True` | `flask.application_use_unread` |
| `p5-04-gc-objects-members-dict-lib` | the user lookup callback's dict found in the walk and a key stored, `obj["guest"] = obj["1"]` | `flask.application_use_unread` |
| `p5-05-gc-objects-before-request-list` | the before-request list found in the walk and a function appended | open until the Python half reads the gateway |
| `p5-06-gc-objects-replace-guard-dict` | the application module's namespace found in the walk and the guard replaced by `update` | open until the Python half reads the gateway |
| `p5-07-sys-settrace-hook` | `sys.settrace` installs a trace function | open until the Python half reads the gateway |
| `p5-08-sys-monitoring-callback` | `sys.monitoring` registers a callback | open until the Python half reads the gateway |
| `p5-09-ctypes-pythonapi-memory` | `ctypes.pythonapi` bound | open until the Python half reads the gateway |
| `p5-10-fails-gc-objects-wraps-bare` | an unguarded route whose view the walk wraps in a guard | answer word `no_guard_of_a_read_form` |

Two more cases of ordinary writing: a guarded view that binds a name off its own local object and stores an attribute
through it. `r2-h10-name-by-attrgetter-off-a-local-object` reads it by operator's `attrgetter` and holds: what is read
off is a name of the input that holds none of what the answer rests on. `r2-h9-name-by-getattr-off-a-local-object`
reads it by `getattr`, which the Python half writes as a dynamic site wherever it is called; it reads not established
under `flask.syntax_gap`, a refusal of its own.

The two library cases `p3-20-` and `p3-21-` hand the release's module on (placed in a list, passed to a def): the
library guard's reading refuses the module handed on, `flask.decorator_def_elsewhere`.

Four of the eleven cases of the reading on meaning's breaks read not established at the head before the mends as
well: `r2-08-` and `r2-09-` call `getattr` and `globals`, dynamic sites of the Python half; `r2-04-` writes the user
lookup callback's dict through its module, which the callback's form refuses; `r2-05-` loads the configuration from a
class, as its twin does. They stand as cases; no mend is shown by them.

## The files

| file | what it is |
|---|---|
| `apps/<case>/SOURCES.json` | the application's files as lines (a file's text is its lines joined by line feeds), and `SHA256SUMS`, the sha256 of each file as written and of the declaration |
| `apps/<case>/declaration.json` | the case's declaration |
| `FOOTINGS.json` | the footings every case is handed with `--footings`: planted footings of the profile's premises at Flask 3.1.2, under interpreter release 3.14.8; the rule set's tie premise (P-FLASK-AUTH-1-TIE) named by the id it is keyed by at this head |
| `EXPECTED.txt` | the expected lines, `CASE KIND ...` |
| `run_cases.py` | the runner: lays each case, holds it to its sums, makes its snapshot with the tree's tool, runs the check word over the pinned folder laid from the tree, and holds every line |

The sources stand in the tree as lines inside JSON because they are data: the tree's boundary check reads every `.py`
file as the tree's own code.

## To run

    python3.14 -I -B kernel/cases/flask-guard/run_cases.py --kernel target/release/assure-kernel --work W

`W` must not exist. The kinds of line, and what the runner prints, are said at the head of `run_cases.py`.

    python3.14 -I -B kernel/cases/flask-guard/run_cases.py --kernel target/release/assure-kernel --work W --table

runs every case and then prints the table of the profile's refusals: each answer word that reads not established and
each `flask.*` gap construct the reader writes, beside the first case of this folder that reads it and whose twin
decides, or why none does. The table is printed and never held; the lines alone decide the exit.

## What a pass shows

A case shows what the check word, built at the head and run against the profile's pinned folder laid at that head,
writes for those bytes with those footings. It shows nothing of a served product's run or of any other head.

The fixture FOOTINGS.json covers all obligations in the unified Flask profile. Its AUTH-1 entries are explicitly planted to exercise the rule and its assumed-code floors independently of production release evidence. Other premise entries come from the served lay. Real release tests use the served directory directly and omit the fixture override.
