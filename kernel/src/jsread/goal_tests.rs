//! The goal function's unit tests. Every expected value below was written by hand from the goal rule's arms, the
//! structured case argument (grammar/TsGoal.lean's `G`) and grammar/TsIngest.lean before the module's code (the
//! series restated the prose arguments to the structured form by hand). The finders' records are PLANTED: each kind and
//! flag is a number of a planted table made here (no compiler's numbers), so a finder that held a bare number would
//! fail them.

use super::goal::{
    annex_b, decided_goals, goal_of, hook_in, is_test_file, load_names, loads_in, HookForms, module_form, nearest_package, pin_of, read_back, read_tables,
    value_at, Facts, Forms, Goal, GoalOutcome, ModuleForm, Pin, PkgFind, PkgRead, Releases, Road, Start,
    Tree, Tri,
};
use super::listing::{self, Answer, ArgValue, CaseArg, GoalCase, GoalsMember, HookMet, StartSeen};
use super::load::{self, Bounds, Entry, FileMode, Input, Names, Node, Records};
use crate::json::Value;
use std::path::PathBuf;

/// The tree's own pinned folder of the computed road, read at run time: the tests run in the crate's folder, whose
/// parent is the repository's root.
fn folder() -> PathBuf {
    let crate_dir = std::env::current_dir().unwrap();
    crate_dir.parent().unwrap().join("ci/spec/kernel_js_read/BASES/js-computed-pinned/pinned")
}

fn data(name: &str) -> Vec<u8> {
    std::fs::read(folder().join(name)).unwrap()
}

// ---- the planted kinds and flags tables ----

const KIND_NAMES: [&str; 45] = [
    "SourceFile",
    "ImportDeclaration",
    "ImportEqualsDeclaration",
    "ExportDeclaration",
    "ExportAssignment",
    "VariableStatement",
    "ClassDeclaration",
    "FunctionDeclaration",
    "MetaProperty",
    "AwaitExpression",
    "ForOfStatement",
    "VariableDeclarationList",
    "Identifier",
    "ExportKeyword",
    "ImportKeyword",
    "NewKeyword",
    "AwaitKeyword",
    "VariableDeclaration",
    "BinaryExpression",
    "LessThanToken",
    "PrefixUnaryExpression",
    "ExclamationToken",
    "MinusMinusToken",
    "FunctionExpression",
    "ArrowFunction",
    "MethodDeclaration",
    "Constructor",
    "GetAccessor",
    "SetAccessor",
    "ExpressionStatement",
    "Block",
    "CallExpression",
    "ObjectBindingPattern",
    "ArrayBindingPattern",
    "BindingElement",
    "InterfaceDeclaration",
    "PropertyAccessExpression",
    "ElementAccessExpression",
    "StringLiteral",
    "ImportClause",
    "NamespaceImport",
    "ImportSpecifier",
    "NamedImports",
    "BinaryExpression",
    "EqualsToken",
];

/// A planted kind number: 700 and the name's place in the list.
fn kind(name: &str) -> Option<usize> {
    KIND_NAMES.iter().position(|n| *n == name).map(|i| 700 + i)
}

fn k(name: &str) -> usize {
    kind(name).unwrap()
}

/// The planted node flags: bits other than the compiler's.
fn flag(name: &str) -> Option<usize> {
    match name {
        "Let" => Some(1 << 9),
        "Const" => Some(1 << 10),
        "Using" => Some(1 << 11),
        "AwaitUsing" => Some((1 << 10) | (1 << 11)),
        "BlockScoped" => Some((1 << 9) | (1 << 10) | (1 << 11)),
        _ => None,
    }
}

fn fl(name: &str) -> usize {
    flag(name).unwrap()
}

fn forms() -> Forms {
    Forms::from_bytes(&data("MODULE-FORMS.json"), &kind, &flag).unwrap()
}

/// One planted node: kind name, flags, start, parent index (-1 for the root), member, extra pairs.
type Spec<'a> = (&'a str, usize, usize, i64, &'a str, Vec<(&'a str, Value)>);

/// A planted record: its nodes and the names line they index.
fn planted(spec: Vec<Spec>) -> (Vec<Node>, Names) {
    let mut members: Vec<String> = Vec::new();
    let mut keys: Vec<String> = Vec::new();
    let mut nodes = Vec::new();
    let mut seen: Vec<(usize, usize, usize)> = Vec::new();
    for (kn, flags, start, parent, member, extra) in spec {
        let (parent, member, index) = if parent < 0 {
            (None, None, None)
        } else {
            let p = parent as usize;
            if !members.iter().any(|m| m == member) {
                members.push(member.to_string());
            }
            let mi = members.iter().position(|m| m == member).unwrap();
            let n = seen.iter().filter(|(a, b, _)| *a == p && *b == mi).count();
            seen.push((p, mi, n));
            (Some(p), Some(mi), Some(n))
        };
        let mut pairs = Vec::new();
        for (key, v) in extra {
            if !keys.iter().any(|x| x == key) {
                keys.push(key.to_string());
            }
            pairs.push((keys.iter().position(|x| x == key).unwrap(), v));
        }
        nodes.push(Node {
            kind: k(kn),
            flags,
            pos: start,
            start,
            end: start,
            parent,
            member,
            index_in_member: index,
            extra: pairs,
        });
    }
    (nodes, Names { member_names: members, extra_keys: keys })
}

fn text(s: &str) -> Value {
    Value::Str(s.to_string())
}

fn number(n: usize) -> Value {
    Value::Int(n.to_string())
}

fn form_of(spec: Vec<Spec>) -> ModuleForm {
    let (nodes, names) = planted(spec);
    module_form(&Tree { nodes: &nodes, names: &names }, &forms())
}

fn annex_of(spec: Vec<Spec>) -> Option<usize> {
    let (nodes, names) = planted(spec);
    annex_b(&Tree { nodes: &nodes, names: &names }, &forms())
}

fn sure(kind: &str, at: usize) -> ModuleForm {
    ModuleForm::Sure { kind: kind.to_string(), at }
}

fn retry(kind: &str, at: usize) -> ModuleForm {
    ModuleForm::Retry { kind: kind.to_string(), at }
}

// ---- the table's arms ----

fn facts(detects: Tri, strips: Tri) -> Facts {
    Facts { detects, strips, start: Start::None }
}

/// A structured case argument: its arm word and its members.
fn arm(word: &'static str, ms: Vec<(&'static str, ArgValue)>) -> CaseArg {
    CaseArg::Arm(word, ms)
}

fn path(s: &str) -> ArgValue {
    ArgValue::Path(s.as_bytes().to_vec())
}

fn word(s: &str) -> ArgValue {
    ArgValue::Word(s.to_string())
}

fn two(c: CaseArg) -> GoalOutcome {
    GoalOutcome::Case(GoalCase::TwoTrees(c))
}

fn outside(c: CaseArg) -> GoalOutcome {
    GoalOutcome::Case(GoalCase::OutsideText(c))
}

fn annex(o: usize) -> CaseArg {
    arm("annexB", vec![("offset", ArgValue::Offset(o))])
}

fn strips_arm(w: &'static str, v: &str) -> CaseArg {
    arm(w, vec![("strips", word(v))])
}

fn sure_arm(kind: &str, o: usize, v: &str) -> CaseArg {
    arm("sureForm", vec![("kind", word(kind)), ("offset", ArgValue::Offset(o)), ("detects", word(v))])
}

fn retry_arm(kind: &str, o: usize) -> CaseArg {
    arm("retryForm", vec![("kind", word(kind)), ("offset", ArgValue::Offset(o))])
}

const SCRIPT: GoalOutcome = GoalOutcome::Decided(Goal::Script);
const MODULE: GoalOutcome = GoalOutcome::Decided(Goal::Module);

fn near(pkg: &str, read: PkgRead) -> PkgFind {
    PkgFind::Nearest { path: pkg.as_bytes().to_vec(), read }
}

fn present(s: &str) -> PkgRead {
    PkgRead::Present(s.to_string())
}

fn g4_at_1() -> CaseArg {
    annex(1)
}

fn none_to_root() -> CaseArg {
    arm("noneToRoot", vec![])
}

#[test]
fn a01_g1_by_suffix_alone() {
    let y = facts(Tri::Yes, Tri::Yes);
    let none = PkgFind::NoneToRoot;
    assert_eq!(goal_of(b"a.mjs", &none, &ModuleForm::None, None, &y), MODULE);
    assert_eq!(goal_of(b"a.mjs", &none, &ModuleForm::None, Some(1), &y), MODULE);
    assert_eq!(goal_of(b"b.cjs", &none, &ModuleForm::None, None, &y), SCRIPT);
    assert_eq!(goal_of(b"b.cjs", &none, &ModuleForm::None, Some(1), &y), two(g4_at_1()));
    // a node_modules segment does not move a decisive suffix (G1 comes first)
    assert_eq!(goal_of(b"node_modules/x/b.cjs", &PkgFind::NodeModules, &ModuleForm::None, None, &y), SCRIPT);
}

#[test]
fn a02_g1_mts_cts_by_strips() {
    let none = PkgFind::NoneToRoot;
    let f = ModuleForm::None;
    assert_eq!(goal_of(b"a.mts", &none, &f, None, &facts(Tri::No, Tri::Yes)), MODULE);
    assert_eq!(goal_of(b"b.cts", &none, &f, None, &facts(Tri::No, Tri::Yes)), SCRIPT);
    assert_eq!(
        goal_of(b"b.cts", &none, &f, Some(5), &facts(Tri::No, Tri::Yes)),
        two(annex(5))
    );
    assert_eq!(
        goal_of(b"a.mts", &none, &f, None, &facts(Tri::Yes, Tri::No)),
        two(strips_arm("suffixStrips", "no"))
    );
    assert_eq!(
        goal_of(b"b.cts", &none, &f, None, &facts(Tri::Yes, Tri::Unknown)),
        two(strips_arm("suffixStrips", "unknown"))
    );
}

#[test]
fn a03_g2x_jsx_tsx_always() {
    let y = facts(Tri::Yes, Tri::Yes);
    let m = near("package.json", present("module"));
    assert_eq!(
        goal_of(b"a.jsx", &m, &ModuleForm::None, None, &y),
        two(arm("unregisteredSuffix", vec![]))
    );
    assert_eq!(
        goal_of(b"b.tsx", &PkgFind::NoneToRoot, &ModuleForm::None, None, &y),
        two(arm("unregisteredSuffix", vec![]))
    );
}

