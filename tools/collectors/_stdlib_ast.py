"""Static Python declaration checks. No code object is created.

The interpreter symbol table validates names, bindings and declarations.
A second AST traversal checks scope-sensitive syntax skipped by ast.parse
and the symbol table. Unsupported dynamic patterns abstain.
"""
import ast
import symtable


def _check(ok):
    if not ok:
        raise ValueError("unsupported Python scope or binding")


class _Scope(ast.NodeVisitor):
    def __init__(self, kind="module"):
        self.kind = kind
        self.loop = 0
        self.generates = False
        self.returns_value = False

    def suite(self, nodes):
        for node in nodes:
            self.visit(node)

    def visit_FunctionDef(self, node):
        self.suite(node.decorator_list)
        self.visit(node.args)
        if node.returns:
            self.visit(node.returns)
        _check(not node.type_params)
        async_fn = isinstance(node, ast.AsyncFunctionDef)
        inner = _Scope("async" if async_fn else "function")
        inner.suite(node.body)
        _check(not (async_fn and inner.generates and inner.returns_value))

    visit_AsyncFunctionDef = visit_FunctionDef

    def visit_Lambda(self, node):
        self.visit(node.args)
        _Scope("function").visit(node.body)

    def visit_ClassDef(self, node):
        self.suite(node.decorator_list)
        self.suite(node.bases)
        self.keywords(node.keywords)
        _check(not node.type_params)
        _Scope("class").suite(node.body)

    def keywords(self, words):
        seen = set()
        for word in words:
            if word.arg is not None:
                _check(word.arg not in seen)
                seen.add(word.arg)
            self.visit(word.value)

    def visit_Call(self, node):
        _check(not isinstance(node.func, (ast.Constant, ast.List, ast.Tuple, ast.Set, ast.Dict, ast.JoinedStr)))
        self.visit(node.func)
        self.suite(node.args)
        self.keywords(node.keywords)

    def visit_Return(self, node):
        _check(self.kind in ("async", "function"))
        if node.value is not None:
            self.returns_value = True
            self.visit(node.value)

    def visit_Yield(self, node):
        _check(self.kind in ("async", "function"))
        _check(self.kind != "async" or not isinstance(node, ast.YieldFrom))
        self.generates = True
        self.generic_visit(node)

    visit_YieldFrom = visit_Yield

    def visit_Await(self, node):
        _check(self.kind == "async")
        self.generic_visit(node)

    visit_AsyncWith = visit_Await

    def visit_While(self, node):
        self.visit(node.test)
        self.loop_body(node)

    def visit_For(self, node):
        _check(self.kind == "async" or not isinstance(node, ast.AsyncFor))
        self.visit(node.target)
        self.visit(node.iter)
        self.loop_body(node)

    visit_AsyncFor = visit_For

    def loop_body(self, node):
        self.loop += 1
        self.suite(node.body)
        self.loop -= 1
        self.suite(node.orelse)

    def visit_Break(self, node):
        _check(self.loop)

    visit_Continue = visit_Break

    def visit_Compare(self, node):
        def identity(value):
            if isinstance(value, ast.Constant):
                return value.value is None or value.value is Ellipsis or type(value.value) is bool
            if isinstance(value, ast.UnaryOp) and isinstance(value.op, (ast.UAdd, ast.USub, ast.Invert)):
                return not isinstance(value.operand, ast.Constant)
            return not isinstance(value, (ast.Tuple, ast.List, ast.Set, ast.Dict, ast.JoinedStr))
        left = node.left
        for op, right in zip(node.ops, node.comparators, strict=True):
            if isinstance(op, (ast.Is, ast.IsNot)):
                _check(identity(left) and identity(right))
            left = right
        self.generic_visit(node)

    def visit_Assert(self, node):
        # A nonempty tuple assertion ignores the apparent condition.
        _check(not isinstance(node.test, ast.Tuple) or not node.test.elts)
        self.generic_visit(node)

    def visit_Subscript(self, node):
        if isinstance(node.value, ast.Constant):
            _check(isinstance(node.value.value, (str, bytes)))
        if isinstance(node.value, (ast.Constant, ast.Tuple, ast.List)):
            if isinstance(node.slice, ast.Constant):
                _check(isinstance(node.slice.value, int))
            _check(not isinstance(node.slice, (ast.Tuple, ast.List, ast.Set, ast.Dict)))
        self.generic_visit(node)

    def visit_Try(self, node):
        _check(all(exc.type is not None for exc in node.handlers[:-1]))
        self.generic_visit(node)

    def visit_TryStar(self, node):
        _check(False)

    visit_Match = visit_TryStar
    visit_TypeAlias = visit_TryStar

    def visit_comprehension(self, node):
        _check(not node.is_async or self.kind == "async")
        self.generic_visit(node)

    def visit_Tuple(self, node):
        if isinstance(node.ctx, ast.Store):
            stars = [i for i, child in enumerate(node.elts) if isinstance(child, ast.Starred)]
            _check(not stars or len(stars) == 1 and stars[0] < 256)
        self.generic_visit(node)

    visit_List = visit_Tuple


def validate_tree(tree, source):
    """Check the complete source and the corresponding parsed module."""
    _check(len(source) <= 524288 and type(tree) is ast.Module)
    symtable.symtable(source, "<declaration>", "exec")
    for i, node in enumerate(ast.walk(tree)):
        _check(i < 100000)
        for child in ast.iter_child_nodes(node):
            if isinstance(child, ast.Starred):
                parents = (ast.List, ast.Tuple, ast.Set, ast.Call, ast.ClassDef)
                _check(isinstance(node, parents))
    _Scope().visit(tree)
