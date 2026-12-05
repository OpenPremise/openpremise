# STRICT-NOTES-RL528A: thirteen Django premise sentences at 5.2.8, strict read

Ground: archive `django-5.2.8.tar.gz`, sha256 `23254866a5bb9a2cfa6004e8b809ec6246eba4b58a7589bc2772f1bcc8456c7f` (matched `given/ARCHIVES.tsv` and `SHA256SUMS` before opening). Members under `django/contrib/auth/` read as text under never-read narrowing 9. Nothing from the archive was run or imported. The byte print was used only as a map; every clause was read at this release's own lines.

Totals: 49 clauses; 47 AGREES, 2 DISAGREES, 0 UNSURE. The DISAGREES are both in MIDDLEWARE-CHAIN-ORDER-ONE-VIEW-CALL (C3 and C4).

## DISAGREES

### MIDDLEWARE-CHAIN-ORDER-ONE-VIEW-CALL C3

Words that fail: "it calls the next handler, with the request it was itself called with, only where the class has no process_request or its process_request returned a false value, and it does not call the next handler where process_request returned a true value".

What the code does: `django/utils/deprecation.py:118-120` (`if hasattr(self, "process_request"):` / `response = self.process_request(request)` / `response = response or self.get_response(request)`) and `:131-136` (async twin). MiddlewareMixin's own lines call the next handler only there, after a false or absent process_request. None of the seven classes overrides `__call__` or calls `get_response` (grep of the seven files: `get_response` only in `__init__`s).

Why it disagrees: the clause says what "it" (the `__call__` / `__acall__` run) calls. It does not set aside code outside the release that process_request runs, and the C0 frame says nothing of such code ("a clause that leans on one says what it needs of it"). Among the seven, process_request runs:
- the object `settings.MESSAGE_STORAGE` names, called with the request (`django/contrib/messages/middleware.py:12`, `django/contrib/messages/storage/__init__.py:12`);
- the session engine's `SessionStore`, from `import_module(settings.SESSION_ENGINE)` (`django/contrib/sessions/middleware.py:15-16, 20`);
- `.search` on each project-given object in `settings.DISALLOWED_USER_AGENTS` (`django/middleware/common.py:43-44`).