#[test]
fn a04_g2f_node_modules() {
    let y = facts(Tri::Yes, Tri::Yes);
    assert_eq!(
        goal_of(b"node_modules/x/index.js", &PkgFind::NodeModules, &ModuleForm::None, None, &y),
        two(arm("nodeModules", vec![]))
    );
}

#[test]
fn a05_g5a_ts_where_strips_is_not_yes() {
    let m = near("package.json", present("module"));
    assert_eq!(
        goal_of(b"a.ts", &m, &ModuleForm::None, None, &facts(Tri::Yes, Tri::No)),
        two(strips_arm("tsStrips", "no"))
    );
    assert_eq!(
        goal_of(b"a.ts", &PkgFind::NoneToRoot, &ModuleForm::None, None, &facts(Tri::Yes, Tri::Unknown)),
        two(strips_arm("tsStrips", "unknown"))
    );
}

#[test]
fn a06_g2_the_nearest_package_json() {
    let y = facts(Tri::Yes, Tri::Yes);
    let f = ModuleForm::None;
    assert_eq!(
        goal_of(b"d/a.js", &near("d/package.json", PkgRead::NotRead), &f, None, &y),
        outside(arm("notRegular", vec![("pkg", path("d/package.json"))]))
    );
    assert_eq!(
        goal_of(b"d/a.js", &near("d/package.json", PkgRead::Failed), &f, None, &y),
        outside(arm("readingFailed", vec![("pkg", path("d/package.json"))]))
    );
    assert_eq!(
        goal_of(b"a.js", &near("package.json", present("esm")), &f, None, &y),
        outside(arm("otherType", vec![("pkg", path("package.json"))]))
    );
    assert_eq!(goal_of(b"a.js", &near("package.json", present("module")), &f, Some(1), &y), MODULE);
    assert_eq!(goal_of(b"a.js", &near("package.json", present("commonjs")), &f, None, &y), SCRIPT);
    assert_eq!(goal_of(b"a.js", &near("package.json", present("commonjs")), &f, Some(1), &y), two(g4_at_1()));
    // a stated type is not moved by a module form on the script record
    assert_eq!(goal_of(b"a.js", &near("package.json", present("commonjs")), &sure("ImportDeclaration", 0), None, &y), SCRIPT);
    assert_eq!(goal_of(b"a.js", &PkgFind::NoneToRoot, &f, None, &y), two(none_to_root()));
}

#[test]
fn a07_g3_ambiguous_input() {
    let pkg = near("package.json", PkgRead::Absent);
    let y = facts(Tri::Yes, Tri::Yes);
    assert_eq!(goal_of(b"a.js", &pkg, &ModuleForm::None, None, &y), SCRIPT);
    assert_eq!(goal_of(b"a.js", &pkg, &ModuleForm::None, None, &facts(Tri::Unknown, Tri::Unknown)), SCRIPT);
    assert_eq!(goal_of(b"a.js", &pkg, &ModuleForm::None, Some(1), &y), two(g4_at_1()));
    assert_eq!(goal_of(b"a.js", &pkg, &sure("ExportDeclaration", 0), Some(1), &y), MODULE);
    assert_eq!(
        goal_of(b"a.js", &pkg, &sure("ExportDeclaration", 0), None, &facts(Tri::No, Tri::No)),
        two(sure_arm("ExportDeclaration", 0, "no"))
    );
    assert_eq!(
        goal_of(b"a.js", &pkg, &sure("MetaProperty", 3), None, &facts(Tri::Unknown, Tri::No)),
        two(sure_arm("MetaProperty", 3, "unknown"))
    );
    assert_eq!(
        goal_of(b"a.js", &pkg, &retry("Identifier", 4), None, &y),
        two(retry_arm("Identifier", 4))
    );
}

#[test]
fn a08_g5_ts_under_strips_yes() {
    let y = facts(Tri::Yes, Tri::Yes);
    let f = ModuleForm::None;
    assert_eq!(goal_of(b"m/a.ts", &near("m/package.json", present("module")), &f, Some(22), &y), MODULE);
    assert_eq!(goal_of(b"s/a.ts", &near("s/package.json", present("commonjs")), &f, None, &y), SCRIPT);
    assert_eq!(
        goal_of(b"a.ts", &near("package.json", PkgRead::Absent), &sure("ImportDeclaration", 0), None, &y),
        two(arm("tsUntyped", vec![]))
    );
    assert_eq!(goal_of(b"src/b.ts", &PkgFind::NoneToRoot, &f, None, &y), two(none_to_root()));
}

#[test]
fn a09_g8a_a_start_flag_shown() {
    let shown = Facts { detects: Tri::Yes, strips: Tri::Yes, start: Start::Flag(b"Dockerfile".to_vec()) };
    let g8a = two(arm("startFlag", vec![("file", path("Dockerfile"))]));
    let absent = near("package.json", PkgRead::Absent);
    assert_eq!(goal_of(b"a.js", &absent, &ModuleForm::None, None, &shown), g8a);
    assert_eq!(goal_of(b"a.js", &absent, &sure("ExportDeclaration", 0), None, &shown), g8a);
    assert_eq!(goal_of(b"a.js", &absent, &ModuleForm::None, Some(1), &shown), g8a);
    // a G3 case keeps its own text; a stated type and a decisive suffix keep their decision
    assert_eq!(
        goal_of(b"a.js", &absent, &retry("AwaitExpression", 0), None, &shown),
        two(retry_arm("AwaitExpression", 0))
    );
    assert_eq!(goal_of(b"m/b.js", &near("m/package.json", present("module")), &ModuleForm::None, None, &shown), MODULE);
    assert_eq!(goal_of(b"hook.mjs", &absent, &ModuleForm::None, None, &shown), MODULE);
    // the series: a flag reaches EVERY TypeScript decision, a stated type and a decisive .mts or .cts included
    let m = near("m/package.json", present("module"));
    assert_eq!(goal_of(b"m/a.ts", &m, &ModuleForm::None, None, &shown), g8a);
    assert_eq!(goal_of(b"m/b.mts", &m, &ModuleForm::None, None, &shown), g8a);
    assert_eq!(goal_of(b"m/c.cts", &m, &ModuleForm::None, None, &shown), g8a);
    // a hook, a preload or NODE_OPTIONS withholds every goal, .mjs and a stated type included
    let hook = Facts { detects: Tri::Yes, strips: Tri::Yes, start: Start::Hook(b"Procfile".to_vec(), None) };
    let g8b = two(arm("startHook", vec![("file", path("Procfile"))]));
    assert_eq!(goal_of(b"hook.mjs", &absent, &ModuleForm::None, None, &hook), g8b);
    assert_eq!(goal_of(b"m/b.js", &m, &ModuleForm::None, None, &hook), g8b);
    assert_eq!(goal_of(b"a.cjs", &absent, &ModuleForm::None, Some(1), &hook), g8b);
}

// ---- the module form finder on planted records ----

#[test]
fn f01_sure_forms() {
    // import x from 'y';
    assert_eq!(
        form_of(vec![("SourceFile", 0, 0, -1, "", vec![]), ("ImportDeclaration", 0, 0, 0, "statements", vec![])]),
        sure("ImportDeclaration", 0)
    );
    // x; export const e = 1;   (the export modifier is the carrier)
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
            ("VariableStatement", 0, 3, 0, "statements", vec![]),
            ("ExportKeyword", 0, 3, 2, "modifiers", vec![]),
            ("VariableDeclarationList", fl("Const"), 10, 2, "declarationList", vec![]),
        ]),
        sure("ExportKeyword", 3)
    );
    // const e = 1; (no modifier): no form
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", fl("Const"), 0, 1, "declarationList", vec![]),
        ]),
        ModuleForm::None
    );
    // import.meta.url;  (a RETRY form at any depth, the top level included)  and  new.target (the NewKeyword: no form)
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
            ("MetaProperty", 0, 0, 1, "expression", vec![("keywordToken", number(k("ImportKeyword")))]),
        ]),
        retry("MetaProperty", 0)
    );
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
            ("MetaProperty", 0, 0, 1, "expression", vec![("keywordToken", number(k("NewKeyword")))]),
        ]),
        ModuleForm::None
    );
}

#[test]
fn f02_retry_forms_read_wide() {
    // { await h(); }
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("Block", 0, 0, 0, "statements", vec![]),
            ("ExpressionStatement", 0, 2, 1, "statements", vec![]),
            ("AwaitExpression", 0, 2, 2, "expression", vec![]),
        ]),
        retry("AwaitExpression", 2)
    );
    // for await (const v of g) {}
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ForOfStatement", 0, 0, 0, "statements", vec![]),
            ("AwaitKeyword", 0, 4, 1, "awaitModifier", vec![]),
        ]),
        retry("ForOfStatement", 0)
    );
    // a ForOfStatement with no awaitModifier: no form
    assert_eq!(
        form_of(vec![("SourceFile", 0, 0, -1, "", vec![]), ("ForOfStatement", 0, 0, 0, "statements", vec![])]),
        ModuleForm::None
    );
    // await using u = h();
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", fl("AwaitUsing"), 0, 1, "declarationList", vec![]),
        ]),
        retry("VariableDeclarationList", 0)
    );
    // using u = h(); (Using alone): no form
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", fl("Using"), 0, 1, "declarationList", vec![]),
        ]),
        ModuleForm::None
    );
    // var await = 1; await(1);   the first Identifier await, at 4
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", 0, 0, 1, "declarationList", vec![]),
            ("VariableDeclaration", 0, 4, 2, "declarations", vec![]),
            ("Identifier", 0, 4, 3, "name", vec![("escapedText", text("await"))]),
            ("ExpressionStatement", 0, 15, 0, "statements", vec![]),
            ("CallExpression", 0, 15, 5, "expression", vec![]),
            ("Identifier", 0, 15, 6, "expression", vec![("escapedText", text("await"))]),
        ]),
        retry("Identifier", 4)
    );
}

