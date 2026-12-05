# Strict read of thirteen premise sentences at 5.2.12: notes

## Ground

- Archive read: `django-5.2.12.tar.gz`, sha256 `6b809af7165c73eff5ce1c87fdae75d4da6520d6667f86401ecf55b681eb1eeb`, checked against the given list before it was opened. It is a public release archive of a published library, held by that sha256; that is the ground on which its members under `django/contrib/auth/` were read as text. Nothing in the archive was run or imported.
- Every clause was read at this archive's own members. The byte print was used only as a map: it marks one cited file, `django/http/response.py`, as different from another release's; the two clauses that lean on that file were judged on this archive's bytes alone.
- 49 clauses: 49 AGREES, 0 DISAGREES, 0 UNSURE. Each row of the table begins with FOUND: and quotes, by path:line, lines of each place the clause cites as this archive has them (the quotes were taken from the unpacked members by a program, by line number).

## DISAGREES and UNSURE in full

None. No clause was found to need a qualifier it lacks, to miss a way an outcome happens or fails, or to rest on something that could not be settled from the archive and the interpreter.

## What was pressed hardest, and what the answer rests on

These are the places where a strict read could have turned a clause, with the lines that settled each. None is a case a clause leaves out.

1. Clauses that list the ways an outcome happens or fails.
   - The chain builder (`django/core/handlers/base.py:39-102`): the only path that passes over an entry and still returns is the handler at 62-68; a fault outside the guarded block 52-61 (the import at 40, a factory that returns None at 72-75) leaves the method without returning, and the clause speaks only of a run that returns.
   - The session user function (`django/contrib/auth/__init__.py:295-336`): every path that returns was enumerated; a user other than the anonymous one survives to 336 only through 311 with the hash test passed or not applied, as the clause lists.
   - The two decorators' wrappers (`django/contrib/auth/decorators.py:52-60`, `django/views/decorators/http.py:53-64`): one calling line each, under one test each.
   - The mixin (`django/utils/deprecation.py:113-136`): the next handler is the right operand of `or` in both modes; none of the seven listed classes defines `__call__` or `__acall__`.
   - The dotted-path import (`django/utils/module_loading.py:8-35`): two ways to get the module, as the clause lists, with the three tests at 11-13.
2. Clauses that say "the only line" or "no line" over the package. These rest on searches of every file of the package outside `django/test`: assignments to an attribute named user (seven on a request, as the clause lists; the others are on forms, a view, a wrapper and template nodes), the cached-user name (one binding), `urlconf` (never assigned as an attribute), `setattr` or `__dict__` writes naming any of them (none), the chain attribute's name (bound at 24 and 102, called at 140 and 162 of `django/core/handlers/base.py`), and calls of the four functions that hold the user assignments (one class in `django/contrib/auth/middleware.py` and three view methods in `django/contrib/auth/views.py`).
3. Clauses about what the hooks of the template's seven classes reach. Each hook's own lines were read; what they call by name in the release (host and path helpers on the request, path resolution, cookie and session reads, the four storage constructors) is not handed a user and reads none. A session store's constructor is called with a key and no request (`django/contrib/sessions/middleware.py:20`).
4. The file marked different in the byte print. All 761 lines of `django/http/response.py` in this archive were searched, letter case ignored: the name the clause speaks of does not occur.
5. C0 (the same text in all thirteen sentences). Its set-asides are written out, in its own words, in each C0 row. What it leaves as a claim about code is small: that the release gives the two application functions and each returns a handler (`django/core/wsgi.py:5-13`, `django/core/asgi.py:5-13`).

## What each clause sets aside

Written in each row's note after the words SETS ASIDE, in the clause's own words, followed by LEFT: what the clause still claims of the code. In every row what is left is a claim on named lines (or on an interpreter fact shown by the run below), and it holds.

## Lines cited and lines used

