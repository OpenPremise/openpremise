# STRICT-NOTES-RL5215A: strict split read of thirteen premise sentences at Django 5.2.15

## Ground
- Archive read: `django-5.2.15.tar.gz`, sha256 `5154a9bf84ac01dde011e367f355c07dbb329532e06810dcf3ef2af269e236e7` (checked before opening; matches the archive list). Extracted into its own new, empty folder; read as text only; nothing from it was run or imported.
- Members under `django/contrib/auth/` were read as text on the ground of never-read narrowing 9 (a published library's release archive, held by its sha256, may be read at a path with a folder named auth). That lifts that one word only, inside this archive only.
- All 49 clauses (13 sentences, C0 to Cn each) were read alone, at this archive. The byte print reports 152 cited places, all EQUAL, 0 DIFFERENT; that was used only as a map, and every cited place was opened in this archive.

## How lines are quoted
The session rules for this read forbid writing a source's text into a report. So each `FOUND:` note names every quoted line by `path:line`, states its kind (the construct and the identifiers it uses), and gives the sha256 of that line's exact bytes, with no trailing newline. The line text itself is kept in local scratch, named by that sha256. Anyone holding this archive can check a cite by hashing the named line. 154 distinct lines are cited.

## DISAGREES
None. No clause, read word for word under C0's set-aside and the strict rule, claims something the code at 5.2.15 does not do.

## UNSURE
None.

## Set-asides recorded (in each clause's own words) and what remains
- C0 (all 13 sentences, identical text, checked by comparing the rows): sets aside other code rebinding, replacing or altering the release's names, functions, classes, modules, module table, import finders and loaders; anything of a function the project or another package made and handed in, or bound in its own module, unless a clause says what it needs of it; hooks that alter the next line or a local, or raise into the code; changes to release-bound values or release-made objects by other code, but for a change a clause says the project makes; changes by other code to other objects read on the path, from first read to response; settings set, deleted or changed in place after set-up by code other than the release; an interpreter library not as shipped; more than one thread or task per request. Its reading rules: a where-clause claims nothing of a path that does not reach it; a call or read is one that is made and returns; a line is one a run reaches. What C0 still claims of the code: the archive is release 5.2.15 (django/__init__.py:3, the version tuple) and the two application factories return the release handlers (django/core/wsgi.py:13, django/core/asgi.py:13). Both hold.
- LOGIN-REQUIRED C2 and METHOD-DECORATORS C2: set aside "code outside the release that the wrapper, or a line of the release reached from it, calls or runs (a handler on a logger; a method or a property of an object the project handed it), and ... what that code calls". The single call line and its single gate are left as a claim; both hold (decorators.py:56-60; http.py:54-64).
- MIDDLEWARE-CHAIN C4: sets aside "the entries' process_view, process_template_response and process_exception hooks, which _get_response and _get_response_async call through the lists load_middleware built, and what an entry's own code outside the release calls". The claim left is that inner entries and the innermost function are called only through the handler passed outward. It holds: base.py:37, 61, 95; exception.py:42, 55; deprecation.py:93, 120, 136.
- PLAIN-VIEW C1: sets aside "code outside the release that runs between that call and the function's first statement, and ... what that code calls". The claim left is that no release line in that span reads request.user. It holds: only Atomic.__enter__ and the database code it reaches run, and the request is not handed to either.
- PLAIN-VIEW C3 and STOCK-MIDDLEWARE C3: set aside "a call of an object that the release's code got by importing a dotted name a setting holds", "anything else that a call of such an object runs, whoever wrote the object", and code outside the release that a hook or a reached release line calls, "however that code was named or registered", with the named examples (failure view, message storage, session engine, template, path converter, logger handler, a release function a setting names). The claim left is about the seven (or six) hooks' own lines, the release lines reached from them by written calls, and the message storage constructors. It holds. In the six files and in storage/, grep finds the word user only in strings and comments. _reject is called only at csrf.py:438, 462 and 467, all on the path past the safe-method test at 424. The storage constructors are base.py:57-62, session.py:15-22, fallback.py:14-19 and cookie.py:90-92.
- LOGGER C4: sets aside a logger class other than the library's own Logger ("Where the logger class ... is its own Logger").

## Faults raised outside a guarded block, and writes to private objects (the strict rule)
Only one clause lists the ways an outcome happens: MIDDLEWARE-CHAIN C1, on which entries are left out. On a run that returns, the only entries left out are those whose 52-61 block raised MiddlewareNotUsed. Every other fault leaves load_middleware without returning, and so does not reach the clause's where-path. Those faults are: a MiddlewareNotUsed or other raise from import_string at base.py:40, which is outside the try; the RuntimeError at 44; and the ImproperlyConfigured at 73. USER-IS-SIGNED-IN C2 lists the conditions for a non-AnonymousUser return. Every failing branch ends at line 336 with a false user: the KeyError at 306, a backend path not listed at 309, an empty or unmatched hash at 315-334 (which flushes and sets user None at 334), and a false backend result. Writes to private release objects (request._cached_user, a SimpleLazyObject's _wrapped, the Settings object) by code other than the release are C0's own set-aside. Within the release, only functional.py:274 and 404 rebind a SimpleLazyObject's _wrapped, and only middleware.py:20 binds _cached_user.