#[test]
fn f03_wrapper_names_and_the_top_level() {
    let binding = |decl: usize, name: &str| {
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", decl, 0, 1, "declarationList", vec![]),
            ("VariableDeclaration", 0, 4, 2, "declarations", vec![]),
            ("Identifier", 0, 4, 3, "name", vec![("escapedText", text(name))]),
        ])
    };
    assert_eq!(binding(fl("Let"), "require"), retry("VariableDeclarationList", 0));
    assert_eq!(binding(fl("Const"), "__filename"), retry("VariableDeclarationList", 0));
    assert_eq!(binding(0, "require"), ModuleForm::None);
    assert_eq!(binding(fl("Let"), "requires"), ModuleForm::None);
    // class exports {}
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ClassDeclaration", 0, 0, 0, "statements", vec![]),
            ("Identifier", 0, 6, 1, "name", vec![("escapedText", text("exports"))]),
        ]),
        retry("ClassDeclaration", 0)
    );
    // export class module {}: sure before retry
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ClassDeclaration", 0, 0, 0, "statements", vec![]),
            ("ExportKeyword", 0, 0, 1, "modifiers", vec![]),
            ("Identifier", 0, 13, 1, "name", vec![("escapedText", text("module"))]),
        ]),
        sure("ExportKeyword", 0)
    );
    // async function f() { await g(); }   the await below a function: no form
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("FunctionDeclaration", 0, 0, 0, "statements", vec![]),
            ("Block", 0, 19, 1, "body", vec![]),
            ("ExpressionStatement", 0, 21, 2, "statements", vec![]),
            ("AwaitExpression", 0, 21, 3, "expression", vec![]),
        ]),
        ModuleForm::None
    );
    // await f(); then export {};  a sure form is named before an earlier retry form
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
            ("AwaitExpression", 0, 0, 1, "expression", vec![]),
            ("ExportDeclaration", 0, 11, 0, "statements", vec![]),
        ]),
        sure("ExportDeclaration", 11)
    );
}

#[test]
fn f04_the_annex_b_lexeme() {
    let lexeme = |lt: usize, bang: usize, dec: usize, op: &str| {
        annex_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
            ("BinaryExpression", 0, 0, 1, "expression", vec![]),
            ("Identifier", 0, 0, 2, "left", vec![("escapedText", text("a"))]),
            ("LessThanToken", 0, lt, 2, "operatorToken", vec![]),
            ("PrefixUnaryExpression", 0, bang, 2, "right", vec![("operator", number(k("ExclamationToken")))]),
            ("PrefixUnaryExpression", 0, dec, 5, "operand", vec![("operator", number(k(op)))]),
        ])
    };
    // a<!--b
    assert_eq!(lexeme(1, 2, 3, "MinusMinusToken"), Some(1));
    // a < !--b: not adjacent
    assert_eq!(lexeme(2, 4, 5, "MinusMinusToken"), None);
    // a<!-b: no decrement
    assert_eq!(lexeme(1, 2, 3, "ExclamationToken"), None);
    // no binary expression
    assert_eq!(annex_of(vec![("SourceFile", 0, 0, -1, "", vec![])]), None);
}

#[test]
fn f05_forms_setup_refuses_a_name_the_kinds_table_lacks() {
    let lacking = |n: &str| if n == "MetaProperty" { None } else { kind(n) };
    assert!(Forms::from_bytes(&data("MODULE-FORMS.json"), &lacking, &flag).is_err());
    assert!(Forms::from_bytes(b"{}", &kind, &flag).is_err());
}

// ---- the package.json, pin and start finders on planted inputs ----

fn bounds() -> Bounds {
    Bounds { path_bytes: 64, file_bytes: 64, tree_depth: 64, json_depth: 64, file_count: 64, total_bytes: 1 << 20 }
}

fn file(p: &str, b: &str) -> (Vec<u8>, Entry) {
    (p.as_bytes().to_vec(), Entry::File { mode: FileMode::Regular, bytes: b.as_bytes().to_vec(), records: Records::Zero })
}

fn other(p: &str) -> (Vec<u8>, Entry) {
    (p.as_bytes().to_vec(), Entry::File { mode: FileMode::Other, bytes: vec![], records: Records::Zero })
}

fn input(mut entries: Vec<(Vec<u8>, Entry)>) -> Input {
    entries.sort_by(|a, b| a.0.cmp(&b.0));
    Input { entries, bounds: bounds() }
}

fn answers(i: &Input) -> Vec<(Vec<u8>, Answer)> {
    match listing::reading(&|_: &Input, _: &[u8]| None, i) {
        listing::Reading::Paths(p) => p,
        listing::Reading::Stop(_) => panic!("a stop"),
    }
}

fn nearest(i: &Input, p: &str) -> PkgFind {
    nearest_package(i, &answers(i), p.as_bytes())
}

#[test]
fn n01_the_nearest_package_json() {
    let i = input(vec![
        file("package.json", "{\"type\": \"esm\"}\n"),
        file("sub/package.json", "{\"type\": \"module\"}\n"),
        file("sub/deep/a.js", "x;\n"),
        file("a.js", "x;\n"),
        file("plain/package.json", "{\"name\": \"p\"}\n"),
        file("plain/a.js", "x;\n"),
        file("bad/package.json", "[]\n"),
        file("bad/a.js", "x;\n"),
        other("link/package.json"),
        file("link/a.js", "x;\n"),
        file("dir/package.json/x.txt", "x\n"),
        file("dir/a.js", "x;\n"),
        file("big/package.json", &format!("{{\"type\": \"module\", \"d\": \"{}\"}}\n", "x".repeat(70))),
        file("big/a.js", "x;\n"),
        file("node_modules/x/index.js", "x;\n"),
    ]);
    assert_eq!(nearest(&i, "sub/deep/a.js"), near("sub/package.json", present("module")));
    assert_eq!(nearest(&i, "a.js"), near("package.json", present("esm")));
    assert_eq!(nearest(&i, "plain/a.js"), near("plain/package.json", PkgRead::Absent));
    assert_eq!(nearest(&i, "bad/a.js"), near("bad/package.json", PkgRead::Failed));
    assert_eq!(nearest(&i, "link/a.js"), near("link/package.json", PkgRead::NotRead));
    assert_eq!(nearest(&i, "dir/a.js"), near("dir/package.json", PkgRead::NotRead));
    assert_eq!(nearest(&i, "big/a.js"), near("big/package.json", PkgRead::NotRead));
    assert_eq!(nearest(&i, "node_modules/x/index.js"), PkgFind::NodeModules);
    let none = input(vec![file("src/a.js", "x;\n")]);
    assert_eq!(nearest(&none, "src/a.js"), PkgFind::NoneToRoot);
}

fn tables() -> (Releases, Releases) {
    (
        Releases::from_bytes(&data("DETECT-RELEASES.json"), "DETECT-RELEASES").unwrap(),
        Releases::from_bytes(&data("TYPES-RELEASES.json"), "TYPES-RELEASES").unwrap(),
    )
}

fn pin_values(entries: Vec<(Vec<u8>, Entry)>) -> (Tri, Tri) {
    let (d, t) = tables();
    let i = input(entries);
    let p = pin_of(&answers(&i));
    (value_at(&d, &p), value_at(&t, &p))
}