Such code can call the entry's next handler while `__call__` runs. It can do this through a reference the project kept when its own factory was handed a handler, or by reaching the entry's `get_response`. It can do it where process_request then returns a false value, and also where it returns a true value (CommonMiddleware's redirect at `common.py:60` comes after `:43-44`). This is the "project's reach into private objects" case that the read rule says may not be left out unless the sentence leaves it out. Missing qualifier: "its own lines call", or a set-aside like the one LOGIN-REQUIRED C2 and METHOD-DECORATORS C2 carry ("of code outside the release that ... process_request calls or runs, and of what that code calls, this clause claims nothing"). With that qualifier, the rest agrees with `deprecation.py:113-136`.

Set aside by the clause: nothing beyond C0's.

### MIDDLEWARE-CHAIN-ORDER-ONE-VIEW-CALL C4

Words that fail: "the release's own lines call an entry inside an entry of the chain (...), and the innermost _get_response or _get_response_async, only through the handler that load_middleware passed to the outer entry's factory".

What the code does: on the chain as built (`django/core/handlers/base.py:61` `mw_instance = middleware(adapted_handler)`, `:95` `handler = convert_exception_to_response(mw_instance)`, `django/utils/deprecation.py:93` `self.get_response = get_response`, `:120`), release lines reach an inner entry only through that handler.

Why it disagrees: the clause's conditions bar only "code outside the release has set the get_response of an entry". They do not bar code outside the release calling a release function with an entry. The clause's set-aside covers "the entries' process_view, process_template_response and process_exception hooks" and "what an entry's own code outside the release calls". It does not cover code outside the release that is not an entry's own: the view the chain calls, a message storage, a session engine, a handler on a logger. Such code can reach an inner entry:
- as the handler's `__wrapped__`, which functools.wraps sets on the converted handler at `django/core/handlers/exception.py:52`;
- or through the handler object's private lists and chain.

It can then hand that entry to release functions that call what they are given:
- `convert_exception_to_response(entry)(request)`: `exception.py:55` `response = get_response(request)`;
- `decorator_from_middleware(X)(entry)(request)`: `django/utils/decorators.py:190` `response = view_func(request, *args, **kwargs)`.

Release lines then call that entry, and not through the handler passed to the outer entry's factory. Missing qualifier: a set-aside of calls that code outside the release makes, or hands to release code, with an entry it reached. Or else limit the claim to the calls made by the chain's own run.

Set aside by the clause (its own words): "the entries' process_view, process_template_response and process_exception hooks, which _get_response and _get_response_async call through the lists load_middleware built, and what an entry's own code outside the release calls". What is left still claims something of the code, and it fails in the case above.

## UNSURE

None.

## What each clause sets aside (beyond C0)

- C0 (every sentence): sets aside rebinding or altering what the release reads, functions the project or another package made and handed in, hooks, other code's changes to release values and objects (but for a change a clause names), changes to other objects read, settings changes after set-up, an altered interpreter library, and concurrency. What is left claims the release identity (`django/__init__.py:3`) and that `get_wsgi_application` / `get_asgi_application` return a handler (`django/core/wsgi.py:13`, `django/core/asgi.py:13`), which agree.
- LOGGER C4: conditions (in its own words) "the logger class ... is its own Logger" and "the factories the dictionary names, and what their construction imports ..., attach no handler or filter".
- LOGIN-REQUIRED C2, METHOD-DECORATORS C2: "of code outside the release that the wrapper, or a line of the release reached from it, calls or runs (a handler on a logger; a method or a property of an object the project handed it), and of what that code calls, this clause claims nothing".
- MIDDLEWARE-CHAIN C4: as above.
- PLAIN-VIEW C1: "of code outside the release that runs between that call and the function's first statement, and of what that code calls, this clause claims nothing".
- PLAIN-VIEW C3: "a call of an object that the release's code got by importing a dotted name a setting holds"; "anything else that a call of such an object runs, whoever wrote the object ..."; "code outside the release that such a hook, or a line of the release reached from it, calls, and of what either calls".
- STOCK-MIDDLEWARE C3: the same kind, with its list "(a failure view, a message storage, a session engine, a template, a path converter, a handler on a logger, a function of the release's own that a setting names)".

In each case what is left still claims the release's own lines, and those agree.

## Interpreter facts: own programs, run on python3.14 (3.14.8), with -I

These programs are my own. They import nothing from the archive. They stand in for the release's factories and Atomic class with classes of the same shape.

### run_logging.py (LOGGER C4)

```python
# Own program: mirrors the shape of DEFAULT_LOGGING (django/utils/log.py:18-64) with
# stand-in factories of this file that attach nothing; imports nothing from the archive.
import sys, logging, logging.config
class RequireDebugFalse(logging.Filter):
    def filter(self, record): return True
class RequireDebugTrue(logging.Filter):
    def filter(self, record): return True
class ServerFormatter(logging.Formatter): pass
class AdminEmailHandler(logging.Handler):
    def emit(self, record): pass
CFG = {
 "version": 1, "disable_existing_loggers": False,
 "filters": {"require_debug_false": {"()": "__main__.RequireDebugFalse"},
             "require_debug_true": {"()": "__main__.RequireDebugTrue"}},
 "formatters": {"django.server": {"()": "__main__.ServerFormatter", "format": "[{server_time}] {message}", "style": "{"}},
 "handlers": {"console": {"level": "INFO", "filters": ["require_debug_true"], "class": "logging.StreamHandler"},
              "django.server": {"level": "INFO", "class": "logging.StreamHandler", "formatter": "django.server"},
              "mail_admins": {"level": "ERROR", "filters": ["require_debug_false"], "class": "__main__.AdminEmailHandler"}},
 "loggers": {"django": {"handlers": ["console", "mail_admins"], "level": "INFO"},
             "django.server": {"handlers": ["django.server"], "level": "INFO", "propagate": False}},
}
print(sys.version.split()[0], logging.getLoggerClass() is logging.Logger)
names = ["other", "app.views", "djangox", "django_extra", "djangoish.sub", "django.request", "django.db.backends"]
pre = {n: logging.getLogger(n) for n in names[:4]}      # some exist before the call
root = logging.getLogger()
before = {n: (list(logging.getLogger(n).handlers), list(logging.getLogger(n).filters)) for n in names}
rb = (list(root.handlers), list(root.filters))
logging.config.dictConfig(CFG)
for n in names:
    lg = logging.getLogger(n)
    print(n, "handlers", lg.handlers, "filters", lg.filters, "before", before[n])
print("root handlers", root.handlers, "filters", root.filters, "before", rb)
print("django", logging.getLogger("django").handlers)
```

Print:

```
3.14.8 True
other handlers [] filters [] before ([], [])
app.views handlers [] filters [] before ([], [])
djangox handlers [] filters [] before ([], [])
django_extra handlers [] filters [] before ([], [])
djangoish.sub handlers [] filters [] before ([], [])
django.request handlers [] filters [] before ([], [])
django.db.backends handlers [] filters [] before ([], [])
root handlers [] filters [] before ([], [])
django [<StreamHandler <stderr> (INFO)>, <AdminEmailHandler (ERROR)>]
```

### run_wraps_cd.py (LOGIN-REQUIRED C1, METHOD-DECORATORS C1, PLAIN-VIEW C2)

```python
# Own program: facts of the interpreter named by clauses; imports nothing from the archive.
import sys, functools, contextlib
print(sys.version.split()[0])
# functools.wraps: called with a function, returns an object; that object called with a
# second function made by a def statement returns that second function itself, attributes set.
def view(request, *a, **k):
    "doc of view"
    return "r"
view.extra = 1
w = functools.wraps(view)
def inner(request, *a, **k):
    return view(request, *a, **k)
res = w(inner)
print("wraps type", type(w).__name__, "result is inner:", res is inner,
      "name:", inner.__name__, "doc:", inner.__doc__, "wrapped is view:", inner.__wrapped__ is view, "extra:", inner.extra)
# ContextDecorator: a subclass defining neither __call__ nor _recreate_cm, like the Atomic class.
log = []
class Blk(contextlib.ContextDecorator):
    def __enter__(self): log.append(("enter", id(self))); return self
    def __exit__(self, *e): log.append(("exit", id(self))); return False
print("Blk defines __call__/_recreate_cm:", "__call__" in Blk.__dict__, "_recreate_cm" in Blk.__dict__)
b = Blk()
print("_recreate_cm returns self:", b._recreate_cm() is b)
def fn(x):
    log.append(("body", x)); return x * 2
g = b(fn)
print("wrapper is fn:", g is fn, "wrapped:", g.__wrapped__ is fn)
print("call ->", g(21))
print("log", [(t, (v == id(b)) if t != "body" else v) for t, v in log])
```

Print:

```
3.14.8
wraps type partial result is inner: True name: view doc: doc of view wrapped is view: True extra: 1
Blk defines __call__/_recreate_cm: False False
_recreate_cm returns self: True
wrapper is fn: False wrapped: True
call -> 42
log [('enter', True), ('body', 21), ('exit', True)]
```

sha256 of the programs and prints:

```
508d07a853c374959857a79a9d1ca920545d718e6fccb4b97045efeb4aec3827  run_logging.py
8991b95a6717cc1a771571c2d803391f85cd670edfc945ed696a9f384c56b900  run_logging.out
b73d610821ac75603456973d6d7ac8bac9a70dd5ebc05e1a3aa368d230b70a3d  run_wraps_cd.py
e7fbee9fee83f51652a396e4289eaac11ab1719edee7620decea93ba5d6dbb7d  run_wraps_cd.out
```
