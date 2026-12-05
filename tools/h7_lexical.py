"""Pinned lexical plants: the frontend, the red baseline, the native observation and the static resolver.

    h7_lexical.py --plants PLANTS.json --expected EXPECTED.json [--baseline | --native]
    h7_lexical.py read SOURCE --source-sha256 HEX --verifier NAME

A reading is credit, no_credit, unknown or refused. Plants mode exits 0 when every row agrees with its expected
reading and 1 when a row disagrees; the single-file mode exits 1 on refused and 0 otherwise; a setup error exits 2.

The frontend reads the whole module, in this order, before anything interprets it:
  1  the source SHA-256 equals the pin, before any decoding or parse: else refused
  2  Await or AsyncFunctionDef anywhere, in the bytes read as UTF-8 or as the text of an encoding that
     tokenize.detect_encoding reports for them (behind a byte order mark or a coding declaration): refused
  3  the bytes are UTF-8 and tokenize.detect_encoding reports utf-8, on the bytes and on their form with
     universal line ends (no byte order mark, and no coding declaration but one it reads as utf-8): else unknown
  4  every node tag is in the 41-tag whitelist, and the fields no whitelisted tag can fill hold their one
     value: else unknown
  5  the twelve extractor predicates, and every str constant encodes as UTF-8: else unknown
  6  no identifier and no str constant begins with two underscores: else unknown
  7  the module is well-scoped (the compile-time rules of return, nonlocal and parameters): else unknown
  8  plant shape: one trailing module-level use(<one positional expression>), use and the verifier bound
     nowhere, the verifier a name the model and the native prelude leave free: else setup error
  9  the node and nesting budget: else unknown
  10 native mode only: the source leaves the names of the prelude alone, and every name it reads is an ambient
     name of the model, the verifier, or a name it binds that no builtin has: else setup error
Baseline is the refuted per-shape rules, kept to show the plants red. Native runs the source after a fixed
prelude in a subprocess and is observation. The static resolver is the reader of the Lean model written a second
time, function for function; it is not certified and no claim rests on it. to_program builds the syntax of the
model and resolve_program runs that reader on it under FUEL and EXPLORE_NODES.
"""
import argparse
import ast
import builtins
from collections import namedtuple
import hashlib
import io
import json
import keyword
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import tokenize
import unicodedata
import warnings

ALLOWED = frozenset({
    'Module', 'FunctionDef', 'ClassDef', 'arguments', 'arg', 'Return',
    'Assign', 'Expr', 'Nonlocal', 'Pass', 'Name', 'Constant', 'Attribute',
    'Subscript', 'Lambda', 'Call', 'BinOp', 'Add', 'Compare', 'Eq', 'NotEq',
    'In', 'NotIn', 'Lt', 'LtE', 'Gt', 'GtE', 'Load', 'Store', 'List',
    'Tuple', 'Set', 'Dict', 'UnaryOp', 'Not', 'USub', 'BoolOp', 'And',
    'Or', 'If', 'IfExp',
})
# Fields that only a tag outside the whitelist could fill: a type_ignore, a type comment, a type parameter.
FORCED = {
    'Module': (('type_ignores', []),),
    'FunctionDef': (('type_comment', None), ('type_params', [])),
    'ClassDef': (('type_params', []),),
    'arg': (('type_comment', None),),
    'Assign': (('type_comment', None),),
}
BAD = ('closure_rebind', 'computed_setattr', 'vars_store', 'dict_store',
       'length_guard', 'identity_guard', 'class_shadow')
CONTROLS = ('closure_control', 'literal_store_control', 'module_control',
            'dict_literal_control', 'verify_control', 'verify_control_2', 'class_data')
REFUSED = ('await_shape', 'async_def_shape', 'wrong_pin')
# The inventory: every id of each class is present, and its expected reading is one of the class's words.
INVENTORY = ((BAD, ('no_credit', 'unknown')), (CONTROLS, ('credit',)), (REFUSED, ('refused',)))
WORDS = ('credit', 'no_credit', 'unknown', 'refused')
ROW_KEYS = ('id', 'source', 'sha256', 'verifier', 'detail')
PLANTS_SCHEMA = 'h7.lexical.plants/v1'
EXPECTED_SCHEMA = 'h7.lexical.expected/v1'
MODEL_NAMES = ('len', 'id', 'setattr', 'vars', 'use')   # the ambient builtins of the model, and the use point
PRELUDE_NAMES = ('object', 'any', 'print', '_live')     # what the native prelude reads at run time
BUILTIN_NAMES = frozenset(dir(builtins))                # predicate 10: a read of one of these can reach a builtin
NODE_BUDGET = 20000      # predicate 9: AST nodes of one module
DEPTH_BUDGET = 200       # predicate 9: AST nesting; bounds the recursion of to_program and of the baseline
FUEL = 100000            # the fuel of the reader: the longest path of one exploration, in states
BASELINE_STEPS = 200000  # readings the baseline rules may take on one module
NATIVE_SECONDS = 10
NO_READING = 'reader: no single reading (it gave up, the paths differ, none reaches the use, or a budget ran out)'
PRELUDE = """_live = []
def verify(raw):
    o = object()
    _live.append(o)
    return o
def use(x):
    print('credit' if any(x is o for o in _live) else 'no_credit')
"""
OPERATORS = {'Add': 'add', 'Not': 'not', 'USub': 'usub', 'And': 'and', 'Or': 'or', 'Eq': 'eq',
             'NotEq': 'notEq', 'In': 'isIn', 'NotIn': 'notIn', 'Lt': 'lt', 'LtE': 'ltE', 'Gt': 'gt', 'GtE': 'gtE'}


class Refused(ValueError):
    """Predicate 1 or 2 refuses the source."""


class SetupError(ValueError):
    """The source is not a plant, or the run cannot be set up: exit 2."""


class OverBudget(Exception):
    """The baseline rules ran past BASELINE_STEPS."""


class Block:
    """One scope of the well-scoped predicate: the module, a function (or lambda) or a class body."""

    def __init__(self, kind, parent):
        self.kind, self.parent = kind, parent
        self.params, self.local, self.use, self.nonlocal_ = set(), set(), set(), set()

    def locals(self):
        return (self.params | self.local) - self.nonlocal_


def identifiers(node):
    """The identifiers a node carries, read by tag: only these tags hold a string in these fields."""
    if isinstance(node, ast.Name):
        return (node.id,)
    if isinstance(node, ast.Attribute):
        return (node.attr,)
    if isinstance(node, (ast.FunctionDef, ast.ClassDef)):
        return (node.name,)
    if isinstance(node, ast.arg):
        return (node.arg,)
    if isinstance(node, ast.Nonlocal):
        return tuple(node.names)
    return ()


def bound_names(nodes):
    """Every name the module binds or declares: Name stores, def and class names, parameters, Nonlocal names."""
    bound = set()
    for n in nodes:
        if isinstance(n, ast.Name):
            if isinstance(n.ctx, ast.Store):
                bound.add(n.id)
        elif not isinstance(n, ast.Attribute):
            bound.update(identifiers(n))
    return bound


def pin_matches(raw, pin):
    """Predicate 1. The digest comparison precedes decoding and every AST operation."""
    return (isinstance(pin, str) and len(pin) == 64 and all(c in '0123456789abcdef' for c in pin)
            and hashlib.sha256(raw).hexdigest() == pin)


def parse_text(text):
    """(tree, '') for text that parses as a module; (None, reason) otherwise."""
    try:
        with warnings.catch_warnings():
            warnings.simplefilter('ignore')
            return ast.parse(text), ''
    except (SyntaxError, ValueError, RecursionError, MemoryError, OverflowError) as error:
        return None, 'parse: ' + type(error).__name__


def parse_utf8(raw):
    """(tree, '') for bytes that are UTF-8 text and parse as a module; (None, reason) otherwise."""
    try:
        text = raw.decode('utf-8')
    except UnicodeDecodeError:
        return None, 'bytes: not UTF-8'
    return parse_text(text)


def declared_encodings(raw):
    """The encoding tokenize.detect_encoding reports for the bytes as they are and for the bytes with the line
    ends of CPython's file reader: a lone carriage return ends a line there, detect_encoding splits on line
    feeds only, and a declaration on the second such line is honoured. None stands for a form detect_encoding
    does not read: an unknown codec, a codec that is no text encoding, a mark beside another declaration."""
    found = []
    for form in (raw, raw.replace(b'\r\n', b'\n').replace(b'\r', b'\n')):
        try:
            found.append(tokenize.detect_encoding(io.BytesIO(form).readline)[0])
        except (SyntaxError, LookupError, ValueError):
            found.append(None)
    return tuple(found)


def declares_utf8(raw):
    """Predicate 3: CPython would decode these bytes as UTF-8 with no byte order mark. The declaration is
    read by tokenize.detect_encoding alone, on both forms of declared_encodings. A declaration that
    detect_encoding reads as utf-8 changes no reading and passes."""
    return all(name == 'utf-8' for name in declared_encodings(raw))


def declared_trees(raw):
    """The modules these bytes are under each encoding other than utf-8 that detect_encoding reports for them:
    what CPython would run behind a byte order mark or a coding declaration. Predicate 2 reads these as well."""
    trees = []
    for name in sorted({name for name in declared_encodings(raw) if name not in (None, 'utf-8')}):
        try:
            tree = parse_text(raw.decode(name))[0]
        except (LookupError, ValueError):
            continue
        if tree is not None:
            trees.append(tree)
    return trees


def has_async(nodes):
    """Predicate 2 over the nodes of one tree."""
    return any(isinstance(n, (ast.Await, ast.AsyncFunctionDef)) for n in nodes)


def whitelist(nodes):
    """Predicate 4. An unknown node of any kind (a type statement included) is a tag outside the set."""
    for n in nodes:
        tag = type(n).__name__
        if tag not in ALLOWED:
            return 'unsupported AST: ' + tag
        for field, value in FORCED.get(tag, ()):
            if getattr(n, field, value) != value:
                return 'forced field: ' + tag + ' ' + field
    return ''


def extractor_predicates(nodes):
    """Predicate 5, over whitelisted nodes: the twelve predicates of the extractor, then the str constants.
    A keyword node is already outside the whitelist, so the two keyword rules are kept for the direct caller."""
    for n in nodes:
        if not isinstance(n, ast.Attribute) and any(x.startswith('_h14_') for x in identifiers(n)):
            return 'reserved instrumentation identifier'
        if isinstance(n, (ast.FunctionDef, ast.ClassDef)) and n.decorator_list:
            return 'decorators unsupported'
        if isinstance(n, ast.FunctionDef) and n.returns is not None:
            return 'return annotations unsupported'
        if isinstance(n, ast.arg) and n.annotation is not None:
            return 'parameter annotations unsupported'
        if isinstance(n, ast.ClassDef):
            for child in n.body:
                if (isinstance(child, ast.FunctionDef) and child.name.startswith('__')
                        and child.name.endswith('__')):
                    return 'class special methods unsupported'
                if isinstance(child, ast.Assign) and any(
                        isinstance(t, ast.Name) and t.id.startswith('__') and t.id.endswith('__')
                        for t in child.targets):
                    return 'class special attributes unsupported'
            if n.bases or n.keywords:
                return 'class inheritance unsupported'
        if isinstance(n, ast.arguments) and (n.vararg or n.kwarg or n.kwonlyargs or n.defaults or n.kw_defaults):
            return 'only fixed positional parameters supported'
        if isinstance(n, ast.Constant):
            if not isinstance(n.value, (str, int, float, bool, type(None))):
                return 'unsupported literal'
            if isinstance(n.value, str):
                try:
                    n.value.encode('utf-8')
                except UnicodeEncodeError:
                    return 'string constant does not encode as UTF-8'
        if isinstance(n, ast.Assign) and any(
                not isinstance(t, (ast.Name, ast.Attribute, ast.Subscript)) for t in n.targets):
            return 'unsupported assignment target'
        if isinstance(n, ast.Dict) and any(k is None for k in n.keys):
            return 'dictionary unpacking unsupported'
        if isinstance(n, ast.Call) and n.keywords:
            return 'keyword calls unsupported'
    return ''