#[test]
fn p01_the_pin_files() {
    assert_eq!(pin_values(vec![file(".nvmrc", "24.11.1\n")]), (Tri::Yes, Tri::Yes));
    // the series: v22.6.0 to v22.18.0 strips only behind the flag (no); v22.18.0 to v22.23.5 strips (yes)
    assert_eq!(pin_values(vec![file(".nvmrc", "v22.12.0\n")]), (Tri::Yes, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "22.20.0\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".nvmrc", "22.23.5\n")]), (Tri::Yes, Tri::Yes));
    // the ends closed: the newest read release of each line is yes, the next one unknown; 27 on unknown
    assert_eq!(pin_values(vec![file(".nvmrc", "22.23.6\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "20.20.2\n")]), (Tri::Yes, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "20.20.3\n")]), (Tri::Unknown, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "23.11.1\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".nvmrc", "23.11.2\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "24.22.3\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".nvmrc", "24.22.4\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "25.9.0\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".nvmrc", "25.9.1\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "26.13.1\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".nvmrc", "26.13.2\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "27.0.0\n")]), (Tri::Unknown, Tri::Unknown));
    // a suffix after the patch number (a nightly, a release candidate)
    assert_eq!(pin_values(vec![file(".nvmrc", "v22.20.0-nightly20250801abcdef0123\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "24.0.0-rc.1\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "20.18.0\n")]), (Tri::No, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "20.19.0\n")]), (Tri::Yes, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "21.7.3\n")]), (Tri::No, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "23.5.0\n")]), (Tri::Yes, Tri::No));
    assert_eq!(pin_values(vec![file(".nvmrc", "lts/*\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "node\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "lts/jod\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".node-version", "24.11.1\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".tool-versions", "ruby 3.3.0\nnodejs 24.11.1\n")]), (Tri::Yes, Tri::Yes));
    assert_eq!(pin_values(vec![file(".tool-versions", "ruby 3.3.0\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "20.15.0\n"), file(".node-version", "24.11.1\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file(".nvmrc", "22.23.4\n"), file(".node-version", "22.23.4\n")]), (Tri::Yes, Tri::Yes));
    // a pin file below the root, and a Dockerfile's FROM, are no pin
    assert_eq!(pin_values(vec![file("app/.nvmrc", "24.11.1\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![file("Dockerfile", "FROM node:24.11.1\n")]), (Tri::Unknown, Tri::Unknown));
    assert_eq!(pin_values(vec![]), (Tri::Unknown, Tri::Unknown));
    let i = input(vec![]);
    assert_eq!(pin_of(&answers(&i)), Pin::None);
}

#[test]
fn p02_each_table_by_whole_line() {
    let line = |n: &str| pin_values(vec![file(".nvmrc", &format!("{n}\n"))]);
    // THE SERIES, the ends closed: no whole line from 20 on is one value any more but 21 (no, both tables) and the
    // lines below 20; every line with a yes now ends in unknown above its newest read release.
    assert_eq!(line("18"), (Tri::No, Tri::No));
    assert_eq!(line("19"), (Tri::No, Tri::No));
    assert_eq!(line("20"), (Tri::Unknown, Tri::No));
    assert_eq!(line("21"), (Tri::No, Tri::No));
    assert_eq!(line("22"), (Tri::Unknown, Tri::Unknown));
    assert_eq!(line("23"), (Tri::Unknown, Tri::Unknown));
    assert_eq!(line("24"), (Tri::Unknown, Tri::Unknown));
    assert_eq!(line("v24"), (Tri::Unknown, Tri::Unknown));
    assert_eq!(line("25"), (Tri::Unknown, Tri::Unknown));
    assert_eq!(line("27"), (Tri::Unknown, Tri::Unknown));
    // a line and minor: v22.7 is yes for Detects and no for Strips (behind the flag below v22.18.0)
    assert_eq!(line("22.7"), (Tri::Yes, Tri::No));
    assert_eq!(line("22.19"), (Tri::Yes, Tri::Yes));
    assert_eq!(line("24.22"), (Tri::Unknown, Tri::Unknown));
    assert_eq!(line("22.5"), (Tri::No, Tri::No));
}

// THE START FORMS' test is RESTATED into start_tests.rs (s01 to s04): the start finder reads every shown start, at
// every folder, by Docker's rule, the shell grammar and the environment words; START-FORMS's forms are read there.

// ---- the computed road's held files (R2) and its member (R3) ----

/// A copy of the tree's pinned folder in the test's own temporary folder, less `drop`, with `change` written.
fn copy(tag: &str, drop: &str, change: Option<(&str, &[u8])>) -> PathBuf {
    let d = std::env::temp_dir().join(format!("goal-tests-{tag}-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&d);
    std::fs::create_dir_all(&d).unwrap();
    for e in std::fs::read_dir(folder()).unwrap() {
        let e = e.unwrap();
        let n = e.file_name().into_string().unwrap();
        if n != drop {
            std::fs::write(d.join(&n), std::fs::read(e.path()).unwrap()).unwrap();
        }
    }
    if let Some((n, b)) = change {
        std::fs::write(d.join(n), b).unwrap();
    }
    d
}

#[test]
fn r01_a_held_file_missing() {
    let d = copy("missing", "MODULE-FORMS.json", None);
    let pinned = load::read_pinned(&d).unwrap();
    assert_eq!(
        read_tables(&d, &pinned).err().unwrap(),
        "the data file MODULE-FORMS.json the manifest MANIFEST.json names is not in the folder"
    );
    let _ = std::fs::remove_dir_all(&d);
}

#[test]
fn r02_a_held_file_of_another_sum() {
    let mut b = data("DETECT-RELEASES.json");
    b.push(b'\n');
    let d = copy("othersum", "", Some(("DETECT-RELEASES.json", &b)));
    let pinned = load::read_pinned(&d).unwrap();
    assert_eq!(
        read_tables(&d, &pinned).err().unwrap(),
        "the data file DETECT-RELEASES.json is not of the sha256 the manifest MANIFEST.json names"
    );
    let _ = std::fs::remove_dir_all(&d);
    let d = copy("startsum", "", Some(("START-FORMS.json", b"{}\n")));
    let pinned = load::read_pinned(&d).unwrap();
    assert_eq!(
        read_tables(&d, &pinned).err().unwrap(),
        "the data file START-FORMS.json is not of the sha256 the manifest MANIFEST.json names"
    );
    let _ = std::fs::remove_dir_all(&d);
    let d = copy("nomanifest", "MANIFEST.json", None);
    let pinned = load::read_pinned(&d).unwrap();
    assert_eq!(read_tables(&d, &pinned).err().unwrap(), "the manifest MANIFEST.json is not in the folder");
    let _ = std::fs::remove_dir_all(&d);
}

const SUMS: [(&str, &str); 12] = [
    ("BASE-IMAGES.json", "9ba23dfc22608548a3be33292a775b5d89599bec83f15959d9b7dd811e7a402f"),
    ("DETECT-RELEASES.json", "6150c929dcabd653a721d64a38863e5a37bc7c091c34e39a40c15d69a42e4bde"),
    ("ENV-NAMES.json", "41dd69da18e2dfe02dd70089408020022231cb9bcb3179d526114829a6803d4a"),
    ("HOOK-FORMS.json", "c14516fba66d8c1f1afeceb81b0569f5b8100f3fa242b50e0c1244c8eacabe91"),
    ("MANAGER-SETTINGS.json", "02f21ed99a14c2e41178c95b2df38bea67ed481f8b5a8859f3fba65c395a4cdc"),
    ("MODULE-FORMS.json", "6a81968dec36a15891da696fc2f304c3cfb4f6015d553d79a68d0370db7c853d"),
    ("NODE-ITSELF.json", "2df75b3de324d2d5f12ba2ab327ced7540233fada24d9fdcec2a9d28d37c5721"),
    ("SHELL.json", "045d378eb96609cda948f467e827b49424557960a421eaf5c7190e3883f4183c"),
    ("START-FORMS.json", "5c1bc58a921b3c3da546ef2b65205bdd71302a0c482591fccaee65e28ae0f56e"),
    ("STARTS.json", "c62e45d39d661b3d4a598edffd66ebe01f5f5236a90392055dd8c8edc46952a5"),
    ("TEST-FILES.json", "59168093fe8bf0bced31a63acce3ffc1f3d37f3afedf7d7e7b144ddeb0e61121"),
    ("TYPES-RELEASES.json", "e23bc6f1edebc45f22654c28e03c339ddfa3afa978121ac13f9729c1aac57d4c"),
];

fn held() -> Vec<(String, String)> {
    SUMS.iter().map(|(n, s)| (n.to_string(), s.to_string())).collect()
}

fn files_json() -> String {
    SUMS.iter().map(|(n, s)| format!("\"{n}\":\"{s}\"")).collect::<Vec<_>>().join(",")
}

#[test]
fn r03_the_member_whole() {
    let pinned = load::read_pinned(&folder()).unwrap();
    let t = read_tables(&folder(), &pinned).unwrap();
    // ONE files table, START-FORMS.json, TEST-FILES.json, MANAGER-SETTINGS.json and the six start files among the twelve
    assert_eq!(t.files, held());
    let r = listing::Reading::Paths(vec![(b"a.js".to_vec(), Answer::Source)]);
    let m = GoalsMember::new(t.files.clone());
    assert_eq!(m, GoalsMember { files: t.files.clone(), start: StartSeen::None, root_none: false, hook_met: HookMet::NotRead, starts_below_root: 0, hooks_passed_over: 0, run_scripts_beside: vec![], locks_unread: vec![] });
    let want = format!(
        "{{\"goals\":{{\"files\":{{{}}},\"hook_met\":\"notRead\",\"hooks_passed_over\":0,\"locks_unread\":[],\"road\":\"computed\",\"root_none\":false,\"run_scripts_beside\":[],\"start\":{{\"seen\":\"none\"}},\"starts_below_root\":0}},\"paths\":[{{\"answer\":{{\"name\":\"source\"}},\"path\":\"YS5qcw==\"}}],\"reading\":\"paths\"}}\n",
        files_json()
    );
    assert_eq!(String::from_utf8(listing::form0_with(&r, Some(&m))).unwrap(), want);
    assert_eq!(listing::form0_with(&r, None), listing::form0(&r));
    assert_eq!(read_back(want.as_bytes(), Some(&held())), Ok(Road::Computed));
    // the member whole with a start shown and root_none true
    let m2 = GoalsMember {
        files: t.files.clone(),
        start: StartSeen::Shown {
            shows: "hook".into(),
            by: Some((b"Procfile".to_vec(), "NODE_OPTIONS".into(), "environment".into())),
            starts: vec![listing::StartEntry {
                file: b"Procfile".to_vec(),
                place: "procfileWeb".into(),
                program: "node".into(),
                node: true,
                by: "node".into(),
                entry: Some("a.js".into()),
            }],
        },
        root_none: true,
        hook_met: HookMet::Met,
        starts_below_root: 2,
        hooks_passed_over: 3,
        run_scripts_beside: vec!["prestart".into(), "poststart".into()],
        locks_unread: vec![(b"package-lock.json".to_vec(), "overSizeBound".into())],
    };
    let want2 = format!(
        "{{\"goals\":{{\"files\":{{{}}},\"hook_met\":\"met\",\"hooks_passed_over\":3,\"locks_unread\":[{{\"file\":\"cGFja2FnZS1sb2NrLmpzb24=\",\"why\":\"overSizeBound\"}}],\"road\":\"computed\",\"root_none\":true,\"run_scripts_beside\":[\"prestart\",\"poststart\"],\"start\":{{\"class\":\"environment\",\"file\":\"UHJvY2ZpbGU=\",\"form\":\"NODE_OPTIONS\",\"seen\":\"shown\",\"shows\":\"hook\",\"starts\":[{{\"by\":\"node\",\"entry\":\"a.js\",\"file\":\"UHJvY2ZpbGU=\",\"node\":true,\"place\":\"procfileWeb\",\"program\":\"node\"}}]}},\"starts_below_root\":2}},\"paths\":[{{\"answer\":{{\"name\":\"source\"}},\"path\":\"YS5qcw==\"}}],\"reading\":\"paths\"}}\n",
        files_json()
    );
    assert_eq!(String::from_utf8(listing::form0_with(&r, Some(&m2))).unwrap(), want2);
    assert_eq!(read_back(want2.as_bytes(), Some(&held())), Ok(Road::Computed));
}

#[test]
fn r04_the_read_back_refuses() {
    let planted = "{\"paths\":[],\"reading\":\"paths\"}\n";
    assert_eq!(read_back(planted.as_bytes(), None), Ok(Road::Planted));
    // absence is the weaker road: never computed
    assert_eq!(read_back(planted.as_bytes(), Some(&held())), Ok(Road::Planted));
    let member = |road: &str, rest: &str| {
        format!(
            "{{\"goals\":{{\"files\":{{{}}}{rest},\"hooks_passed_over\":0,\"locks_unread\":[],\"road\":\"{road}\",\"run_scripts_beside\":[],\"starts_below_root\":0}},\"paths\":[],\"reading\":\"paths\"}}\n",
            files_json()
        )
    };
    // RESTATED (the root alone, the test files): the two counts are members; lacking either, or not a number, refused
    let bare = format!(
        "{{\"goals\":{{\"files\":{{{}}},\"hook_met\":\"notRead\",\"locks_unread\":[],\"road\":\"computed\",\"root_none\":false,\"run_scripts_beside\":[],\"start\":{{\"seen\":\"none\"}}}},\"paths\":[],\"reading\":\"paths\"}}\n",
        files_json()
    );
    assert!(read_back(bare.as_bytes(), Some(&held())).is_err());
    assert!(read_back(bare.replace("\"road\"", "\"starts_below_root\":0,\"road\"").as_bytes(), Some(&held())).is_err());
    assert!(read_back(bare.replace("\"road\"", "\"hooks_passed_over\":0,\"road\"").as_bytes(), Some(&held())).is_err());
    let both = |a: &str, b: &str| bare.replace("\"road\"", &format!("\"hooks_passed_over\":{a},\"starts_below_root\":{b},\"road\""));
    assert_eq!(read_back(both("0", "4").as_bytes(), Some(&held())), Ok(Road::Computed));
    assert!(read_back(both("\"0\"", "0").as_bytes(), Some(&held())).is_err());
    assert!(read_back(both("0", "-1").as_bytes(), Some(&held())).is_err());
    assert!(read_back(both("0", "true").as_bytes(), Some(&held())).is_err());
    let five = ",\"hook_met\":\"notRead\",\"root_none\":false,\"start\":{\"seen\":\"none\"}";
    let ok = |s: String| read_back(s.as_bytes(), Some(&held()));
    assert_eq!(ok(member("computed", five)), Ok(Road::Computed));
    // another road word
    assert!(ok(member("planted", five)).is_err());
    assert!(ok(member("Computed", five)).is_err());
    // a member on a planted reading
    assert!(read_back(member("computed", five).as_bytes(), None).is_err());
    // sums not those held
    let mut other = held();
    other[0].1 = "0".repeat(64);
    assert!(read_back(member("computed", five).as_bytes(), Some(&other)).is_err());
    // LACKING ONE: each of the three new members missing, and the two-member form of before
    assert!(ok(member("computed", ",\"root_none\":false,\"start\":{\"seen\":\"none\"}")).is_err());
    assert!(ok(member("computed", ",\"hook_met\":\"notRead\",\"start\":{\"seen\":\"none\"}")).is_err());
    assert!(ok(member("computed", ",\"hook_met\":\"notRead\",\"root_none\":false")).is_err());
    assert!(ok(member("computed", "")).is_err());
    // HOLDING A SIXTH
    assert!(ok(member("computed", &format!("{five},\"x\":1"))).is_err());
    // each member closed in its own values
    assert!(ok(member("computed", ",\"hook_met\":\"no\",\"root_none\":false,\"start\":{\"seen\":\"none\"}")).is_err());
    assert!(ok(member("computed", ",\"hook_met\":\"notRead\",\"root_none\":\"false\",\"start\":{\"seen\":\"none\"}")).is_err());
    assert!(ok(member("computed", ",\"hook_met\":\"notRead\",\"root_none\":false,\"start\":{\"seen\":\"maybe\"}")).is_err());
    assert!(ok(member("computed", ",\"hook_met\":\"notRead\",\"root_none\":false,\"start\":{\"file\":\"YQ==\",\"seen\":\"none\"}")).is_err());
    assert!(ok(member(
        "computed",
        ",\"hook_met\":\"notRead\",\"root_none\":false,\"start\":{\"class\":\"hook\",\"file\":\"YQ==\",\"form\":\"-r\",\"seen\":\"shown\"}"
    ))
    .is_err());
    // RESTATED: the member of before (no shows, no starts) is refused; the widened one is read
    assert!(ok(member(
        "computed",
        ",\"hook_met\":\"met\",\"root_none\":true,\"start\":{\"class\":\"preload\",\"file\":\"YQ==\",\"form\":\"-r\",\"seen\":\"shown\"}"
    ))
    .is_err());
    let e = "{\"by\":\"node\",\"file\":\"YQ==\",\"node\":true,\"place\":\"dockerfile\",\"program\":\"node\"}";
    let w = |st: &str| format!(",\"hook_met\":\"met\",\"root_none\":true,\"start\":{st}");
    assert_eq!(
        ok(member("computed", &w(&format!("{{\"class\":\"preload\",\"file\":\"YQ==\",\"form\":\"-r\",\"seen\":\"shown\",\"shows\":\"hook\",\"starts\":[{e}]}}")))),
        Ok(Road::Computed)
    );
    assert_eq!(ok(member("computed", &w(&format!("{{\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[{e}]}}")))), Ok(Road::Computed));
    // shows none with a form; no starts; an entry whose node disagrees with its by; a by outside its words
    assert!(ok(member("computed", &w(&format!("{{\"class\":\"preload\",\"file\":\"YQ==\",\"form\":\"-r\",\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[{e}]}}")))).is_err());
    assert!(ok(member("computed", &w("{\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[]}"))).is_err());
    let bad = e.replace("\"node\":true", "\"node\":false");
    assert!(ok(member("computed", &w(&format!("{{\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[{bad}]}}")))).is_err());
    let bad = e.replace("\"by\":\"node\"", "\"by\":\"maybe\"").replace("\"node\":true", "\"node\":false");
    assert!(ok(member("computed", &w(&format!("{{\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[{bad}]}}")))).is_err());
    // THE ENTRY WORD: read on a start by node itself; refused on another program's, empty, or not a text
    let st = |x: &str| w(&format!("{{\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[{x}]}}"));
    let with = |x: &str| e.replace("\"file\"", &format!("\"entry\":{x},\"file\""));
    assert_eq!(ok(member("computed", &st(&with("\"a.js\"")))), Ok(Road::Computed));
    assert!(ok(member("computed", &st(&with("\"\"")))).is_err());
    assert!(ok(member("computed", &st(&with("1")))).is_err());
    let other = with("\"a.js\"").replace("\"by\":\"node\"", "\"by\":\"program\"").replace("\"node\":true", "\"node\":false");
    assert!(ok(member("computed", &st(&other))).is_err());
    // the class unread is read beside flag, preload and environment
    assert_eq!(
        ok(member("computed", &w(&format!("{{\"class\":\"unread\",\"file\":\"YQ==\",\"form\":\"--frozen-intrinsics\",\"seen\":\"shown\",\"shows\":\"hook\",\"starts\":[{e}]}}")))),
        Ok(Road::Computed)
    );
}

// ---- the decided goal for the makers (K4) ----

#[test]
fn k01_decided_goals_list_source_paths_only() {
    let pinned = load::read_pinned(&folder()).unwrap();
    let t = read_tables(&folder(), &pinned).unwrap();
    let i = input(vec![
        file(".nvmrc", "24.11.1\n"),
        file("a.cjs", "x;\n"),
        file("b.mjs", "x;\n"),
        file("c.jsx", "x;\n"),
        file("notes.txt", "x\n"),
    ]);
    let trees = load::Trees { names: Names { member_names: vec![], extra_keys: vec![] }, first: vec![] };
    // RESTATED (the listing is asked first): the three source paths carry no parse record, the listing's reason 2,
    // so none has a decided goal; the computed road's outcome for each is unchanged
    let got = decided_goals(&i, &trees, &t);
    assert_eq!(got, vec![]);
    assert_eq!(
        super::goal::computed(&i, &trees, &t).0,
        vec![
            (b"a.cjs".to_vec(), SCRIPT),
            (b"b.mjs".to_vec(), MODULE),
            (b"c.jsx".to_vec(), two(arm("unregisteredSuffix", vec![]))),
        ]
    );
}

/// THE LISTING IS ASKED FIRST: a source path the listing lists by reasons 1 to 6 is given no decided goal (written
/// before the code: an over-bound `.cjs`, a `.mjs` of another mode, a `.js` that is not UTF-8, beside one decided).
#[test]
fn k02_decided_goals_ask_the_listing_first() {
    let pinned = load::read_pinned(&folder()).unwrap();
    let t = read_tables(&folder(), &pinned).unwrap();
    let mut big = file("big.cjs", &"x".repeat(100));
    if let Entry::File { bytes, .. } = &mut big.1 {
        bytes.push(b'\n');
    }
    let bad = (b"bad.js".to_vec(), Entry::File { mode: FileMode::Regular, bytes: b"x\xff;\n".to_vec(), records: Records::Zero });
    // a.cjs with its one record (the listing reads it: no reason 1 to 6); n.cjs with none (reason 2)
    let rec = load::ParseRecord {
        diagnostics: vec![],
        error_marks: vec![],
        missing_nodes: vec![],
        line_starts: vec![0],
        depth: 0,
        positions: vec![0, 2],
    };
    let a = (b"a.cjs".to_vec(), Entry::File { mode: FileMode::Regular, bytes: b"x;\n".to_vec(), records: Records::One(rec) });
    let i = input(vec![file(".nvmrc", "24.11.1\n"), a, file("n.cjs", "x;\n"), big, other("o.mjs"), bad]);
    let trees = load::Trees { names: Names { member_names: vec![], extra_keys: vec![] }, first: vec![] };
    assert_eq!(decided_goals(&i, &trees, &t), vec![(b"a.cjs".to_vec(), SCRIPT)]);
}

// ---- written AFTER the code, from the first run of the rows (the compiler's escape of a leading double underscore) ----

#[test]
fn f06_a_wrapper_name_of_two_leading_underscores_as_the_compiler_writes_it() {
    let class = |written: &str| {
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ClassDeclaration", 0, 0, 0, "statements", vec![]),
            ("Identifier", 0, 6, 1, "name", vec![("escapedText", text(written))]),
        ])
    };
    assert_eq!(class("___dirname"), retry("ClassDeclaration", 0));
    assert_eq!(class("___filename"), retry("ClassDeclaration", 0));
    // the name _dirname is no wrapper name
    assert_eq!(class("_dirname"), ModuleForm::None);
}

// ---- THE SERIES: the finders' three misses and the name escape, on planted records ----

#[test]
fn f07_import_meta_at_any_depth_is_a_retry_form() {
    // function f() { return import.meta.url }
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("FunctionDeclaration", 0, 0, 0, "statements", vec![]),
            ("Block", 0, 13, 1, "body", vec![]),
            ("MetaProperty", 0, 22, 2, "statements", vec![("keywordToken", number(k("ImportKeyword")))]),
        ]),
        retry("MetaProperty", 22)
    );
    // a sure form elsewhere in the file is still named first
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("FunctionDeclaration", 0, 0, 0, "statements", vec![]),
            ("MetaProperty", 0, 22, 1, "body", vec![("keywordToken", number(k("ImportKeyword")))]),
            ("ExportDeclaration", 0, 40, 0, "statements", vec![]),
        ]),
        sure("ExportDeclaration", 40)
    );
}