## Interpreter facts: my own program, run on python3.14 (3.14.8) with -I
Used for LOGIN-REQUIRED C1 and METHOD-DECORATORS C1 (fact A), PLAIN-VIEW C2 (fact B) and LOGGER C4 (fact C). For fact C, the three release factory entries (two filter factories and one handler class, plus the formatter factory) are replaced by standard-library classes, because nothing from the archive may be imported. The keys, the logger names and the wiring of handlers and filters are the same as django/utils/log.py:18-64. dictConfig attaches handlers and filters to loggers only through the loggers and root keys, so the swap does not change what is attached to which logger.

```python
import sys, functools, contextlib, logging, logging.config, copy
print("python", sys.version.split()[0])
# Fact A: functools.wraps(f)(g) returns g itself, attributes set
def f(a): "doc f"; return a
w = functools.wraps(f)
def g(*a, **k): return 1
r = w(g)
print("A wraps returns same object:", r is g, "name:", g.__name__, "wrapped is f:", g.__wrapped__ is f)
# Fact B: ContextDecorator.__call__ on a subclass defining neither __call__ nor _recreate_cm
log = []
class CM(contextlib.ContextDecorator):
    def __enter__(self): log.append(("enter", id(self))); return self
    def __exit__(self, *e): log.append(("exit",)); return False
cm = CM()
print("B CM defines __call__:", "__call__" in CM.__dict__, "_recreate_cm:", "_recreate_cm" in CM.__dict__)
print("B _recreate_cm returns self:", cm._recreate_cm() is cm)
def body(x): log.append(("body", x)); return x * 2
inner = cm(body)
print("B inner is body:", inner is body, "inner wrapped:", inner.__wrapped__ is body)
print("B call result:", inner(21), "log:", [(e[0], e[1] == id(cm) if e[0]=="enter" else e[1:]) for e in log])
# Fact C: dictConfig with DEFAULT_LOGGING-shaped dict (copied from django/utils/log.py:18-64 structure, names only)
print("C logger class is Logger:", logging.getLoggerClass() is logging.Logger)
other = logging.getLogger("myproject.views"); other2 = logging.getLogger("djangox"); other3=logging.getLogger("djang")
D = {
 "version": 1, "disable_existing_loggers": False,
 "filters": {"require_debug_false": {"()": "logging.Filter"}, "require_debug_true": {"()": "logging.Filter"}},
 "formatters": {"django.server": {"format": "[{server_time}] {message}", "style": "{"}},
 "handlers": {"console": {"level": "INFO", "filters": ["require_debug_true"], "class": "logging.StreamHandler"},
              "django.server": {"level": "INFO", "class": "logging.StreamHandler", "formatter": "django.server"},
              "mail_admins": {"level": "ERROR", "filters": ["require_debug_false"], "class": "logging.NullHandler"}},
 "loggers": {"django": {"handlers": ["console", "mail_admins"], "level": "INFO"},
             "django.server": {"handlers": ["django.server"], "level": "INFO", "propagate": False}},
}
logging.config.dictConfig(D)
for n in ["", "myproject.views", "djangox", "djang", "django", "django.server", "django.request", "new.after"]:
    lg = logging.getLogger(n) if n else logging.getLogger()
    print("C", repr(n), "handlers", len(lg.handlers), "filters", len(lg.filters), "disabled", lg.disabled)
```

Print:
```
python 3.14.8
A wraps returns same object: True name: f wrapped is f: True
B CM defines __call__: False _recreate_cm: False
B _recreate_cm returns self: True
B inner is body: False inner wrapped: True
B call result: 42 log: [('enter', True), ('body', (21,)), ('exit', ())]
C logger class is Logger: True
C '' handlers 0 filters 0 disabled False
C 'myproject.views' handlers 0 filters 0 disabled False
C 'djangox' handlers 0 filters 0 disabled False
C 'djang' handlers 0 filters 0 disabled False
C 'django' handlers 2 filters 0 disabled False
C 'django.server' handlers 1 filters 0 disabled False
C 'django.request' handlers 0 filters 0 disabled False
C 'new.after' handlers 0 filters 0 disabled False
```

Program sha256: 45bf118f4bce22a68de8f02ca6efc13b79fb68147f9a3e2a153d6e51223f5808; print sha256: 364974c94335a1fa1141dcf618db9b15282d5d5bf3c1eeb0e49873b657b7b3e1.