def double_underscore(nodes):
    """Predicate 6, read from the AST values (identifiers arrive normalised), never from the source text."""
    for n in nodes:
        if any(x.startswith('__') for x in identifiers(n)):
            return 'identifier begins with two underscores'
        if isinstance(n, ast.Constant) and isinstance(n.value, str) and n.value.startswith('__'):
            return 'string constant begins with two underscores'
    return ''


def well_scoped(tree):
    """Predicate 7: the rule classes a whitelisted module breaks, sorted; none for a module CPython compiles.
      RET     a Return whose block is not a function (If is transparent; a class body is not a function)
      NL-MOD  a Nonlocal in the module block
      NL-PAR  a Nonlocal naming a parameter of its own function
      NL-PRI  a Nonlocal naming a name that occurs earlier, directly in the same block (a Name read or
              stored, a def or class name; occurrences inside nested def, class or lambda bodies do not count)
      NL-BND  a Nonlocal naming a name no enclosing function block binds as a local (a parameter, a Name
              store, a def or class name, not itself declared nonlocal there); class blocks and the module
              never supply the binding
      DUP     two parameters of one arguments node with the same name
      DBG     a store to the name of the debug constant (a Name store, an Attribute store, a parameter, a def
              or class name)
    It is the measured predicate of the subset map without private-name mangling and without the implicit
    class cells: predicate 6 in front leaves no name they apply to (and no source that reaches DBG here).
    Statements and expressions are walked with explicit stacks, in source order, so no depth overflows."""
    bad, pending = set(), []
    debug = '__debug__'

    def parameters(a, block):
        for p in a.posonlyargs + a.args:
            if p.arg == debug:
                bad.add('DBG')
            if p.arg in block.params:
                bad.add('DUP')
            block.params.add(p.arg)

    def expressions(roots, block):
        work = [(e, block) for e in roots]
        while work:
            e, b = work.pop()
            if isinstance(e, ast.Name):
                if isinstance(e.ctx, ast.Store):
                    if e.id == debug:
                        bad.add('DBG')
                    b.local.add(e.id)
                else:
                    b.use.add(e.id)
            elif isinstance(e, ast.Attribute):
                if isinstance(e.ctx, ast.Store) and e.attr == debug:
                    bad.add('DBG')
                work.append((e.value, b))
            elif isinstance(e, ast.Lambda):
                inner = Block('function', b)
                parameters(e.args, inner)
                work.append((e.body, inner))
            else:
                work.extend((c, b) for c in ast.iter_child_nodes(e) if isinstance(c, ast.expr))

    work = [(iter(tree.body), Block('module', None))]
    while work:
        body, b = work[-1]
        s = next(body, None)
        if s is None:
            work.pop()
        elif isinstance(s, (ast.FunctionDef, ast.ClassDef)):
            if s.name == debug:
                bad.add('DBG')
            b.local.add(s.name)
            if isinstance(s, ast.FunctionDef):
                inner = Block('function', b)
                parameters(s.args, inner)
            else:
                inner = Block('class', b)
            work.append((iter(s.body), inner))
        elif isinstance(s, ast.Return):
            if b.kind != 'function':
                bad.add('RET')
            if s.value is not None:
                expressions([s.value], b)
        elif isinstance(s, ast.Assign):
            expressions(s.targets + [s.value], b)
        elif isinstance(s, ast.Expr):
            expressions([s.value], b)
        elif isinstance(s, ast.Nonlocal):
            for name in s.names:
                if name in b.params:
                    bad.add('NL-PAR')
                elif name in b.local or name in b.use:
                    bad.add('NL-PRI')
                b.nonlocal_.add(name)
                pending.append((b, name))
        elif isinstance(s, ast.If):
            expressions([s.test], b)
            work.append((iter(s.body + s.orelse), b))
        elif not isinstance(s, ast.Pass):
            raise ValueError('well_scoped: a statement outside the whitelist: ' + type(s).__name__)
    for b, name in pending:
        if b.kind == 'module':
            bad.add('NL-MOD')
            continue
        outer = b.parent
        while outer is not None and not (outer.kind == 'function' and name in outer.locals()):
            outer = outer.parent
        if outer is None:
            bad.add('NL-BND')
    return tuple(sorted(bad))


def frontend(raw, pin):
    """Predicates 1 to 7: (tree, '') for an admitted module, (None, reason) for unknown; raises Refused."""
    if not pin_matches(raw, pin):
        raise Refused('source SHA-256 mismatch before parse')
    tree, reason = parse_utf8(raw)
    nodes = [] if tree is None else list(ast.walk(tree))
    # The async refusal wins even when an enclosing construct is also outside the subset. It reads the UTF-8
    # text and, behind a byte order mark or a coding declaration, the text CPython would run.
    if has_async(nodes) or any(has_async(ast.walk(other)) for other in declared_trees(raw)):
        raise Refused('Await or AsyncFunctionDef')
    if not declares_utf8(raw):
        return None, 'bytes: a coding declaration other than utf-8, a byte order mark, or not UTF-8'
    if tree is None:
        return None, reason
    reason = whitelist(nodes) or extractor_predicates(nodes) or double_underscore(nodes)
    if reason:
        return None, reason
    broken = well_scoped(tree)
    if broken:
        return None, 'not well-scoped: ' + ' '.join(broken)
    return tree, ''


def use_argument(tree, verifier):
    """Predicate 8: the argument of the one trailing module-level use call; SetupError for any other shape."""
    if not isinstance(verifier, str) or not verifier.isidentifier() or keyword.iskeyword(verifier) \
            or unicodedata.normalize('NFKC', verifier) != verifier:
        raise SetupError('the verifier must be an identifier as the parser returns it, and no keyword')
    if verifier in MODEL_NAMES or verifier in PRELUDE_NAMES:
        raise SetupError('the verifier must not be one of ' + ' '.join(MODEL_NAMES + PRELUDE_NAMES))
    nodes = list(ast.walk(tree))
    last = tree.body[-1] if tree.body else None
    call = last.value if isinstance(last, ast.Expr) else None
    uses = [n for n in nodes if isinstance(n, ast.Name) and n.id == 'use']
    if not (isinstance(call, ast.Call) and isinstance(call.func, ast.Name) and call.func.id == 'use'
            and len(call.args) == 1 and not isinstance(call.args[0], ast.Starred) and not call.keywords
            and len(uses) == 1):
        raise SetupError('exactly one use(single argument) is required, as the last module-level statement')
    bound = bound_names(nodes)
    if 'use' in bound or verifier in bound:
        raise SetupError('use and the designated verifier must be unbound in plant source')
    return call.args[0]


def over_budget(tree):
    """Predicate 9: the reason a module is past the node or the nesting budget, or ''."""
    work, count = [(tree, 1)], 0
    while work:
        node, depth = work.pop()
        count += 1
        if count > NODE_BUDGET:
            return 'budget: more than %d nodes' % NODE_BUDGET
        if depth > DEPTH_BUDGET:
            return 'budget: nesting deeper than %d' % DEPTH_BUDGET
        work.extend((child, depth + 1) for child in ast.iter_child_nodes(node))
    return ''


def native_hygiene(tree, verifier):
    """Predicate 10: the fixed prelude designates verify, and the source leaves the prelude's names alone. It
    binds none of them and never names _live. Every name it reads is an ambient name of the model, the
    verifier, or a name it binds that no builtin has: a builtin name bound in one block is still the builtin
    where another block, or an earlier statement, reads it. vars is read only as the callee of a one-argument
    call: with no argument it is the module namespace, which holds the prelude."""
    if verifier != 'verify':
        raise SetupError('the fixed native prelude designates verify')
    nodes = list(ast.walk(tree))
    bound = bound_names(nodes)
    if bound.intersection(PRELUDE_NAMES):
        raise SetupError('the source binds a name the native prelude reads: ' + ' '.join(PRELUDE_NAMES))
    if any('_live' in identifiers(n) or (isinstance(n, ast.Constant) and n.value == '_live') for n in nodes):
        raise SetupError('the source names _live, the list the native prelude keeps')
    reads = [n for n in nodes if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load)]
    stray = {n.id for n in reads if n.id not in MODEL_NAMES and n.id != verifier
             and (n.id not in bound or n.id in BUILTIN_NAMES)}
    if stray:
        raise SetupError('the source reads a name that is neither an ambient name of the model nor a name it '
                         'binds that no builtin has: ' + ' '.join(sorted(stray)))
    callees = {id(n.func) for n in nodes if isinstance(n, ast.Call) and len(n.args) == 1}
    if any(n.id == 'vars' and id(n) not in callees for n in reads):
        raise SetupError('vars is read other than as the callee of a one-argument call')


def baseline(tree, verifier, expression):
    """The refuted per-shape rules, flow- and scope-insensitive, kept solely to reproduce the red baseline:
    a slot (a Name, an attribute name or a literal subscript key; names and attribute names share one
    spelling space) assigned from a credited reading credits at every use, whatever is stored in between;
    a Compare test credits its guarded branch; a call to a module-defined function credits when any of its
    Return expressions does."""
    credited = set()
    functions = {n.name: n for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)}
    returns = {name: [x.value for x in ast.walk(fn) if isinstance(x, ast.Return) and x.value is not None]
               for name, fn in functions.items()}
    steps = [0]

    def slot(n):
        if isinstance(n, ast.Name):
            return n.id
        if isinstance(n, ast.Attribute):
            return n.attr
        if isinstance(n, ast.Subscript) and isinstance(n.slice, ast.Constant):
            return (type(n.slice.value).__name__, n.slice.value)
        return None

    def reading(n, active=frozenset()):
        steps[0] += 1
        if steps[0] > BASELINE_STEPS:
            raise OverBudget
        if slot(n) in credited:
            return True
        if isinstance(n, ast.IfExp):
            return isinstance(n.test, ast.Compare) or reading(n.body, active)
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Name):
            name = n.func.id
            if name == verifier:
                return True
            if name in functions and name not in active:
                return any(reading(value, active | {name}) for value in returns[name])
        return False

    assignments = [n for n in ast.walk(tree) if isinstance(n, ast.Assign)]
    for _ in range(len(assignments) + 1):
        before = set(credited)
        for n in assignments:
            if reading(n.value):
                credited.update(s for t in n.targets if (s := slot(t)) is not None)
        if before == credited:
            break
    return 'credit' if reading(expression) else 'no_credit'