#[test]
fn f08_a_wrapper_name_bound_by_a_pattern_at_any_depth() {
    // const { module } = x;   const { a: { exports } } = x;   const { module: m } = x;   const [require] = y;
    let pattern = |inner: Vec<Spec<'static>>| {
        let mut v: Vec<Spec> = vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", fl("Const"), 0, 1, "declarationList", vec![]),
            ("VariableDeclaration", 0, 6, 2, "declarations", vec![]),
        ];
        v.extend(inner);
        form_of(v)
    };
    let id = |s: &'static str| vec![("escapedText", text(s))];
    assert_eq!(
        pattern(vec![
            ("ObjectBindingPattern", 0, 6, 3, "name", vec![]),
            ("BindingElement", 0, 8, 4, "elements", vec![]),
            ("Identifier", 0, 8, 5, "name", id("module")),
        ]),
        retry("VariableDeclarationList", 0)
    );
    assert_eq!(
        pattern(vec![
            ("ObjectBindingPattern", 0, 6, 3, "name", vec![]),
            ("BindingElement", 0, 8, 4, "elements", vec![]),
            ("Identifier", 0, 8, 5, "propertyName", id("a")),
            ("ObjectBindingPattern", 0, 11, 5, "name", vec![]),
            ("BindingElement", 0, 13, 7, "elements", vec![]),
            ("Identifier", 0, 13, 8, "name", id("exports")),
        ]),
        retry("VariableDeclarationList", 0)
    );
    // a property name binds nothing, nor does an initializer
    assert_eq!(
        pattern(vec![
            ("ObjectBindingPattern", 0, 6, 3, "name", vec![]),
            ("BindingElement", 0, 8, 4, "elements", vec![]),
            ("Identifier", 0, 8, 5, "propertyName", id("module")),
            ("Identifier", 0, 16, 5, "name", id("m")),
            ("Identifier", 0, 20, 5, "initializer", id("require")),
        ]),
        ModuleForm::None
    );
    assert_eq!(
        pattern(vec![
            ("ArrayBindingPattern", 0, 6, 3, "name", vec![]),
            ("BindingElement", 0, 7, 4, "elements", vec![]),
            ("Identifier", 0, 7, 5, "name", id("require")),
        ]),
        retry("VariableDeclarationList", 0)
    );
    // under var: no form
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableStatement", 0, 0, 0, "statements", vec![]),
            ("VariableDeclarationList", 0, 0, 1, "declarationList", vec![]),
            ("VariableDeclaration", 0, 4, 2, "declarations", vec![]),
            ("ArrayBindingPattern", 0, 4, 3, "name", vec![]),
            ("BindingElement", 0, 5, 4, "elements", vec![]),
            ("Identifier", 0, 5, 5, "name", id("require")),
        ]),
        ModuleForm::None
    );
}