No clause was found to cite wrong lines. Three cite less than was needed to judge them, and the rows name the further lines:
- the logging clause that cites no place: the dictionary is at `django/utils/log.py:18-64` and the import its bracket names at `django/utils/log.py:90-92`;
- the settings set-up clause: the set-up from the environment variable is at `django/conf/__init__.py:58-68`;
- the unpacking clause: the match's item method is at `django/urls/resolvers.py:76-77`.

## Interpreter facts: the program and its print

Four clauses say a fact of the interpreter is shown by a run. One program of my own was run once on python3.14 (3.14.8), isolated mode, with one argument: the path of the unpacked member `django/utils/log.py`, which it reads as text and parses for one literal (nothing from the archive is imported or run).

Program:

```python
# Own program: three facts of the interpreter. Reads one archive member as TEXT (ast only; nothing imported or run from it).
import sys, ast, functools, contextlib, logging, logging.config
print("interpreter", sys.version.split()[0])

# --- fact 1: functools.wraps
def view(request, *a, **k): "doc of view"
def wrapper(request, *a, **k): pass
before = set(vars(wrapper))
mid = functools.wraps(view)
out = mid(wrapper)
print("F1 wraps(view)(wrapper) is wrapper:", out is wrapper)
print("F1 type of wraps(view):", type(mid).__name__, "| attrs set on wrapper:", sorted(set(vars(wrapper)) - before),
      "| __name__", wrapper.__name__, "| __wrapped__ is view:", wrapper.__wrapped__ is view)

# --- fact 2: contextlib.ContextDecorator on a subclass that defines neither __call__ nor _recreate_cm
ev = []
class Block(contextlib.ContextDecorator):
    def __init__(self, fail=False): self.fail = fail
    def __enter__(self):
        ev.append("enter")
        if self.fail: raise RuntimeError("enter failed")
    def __exit__(self, *exc): ev.append("exit")
print("F2 Block defines __call__/_recreate_cm itself:", "__call__" in vars(Block), "_recreate_cm" in vars(Block),
      "| taken from ContextDecorator:", Block.__call__ is contextlib.ContextDecorator.__call__,
      Block._recreate_cm is contextlib.ContextDecorator._recreate_cm)
def body(x): ev.append("body %r" % (x,)); return "ret"
b = Block()
w = b(body)
print("F2 _recreate_cm() is the same object:", b._recreate_cm() is b, "| result type:", type(w).__name__, "| is body:", w is body)
print("F2 call gives:", w(7), "| order:", ev)
ev.clear()
try: Block(fail=True)(body)(8)
except RuntimeError as e: print("F2 enter raised:", e, "| order:", ev)

# --- fact 3: logging.config.dictConfig with the dictionary the archive member binds (literal read by ast)
src = open(sys.argv[1], encoding="utf-8").read()
node = [n for n in ast.parse(src).body if isinstance(n, ast.Assign) and n.targets[0].id == "DEFAULT_LOGGING"][0]
cfg = ast.literal_eval(node.value)
print("F3 keys:", sorted(cfg), "| disable_existing_loggers:", cfg["disable_existing_loggers"], "| root in cfg:", "root" in cfg,
      "| loggers:", sorted(cfg["loggers"]))
class StandInFilter(logging.Filter): pass
class StandInFormatter(logging.Formatter):
    def __init__(self, *a, **k): super().__init__(*a, **k)
class StandInHandler(logging.Handler): pass
stand = {"django.utils.log.RequireDebugFalse": "__main__.StandInFilter", "django.utils.log.RequireDebugTrue": "__main__.StandInFilter",
         "django.utils.log.ServerFormatter": "__main__.StandInFormatter", "django.utils.log.AdminEmailHandler": "__main__.StandInHandler"}
def swap(o):
    if isinstance(o, dict): return {k: swap(v) for k, v in o.items()}
    if isinstance(o, list): return [swap(v) for v in o]
    return stand.get(o, o) if isinstance(o, str) else o
cfg = swap(cfg)
print("F3 logger class:", logging.getLoggerClass() is logging.Logger)
names = ["", "app", "app.views", "djangox", "djang", "Django", "django", "django.request", "django.server", "django.server.x", "django.x.y"]
def snap():
    return {n or "<root>": (len(logging.getLogger(n).handlers), len(logging.getLogger(n).filters)) for n in names}
for n in names: logging.getLogger(n)
b4 = snap()
logging.config.dictConfig(cfg)
af = snap()
for n in b4: print("F3 %-16s (handlers, filters) before %s after %s" % (n, b4[n], af[n]))
others = {n: (len(l.handlers), len(l.filters)) for n, l in logging.root.manager.loggerDict.items()
          if isinstance(l, logging.Logger) and n != "django" and not n.startswith("django.")}
print("F3 every other logger in the table:", others, "| root:", (len(logging.root.handlers), len(logging.root.filters)))
```