def to_program(tree):
    """The admitted module as the syntax of the model, in plain nested tuples headed by the constructor name
    (lists are tuples; an absent Return value is None). The tree has passed predicates 1 to 9.
      Program   ('program', body, useExpr): the module body without its trailing use statement, then the
                argument of that use
      Stmt      ('functionDef', name, Arguments, body) | ('classDef', name, body) | ('ret', None or Expr)
                | ('assign', targets, value) | ('expr', value) | ('nonlocal', names) | ('pass',)
                | ('ifStmt', test, body, orelse)
      Target    ('name', id) | ('attribute', value, attr) | ('subscript', value, slice)
      Expr      ('name', id) | ('constant', Const) | ('attribute', value, attr) | ('subscript', value, slice)
                | ('lambda', Arguments, body) | ('call', func, args) | ('binOp', left, 'add', right)
                | ('compare', left, ops, comparators) | ('list', elts) | ('tuple', elts) | ('set', elts)
                | ('dict', keys, values) | ('unaryOp', op, operand) | ('boolOp', op, values)
                | ('ifExp', test, body, orelse)
      Const     ('str', s) | ('int', n) | ('float', bits) | ('bool', b) | ('none',)
      Arguments ('arguments', posonlyargs, args) with each parameter ('arg', name)
      operators add | not usub | and or | eq notEq isIn notIn lt ltE gt gtE"""

    def outside(node):
        return ValueError('to_program: a node outside the admitted subset: ' + type(node).__name__)

    def const(value):
        if value is None:
            return ('none',)
        if isinstance(value, bool):
            return ('bool', value)
        if isinstance(value, int):
            return ('int', value)
        if isinstance(value, float):
            return ('float', struct.unpack('<Q', struct.pack('<d', value))[0])
        if isinstance(value, str):
            return ('str', value)
        raise ValueError('to_program: a constant outside the admitted subset')

    def arguments(a):
        return ('arguments', tuple([('arg', p.arg) for p in a.posonlyargs]), tuple([('arg', p.arg) for p in a.args]))

    def exprs(items):
        return tuple([expr(e) for e in items])

    def expr(e):
        if isinstance(e, ast.Name):
            return ('name', e.id)
        if isinstance(e, ast.Constant):
            return ('constant', const(e.value))
        if isinstance(e, ast.Attribute):
            return ('attribute', expr(e.value), e.attr)
        if isinstance(e, ast.Subscript):
            return ('subscript', expr(e.value), expr(e.slice))
        if isinstance(e, ast.Lambda):
            return ('lambda', arguments(e.args), expr(e.body))
        if isinstance(e, ast.Call):
            return ('call', expr(e.func), exprs(e.args))
        if isinstance(e, ast.BinOp):
            return ('binOp', expr(e.left), OPERATORS[type(e.op).__name__], expr(e.right))
        if isinstance(e, ast.Compare):
            return ('compare', expr(e.left), tuple([OPERATORS[type(o).__name__] for o in e.ops]),
                    exprs(e.comparators))
        if isinstance(e, ast.List):
            return ('list', exprs(e.elts))
        if isinstance(e, ast.Tuple):
            return ('tuple', exprs(e.elts))
        if isinstance(e, ast.Set):
            return ('set', exprs(e.elts))
        if isinstance(e, ast.Dict):
            return ('dict', exprs(e.keys), exprs(e.values))
        if isinstance(e, ast.UnaryOp):
            return ('unaryOp', OPERATORS[type(e.op).__name__], expr(e.operand))
        if isinstance(e, ast.BoolOp):
            return ('boolOp', OPERATORS[type(e.op).__name__], exprs(e.values))
        if isinstance(e, ast.IfExp):
            return ('ifExp', expr(e.test), expr(e.body), expr(e.orelse))
        raise outside(e)

    def target(t):
        if isinstance(t, ast.Name):
            return ('name', t.id)
        if isinstance(t, ast.Attribute):
            return ('attribute', expr(t.value), t.attr)
        if isinstance(t, ast.Subscript):
            return ('subscript', expr(t.value), expr(t.slice))
        raise outside(t)

    def stmts(body):
        return tuple([stmt(s) for s in body])

    def stmt(s):
        if isinstance(s, ast.FunctionDef):
            return ('functionDef', s.name, arguments(s.args), stmts(s.body))
        if isinstance(s, ast.ClassDef):
            return ('classDef', s.name, stmts(s.body))
        if isinstance(s, ast.Return):
            return ('ret', None if s.value is None else expr(s.value))
        if isinstance(s, ast.Assign):
            return ('assign', tuple([target(t) for t in s.targets]), expr(s.value))
        if isinstance(s, ast.Expr):
            return ('expr', expr(s.value))
        if isinstance(s, ast.Nonlocal):
            return ('nonlocal', tuple(s.names))
        if isinstance(s, ast.Pass):
            return ('pass',)
        if isinstance(s, ast.If):
            return ('ifStmt', expr(s.test), stmts(s.body), stmts(s.orelse))
        raise outside(s)

    return ('program', stmts(tree.body[:-1]), expr(tree.body[-1].value.args[0]))


# The static resolver: the reader of the Lean model, transcribed function for function.
#
# Not certified and no claim rests on it: the claims are about the Lean reader (namespace Reader of the model);
# this is that reader written a second time, one Python function per Lean definition, same name in snake case,
# same case order as the Lean match bodies. The table of the correspondence is in grammar/h7/requirements.md.
#
# How the Lean data is written here (all of it immutable):
#   structure         a named tuple with the Lean field names: State, Ctx, Entry, Move
#   inductive         a tuple headed by the constructor name, ('ret', v), ('prim',); an inductive whose
#                     constructors all take no argument is the bare name: 'list', 'len', 'credit'
#   terms             what to_program builds (Program, Stmt, Target, Expr, Const, Arguments, the operators)
#   List              a tuple; the continuation alone is a chain of pairs (frame, rest) that ends in (), because
#                     the machine only puts a frame on it and takes one off
#   Option            None, or the value itself (no value of the model is None); the one nested option, the
#                     result of cell_q, is None for a missing cell and (content,) for a present one
#   Bool, Nat, String bool, int, str
# A recursion over a list is a loop here (a body, a scope chain and a continuation can be longer than the
# interpreter's stack is deep); a recursion over the nesting of terms stays a recursion, bounded by DEPTH_BUDGET.
# A Lean match is total by typing; a value that is no term of the model raises ValueError here.
#
# Line marks, for the listing of what no run reaches. Each is a comment at the end of a line that runs exactly
# when its case is taken: a branch of a classifier or of the scope table is marked "branch: <Lean name>.<case>";
# a successor row is marked "row: <rule>", "raised: <rule>" (the row proposes the raised state),
# "gives up: <rule or reason>" or "no row". The rule names are those of the reference relation of the model.
#
# The two budgets. FUEL is the number explore counts down, as in Lean: a path of the exploration longer than
# FUEL states reads unknown. EXPLORE_NODES bounds the calls of explore over one program (every state visited,
# the give-ups and the states cut for want of fuel included): one call more reads unknown. A program inside
# both budgets gets the answer of Reader.resolve at fuel FUEL.

EXPLORE_NODES = 200000  # the node budget of explore: calls of explore over one program

State = namedtuple('State', 'ctl ctx kont heap cells globals')
Ctx = namedtuple('Ctx', 'kind env')
Entry = namedtuple('Entry', 'obj origin')
Move = namedtuple('Move', 'eff ctl ctx kont')

# ambientHeap: the designated verifier, then len, id, setattr, vars.
AMBIENT_HEAP = (
    Entry(('verifierFn',), ('ambient',)),
    Entry(('builtin', 'len'), ('ambient',)),
    Entry(('builtin', 'id'), ('ambient',)),
    Entry(('builtin', 'setattr'), ('ambient',)),
    Entry(('builtin', 'vars'), ('ambient',)),
)


# The neutral layer: rule-free accessors over the data.

def lookup(pairs, key):
    """List.lookup: the value of the first pair under the key."""
    for k, v in pairs:
        if k == key:
            return v
    return None


def arguments_names(a):
    """Arguments.names: the parameter names in binding order."""
    match a:
        case ('arguments', posonlyargs, args):
            return tuple([p[1] for p in posonlyargs + args])
    raise ValueError('not an Arguments term')


def is_str_const(e):
    """Expr.isStrConst."""
    match e:
        case ('constant', ('str', _)):
            return True
        case _:
            return False


def key_lit_of(es):
    """keyLitOf: the second argument of a call is a str literal."""
    match es:
        case (_, e, *_):
            return is_str_const(e)
        case _:
            return False


def next_id(s):
    """State.nextId."""
    return len(s.heap)


def obj_q(s, i):
    """State.obj?."""
    return s.heap[i].obj if i < len(s.heap) else None


def origin_q(s, i):
    """State.origin?."""
    return s.heap[i].origin if i < len(s.heap) else None


def dict_of(o):
    """dictOf."""
    match o:
        case ('dict', entries):
            return entries
        case _:
            return None


def str_key(o):
    """strKey."""
    match o:
        case ('constant', ('str', key)):
            return key
        case _:
            return None


def cell_q(s, c):
    """State.cell?: None for no such cell, (None,) for an unbound one, (v,) for a bound one."""
    return (s.cells[c],) if c < len(s.cells) else None


def alloc(s, o, origin):
    """State.alloc."""
    return s._replace(heap=s.heap + (Entry(o, origin),))


def set_obj_at(entries, i, o):
    """setObjAt: the object at an index replaced, its origin kept; an index past the end changes nothing."""
    if i < len(entries):
        return entries[:i] + (Entry(o, entries[i].origin),) + entries[i + 1:]
    return entries


def set_obj(s, i, o):
    """State.setObj."""
    return s._replace(heap=set_obj_at(s.heap, i, o))


def set_cell(s, c, v):
    """State.setCell (List.set: an index past the end changes nothing)."""
    if c < len(s.cells):
        return s._replace(cells=s.cells[:c] + (v,) + s.cells[c + 1:])
    return s


def assoc_put(pairs, k, v):
    """assocPut: the first entry under the key replaced, or one appended."""
    for i, pair in enumerate(pairs):
        if pair[0] == k:
            return pairs[:i] + ((k, v),) + pairs[i + 1:]
    return pairs + ((k, v),)


def put_global(s, x, v):
    """State.putGlobal."""
    return s._replace(globals=assoc_put(s.globals, x, v))


def mk_scope(xs, base):
    """mkScope: the names numbered from a base."""
    return tuple([(x, base + i) for i, x in enumerate(xs)])


def apply_effect(s, eff):
    """State.applyEffect."""
    match eff:
        case ('none',):
            return s
        case ('alloc', o, g):
            return alloc(s, o, g)
        case ('setDict', ns, es):
            return set_obj(s, ns, ('dict', es))
        case ('setCell', c, v):
            return set_cell(s, c, v)
        case ('putGlobal', x, v):
            return put_global(s, x, v)
        case ('newCells', init):
            return s._replace(cells=s.cells + init)
    raise ValueError('not an Effect')


def state_next(s, eff, ctl, ctx, kont):
    """State.next: the store change, then the new control, block and continuation."""
    return apply_effect(s, eff)._replace(ctl=ctl, ctx=ctx, kont=kont)