#[test]
fn f09_an_export_modifier_on_any_top_level_statement_is_sure() {
    // export interface I {}   (a kind the finder named no list for before)
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("InterfaceDeclaration", 0, 0, 0, "statements", vec![]),
            ("ExportKeyword", 0, 0, 1, "modifiers", vec![]),
        ]),
        sure("ExportKeyword", 0)
    );
    // an ExportKeyword on a node not directly under the source file is no form
    assert_eq!(
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("Block", 0, 0, 0, "statements", vec![]),
            ("VariableStatement", 0, 2, 1, "statements", vec![]),
            ("ExportKeyword", 0, 2, 2, "modifiers", vec![]),
        ]),
        ModuleForm::None
    );
}

#[test]
fn f10_the_name_escape_once_for_every_name_compared() {
    let class = |written: &str| {
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ClassDeclaration", 0, 0, 0, "statements", vec![]),
            ("Identifier", 0, 6, 1, "name", vec![("escapedText", text(written))]),
        ])
    };
    // the source's __dirname, as the compiler writes it
    assert_eq!(class("___dirname"), retry("ClassDeclaration", 0));
    // the source's ___dirname (three underscores), written with four: it reads back ___dirname, no wrapper name
    assert_eq!(class("____dirname"), ModuleForm::None);
    assert_eq!(class("____filename"), ModuleForm::None);
    let named = |written: &str| {
        form_of(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
            ("Identifier", 0, 0, 1, "expression", vec![("escapedText", text(written))]),
        ])
    };
    assert_eq!(named("await"), retry("Identifier", 0));
    assert_eq!(named("___await"), ModuleForm::None);
}

// ---- THE SERIES: the kernel's table is the Lean table, every input combination ----

/// grammar/TsGoal.lean's `goalOf`, transcribed AS TEST DATA: every combination of the table's finite arguments (the
/// path's eight suffixes; the walk's eight readings; the three module forms; the two Annex B values; the three
/// Detects and three Strips values; the four starts), one line each, printed by Lean itself (the tracked
/// grammar/TsGoalTable.lean's `main` over the Lean file's own `goalOf`) and kept beside this file.
const LEAN_TABLE: &str = include_str!("goal_of_table.txt");

fn render(o: &GoalOutcome) -> String {
    let arg = |c: &CaseArg| match c {
        CaseArg::Arm(w, ms) => {
            let mut s = w.to_string();
            for (k, v) in ms {
                s.push(' ');
                s.push_str(k);
                s.push('=');
                match v {
                    ArgValue::Path(p) => s.push_str(&String::from_utf8_lossy(p)),
                    ArgValue::Word(x) => s.push_str(x),
                    ArgValue::Offset(n) => s.push_str(&n.to_string()),
                }
            }
            s
        }
        CaseArg::Text(x) => format!("text {x}"),
    };
    match o {
        GoalOutcome::Decided(Goal::Script) => "decided script".into(),
        GoalOutcome::Decided(Goal::Module) => "decided module".into(),
        GoalOutcome::Case(GoalCase::TwoTrees(c)) => format!("twoTrees {}", arg(c)),
        GoalOutcome::Case(GoalCase::OutsideText(c)) => format!("outsideText {}", arg(c)),
    }
}

#[test]
fn t01_the_kernel_table_is_the_lean_table_at_every_input() {
    let tri = |w: &str| match w {
        "yes" => Tri::Yes,
        "no" => Tri::No,
        _ => Tri::Unknown,
    };
    let mut n = 0;
    for line in LEAN_TABLE.lines() {
        let (args, want) = line.split_once(" => ").unwrap();
        let a: Vec<&str> = args.split('|').collect();
        assert_eq!(a.len(), 7, "{line}");
        let path = format!("p/x{}", a[0]);
        let pkg = match a[1] {
            "present module" => near("p/package.json", present("module")),
            "present commonjs" => near("p/package.json", present("commonjs")),
            "present other" => near("p/package.json", present("esm")),
            "absent" => near("p/package.json", PkgRead::Absent),
            "failed" => near("p/package.json", PkgRead::Failed),
            "notRegular" => near("p/package.json", PkgRead::NotRead),
            "nodeModules" => PkgFind::NodeModules,
            "noneToRoot" => PkgFind::NoneToRoot,
            x => panic!("{x}"),
        };
        let form = match a[2] {
            "none" => ModuleForm::None,
            "sure" => sure("ExportDeclaration", 5),
            "retry" => retry("AwaitExpression", 6),
            x => panic!("{x}"),
        };
        let annex = match a[3] {
            "none" => None,
            "at" => Some(7),
            x => panic!("{x}"),
        };
        let start = match a[6] {
            "none" => Start::None,
            "flag" => Start::Flag(b"Dockerfile".to_vec()),
            "hook" => Start::Hook(b"Procfile".to_vec(), None),
            "hookCode" => Start::Hook(b"src/h.js".to_vec(), Some(9)),
            x => panic!("{x}"),
        };
        let f = Facts { detects: tri(a[4]), strips: tri(a[5]), start };
        assert_eq!(render(&goal_of(path.as_bytes(), &pkg, &form, annex, &f)), want, "at {args}");
        n += 1;
    }
    // 8 suffixes x 8 readings x 3 forms x 2 Annex B values x 3 x 3 table values x 4 starts
    assert_eq!(n, 8 * 8 * 3 * 2 * 3 * 3 * 4);
    println!("t01: the kernel's table and the Lean goalOf agree at all {n} input combinations");
}

// ---- THE SERIES: the copies of the five landed files held equal ----

#[test]
fn c01_the_computed_folder_holds_the_landed_five_byte_for_byte() {
    let landed = folder().parent().unwrap().parent().unwrap().join("js-planted-pinned/pinned");
    let five = ["DOUBLE-HELD.json", "ERROR-FLAG.json", "JS-HEAD.json", "MEMBERS-UNREAD.json", "ZERO-WIDTH-KINDS.json"];
    for n in five {
        assert_eq!(std::fs::read(folder().join(n)).unwrap(), std::fs::read(landed.join(n)).unwrap(), "{n} differs");
    }
    // the computed folder holds the five, the twelve data files and the manifest, and nothing else
    let mut names: Vec<String> =
        std::fs::read_dir(folder()).unwrap().map(|e| e.unwrap().file_name().into_string().unwrap()).collect();
    names.sort();
    let mut want: Vec<String> = five.iter().map(|s| s.to_string()).collect();
    want.extend(
        [
            "BASE-IMAGES.json",
            "DETECT-RELEASES.json",
            "ENV-NAMES.json",
            "HOOK-FORMS.json",
            "MANAGER-SETTINGS.json",
            "MANIFEST.json",
            "MODULE-FORMS.json",
            "NODE-ITSELF.json",
            "SHELL.json",
            "START-FORMS.json",
            "STARTS.json",
            "TEST-FILES.json",
            "TYPES-RELEASES.json",
        ]
        .iter()
            .map(|s| s.to_string()),
    );
    want.sort();
    assert_eq!(names, want);
}

// ---- THE SERIES: the kernel's walk is grammar/TsGoal.lean's nearestReading ----