Print:

```
interpreter 3.14.8
F1 wraps(view)(wrapper) is wrapper: True
F1 type of wraps(view): partial | attrs set on wrapper: ['__wrapped__'] | __name__ view | __wrapped__ is view: True
F2 Block defines __call__/_recreate_cm itself: False False | taken from ContextDecorator: True True
F2 _recreate_cm() is the same object: True | result type: function | is body: False
F2 call gives: ret | order: ['enter', 'body 7', 'exit']
F2 enter raised: enter failed | order: ['enter']
F3 keys: ['disable_existing_loggers', 'filters', 'formatters', 'handlers', 'loggers', 'version'] | disable_existing_loggers: False | root in cfg: False | loggers: ['django', 'django.server']
F3 logger class: True
F3 <root>           (handlers, filters) before (0, 0) after (0, 0)
F3 app              (handlers, filters) before (0, 0) after (0, 0)
F3 app.views        (handlers, filters) before (0, 0) after (0, 0)
F3 djangox          (handlers, filters) before (0, 0) after (0, 0)
F3 djang            (handlers, filters) before (0, 0) after (0, 0)
F3 Django           (handlers, filters) before (0, 0) after (0, 0)
F3 django           (handlers, filters) before (0, 0) after (2, 0)
F3 django.request   (handlers, filters) before (0, 0) after (0, 0)
F3 django.server    (handlers, filters) before (0, 0) after (1, 0)
F3 django.server.x  (handlers, filters) before (0, 0) after (0, 0)
F3 django.x.y       (handlers, filters) before (0, 0) after (0, 0)
F3 every other logger in the table: {'app': (0, 0), 'app.views': (0, 0), 'djangox': (0, 0), 'djang': (0, 0), 'Django': (0, 0)} | root: (0, 0)
```

Reading of the print:
- F1 (the two decorator clauses): `wraps(f)` called with a function made by a def statement returns that same function, after setting attributes on it (`__wrapped__` is new; `__name__` and the others are overwritten).
- F2 (the transaction clause): a class with ContextDecorator as its one base that defines neither `__call__` nor `_recreate_cm` takes both from ContextDecorator; `_recreate_cm` returns the same object; the function returned enters the block, calls the given function inside it and exits; where entering raises, the given function is not called. The class in the run is a stand-in of the same shape as the archive's class at `django/db/transaction.py:142`, which could not be imported under the rule that nothing from the archive is run.
- F3 (the logging clause): with the archive's dictionary, its four release factories replaced by stand-ins that attach nothing (the clause's own condition), the root logger and every logger whose name is neither `django` nor begins with `django.` had 0 handlers and 0 filters before and after; `djangox`, `djang` and `Django` were included to test the edge of the name rule.

## Limits of this read

- "Reached by following the calls written in the release's own files" was followed by reading and by search, not by a tool that builds a call graph; the hook clauses' answers rest on the hooks' own lines, the definitions they name, and package-wide searches for the lines that could make the clause false.
- asgiref is not in the archive; where a clause conditions on what its adapters do, that condition was taken as the clause states it.