def single_q(xs):
    """single?."""
    match xs:
        case (x,):
            return x
        case _:
            return None


def triple_q(xs):
    """triple?."""
    match xs:
        case (a, b, c):
            return (a, b, c)
        case _:
            return None


def program_initial(p):
    """Program.initial: the module body to execute, the use expression waiting behind it."""
    match p:
        case ('program', body, use_expr):
            return State(('exec', body), Ctx(('module',), ()), (('modEnd', use_expr), ()), AMBIENT_HEAP, (), ())
    raise ValueError('not a Program term')


# The static reader, part 1: its scope table and its classifiers K1 to K19.

def a_target_names(ts):
    """aTargetNames."""
    names = []
    for t in ts:
        match t:
            case ('name', x):
                names.append(x)  # branch: aTargetNames.name
            case ('attribute', _, _):
                pass  # branch: aTargetNames.attribute
            case ('subscript', _, _):
                pass  # branch: aTargetNames.subscript
            case _:
                raise ValueError('not a Target term')
    return tuple(names)  # branch: aTargetNames.nil


def a_binds(st):
    """aBinds."""
    match st:
        case ('functionDef', n, _, _):
            return (n,)  # branch: aBinds.functionDef
        case ('classDef', n, _):
            return (n,)  # branch: aBinds.classDef
        case ('ret', _):
            return ()  # branch: aBinds.ret
        case ('assign', ts, _):
            return a_target_names(ts)  # branch: aBinds.assign
        case ('expr', _):
            return ()  # branch: aBinds.expr
        case ('nonlocal', _):
            return ()  # branch: aBinds.nonlocal
        case ('pass',):
            return ()  # branch: aBinds.pass
        case ('ifStmt', _, b, o):
            return a_binds_list(b) + a_binds_list(o)  # branch: aBinds.ifStmt
    raise ValueError('not a Stmt term')


def a_binds_list(ss):
    """aBindsList."""
    names = ()
    for st in ss:
        names = names + a_binds(st)  # branch: aBindsList.cons
    return names  # branch: aBindsList.nil


def a_nonlocals(st):
    """aNonlocals."""
    match st:
        case ('functionDef', _, _, _):
            return ()  # branch: aNonlocals.functionDef
        case ('classDef', _, _):
            return ()  # branch: aNonlocals.classDef
        case ('ret', _):
            return ()  # branch: aNonlocals.ret
        case ('assign', _, _):
            return ()  # branch: aNonlocals.assign
        case ('expr', _):
            return ()  # branch: aNonlocals.expr
        case ('nonlocal', xs):
            return xs  # branch: aNonlocals.nonlocal
        case ('pass',):
            return ()  # branch: aNonlocals.pass
        case ('ifStmt', _, b, o):
            return a_nonlocals_list(b) + a_nonlocals_list(o)  # branch: aNonlocals.ifStmt
    raise ValueError('not a Stmt term')


def a_nonlocals_list(ss):
    """aNonlocalsList."""
    names = ()
    for st in ss:
        names = names + a_nonlocals(st)  # branch: aNonlocalsList.cons
    return names  # branch: aNonlocalsList.nil


def a_fn_locals(params, body):
    """aFnLocals: the parameters, then every name the body makes local and does not declare nonlocal."""
    declared = a_nonlocals_list(body)
    return params + tuple([x for x in a_binds_list(body) if x not in declared])


def a_class_binds(body):
    """aClassBinds."""
    declared = a_nonlocals_list(body)
    return tuple([x for x in a_binds_list(body) if x not in declared])


def a_class_nonlocals(body):
    """aClassNonlocals."""
    return a_nonlocals_list(body)


def a_ambient_of(verifier, x):
    """aAmbientOf (K1)."""
    if x == verifier:
        return 0  # branch: aAmbientOf.verifier
    elif x == 'len':
        return 1  # branch: aAmbientOf.len
    elif x == 'id':
        return 2  # branch: aAmbientOf.id
    elif x == 'setattr':
        return 3  # branch: aAmbientOf.setattr
    elif x == 'vars':
        return 4  # branch: aAmbientOf.vars
    else:
        return None  # branch: aAmbientOf.none


def a_read_global(verifier, s, x):
    """aReadGlobal (K2)."""
    match lookup(s.globals, x):
        case int() as v:
            return ('value', v, None)  # branch: aReadGlobal.bound
        case None:
            match a_ambient_of(verifier, x):
                case int() as i:
                    return ('value', i, None)  # branch: aReadGlobal.ambient
                case None:
                    return ('unmodelled',)  # branch: aReadGlobal.unmodelled


def a_chain_cell(env, x):
    """aChainCell (K3)."""
    for sc in env:
        match lookup(sc, x):
            case int() as c:
                return c  # branch: aChainCell.found
            case None:
                pass  # branch: aChainCell.next
    return None  # branch: aChainCell.nil


def a_read_chain(verifier, s, env, x):
    """aReadChain (K4)."""
    match a_chain_cell(env, x):
        case int() as c:
            match cell_q(s, c):
                case (int() as v,):
                    return ('value', v, c)  # branch: aReadChain.bound
                case (None,):
                    return ('unbound',)  # branch: aReadChain.unbound
                case None:
                    return ('unmodelled',)  # branch: aReadChain.noCell
        case None:
            return a_read_global(verifier, s, x)  # branch: aReadChain.global


def a_read_name(verifier, s, x):
    """aReadName (K5)."""
    match s.ctx.kind:
        case ('module',):
            return a_read_global(verifier, s, x)  # branch: aReadName.module
        case ('function',):
            return a_read_chain(verifier, s, s.ctx.env, x)  # branch: aReadName.function
        case ('classBody', ns, b, _):
            match dict_of(obj_q(s, ns)):
                case None:
                    return ('unmodelled',)  # branch: aReadName.classNoDict
                case tuple() as es:
                    match lookup(es, x):
                        case int() as v:
                            return ('value', v, None)  # branch: aReadName.classSlot
                        case None:
                            match (x in b):
                                case True:
                                    return a_read_global(verifier, s, x)  # branch: aReadName.classOwnName
                                case False:
                                    return a_read_chain(verifier, s, s.ctx.env, x)  # branch: aReadName.classChain
    raise ValueError('not a ScopeKind')


def a_cell_target(s, env, x):
    """aCellTarget (K6)."""
    match a_chain_cell(env, x):
        case int() as c:
            if c < len(s.cells):
                return c  # branch: aCellTarget.cell
            else:
                return None  # branch: aCellTarget.noCell
        case None:
            return None  # branch: aCellTarget.noName


def a_is_prim_obj(o):
    """aIsPrimObj (K7)."""
    match o:
        case ('constant', _):
            return True  # branch: aIsPrimObj.constant
        case ('prim',):
            return True  # branch: aIsPrimObj.prim
        case _:
            return False  # branch: aIsPrimObj.other


def a_plain_obj(o):
    """aPlainObj (K8)."""
    match o:
        case None:
            return False  # branch: aPlainObj.none
        case ('vresult',):
            return False  # branch: aPlainObj.vresult
        case tuple():
            return True  # branch: aPlainObj.some


def a_attr_case(s, v, a):
    """aAttrCase (K9)."""
    match obj_q(s, v):
        case ('cls', _, cn):
            match dict_of(obj_q(s, cn)):
                case tuple() as ces:
                    match lookup(ces, a):
                        case int() as w:
                            return ('clsSlot', cn, w)  # branch: aAttrCase.clsSlot
                        case None:
                            return ('out',)  # branch: aAttrCase.clsMiss
                case None:
                    return ('out',)  # branch: aAttrCase.clsNoDict
        case ('inst', c, ns):
            match dict_of(obj_q(s, ns)):
                case tuple() as es:
                    match lookup(es, a):
                        case int() as w:
                            return ('instSlot', ns, w)  # branch: aAttrCase.instSlot
                        case None:
                            match obj_q(s, c):
                                case ('cls', _, cn):
                                    match dict_of(obj_q(s, cn)):
                                        case tuple() as ces:
                                            match lookup(ces, a):
                                                case int() as w:
                                                    match obj_q(s, w):
                                                        case ('func', _, _, _):
                                                            return ('method', ns, cn, w)  # branch: aAttrCase.method
                                                        case ('verifierFn',):
                                                            return ('out',)  # branch: aAttrCase.verifierOnClass
                                                        case tuple():
                                                            return ('viaClass', ns, cn, w)  # branch: aAttrCase.viaClass
                                                        case None:
                                                            return ('out',)  # branch: aAttrCase.valueMissing
                                                case None:
                                                    return ('instMiss', ns, cn)  # branch: aAttrCase.instMiss
                                        case None:
                                            return ('out',)  # branch: aAttrCase.instClassNoDict
                                case _:
                                    return ('out',)  # branch: aAttrCase.instNoClass
                case None:
                    return ('out',)  # branch: aAttrCase.instNoDict
        case _:
            return ('out',)  # branch: aAttrCase.other


def a_ns_target(s, v):
    """aNsTarget (K10)."""
    match obj_q(s, v):
        case ('inst', _, ns):
            match dict_of(obj_q(s, ns)):
                case tuple() as es:
                    return (ns, es)  # branch: aNsTarget.inst
                case None:
                    return None  # branch: aNsTarget.instNoDict
        case ('cls', _, ns):
            match dict_of(obj_q(s, ns)):
                case tuple() as es:
                    return (ns, es)  # branch: aNsTarget.cls
                case None:
                    return None  # branch: aNsTarget.clsNoDict
        case _:
            return None  # branch: aNsTarget.other


def a_sub_case(s, b, v):
    """aSubCase (K11)."""
    match dict_of(obj_q(s, b)):
        case tuple() as es:
            match str_key(obj_q(s, v)):
                case str() as key:
                    match lookup(es, key):
                        case int() as w:
                            return ('hit', key, w)  # branch: aSubCase.hit
                        case None:
                            return ('miss', key)  # branch: aSubCase.miss
                case None:
                    return ('out',)  # branch: aSubCase.keyNotStr
        case None:
            return ('out',)  # branch: aSubCase.baseNotDict


def a_sub_target(s, b, v):
    """aSubTarget (K12)."""
    match dict_of(obj_q(s, b)):
        case tuple() as es:
            match str_key(obj_q(s, v)):
                case str() as key:
                    return (key, es)  # branch: aSubTarget.target
                case None:
                    return None  # branch: aSubTarget.keyNotStr
        case None:
            return None  # branch: aSubTarget.baseNotDict


def a_add_case(l, r):
    """aAddCase (K13)."""
    match (l, r):
        case (('seq', q, a), ('seq', q1, b)):
            if q == q1:
                match q:
                    case 'list':
                        return ('seqs', q, a + b)  # branch: aAddCase.lists
                    case 'tuple':
                        return ('seqs', q, a + b)  # branch: aAddCase.tuples
                    case 'set':
                        return ('seqRaise',)  # branch: aAddCase.sets
            else:
                return ('seqRaise',)  # branch: aAddCase.mixedSeqs
        case _:
            match (a_is_prim_obj(l), a_is_prim_obj(r)):
                case (True, True):
                    return ('prims',)  # branch: aAddCase.prims
                case _:
                    return ('out',)  # branch: aAddCase.out
    raise ValueError('not a SeqKind')