/// TsGoal.lean's `nearestReading`, transcribed: a node_modules segment; else the chain of candidates (the file's
/// folder, then each folder above, to the root), the first the walk reads anything at decides (`readAt`: an entry at
/// it, read when its own path has no fault of form (TsIngest's `pathFault`) and it is a file of a regular mode
/// within the bound, else notRegular; or a path under it, notRegular).
fn lean_walk(i: &Input, p: &str) -> PkgFind {
    let segs: Vec<&str> = p.split('/').collect();
    if segs.contains(&"node_modules") {
        return PkgFind::NodeModules;
    }
    let dirs = &segs[..segs.len() - 1];
    for k in (0..=dirs.len()).rev() {
        let mut q: Vec<&str> = dirs[..k].to_vec();
        q.push("package.json");
        let q = q.join("/");
        let entry = i.entries.iter().find(|(x, _)| x.as_slice() == q.as_bytes());
        let under = format!("{q}/");
        let folder = i.entries.iter().any(|(x, _)| x.starts_with(under.as_bytes()));
        let read = match entry {
            Some((_, Entry::File { mode, bytes, .. }))
                if !lean_fault(i, q.as_bytes())
                    && matches!(mode, FileMode::Regular | FileMode::Executable)
                    && bytes.len() <= i.bounds.file_bytes =>
            {
                match super::pkg::read_package_json(i.bounds.json_depth, bytes) {
                    super::pkg::PkgOutcome::Present(s) => PkgRead::Present(s),
                    super::pkg::PkgOutcome::Absent => PkgRead::Absent,
                    super::pkg::PkgOutcome::Failed(_) => PkgRead::Failed,
                }
            }
            Some(_) => PkgRead::NotRead,
            None if folder => PkgRead::NotRead,
            None => continue,
        };
        return PkgFind::Nearest { path: q.into_bytes(), read };
    }
    PkgFind::NoneToRoot
}

/// TsIngest's `FaultHolds`, its seven faults transcribed: over the path bound, absolute, a bad segment, a zero byte,
/// a backslash, not UTF-8, a proper prefix of another path ending at a segment.
fn lean_fault(i: &Input, q: &[u8]) -> bool {
    let mut under = q.to_vec();
    under.push(b'/');
    q.len() > i.bounds.path_bytes
        || q.first() == Some(&b'/')
        || q.split(|&c| c == b'/').any(|s| s.is_empty() || s == b"." || s == b"..")
        || q.contains(&0)
        || q.contains(&b'\\')
        || std::str::from_utf8(q).is_err()
        || i.entries.iter().any(|(x, _)| x.starts_with(&under))
}

#[test]
fn w01_the_walk_matches_the_lean_walk() {
    let trees: Vec<Vec<(Vec<u8>, Entry)>> = vec![
        // the acceptance's package.json rows, their trees
        vec![file("a.js", "x;\n"), file("package.json", "{\"type\": \"module\"}\n")],
        vec![file("a.js", "x;\n"), file("b.js", "x;\n"), file("package.json", "{\"type\": \"commonjs\"}\n")],
        vec![file("a.js", "x;\n"), file("package.json", "{\"type\": \"esm\"}\n")],
        vec![file("s1/a.js", "x;\n"), file("s1/package.json", "[1\n"), file("s3/a.js", "x;\n"), file("s3/package.json", "[]\n")],
        vec![
            file("d2/a.js", "x;\n"),
            other("d2/package.json"),
            file("d4/a.js", "x;\n"),
            file("d4/package.json/x.txt", "x\n"),
            file("package.json", "{\"type\": \"commonjs\"}\n"),
        ],
        vec![file("a.js", "x;\n"), file("package.json", &format!("{{\"type\": \"module\", \"d\": \"{}\"}}\n", "x".repeat(70)))],
        vec![file("a.js", "x;\n"), file("package.json", "{\"name\": \"app\"}\n")],
        vec![file("src/a.js", "x;\n"), file("src/b.ts", "x;\n")],
        vec![file("node_modules/x/index.js", "x;\n"), file("node_modules/x/package.json", "{}\n"), file("package.json", "{}\n")],
        vec![
            file("a.js", "x;\n"),
            file("package.json", "{\"type\": \"esm\"}\n"),
            file("sub/a.js", "x;\n"),
            file("sub/package.json", "{\"type\": \"module\"}\n"),
            file("sub2/a.js", "x;\n"),
            file("sub2/package.json", "{\"type\": \"cjs\"}\n"),
        ],
        // planted: two package.json files on one chain (the nearer decides)
        vec![
            file("package.json", "{\"type\": \"commonjs\"}\n"),
            file("a/package.json", "{\"type\": \"module\"}\n"),
            file("a/b/c/d.js", "x;\n"),
        ],
        // planted: one off the chain (a sibling folder's; it changes nothing)
        vec![file("package.json", "{\"type\": \"commonjs\"}\n"), file("other/package.json", "{\"type\": \"module\"}\n"), file("a/d.js", "x;\n")],
        // planted: a folder named package.json on the chain
        vec![file("package.json", "{\"type\": \"module\"}\n"), file("a/package.json/k.txt", "x\n"), file("a/d.js", "x;\n")],
        // planted: a package.json stating module that is also a prefix of another path (its own path has a fault of
        // form, the listing's reason 1): not read
        vec![
            file("a/package.json", "{\"type\": \"module\"}\n"),
            file("a/package.json/x", "x\n"),
            file("a/s.js", "x;\n"),
        ],
    ];
    let want = [
        ("a/b/c/d.js", near("a/package.json", present("module"))),
        ("a/d.js", near("package.json", present("commonjs"))),
        ("a/d.js", near("a/package.json", PkgRead::NotRead)),
        ("a/s.js", near("a/package.json", PkgRead::NotRead)),
    ];
    let mut n = 0;
    for (k, t) in trees.into_iter().enumerate() {
        let i = input(t);
        for (p, _) in &i.entries {
            if !p.ends_with(b".js") && !p.ends_with(b".ts") {
                continue;
            }
            let ps = std::str::from_utf8(p).unwrap();
            assert_eq!(nearest(&i, ps), lean_walk(&i, ps), "tree {k} path {ps}");
            n += 1;
            if k >= 10 {
                assert_eq!(nearest(&i, ps), want[k - 10].1, "planted tree {k}");
            }
        }
    }
    assert_eq!(n, 20);
}

// ---- the hook MENTION and the test files (written by hand from the plan's rows before the code) ----

fn hooks() -> HookForms {
    HookForms::from_bytes(&data("HOOK-FORMS.json"), &kind).unwrap()
}

/// Several planted records over ONE names line, each by its path, each kind given the PINNED table's number for
/// its name (the computed road reads the pinned kinds).
fn planted_many(files: Vec<(&str, Vec<Spec>)>, pinned: &load::Pinned) -> load::Trees {
    let mut all: Vec<Spec> = Vec::new();
    let mut cuts = Vec::new();
    for (p, spec) in files {
        let base = all.len() as i64;
        let n = spec.len();
        for (kn, f, st, parent, m, x) in spec {
            all.push((kn, f, st, if parent < 0 { -1 } else { parent + base }, m, x));
        }
        cuts.push((p, base as usize, n));
    }
    let (nodes, names) = planted(all);
    let first = cuts
        .into_iter()
        .map(|(p, b, n)| {
            let ns: Vec<Node> = nodes[b..b + n]
                .iter()
                .cloned()
                .map(|mut x| {
                    x.parent = x.parent.map(|q| q - b);
                    x.kind = pinned.kind_number(KIND_NAMES[x.kind - 700]).unwrap();
                    x
                })
                .collect();
            (p.as_bytes().to_vec(), ns)
        })
        .collect();
    load::Trees { names, first }
}

/// `require.extensions['.x'] = f;` with the access at `at`.
fn ext_write(at: usize) -> Vec<Spec<'static>> {
    vec![
        ("SourceFile", 0, 0, -1, "", vec![]),
        ("ExpressionStatement", 0, at, 0, "statements", vec![]),
        ("BinaryExpression", 0, at, 1, "expression", vec![]),
        ("ElementAccessExpression", 0, at, 2, "left", vec![]),
        ("PropertyAccessExpression", 0, at, 3, "expression", vec![]),
        ("Identifier", 0, at, 4, "expression", vec![("escapedText", text("require"))]),
        ("Identifier", 0, at + 8, 4, "name", vec![("escapedText", text("extensions"))]),
        ("StringLiteral", 0, at + 19, 3, "argumentExpression", vec![("text", text(".x"))]),
    ]
}

/// A load's text one folder up, built from its parts.
fn up(rest: &str) -> String {
    ["..", rest].join("/")
}

/// `require('<t>');` (or `import('<t>')` where `import` is true).
fn load_of(t: &str, import: bool) -> Vec<Spec<'static>> {
    vec![
        ("SourceFile", 0, 0, -1, "", vec![]),
        ("ExpressionStatement", 0, 0, 0, "statements", vec![]),
        ("CallExpression", 0, 0, 1, "expression", vec![]),
        if import {
            ("ImportKeyword", 0, 0, 2, "expression", vec![])
        } else {
            ("Identifier", 0, 0, 2, "expression", vec![("escapedText", text("require"))])
        },
        ("StringLiteral", 0, 8, 2, "arguments", vec![("text", text(t))]),
    ]
}

#[test]
fn h01_a_mention_read_or_written() {
    let h = hooks();
    let at = |spec: Vec<Spec>| {
        let (n, names) = planted(spec);
        hook_in(&Tree { nodes: &n, names: &names }, &h)
    };
    // a write through the object, and the ALIAS: the object taken into a name (only the mention is read)
    assert_eq!(at(ext_write(0)), Some((0, "requireExtensions")));
    assert_eq!(
        at(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableDeclaration", 0, 6, 0, "declarations", vec![]),
            ("Identifier", 0, 6, 1, "name", vec![("escapedText", text("ext"))]),
            ("PropertyAccessExpression", 0, 12, 1, "initializer", vec![]),
            ("Identifier", 0, 12, 3, "expression", vec![("escapedText", text("require"))]),
            ("Identifier", 0, 20, 3, "name", vec![("escapedText", text("extensions"))]),
        ]),
        Some((12, "requireExtensions"))
    );
    // the module module's members by a bound name, read and not called; by an element of a string literal
    let module_member = |m: &'static str, elem: bool| {
        let mut v: Vec<Spec> = vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableDeclaration", 0, 6, 0, "declarations", vec![]),
            ("Identifier", 0, 6, 1, "name", vec![("escapedText", text("M"))]),
            ("CallExpression", 0, 10, 1, "initializer", vec![]),
            ("Identifier", 0, 10, 3, "expression", vec![("escapedText", text("require"))]),
            ("StringLiteral", 0, 18, 3, "arguments", vec![("text", text("node:module"))]),
        ];
        if elem {
            v.push(("ElementAccessExpression", 0, 34, 0, "statements", vec![]));
            v.push(("Identifier", 0, 34, 6, "expression", vec![("escapedText", text("M"))]));
            v.push(("StringLiteral", 0, 36, 6, "argumentExpression", vec![("text", text(m))]));
        } else {
            v.push(("PropertyAccessExpression", 0, 34, 0, "statements", vec![]));
            v.push(("Identifier", 0, 34, 6, "expression", vec![("escapedText", text("M"))]));
            v.push(("Identifier", 0, 36, 6, "name", vec![("escapedText", text(m))]));
        }
        v
    };
    for (m, f) in [("_extensions", "moduleExtensions"), ("_load", "moduleLoad"), ("_resolveFilename", "moduleResolveFilename"), ("register", "register"), ("registerHooks", "registerHooks")] {
        assert_eq!(at(module_member(m, false)), Some((34, f)), "{m}");
        assert_eq!(at(module_member(m, true)), Some((34, f)), "{m}");
    }
    // the same member names on another object are no mention
    let mut other = module_member("register", false);
    other[2] = ("Identifier", 0, 6, 1, "name", vec![("escapedText", text("x"))]);
    assert_eq!(at(other), None);
    // a name imported from 'module' or destructured from its require: the binding is the mention
    assert_eq!(
        at(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("VariableDeclaration", 0, 6, 0, "declarations", vec![]),
            ("ObjectBindingPattern", 0, 6, 1, "name", vec![]),
            ("BindingElement", 0, 8, 2, "elements", vec![]),
            ("Identifier", 0, 8, 3, "name", vec![("escapedText", text("registerHooks"))]),
            ("CallExpression", 0, 26, 1, "initializer", vec![]),
            ("Identifier", 0, 26, 5, "expression", vec![("escapedText", text("require"))]),
            ("StringLiteral", 0, 34, 5, "arguments", vec![("text", text("module"))]),
        ]),
        Some((8, "registerHooks"))
    );
    assert_eq!(
        at(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("ImportDeclaration", 0, 0, 0, "statements", vec![]),
            ("ImportClause", 0, 7, 1, "importClause", vec![]),
            ("NamedImports", 0, 7, 2, "namedBindings", vec![]),
            ("ImportSpecifier", 0, 9, 3, "elements", vec![]),
            ("Identifier", 0, 9, 4, "name", vec![("escapedText", text("register"))]),
            ("StringLiteral", 0, 25, 1, "moduleSpecifier", vec![("text", text("node:module"))]),
        ]),
        Some((9, "register"))
    );
    // the prototype's require; module.constructor as the module module
    assert_eq!(
        at(vec![
            ("SourceFile", 0, 0, -1, "", vec![]),
            ("PropertyAccessExpression", 0, 0, 0, "statements", vec![]),
            ("PropertyAccessExpression", 0, 0, 1, "expression", vec![]),
            ("PropertyAccessExpression", 0, 0, 2, "expression", vec![]),
            ("Identifier", 0, 0, 3, "expression", vec![("escapedText", text("module"))]),
            ("Identifier", 0, 7, 3, "name", vec![("escapedText", text("constructor"))]),
            ("Identifier", 0, 19, 2, "name", vec![("escapedText", text("prototype"))]),
            ("Identifier", 0, 29, 1, "name", vec![("escapedText", text("require"))]),
        ]),
        Some((0, "prototypeRequire"))
    );
    // a load's text, by the four forms
    let (n, names) = planted(load_of(&up("test/setup"), false));
    assert_eq!(loads_in(&Tree { nodes: &n, names: &names }, &h), vec![up("test/setup")]);
    let (n, names) = planted(load_of(&up("spec/x.js"), true));
    assert_eq!(loads_in(&Tree { nodes: &n, names: &names }, &h), vec![up("spec/x.js")]);
    let (n, names) = planted(vec![
        ("SourceFile", 0, 0, -1, "", vec![]),
        ("ExportDeclaration", 0, 0, 0, "statements", vec![]),
        ("StringLiteral", 0, 14, 1, "moduleSpecifier", vec![("text", text("./x"))]),
    ]);
    assert_eq!(loads_in(&Tree { nodes: &n, names: &names }, &h), vec!["./x".to_string()]);
}

#[test]
fn h02_test_files_passed_over_unless_named() {
    // the closed rule
    for p in ["test/setup.js", "a/tests/x.js", "__tests__/x.js", "spec/x.js", "src/hooks.test.js", "src/x.spec.ts"] {
        assert!(is_test_file(p.as_bytes()), "{p}");
    }
    for p in ["src/testing/util.js", "src/test.js", "contest/x.js", "src/spec.js", "a.js"] {
        assert!(!is_test_file(p.as_bytes()), "{p}");
    }
    assert!(load_names(&up("test/setup"), b"test/setup.js"));
    assert!(load_names("./setup", b"test/setup.js"));
    assert!(load_names("./setup.js", b"test/setup.js"));
    assert!(!load_names("./other", b"test/setup.js"));
    let pinned = load::read_pinned(&folder()).unwrap();
    let t = read_tables(&folder(), &pinned).unwrap();
    let run = |files: Vec<(&str, Vec<Spec>)>, extra: Vec<&str>| {
        let mut es = vec![file(".nvmrc", "24.11.1\n"), file("a.js", "x;\n"), file("package.json", "{\"name\": \"app\"}\n")];
        for (p, _) in &files {
            es.push(file(p, "x;\n"));
        }
        for p in extra {
            es.push(file(p, "x;\n"));
        }
        let i = input(es);
        let trees = planted_many(files, &pinned);
        let (out, m) = super::goal::computed(&i, &trees, &t);
        let hook = out.iter().find_map(|(_, o)| match o {
            GoalOutcome::Case(GoalCase::TwoTrees(CaseArg::Arm("startHook", ms))) => Some(ms.clone()),
            _ => None,
        });
        (m.hook_met, m.hooks_passed_over, hook)
    };
    let held = |f: &str, at: usize| Some(vec![("file", path(f)), ("offset", ArgValue::Offset(at))]);
    // test/setup.js named by nothing: passed over, the count 1
    assert_eq!(run(vec![("test/setup.js", ext_write(0))], vec![]), (HookMet::NotMet, 1, None));
    // the same with src/server.js loading the test folder's setup one folder up: withheld
    assert_eq!(
        run(vec![("src/server.js", load_of(&up("test/setup"), false)), ("test/setup.js", ext_write(0))], vec![]),
        (HookMet::Met, 0, held("test/setup.js", 0))
    );
    // loaded as ./setup only from a file beside it in the test folder: passed over
    assert_eq!(run(vec![("test/run.js", load_of("./setup", false)), ("test/setup.js", ext_write(0))], vec![]), (HookMet::NotMet, 1, None));
    // a test file by its name; a folder holding no segment of the rule
    assert_eq!(run(vec![("src/hooks.test.js", ext_write(0))], vec![]), (HookMet::NotMet, 1, None));
    assert_eq!(run(vec![("src/testing/util.js", ext_write(0))], vec![]), (HookMet::Met, 0, held("src/testing/util.js", 0)));
    // spec/x.js with lib/a.js importing spec/x.js one folder up: withheld
    assert_eq!(
        run(vec![("lib/a.js", load_of(&up("spec/x.js"), true)), ("spec/x.js", ext_write(0))], vec![]),
        (HookMet::Met, 0, held("spec/x.js", 0))
    );
    // one passed over and one not: the count and the withholding file both
    assert_eq!(
        run(vec![("src/h.js", ext_write(5)), ("test/setup.js", ext_write(0))], vec![]),
        (HookMet::Met, 1, held("src/h.js", 5))
    );
}

#[test]
fn r05_the_start_arms_held_to_the_member() {
    let ok = |hook_met: &str, st: &str, c: &str| {
        let r = format!(
            "{{\"goals\":{{\"files\":{{{}}},\"hook_met\":\"{hook_met}\",\"hooks_passed_over\":0,\"locks_unread\":[],\"road\":\"computed\",\"root_none\":false,\"run_scripts_beside\":[],\"start\":{st},\"starts_below_root\":0}},\"paths\":[{{\"answer\":{{\"name\":\"listed\",\"reason\":{{\"c\":{c},\"name\":\"moduleGoalTwoTrees\"}}}},\"path\":\"YS5qcw==\"}}],\"reading\":\"paths\"}}\n",
            files_json()
        );
        read_back(r.as_bytes(), Some(&held()))
    };
    let e = "{\"by\":\"node\",\"file\":\"UHJvY2ZpbGU=\",\"node\":true,\"place\":\"procfileWeb\",\"program\":\"node\"}";
    let shown = |shows: &str, class: &str| {
        format!("{{\"class\":\"{class}\",\"file\":\"UHJvY2ZpbGU=\",\"form\":\"x\",\"seen\":\"shown\",\"shows\":\"{shows}\",\"starts\":[{e}]}}")
    };
    let hook_start = "{\"arm\":\"startHook\",\"file\":\"UHJvY2ZpbGU=\"}";
    let flag_start = "{\"arm\":\"startFlag\",\"file\":\"UHJvY2ZpbGU=\"}";
    let hook_code = "{\"arm\":\"startHook\",\"file\":\"YS5qcw==\",\"offset\":3}";
    // RIGHT: the start's arm under the start that shows it; the code's arm where hook_met is met
    assert_eq!(ok("notMet", &shown("hook", "unread"), hook_start), Ok(Road::Computed));
    assert_eq!(ok("notMet", &shown("flag", "flag"), flag_start), Ok(Road::Computed));
    assert_eq!(ok("met", "{\"seen\":\"none\"}", hook_code), Ok(Road::Computed));
    // WRONG ON PURPOSE, the start's way: no start shown; shows the other arm; another file
    assert!(ok("notMet", "{\"seen\":\"none\"}", hook_start).is_err());
    assert!(ok("met", "{\"seen\":\"none\"}", hook_start).is_err());
    assert!(ok("notMet", &shown("flag", "flag"), hook_start).is_err());
    assert!(ok("notMet", &shown("hook", "unread"), flag_start).is_err());
    assert!(ok("notMet", &format!("{{\"seen\":\"shown\",\"shows\":\"none\",\"starts\":[{e}]}}"), flag_start).is_err());
    assert!(ok("notMet", &shown("hook", "unread"), "{\"arm\":\"startHook\",\"file\":\"YS5qcw==\"}").is_err());
    // WRONG ON PURPOSE, the code's way: a mention's arm where hook_met is not met
    assert!(ok("notMet", "{\"seen\":\"none\"}", hook_code).is_err());
    assert!(ok("notMet", &shown("hook", "unread"), hook_code).is_err());
    // another arm is not held
    assert_eq!(ok("notMet", "{\"seen\":\"none\"}", "{\"arm\":\"annexB\",\"offset\":3}"), Ok(Road::Computed));
}