def a_comparable(op, l, r):
    """aComparable (K14)."""
    match (a_is_prim_obj(l), a_is_prim_obj(r)):
        case (True, True):
            return True  # branch: aComparable.prims
        case _:
            match (op, a_is_prim_obj(l), r):
                case ('isIn', True, ('dict', _)):
                    return True  # branch: aComparable.inDict
                case ('notIn', True, ('dict', _)):
                    return True  # branch: aComparable.notInDict
                case _:
                    return False  # branch: aComparable.other


def a_elem_ok(q, o):
    """aElemOk (K15)."""
    match q:
        case 'set':
            return a_is_prim_obj(o)  # branch: aElemOk.set
        case 'list':
            return True  # branch: aElemOk.list
        case 'tuple':
            return True  # branch: aElemOk.tuple
    raise ValueError('not a SeqKind')


def a_all_prims(s, args):
    """aAllPrims (K16)."""
    return all([a_is_prim_obj(obj_q(s, a)) for a in args])


def a_setattr_target(s, o, key):
    """aSetattrTarget (K17)."""
    match a_ns_target(s, o):
        case (ns, es):
            match str_key(obj_q(s, key)):
                case str() as a:
                    match a.startswith('__'):
                        case False:
                            return (ns, es, a)  # branch: aSetattrTarget.target
                        case True:
                            return None  # branch: aSetattrTarget.twoUnderscores
                case None:
                    return None  # branch: aSetattrTarget.keyNotStr
        case None:
            return None  # branch: aSetattrTarget.noNamespace


def a_vars_target(s, args):
    """aVarsTarget (K18)."""
    match single_q(args):
        case int() as o:
            match obj_q(s, o):
                case ('inst', _, ns):
                    return ns  # branch: aVarsTarget.inst
                case _:
                    return None  # branch: aVarsTarget.notInst
        case None:
            return None  # branch: aVarsTarget.notOneArgument


def a_not_callable(o):
    """aNotCallable (K19)."""
    match o:
        case ('constant', _):
            return True  # branch: aNotCallable.constant
        case ('prim',):
            return True  # branch: aNotCallable.prim
        case ('dict', _):
            return True  # branch: aNotCallable.dict
        case ('seq', _, _):
            return True  # branch: aNotCallable.seq
        case ('inst', _, _):
            return True  # branch: aNotCallable.inst
        case _:
            return False  # branch: aNotCallable.other


def active_fns(k):
    """activeFns: the fn of every callRet frame of a continuation, innermost first."""
    fns = []
    while k:
        f, k = k
        match f:
            case ('callRet', fn, _):
                fns.append(fn)  # branch: activeFns.callRet
            case _:
                pass  # branch: activeFns.other
    return tuple(fns)  # branch: activeFns.nil


# The static reader, part 2: the successors of four controls. A list of proposals is a tuple whose members
# are a Move, or None for "give up".

def asucc_eval(verifier, s, e):
    """asuccEval."""
    match e:
        case ('name', x):
            match a_read_name(verifier, s, x):
                case ('value', v, _):
                    return (Move(('none',), ('ret', v), s.ctx, s.kont),)  # row: E-NAME-CELL, E-NAME-GLOBAL
                case ('unbound',):
                    return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: E-NAME-UNBOUND
                case ('unmodelled',):
                    return (None,)  # gives up: E-NAME-OUT
        case ('constant', c):
            return (Move(('alloc', ('constant', c), ('other', ('constant',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: E-CONST
        case ('attribute', e1, a):
            return (Move(('none',), ('eval', e1), s.ctx, (('attrK', a), s.kont)),)  # row: E-ATTR
        case ('subscript', e1, e2):
            return (Move(('none',), ('eval', e1), s.ctx, (('subK1', e2), s.kont)),)  # row: E-SUB
        case ('lambda', args, b):
            fun = ('func', arguments_names(args), (('ret', b),), s.ctx.env)
            return (Move(('alloc', fun, ('other', ('function',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: E-LAMBDA
        case ('call', f, args):
            return (Move(('none',), ('eval', f), s.ctx, (('callFnK', args), s.kont)),)  # row: E-CALL
        case ('binOp', l, op, r):
            match op:
                case 'add':
                    return (Move(('none',), ('eval', l), s.ctx, (('binK1', r), s.kont)),)  # row: E-BINOP
        case ('compare', l, ops, cs):
            return (Move(('none',), ('eval', l), s.ctx, (('cmpK1', ops, cs), s.kont)),)  # row: E-CMP
        case ('list', elts):
            match elts:
                case ():
                    return (Move(('alloc', ('seq', 'list', ()), ('other', ('display',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: E-LIST0
                case (e1, *_):
                    return (Move(('none',), ('eval', e1), s.ctx, (('seqK', 'list', (), elts[1:]), s.kont)),)  # row: E-LIST
        case ('tuple', elts):
            match elts:
                case ():
                    return (Move(('alloc', ('seq', 'tuple', ()), ('other', ('display',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: E-TUPLE0
                case (e1, *_):
                    return (Move(('none',), ('eval', e1), s.ctx, (('seqK', 'tuple', (), elts[1:]), s.kont)),)  # row: E-TUPLE
        case ('set', elts):
            match elts:
                case ():
                    return (Move(('alloc', ('seq', 'set', ()), ('other', ('display',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: E-SET0
                case (e1, *_):
                    return (Move(('none',), ('eval', e1), s.ctx, (('seqK', 'set', (), elts[1:]), s.kont)),)  # row: E-SET
        case ('dict', keys, vals):
            match keys:
                case ():
                    match vals:
                        case ():
                            return (Move(('alloc', ('dict', ()), ('other', ('display',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: E-DICT0
                        case (_, *_):
                            return ()  # no row
                case (k1, *_):
                    match vals:
                        case ():
                            return ()  # no row
                        case (v1, *_):
                            return (Move(('none',), ('eval', k1), s.ctx, (('dictKeyK', (), v1, keys[1:], vals[1:]), s.kont)),)  # row: E-DICT
        case ('unaryOp', op, e1):
            return (Move(('none',), ('eval', e1), s.ctx, (('unaryK', op), s.kont)),)  # row: E-UNARY
        case ('boolOp', op, operands):
            match operands:
                case ():
                    return ()  # no row
                case (e1, *_):
                    return (Move(('none',), ('eval', e1), s.ctx, (('boolK', op, operands[1:]), s.kont)),)  # row: E-BOOL
        case ('ifExp', t, b, o):
            return (Move(('none',), ('eval', t), s.ctx, (('ifExpK', b, o), s.kont)),)  # row: E-IFEXP
    raise ValueError('not an Expr term')


def asucc_exec(s, ss):
    """asuccExec."""
    match ss:
        case ():
            match s.kont:
                case ():
                    return ()  # no row
                case (f, k):
                    match f:
                        case ('callRet', _, saved):
                            return (Move(('none',), ('eval', ('constant', ('none',))), saved, k),)  # row: X-END-CALL
                        case ('classEnd', n, ns, saved, rest):
                            made = ('cls', n, ns)
                            return (Move(('alloc', made, ('other', ('classObj',))), ('assign', next_id(s), (('name', n),), rest), saved, k),)  # row: X-END-CLASS
                        case ('modEnd', e):
                            return (Move(('none',), ('eval', e), s.ctx, (('useK',), k)),)  # row: X-END-MODULE
                        case _:
                            return ()  # no row
        case (st, *_):
            rest = ss[1:]
            match st:
                case ('functionDef', n, args, body):
                    fun = ('func', arguments_names(args), body, s.ctx.env)
                    return (Move(('alloc', fun, ('other', ('function',))), ('assign', next_id(s), (('name', n),), rest), s.ctx, s.kont),)  # row: X-DEF
                case ('classDef', n, body):
                    block = Ctx(('classBody', next_id(s), a_class_binds(body), a_class_nonlocals(body)), s.ctx.env)
                    return (Move(('alloc', ('dict', ()), ('other', ('classNs',))), ('exec', body), block, (('classEnd', n, next_id(s), s.ctx, rest), s.kont)),)  # row: X-CLASS
                case ('ret', value):
                    match value:
                        case tuple() as e:
                            return (Move(('none',), ('eval', e), s.ctx, (('retK',), s.kont)),)  # row: X-RET
                        case None:
                            return (Move(('none',), ('eval', ('constant', ('none',))), s.ctx, (('retK',), s.kont)),)  # row: X-RET-NONE
                case ('assign', ts, e):
                    return (Move(('none',), ('eval', e), s.ctx, (('assignK', ts, rest), s.kont)),)  # row: X-ASSIGN
                case ('expr', e):
                    return (Move(('none',), ('eval', e), s.ctx, (('discardK', rest), s.kont)),)  # row: X-EXPR
                case ('nonlocal', _):
                    return (Move(('none',), ('exec', rest), s.ctx, s.kont),)  # row: X-NONLOCAL
                case ('pass',):
                    return (Move(('none',), ('exec', rest), s.ctx, s.kont),)  # row: X-PASS
                case ('ifStmt', t, b, o):
                    return (Move(('none',), ('eval', t), s.ctx, (('ifK', b, o, rest), s.kont)),)  # row: X-IF
    raise ValueError('not a Stmt term')


def asucc_assign(s, v, ts, rest):
    """asuccAssign."""
    match ts:
        case ():
            return (Move(('none',), ('exec', rest), s.ctx, s.kont),)  # row: A-DONE
        case (t, *_):
            ts1 = ts[1:]
            match t:
                case ('name', x):
                    match s.ctx.kind:
                        case ('module',):
                            return (Move(('putGlobal', x, v), ('assign', v, ts1, rest), s.ctx, s.kont),)  # row: A-NAME-MODULE
                        case ('function',):
                            match a_cell_target(s, s.ctx.env, x):
                                case int() as c:
                                    return (Move(('setCell', c, v), ('assign', v, ts1, rest), s.ctx, s.kont),)  # row: A-NAME-FN
                                case None:
                                    return (None,)  # gives up: A-NAME-FN-OUT
                        case ('classBody', ns, _, nl):
                            match (x in nl):
                                case False:
                                    match dict_of(obj_q(s, ns)):
                                        case tuple() as es:
                                            return (Move(('setDict', ns, assoc_put(es, x, v)), ('assign', v, ts1, rest), s.ctx, s.kont),)  # row: A-NAME-CLASS
                                        case None:
                                            return ()  # no row
                                case True:
                                    match a_cell_target(s, s.ctx.env, x):
                                        case int() as c:
                                            return (Move(('setCell', c, v), ('assign', v, ts1, rest), s.ctx, s.kont),)  # row: A-NAME-CLASS-NL
                                        case None:
                                            return (None,)  # gives up: A-NAME-CLASS-NL-OUT
                case ('attribute', e, a):
                    return (Move(('none',), ('eval', e), s.ctx, (('storeAttrK', a, v, ts1, rest), s.kont)),)  # row: A-ATTR
                case ('subscript', e1, e2):
                    return (Move(('none',), ('eval', e1), s.ctx, (('storeSubK1', e2, v, ts1, rest), s.kont)),)  # row: A-SUB
    raise ValueError('not a Target term or not a ScopeKind')


def asucc_returning(s, v):
    """asuccReturning."""
    match s.kont:
        case ():
            return ()  # no row
        case (f, k):
            match f:
                case ('callRet', _, saved):
                    return (Move(('none',), ('ret', v), saved, k),)  # row: M-RETURN
                case _:
                    return ()  # no row


# The static reader, part 3: the successors of a returned value, by the group of the top frame.

def asucc_ret_a(s, v, f, k):
    """asuccRetA: attribute load, subscript load, call assembly, Add, comparison chains."""
    match f:
        case ('attrK', a):
            match a_attr_case(s, v, a):
                case ('instSlot', _, w):
                    return (Move(('none',), ('ret', w), s.ctx, k),)  # row: R-ATTR-INST
                case ('viaClass', _, _, w):
                    return (Move(('none',), ('ret', w), s.ctx, k),)  # row: R-ATTR-INST-CLS
                case ('method', _, _, w):
                    return (Move(('none',), ('bindMethod', v, w), s.ctx, k),)  # row: R-ATTR-INST-METH
                case ('instMiss', _, _):
                    return (Move(('none',), ('raised',), s.ctx, k),)  # raised: R-ATTR-INST-MISS
                case ('clsSlot', _, w):
                    return (Move(('none',), ('ret', w), s.ctx, k),)  # row: R-ATTR-CLS
                case ('out',):
                    return (None,)  # gives up: R-ATTR-OUT
        case ('subK1', e2):
            return (Move(('none',), ('eval', e2), s.ctx, (('subK2', v), k)),)  # row: R-SUB1
        case ('subK2', b):
            match a_sub_case(s, b, v):
                case ('hit', _, w):
                    return (Move(('none',), ('ret', w), s.ctx, k),)  # row: R-SUB
                case ('miss', _):
                    return (Move(('none',), ('raised',), s.ctx, k),)  # raised: R-SUB-MISS
                case ('out',):
                    return (None,)  # gives up: R-SUB-OUT
        case ('callFnK', args):
            match args:
                case ():
                    return (Move(('none',), ('call', v, (), False), s.ctx, k),)  # row: R-CALLFN0
                case (e, *_):
                    return (Move(('none',), ('eval', e), s.ctx, (('callArgsK', v, (), args[1:], key_lit_of(args)), k)),)  # row: R-CALLFN
        case ('callArgsK', fn, done, rest, kl):
            match rest:
                case ():
                    return (Move(('none',), ('call', fn, done + (v,), kl), s.ctx, k),)  # row: R-CALLARG-LAST
                case (e, *_):
                    return (Move(('none',), ('eval', e), s.ctx, (('callArgsK', fn, done + (v,), rest[1:], kl), k)),)  # row: R-CALLARG
        case ('binK1', r):
            return (Move(('none',), ('eval', r), s.ctx, (('binK2', v), k)),)  # row: R-BIN1
        case ('binK2', l):
            match a_add_case(obj_q(s, l), obj_q(s, v)):
                case ('seqs', q, items):
                    return (Move(('alloc', ('seq', q, items), ('other', ('display',))), ('ret', next_id(s)), s.ctx, k),)  # row: R-ADD-SEQ
                case ('seqRaise',):
                    return (Move(('none',), ('raised',), s.ctx, k),)  # raised: R-ADD-SEQ-RAISE
                case ('prims',):
                    return (
                        Move(('alloc', ('prim',), ('other', ('arith',))), ('ret', next_id(s)), s.ctx, k),  # row: R-ADD-PRIM
                        Move(('none',), ('raised',), s.ctx, k),  # raised: R-ADD-PRIM-RAISE
                    )
                case ('out',):
                    return (None,)  # gives up: R-ADD-OUT
        case ('cmpK1', ops, rest):
            match ops:
                case ():
                    return ()  # no row
                case (op, *_):
                    match rest:
                        case ():
                            return ()  # no row
                        case (e, *_):
                            return (Move(('none',), ('eval', e), s.ctx, (('cmpK2', v, op, ops[1:], rest[1:]), k)),)  # row: R-CMP1
        case ('cmpK2', l, op, ops, rest):
            match a_comparable(op, obj_q(s, l), obj_q(s, v)):
                case False:
                    return (None,)  # gives up: R-CMP-OUT
                case True:
                    match ops:
                        case ():
                            return (
                                Move(('alloc', ('prim',), ('other', ('compare',))), ('ret', next_id(s)), s.ctx, k),  # row: R-CMP-LAST
                                Move(('none',), ('raised',), s.ctx, k),  # raised: R-CMP-RAISE
                            )
                        case (o2, *_):
                            match rest:
                                case ():
                                    return (Move(('none',), ('raised',), s.ctx, k),)  # raised: R-CMP-RAISE
                                case (e, *_):
                                    return (
                                        Move(('alloc', ('prim',), ('other', ('compare',))), ('ret', next_id(s)), s.ctx, k),  # row: R-CMP-STOP
                                        Move(('none',), ('eval', e), s.ctx, (('cmpK2', v, o2, ops[1:], rest[1:]), k)),  # row: R-CMP-GO
                                        Move(('none',), ('raised',), s.ctx, k),  # raised: R-CMP-RAISE
                                    )
        case ('seqK', _, _, _):
            return ()  # no row
        case ('dictKeyK', _, _, _, _):
            return ()  # no row
        case ('dictValK', _, _, _, _):
            return ()  # no row
        case ('unaryK', _):
            return ()  # no row
        case ('boolK', _, _):
            return ()  # no row
        case ('ifExpK', _, _):
            return ()  # no row
        case ('discardK', _):
            return ()  # no row
        case ('assignK', _, _):
            return ()  # no row
        case ('storeAttrK', _, _, _, _):
            return ()  # no row
        case ('storeSubK1', _, _, _, _):
            return ()  # no row
        case ('storeSubK2', _, _, _, _, _):
            return ()  # no row
        case ('ifK', _, _, _):
            return ()  # no row
        case ('retK',):
            return ()  # no row
        case ('callRet', _, _):
            return ()  # no row
        case ('classEnd', _, _, _, _):
            return ()  # no row
        case ('modEnd', _):
            return ()  # no row
        case ('useK',):
            return ()  # no row
    raise ValueError('not a Frame')


def asucc_ret_b(s, v, f, k):
    """asuccRetB: displays, the two unary operators, the two boolean operators, the conditional expression."""
    match f:
        case ('attrK', _):
            return ()  # no row
        case ('subK1', _):
            return ()  # no row
        case ('subK2', _):
            return ()  # no row
        case ('callFnK', _):
            return ()  # no row
        case ('callArgsK', _, _, _, _):
            return ()  # no row
        case ('binK1', _):
            return ()  # no row
        case ('binK2', _):
            return ()  # no row
        case ('cmpK1', _, _):
            return ()  # no row
        case ('cmpK2', _, _, _, _):
            return ()  # no row
        case ('seqK', q, done, rest):
            match a_elem_ok(q, obj_q(s, v)):
                case False:
                    return (None,)  # gives up: R-SEQ-OUT
                case True:
                    match rest:
                        case ():
                            return (Move(('alloc', ('seq', q, done + (v,)), ('other', ('display',))), ('ret', next_id(s)), s.ctx, k),)  # row: R-SEQ-LAST
                        case (e, *_):
                            return (Move(('none',), ('eval', e), s.ctx, (('seqK', q, done + (v,), rest[1:]), k)),)  # row: R-SEQ
        case ('dictKeyK', acc, ve, ks, vs):
            match str_key(obj_q(s, v)):
                case str() as key:
                    return (Move(('none',), ('eval', ve), s.ctx, (('dictValK', acc, key, ks, vs), k)),)  # row: R-DICT-KEY
                case None:
                    return (None,)  # gives up: R-DICT-KEY-OUT
        case ('dictValK', acc, key, ks, vs):
            match ks:
                case ():
                    match vs:
                        case ():
                            return (Move(('alloc', ('dict', assoc_put(acc, key, v)), ('other', ('display',))), ('ret', next_id(s)), s.ctx, k),)  # row: R-DICT-VAL-LAST
                        case (_, *_):
                            return ()  # no row
                case (k2, *_):
                    match vs:
                        case ():
                            return ()  # no row
                        case (v2, *_):
                            return (Move(('none',), ('eval', k2), s.ctx, (('dictKeyK', assoc_put(acc, key, v), v2, ks[1:], vs[1:]), k)),)  # row: R-DICT-VAL
        case ('unaryK', op):
            match op:
                case 'not':
                    match a_plain_obj(obj_q(s, v)):
                        case True:
                            return (Move(('alloc', ('prim',), ('other', ('unary',))), ('ret', next_id(s)), s.ctx, k),)  # row: R-NOT
                        case False:
                            return (None,)  # gives up: R-NOT-OUT
                case 'usub':
                    match a_is_prim_obj(obj_q(s, v)):
                        case True:
                            return (
                                Move(('alloc', ('prim',), ('other', ('unary',))), ('ret', next_id(s)), s.ctx, k),  # row: R-USUB
                                Move(('none',), ('raised',), s.ctx, k),  # raised: R-USUB-RAISE
                            )
                        case False:
                            return (None,)  # gives up: R-USUB-OUT
        case ('boolK', op, rest):
            match rest:
                case ():
                    return (Move(('none',), ('ret', v), s.ctx, k),)  # row: R-BOOL-LAST
                case (e, *_):
                    match a_plain_obj(obj_q(s, v)):
                        case True:
                            return (
                                Move(('none',), ('ret', v), s.ctx, k),  # row: R-BOOL-STOP
                                Move(('none',), ('eval', e), s.ctx, (('boolK', op, rest[1:]), k)),  # row: R-BOOL-GO
                            )
                        case False:
                            return (None,)  # gives up: R-BOOL-OUT
        case ('ifExpK', b, o):
            match a_plain_obj(obj_q(s, v)):
                case True:
                    return (
                        Move(('none',), ('eval', b), s.ctx, k),  # row: R-IFEXP-THEN
                        Move(('none',), ('eval', o), s.ctx, k),  # row: R-IFEXP-ELSE
                    )
                case False:
                    return (None,)  # gives up: R-IFEXP-OUT
        case ('discardK', _):
            return ()  # no row
        case ('assignK', _, _):
            return ()  # no row
        case ('storeAttrK', _, _, _, _):
            return ()  # no row
        case ('storeSubK1', _, _, _, _):
            return ()  # no row
        case ('storeSubK2', _, _, _, _, _):
            return ()  # no row
        case ('ifK', _, _, _):
            return ()  # no row
        case ('retK',):
            return ()  # no row
        case ('callRet', _, _):
            return ()  # no row
        case ('classEnd', _, _, _, _):
            return ()  # no row
        case ('modEnd', _):
            return ()  # no row
        case ('useK',):
            return ()  # no row
    raise ValueError('not a Frame or not a UnaryOperator')


def asucc_ret_s(s, v, f, k):
    """asuccRetS: the statement frames."""
    match f:
        case ('attrK', _):
            return ()  # no row
        case ('subK1', _):
            return ()  # no row
        case ('subK2', _):
            return ()  # no row
        case ('callFnK', _):
            return ()  # no row
        case ('callArgsK', _, _, _, _):
            return ()  # no row
        case ('binK1', _):
            return ()  # no row
        case ('binK2', _):
            return ()  # no row
        case ('cmpK1', _, _):
            return ()  # no row
        case ('cmpK2', _, _, _, _):
            return ()  # no row
        case ('seqK', _, _, _):
            return ()  # no row
        case ('dictKeyK', _, _, _, _):
            return ()  # no row
        case ('dictValK', _, _, _, _):
            return ()  # no row
        case ('unaryK', _):
            return ()  # no row
        case ('boolK', _, _):
            return ()  # no row
        case ('ifExpK', _, _):
            return ()  # no row
        case ('discardK', rest):
            return (Move(('none',), ('exec', rest), s.ctx, k),)  # row: R-DISCARD
        case ('assignK', ts, rest):
            return (Move(('none',), ('assign', v, ts, rest), s.ctx, k),)  # row: R-ASSIGN
        case ('storeAttrK', a, w, ts, rest):
            match a_ns_target(s, v):
                case (ns, es):
                    return (Move(('setDict', ns, assoc_put(es, a, w)), ('assign', w, ts, rest), s.ctx, k),)  # row: R-STOREATTR
                case None:
                    return (None,)  # gives up: R-STOREATTR-OUT
        case ('storeSubK1', e2, w, ts, rest):
            return (Move(('none',), ('eval', e2), s.ctx, (('storeSubK2', v, is_str_const(e2), w, ts, rest), k)),)  # row: R-STORESUB1
        case ('storeSubK2', b, kl, w, ts, rest):
            match kl:
                case False:
                    return (None,)  # gives up: a computed-key store, before any classifier (R-STORESUB-COMPUTED, R-STORESUB-OUT)
                case True:
                    match a_sub_target(s, b, v):
                        case (key, es):
                            return (Move(('setDict', b, assoc_put(es, key, w)), ('assign', w, ts, rest), s.ctx, k),)  # row: R-STORESUB-LIT
                        case None:
                            return (None,)  # gives up: R-STORESUB-OUT
        case ('ifK', body, orelse, rest):
            match a_plain_obj(obj_q(s, v)):
                case True:
                    return (
                        Move(('none',), ('exec', body + rest), s.ctx, k),  # row: R-IF-THEN
                        Move(('none',), ('exec', orelse + rest), s.ctx, k),  # row: R-IF-ELSE
                    )
                case False:
                    return (None,)  # gives up: R-IF-OUT
        case ('retK',):
            return (Move(('none',), ('returning', v), s.ctx, k),)  # row: R-RETK
        case ('callRet', _, _):
            return ()  # no row
        case ('classEnd', _, _, _, _):
            return ()  # no row
        case ('modEnd', _):
            return ()  # no row
        case ('useK',):
            return (Move(('none',), ('used', v), s.ctx, k),)  # row: R-USE
    raise ValueError('not a Frame')


def asucc_ret(s, v):
    """asuccRet: the top frame picks the group function."""
    match s.kont:
        case ():
            return ()  # no row
        case (f, k):
            match f:
                case ('attrK', _):
                    return asucc_ret_a(s, v, f, k)
                case ('subK1', _):
                    return asucc_ret_a(s, v, f, k)
                case ('subK2', _):
                    return asucc_ret_a(s, v, f, k)
                case ('callFnK', _):
                    return asucc_ret_a(s, v, f, k)
                case ('callArgsK', _, _, _, _):
                    return asucc_ret_a(s, v, f, k)
                case ('binK1', _):
                    return asucc_ret_a(s, v, f, k)
                case ('binK2', _):
                    return asucc_ret_a(s, v, f, k)
                case ('cmpK1', _, _):
                    return asucc_ret_a(s, v, f, k)
                case ('cmpK2', _, _, _, _):
                    return asucc_ret_a(s, v, f, k)
                case ('seqK', _, _, _):
                    return asucc_ret_b(s, v, f, k)
                case ('dictKeyK', _, _, _, _):
                    return asucc_ret_b(s, v, f, k)
                case ('dictValK', _, _, _, _):
                    return asucc_ret_b(s, v, f, k)
                case ('unaryK', _):
                    return asucc_ret_b(s, v, f, k)
                case ('boolK', _, _):
                    return asucc_ret_b(s, v, f, k)
                case ('ifExpK', _, _):
                    return asucc_ret_b(s, v, f, k)
                case ('discardK', _):
                    return asucc_ret_s(s, v, f, k)
                case ('assignK', _, _):
                    return asucc_ret_s(s, v, f, k)
                case ('storeAttrK', _, _, _, _):
                    return asucc_ret_s(s, v, f, k)
                case ('storeSubK1', _, _, _, _):
                    return asucc_ret_s(s, v, f, k)
                case ('storeSubK2', _, _, _, _, _):
                    return asucc_ret_s(s, v, f, k)
                case ('ifK', _, _, _):
                    return asucc_ret_s(s, v, f, k)
                case ('retK',):
                    return asucc_ret_s(s, v, f, k)
                case ('callRet', _, _):
                    return ()  # no row
                case ('classEnd', _, _, _, _):
                    return ()  # no row
                case ('modEnd', _):
                    return ()  # no row
                case ('useK',):
                    return asucc_ret_s(s, v, f, k)
    raise ValueError('not a Frame')


# The static reader, part 4: calls, the dispatcher, the exploration and the answer.

def asucc_call(s, fn, args, kl):
    """asuccCall: by the shape of the callee object."""
    match obj_q(s, fn):
        case ('verifierFn',):
            match a_all_prims(s, args):
                case True:
                    return (
                        Move(('alloc', ('vresult',), ('verifier',)), ('ret', next_id(s)), s.ctx, s.kont),  # row: C-VERIFY
                        Move(('none',), ('raised',), s.ctx, s.kont),  # raised: C-VERIFY-RAISE
                    )
                case False:
                    return (None,)  # gives up: C-VERIFY-OUT
        case ('builtin', 'len'):
            match single_q(args):
                case None:
                    return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: C-LEN-ARITY
                case int() as x:
                    match a_plain_obj(obj_q(s, x)):
                        case True:
                            return (
                                Move(('alloc', ('prim',), ('other', ('builtin', 'len'))), ('ret', next_id(s)), s.ctx, s.kont),  # row: C-LEN
                                Move(('none',), ('raised',), s.ctx, s.kont),  # raised: C-LEN-RAISE
                            )
                        case False:
                            return (None,)  # gives up: C-LEN-OUT
        case ('builtin', 'id'):
            match single_q(args):
                case None:
                    return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: C-ID-ARITY
                case int():
                    return (Move(('alloc', ('prim',), ('other', ('builtin', 'id'))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: C-ID
        case ('builtin', 'setattr'):
            match kl:
                case False:
                    return (None,)  # gives up: a setattr whose key is no literal, before the count or the target (C-SETATTR-COMPUTED)
                case True:
                    match triple_q(args):
                        case None:
                            return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: C-SETATTR-ARITY
                        case (o, key, w):
                            match a_setattr_target(s, o, key):
                                case (ns, es, a):
                                    return (Move(('setDict', ns, assoc_put(es, a, w)), ('eval', ('constant', ('none',))), s.ctx, s.kont),)  # row: C-SETATTR-LIT
                                case None:
                                    return (None,)  # gives up: C-SETATTR-OUT
        case ('builtin', 'vars'):
            match a_vars_target(s, args):
                case int() as ns:
                    return (Move(('none',), ('ret', ns), s.ctx, s.kont),)  # row: C-VARS
                case None:
                    return (None,)  # gives up: C-VARS-OUT
        case ('func', ps, body, env):
            match (fn in active_fns(s.kont)):
                case True:
                    return (None,)  # gives up: the function has an activation on the continuation (recursion)
                case False:
                    match (len(ps) == len(args)):
                        case True:
                            names = a_fn_locals(ps, body)
                            cells = tuple([lookup(tuple(zip(ps, args)), x) for x in names])
                            block = Ctx(('function',), (mk_scope(names, len(s.cells)),) + env)
                            return (Move(('newCells', cells), ('exec', body), block, (('callRet', fn, s.ctx), s.kont)),)  # row: C-FUNC
                        case False:
                            return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: C-FUNC-ARITY
        case ('cls', _, _):
            match args:
                case ():
                    return (Move(('alloc', ('dict', ()), ('other', ('instNs',))), ('mkInst', fn, next_id(s)), s.ctx, s.kont),)  # row: C-CLASS
                case (_, *_):
                    return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: C-CLASS-ARGS
        case ('bound', r, f):
            return (Move(('none',), ('call', f, (r,) + args, False), s.ctx, s.kont),)  # row: C-BOUND
        case ('vresult',):
            return (None,)  # gives up: C-VRESULT-OUT
        case o:
            match a_not_callable(o):
                case True:
                    return (Move(('none',), ('raised',), s.ctx, s.kont),)  # raised: C-NOTCALLABLE
                case False:
                    return ()  # no row


def join(a, b):
    """Summary.join: noUse is the unit, two equal words keep the word, every other pairing is unknown."""
    match a:
        case 'noUse':
            return b
        case 'credit':
            match b:
                case 'noUse':
                    return 'credit'
                case 'credit':
                    return 'credit'
                case 'noCredit':
                    return 'unknown'
                case 'unknown':
                    return 'unknown'
        case 'noCredit':
            match b:
                case 'noUse':
                    return 'noCredit'
                case 'credit':
                    return 'unknown'
                case 'noCredit':
                    return 'noCredit'
                case 'unknown':
                    return 'unknown'
        case 'unknown':
            return 'unknown'
    raise ValueError('not a Summary')


def join_all(xs):
    """joinAll: xs.foldr join noUse."""
    total = 'noUse'
    for x in reversed(xs):
        total = join(x, total)
    return total


def leaf(s):
    """leaf: at a use, credit exactly when the allocation origin of the used identity is a verifier call."""
    match s.ctl:
        case ('used', v):
            if origin_q(s, v) == ('verifier',):
                return 'credit'
            else:
                return 'noCredit'
        case _:
            return 'noUse'


def to_reading(r):
    """toReading: only credit holds."""
    match r:
        case 'credit':
            return 'holds'
        case 'noCredit':
            return 'notEstablished'
        case 'unknown':
            return 'notEstablished'
    raise ValueError('not a Reading3')


def or_give_up(xs):
    """orGiveUp: a state the table has no row for makes the reader give up."""
    match xs:
        case ():
            return (None,)
        case (_, *_):
            return xs
    raise ValueError('not a list of proposals')


def asucc_r(verifier, s):
    """asuccR: the reader's proposals at a machine state, by its control."""
    match s.ctl:
        case ('eval', e):
            return or_give_up(asucc_eval(verifier, s, e))
        case ('ret', v):
            return or_give_up(asucc_ret(s, v))
        case ('exec', ss):
            return or_give_up(asucc_exec(s, ss))
        case ('assign', v, ts, rest):
            return or_give_up(asucc_assign(s, v, ts, rest))
        case ('call', fn, args, kl):
            return or_give_up(asucc_call(s, fn, args, kl))
        case ('bindMethod', r, f):
            return (Move(('alloc', ('bound', r, f), ('other', ('boundMethod',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: M-BIND
        case ('mkInst', c, ns):
            return (Move(('alloc', ('inst', c, ns), ('other', ('instance',))), ('ret', next_id(s)), s.ctx, s.kont),)  # row: M-INST
        case ('returning', v):
            return or_give_up(asucc_returning(s, v))
        case ('used', _):
            return ()
        case ('raised',):
            return ()
        case ('outside',):
            return (None,)
    raise ValueError('not a Ctl')


def asucc(verifier, a):
    """asucc: the successors of an abstract state; giving up is absorbing."""
    match a:
        case ('gaveUp',):
            return (('gaveUp',),)
        case ('run', s):
            successors = []
            for m in asucc_r(verifier, s):
                match m:
                    case None:
                        successors.append(('gaveUp',))
                    case Move():
                        successors.append(('run', state_next(s, m.eff, m.ctl, m.ctx, m.kont)))
            return tuple(successors)
    raise ValueError('not an AState')


def explore(verifier, fuel, a, nodes):
    """explore, with a node budget beside the fuel. The Lean function calls itself on every successor; here the
    calls in progress are kept on a list, so a path may be as long as the fuel. Each call computes what the Lean
    one does: unknown with no fuel left or at a state where the reader gave up, else the join of what the state
    says by itself with joinAll of what the calls on its successors returned, in their order. One call more than
    `nodes` over the whole exploration reads unknown."""
    calls = 0
    waiting = []   # per call in progress: [leaf of its state, successors not explored yet (last first), summaries so far, their fuel]
    start = (fuel, a)
    while True:
        n, a = start
        calls += 1
        if calls > nodes:
            return 'unknown'
        if n == 0:
            summary = 'unknown'
        elif a[0] == 'gaveUp':
            summary = 'unknown'
        else:
            successors = list(asucc(verifier, a))
            successors.reverse()
            waiting.append([leaf(a[1]), successors, [], n - 1])
            summary = None
        while True:
            if not waiting:
                return summary
            top = waiting[-1]
            if summary is not None:
                top[2].append(summary)
            if top[1]:
                start = (top[3], top[1].pop())
                break
            waiting.pop()
            summary = join(top[0], join_all(top[2]))


def resolve(verifier, fuel, p, nodes):
    """resolve: explore from the initial state; credit and noCredit stand, every other summary is unknown."""
    match explore(verifier, fuel, ('run', program_initial(p)), nodes):
        case 'credit':
            return 'credit'
        case 'noCredit':
            return 'noCredit'
        case _:
            return 'unknown'


def resolve_program(program, verifier):
    """The reading of a program of to_program under the designated verifier: the reader's answer with FUEL
    and EXPLORE_NODES, in the words of the tool."""
    match resolve(verifier, FUEL, program, EXPLORE_NODES):
        case 'credit':
            return 'credit'
        case 'noCredit':
            return 'no_credit'
        case 'unknown':
            return 'unknown'


def native(raw):
    """Observation: the fixed prelude, then the source bytes, run as one module in a subprocess. The scratch
    module lives under the temporary directory, which must lie outside the tree that holds this tool."""
    base = Path(tempfile.gettempdir()).resolve()
    holder = Path(__file__).resolve().parent.parent
    if any(part.samefile(holder) for part in (base, *base.parents)):   # by file identity, not by spelling
        raise SetupError('the temporary directory lies inside the tree that holds this tool')
    with tempfile.TemporaryDirectory(prefix='h7-native-') as scratch:
        path = Path(scratch) / 'plant.py'
        path.write_bytes(PRELUDE.encode('utf-8') + raw)
        try:
            result = subprocess.run([sys.executable, '-I', '-B', str(path)], cwd=scratch,
                                    stdin=subprocess.DEVNULL, capture_output=True, timeout=NATIVE_SECONDS)
        except subprocess.TimeoutExpired:
            raise SetupError('native subprocess timed out') from None
    printed = result.stdout.decode('utf-8', 'replace').splitlines()
    if result.returncode != 0 or printed not in (['credit'], ['no_credit']):
        trail = result.stderr.decode('utf-8', 'replace').split()
        raise SetupError('native subprocess failed: ' + (' '.join(trail[-12:]) or 'it printed no single word'))
    return printed[0]


def read(raw, pin, verifier, mode):
    """One source under one mode (final, baseline or native): the pair (reading word, detail)."""
    if mode not in ('final', 'baseline', 'native'):
        raise SetupError('the mode is final, baseline or native')
    if not isinstance(raw, bytes):
        raise SetupError('the source must be bytes')
    try:
        tree, reason = frontend(raw, pin)
    except Refused as error:
        return 'refused', str(error)
    if tree is None:
        return 'unknown', reason
    expression = use_argument(tree, verifier)
    reason = over_budget(tree)
    if reason:
        return 'unknown', reason
    if mode == 'native':
        native_hygiene(tree, verifier)
        return native(raw), ''
    try:
        if mode == 'baseline':
            return baseline(tree, verifier, expression), ''
        word = resolve_program(to_program(tree), verifier)
    except (OverBudget, RecursionError):
        return 'unknown', 'budget: the rules ran past their step or recursion bound'
    return word, NO_READING if word == 'unknown' else ''


def file_bytes(path):
    """The bytes of a file; an OSError passes to main, which reports it as a setup error."""
    try:
        return path.read_bytes()
    except ValueError as error:   # a path the system cannot name
        raise SetupError('cannot read the file: ' + str(error)) from None


def load_json(path):
    """A JSON file read as UTF-8, with a key written twice in one object refused."""
    def pairs(items):
        keys = [k for k, _ in items]
        if len(set(keys)) != len(keys):
            raise SetupError(path.name + ': a key is written twice in one object')
        return dict(items)

    try:
        return json.loads(file_bytes(path).decode('utf-8'), object_pairs_hook=pairs)
    except SetupError:
        raise
    except (ValueError, RecursionError) as error:
        raise SetupError(path.name + ': not UTF-8 JSON: ' + str(error)) from None


def load_rows(plants_path, expected_path):
    """Both files, validated whole before any row is read: (rows, expected reading by id)."""
    plants, expected = load_json(plants_path), load_json(expected_path)
    if not (isinstance(plants, dict) and set(plants) == {'schema', 'rows'} and plants['schema'] == PLANTS_SCHEMA
            and isinstance(plants['rows'], list)):
        raise SetupError('the plants file must be {schema: ' + PLANTS_SCHEMA + ', rows: a list}')
    if not (isinstance(expected, dict) and set(expected) == {'schema', 'readings'}
            and expected['schema'] == EXPECTED_SCHEMA and isinstance(expected['readings'], dict)):
        raise SetupError('the expected file must be {schema: ' + EXPECTED_SCHEMA + ', readings: an object}')
    rows, readings = plants['rows'], expected['readings']
    for index, row in enumerate(rows):
        if not (isinstance(row, dict) and set(row) == set(ROW_KEYS) and all(isinstance(row[k], str) for k in ROW_KEYS)):
            raise SetupError('plant row %d must have exactly the five string fields %s' % (index, ' '.join(ROW_KEYS)))
        try:
            row['source'].encode('utf-8')
        except UnicodeEncodeError:
            raise SetupError('plant row %d: the source does not encode as UTF-8' % index) from None
    ids = [row['id'] for row in rows]
    if len(set(ids)) != len(ids) or set(readings) != set(ids):
        raise SetupError('duplicate plant id or expected inventory mismatch')
    if any(word not in WORDS for word in readings.values()):
        raise SetupError('an expected reading must be one of ' + ' '.join(WORDS))
    for group, words in INVENTORY:
        for name in group:
            if name not in readings:
                raise SetupError('inventory: the row ' + name + ' is missing')
            if readings[name] not in words:
                raise SetupError('inventory: the row ' + name + ' expects a reading outside its class')
    return rows, readings


class Once(argparse.Action):
    """An option written twice is a setup error: a later value never silently replaces an earlier one."""

    def __call__(self, parser, namespace, values, option_string=None):
        if getattr(namespace, self.dest) is not None:
            parser.error('the option ' + option_string + ' is written twice')
        setattr(namespace, self.dest, values)


class Parser(argparse.ArgumentParser):
    """A command line the parser cannot read is a setup error with the usage in it, never a usage exit."""

    def error(self, message):
        raise SetupError(message + '; usage: --plants PLANTS --expected EXPECTED [--baseline or --native], '
                                   'or: read SOURCE --source-sha256 HEX --verifier NAME')


def run(argv):
    parser = Parser(add_help=False, allow_abbrev=False)
    single = bool(argv and argv[0] == 'read')
    if single:
        parser.add_argument('command', choices=['read'])
        parser.add_argument('source', type=Path)
        parser.add_argument('--source-sha256', required=True, action=Once)
        parser.add_argument('--verifier', required=True, action=Once)
    else:
        parser.add_argument('--plants', required=True, type=Path, action=Once)
        parser.add_argument('--expected', required=True, type=Path, action=Once)
        modes = parser.add_mutually_exclusive_group()
        modes.add_argument('--baseline', action='store_true')
        modes.add_argument('--native', action='store_true')
    args = parser.parse_args(argv)
    if single:
        word, reason = read(file_bytes(args.source), args.source_sha256, args.verifier, 'final')
        print(json.dumps({'reading': word, 'detail': reason}))
        return int(word == 'refused')
    rows, expected = load_rows(args.plants, args.expected)
    mode = 'baseline' if args.baseline else 'native' if args.native else 'final'
    results = []
    for row in rows:
        try:
            word, reason = read(row['source'].encode('utf-8'), row['sha256'], row['verifier'], mode)
        except SetupError as error:
            raise SetupError('row ' + row['id'] + ': ' + str(error)) from None
        target = expected[row['id']]
        if mode == 'native' and target == 'unknown' and word in ('credit', 'no_credit'):
            target = 'no_credit'   # the row ran, and execution prints no third word
        results.append({'id': row['id'], 'expected': expected[row['id']], 'reading': word, 'mode': mode,
                        'agrees': word == target, 'detail': reason})
    for result in results:
        print(json.dumps(result, sort_keys=True))
    by_id = {result['id']: result for result in results}
    print('bad shapes credited %d/%d, controls credited %d/%d, refused %d/%d' % (
        sum(by_id[i]['reading'] == 'credit' for i in BAD), len(BAD),
        sum(by_id[i]['reading'] == 'credit' for i in CONTROLS), len(CONTROLS),
        sum(by_id[i]['reading'] == 'refused' for i in REFUSED), len(REFUSED)))
    if mode == 'native':
        print('native agrees %d/%d in-subset rows' % (
            sum(by_id[i]['agrees'] for i in BAD + CONTROLS), len(BAD + CONTROLS)))
    extra = [result for result in results if result['id'] not in BAD + CONTROLS + REFUSED]
    if extra:   # rows beyond the inventory are counted here and never in the three counts above
        print('extra rows credited %d/%d, agreeing %d/%d' % (
            sum(result['reading'] == 'credit' for result in extra), len(extra),
            sum(result['agrees'] for result in extra), len(extra)))
    return int(not all(result['agrees'] for result in results))


def main(argv=None):
    try:
        return run(list(sys.argv[1:] if argv is None else argv))
    except (SetupError, OSError) as error:
        message = str(error)
    except Exception as error:   # no input ends in a traceback
        message = 'internal: ' + type(error).__name__ + ' ' + str(error)
    if sys.stderr is not None:   # print(file=None) would fall back to standard output
        print('h7_lexical: setup error: ' + ' '.join(message.split())[:400], file=sys.stderr)
    return 2


if __name__ == '__main__':
    raise SystemExit(main())
