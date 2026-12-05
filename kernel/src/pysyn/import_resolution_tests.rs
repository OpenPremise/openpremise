//! The real module-name and import-target makers, handed a listing and one import fact.

use super::imports::{GAP, IMPORT, IMPORT_TARGET, MODULE_SHADOWED, text};
use crate::eval::kinds::{self, Entry, KindList};
use crate::json::{self, Value};
use crate::pysyn::modules::{self, STRING_CAP, val};
use crate::trunk::declared_form::Notes;
use crate::trunk::step::{
    self, Caps, Entries, Handed, Input, Made, Member, Optional, PyFile, PyInput, Status,
};

const SNAPSHOT: &[u8] = br#"{"schema":"assure.py-ast-snapshot/v2","python":"3.14.8","python_implementation":"CPython","files":{},"files_path_form":[],"walk_left_out":{"symlinks":0,"under_pycache":0,"not_regular":0,"folders_with_no_listed_file":0}}"#;

fn string(s: &str) -> Value {
    Value::Str(s.to_string())
}

const SYN_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/SYN-KINDS.json"));
const TRUNK_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/TRUNK-KINDS.json"));
const PYSYN_KINDS: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/vocab/PYSYN-KINDS.json"));
const MODULE_OWN_NAMES: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/src/pysyn/tables/3.14.8/module-own-names.json"));

fn kinds() -> KindList {
    let entries = [SYN_KINDS, TRUNK_KINDS, PYSYN_KINDS].map(|bytes| Entry {
        sha256: crate::sha256::hex(bytes),
        bytes: bytes.to_vec(),
        open_to_served: true,
    });
    kinds::check(&entries)
        .map_err(|r| r.line())
        .expect("the vocabulary list")
}

fn input(files: &[&str], app_roots: &[&str], import_roots: Option<&[&str]>) -> Input {
    let roots = |roots: &[&str]| Value::Arr(roots.iter().map(|r| string(r)).collect());
    let mut decl = vec![("app_roots".to_string(), roots(app_roots))];
    if let Some(import_roots) = import_roots {
        decl.push(("import_roots".to_string(), roots(import_roots)));
    }
    let declaration = json::ordered(&Value::Obj(decl));
    let loaded = crate::k2::load(SNAPSHOT, &declaration)
        .map_err(|f| f.0)
        .expect("the load");
    let files = files
        .iter()
        .map(|p| PyFile {
            path: Some((*p).to_string()),
            path_byte_count: p.len() as u64,
            path_sha256: crate::sha256::hex(p.as_bytes()),
            word: "accepted".to_string(),
            line: None,
            col: None,
            warnings: 0,
        })
        .collect();
    Input::Py(PyInput {
        files,
        loaded,
        declaration_made: declaration.clone(),
        declaration,
        declaration_notes: Notes::default(),
        tables: Default::default(),
        record: Optional::NotHanded,
        pinned_interpreter_release: Optional::NotHanded,
        entries: Entries::Handed(Vec::new()),
        walk_left_out: crate::trunk::facts::walk_left_out(SNAPSHOT)
            .map_err(|failure| failure.0)
            .expect("the snapshot walk"),
    })
}

fn outputs(input: Input, site: &str, written: &str, taken: Option<&str>) -> (KindList, Vec<Made>) {
    let kinds = kinds();
    let caps = Caps::from([(STRING_CAP.to_string(), 4096)]);
    let h = Handed {
        input: &input,
        kinds: &kinds,
        caps: &caps,
        made: &[],
        prepared: &[],
    };
    let mut made = modules::make(&h).expect("the module names");
    made.extend(crate::pysyn::scopes::scopes(&h).expect("the module scopes"));
    let num = |n: &str| Value::Int(n.to_string());
    let scope = step::fact_id(
        &kinds,
        "syn.scope",
        &[string(site), num("0"), string("module")],
    )
    .expect("the scope id");
    let (level, module) = written
        .strip_prefix('.')
        .map_or(("0", written), |m| ("1", m));
    made.push(Made {
        kind: IMPORT.to_string(),
        status: Status::Known,
        values: modules::operands(&kinds, IMPORT)
            .expect("the import operands")
            .into_iter()
            .map(|name| match name {
                "path" => string(site),
                "node" | "line" | "end_line" => num("1"),
                "col" => num("0"),
                "end_col" => num("10"),
                "scope" => string(&scope),
                "form" => string(if taken.is_some() {
                    "from_import"
                } else {
                    "import"
                }),
                "module" | "dotted" if !module.is_empty() => string(module),
                "level" => num(level),
                "imported" => taken.map(string).unwrap_or(Value::Null),
                "parts" => num("1"),
                "language" => string("python"),
                _ => Value::Null,
            })
            .collect(),
    });
    let out = super::imports::make(&Handed { made: &made, ..h }).expect("the import target");
    (kinds, out)
}

fn local(result: (KindList, Vec<Made>), module: &str, path: &str) {
    let (kinds, out) = result;
    let target = out
        .iter()
        .find(|f| f.kind == IMPORT_TARGET)
        .expect("one import target");
    assert_eq!(target.status, Status::Known, "{out:?}");
    assert_eq!(text(&kinds, target, "module"), Some(module));
    assert_eq!(text(&kinds, target, "path"), Some(path));
    assert!(matches!(
        val(&kinds, target, "outside_input"),
        Some(Value::Bool(false))
    ));
    assert!(!out.iter().any(|f| f.kind == GAP), "{out:?}");
}

fn unread(result: (KindList, Vec<Made>), construct: &str) {
    let (kinds, out) = result;
    let target = out
        .iter()
        .find(|f| f.kind == IMPORT_TARGET)
        .expect("one import target");
    assert!(matches!(target.status, Status::Uncertain(_)), "{out:?}");
    assert!(matches!(val(&kinds, target, "path"), Some(Value::Null)));
    assert!(
        out.iter()
            .any(|f| f.kind == GAP && text(&kinds, f, "construct") == Some(construct)),
        "{out:?}"
    );
}

#[test]
fn exact_top_level_import_with_no_competing_name() {
    let files = ["start.py", "localmod.py", "examples/runner.py"];
    let roots = ["start.py", "localmod.py"];
    local(
        outputs(input(&files, &roots, None), "start.py", "localmod", None),
        "localmod",
        "localmod.py",
    );
}

#[test]
fn regular_package_import_with_unique_initializers() {
    let files = [
        "start.py",
        "localpkg/__init__.py",
        "localpkg/worker.py",
        "examples/otherpkg/__init__.py",
        "examples/otherpkg/worker.py",
    ];
    let roots = ["start.py", "localpkg"];
    local(
        outputs(
            input(&files, &roots, None),
            "start.py",
            "localpkg.worker",
            None,
        ),
        "localpkg.worker",
        "localpkg/worker.py",
    );
    local(
        outputs(
            input(&files, &roots, None),
            "localpkg/worker.py",
            ".",
            Some("worker"),
        ),
        "localpkg",
        "localpkg/__init__.py",
    );
}

#[test]
fn relative_import_keeps_its_package_while_absolute_import_has_a_competitor() {
    let files = [
        "start.py",
        "localpkg/__init__.py",
        "localpkg/worker.py",
        "examples/localpkg/__init__.py",
        "examples/localpkg/worker.py",
    ];
    let roots = ["start.py", "localpkg"];
    unread(
        outputs(
            input(&files, &roots, None),
            "start.py",
            "localpkg.worker",
            None,
        ),
        super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
    );
    local(
        outputs(
            input(&files, &roots, None),
            "localpkg/worker.py",
            ".",
            Some("worker"),
        ),
        "localpkg",
        "localpkg/__init__.py",
    );
}

#[test]
fn competitor_outside_app_roots_remains_possible_with_either_root_form() {
    let files = ["start.py", "localmod.py", "examples/launcher.py", "examples/localmod.py"];
    let roots = ["start.py", "localmod.py"];
    unread(outputs(input(&files, &roots, None), "start.py", "localmod", None),
           super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT);
    unread(outputs(input(&files, &roots, Some(&["."])), "start.py", "localmod", None),
           MODULE_SHADOWED);
}

#[test]
fn nested_candidate_without_a_top_level_module_is_not_external() {
    let files = ["start.py", "examples/localmod.py"];
    unread(outputs(input(&files, &files, None), "start.py", "localmod", None), super::imports::MODULE_BELOW_TOP);
    unread(outputs(input(&files, &["start.py"], None), "start.py", "localmod", None),
           super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT);
}

#[test]
fn unlisted_package_link_can_supersede_a_local_module() {
    let files = ["start.py", "localmod.py", "implementation/__init__.py"];
    let roots = ["start.py", "localmod.py"];
    local(outputs(input(&files, &roots, None), "start.py", "localmod", None), "localmod", "localmod.py");
    for walk in [Member::NotHanded, Member::Handed(Value::Obj(vec![
        ("symlinks".to_owned(), Value::Int("1".to_owned())),
        ("not_regular".to_owned(), Value::Int("0".to_owned())),
    ]))] {
        let Input::Py(mut p) = input(&files, &roots, None) else { unreachable!() };
        p.walk_left_out = walk;
        unread(outputs(Input::Py(p), "start.py", "localmod", None), super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT);
    }
}

#[test]
fn dotted_module_requires_the_full_regular_package_chain() {
    let files = ["start.py", "project/__init__.py", "project/inner/value.py"];
    unread(outputs(input(&files, &["start.py", "project"], Some(&["."])), "start.py", "project.inner.value", None),
           super::imports::IMPORT_OF_BARE_FOLDER);
}

#[test]
fn same_root_unread_source_still_withholds() {
    let files = ["start.py", "localpkg/__init__.py", "localpkg/worker.py"];
    unread(
        outputs(
            input(&files, &["start.py", "localpkg/worker.py"], None),
            "start.py",
            "localpkg.worker",
            None,
        ),
        super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
    );
}

#[test]
fn bare_prefix_does_not_establish_a_regular_package() {
    let files = [
        "start.py",
        "localpkg/worker.py",
        "examples/localpkg/worker.py",
    ];
    unread(
        outputs(
            input(&files, &["start.py", "localpkg"], None),
            "start.py",
            "localpkg.worker",
            None,
        ),
        super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
    );
}

#[test]
fn a_known_local_file_needs_its_package_initializer() {
    let files = ["start.py", "localpkg/worker.py"];
    unread(
        outputs(input(&files, &files, None), "start.py", "localpkg.worker", None),
        super::imports::IMPORT_OF_BARE_FOLDER,
    );
    let files = ["start.py", "localpkg/worker.py", "localpkg/__init__.py"];
    local(
        outputs(input(&files, &files, None), "start.py", "localpkg.worker", None),
        "localpkg.worker",
        "localpkg/worker.py",
    );
}

#[test]
fn two_declared_roots_remain_ambiguous() {
    let files = ["start.py", "localmod.py", "examples/localmod.py"];
    unread(
        outputs(
            input(&files, &files, Some(&[".", "examples"])),
            "start.py",
            "localmod",
            None,
        ),
        MODULE_SHADOWED,
    );
}

#[test]
fn missing_child_of_regular_package_still_withholds() {
    let files = ["start.py", "localpkg/__init__.py"];
    unread(
        outputs(
            input(&files, &["start.py", "localpkg"], None),
            "start.py",
            "localpkg.missing",
            None,
        ),
        super::imports::IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER,
    );
}

fn package_with_empty_initialiser() -> Input {
    const SNAPSHOT: &[u8] = br#"{"schema":"assure.py-ast-snapshot/v2","python":"3.14.8","python_implementation":"CPython","files":{"localpkg/__init__.py":{"bytes":0,"sha256":"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855","content_b64":"","tree":{"_type":"Module","body":[],"type_ignores":[]},"logical_line_starts":[],"outcome":{"word":"accepted","line":null,"col":null,"warnings":0}}},"files_path_form":[],"walk_left_out":{"symlinks":0,"under_pycache":0,"not_regular":0,"folders_with_no_listed_file":0}}"#;
    let files = ["start.py", "localpkg/__init__.py"];
    let Input::Py(mut hand) = input(&files, &["start.py", "localpkg"], Some(&["."])) else {
        unreachable!()
    };
    hand.loaded = crate::k2::load(SNAPSHOT, &hand.declaration_made)
        .map_err(|failure| failure.0)
        .expect("the initializer's accepted tree");
    hand.tables.insert(
        "module-own-names.json".to_string(),
        MODULE_OWN_NAMES.to_vec(),
    );
    Input::Py(hand)
}

#[test]
fn implicit_attribute_on_a_read_regular_package_does_not_need_a_child_module() {
    local(
        outputs(
            package_with_empty_initialiser(),
            "start.py",
            "localpkg",
            Some("__name__"),
        ),
        "localpkg",
        "localpkg/__init__.py",
    );
}

#[test]
fn an_absent_ordinary_package_attribute_still_needs_a_child_module() {
    unread(
        outputs(
            package_with_empty_initialiser(),
            "start.py",
            "localpkg",
            Some("missing"),
        ),
        super::imports::IMPORT_OF_MODULE_OF_INPUT_NOT_IN_FOLDER,
    );
}

#[test]
fn probable_script_directory_keeps_its_alternative_module() {
    let files = ["runner/start.py", "localmod.py", "runner/localmod.py"];
    unread(
        outputs(
            input(&files, &["runner/start.py", "localmod.py"], None),
            "runner/start.py",
            "localmod",
            None,
        ),
        super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
    );
}

#[test]
fn launcher_outside_the_read_roots_keeps_its_competing_module() {
    let files = [
        "start.py",
        "localmod.py",
        "examples/launcher.py",
        "examples/localmod.py",
    ];
    let roots = ["start.py", "localmod.py"];
    unread(
        outputs(input(&files, &roots, None), "start.py", "localmod", None),
        super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
    );
    // Naming the import root alone does not establish which launcher ran.
    unread(
        outputs(
            input(&files, &roots, Some(&["."])),
            "start.py",
            "localmod",
            None,
        ),
        MODULE_SHADOWED,
    );
}

#[test]
fn a_skipped_entry_can_hide_a_package_before_a_known_module() {
    let files = ["start.py", "localmod.py"];
    for search in [None, Some(&["."][..])] {
        local(
            outputs(input(&files, &files, search), "start.py", "localmod", None),
            "localmod",
            "localmod.py",
        );
        for count in ["symlinks", "under_pycache", "not_regular"] {
            let Input::Py(mut hand) = input(&files, &files, search) else {
                unreachable!()
            };
            let Member::Handed(Value::Obj(fields)) = &mut hand.walk_left_out else {
                unreachable!()
            };
            fields.iter_mut().find(|(key, _)| key == count).unwrap().1 = Value::Int("1".into());
            unread(
                outputs(Input::Py(hand), "start.py", "localmod", None),
                super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
            );
        }
        let Input::Py(mut hand) = input(&files, &files, search) else {
            unreachable!()
        };
        hand.walk_left_out = Member::NotHanded;
        unread(
            outputs(Input::Py(hand), "start.py", "localmod", None),
            super::imports::IMPORT_OF_UNREAD_FILE_OF_INPUT,
        );
    }
}

#[test]
fn two_read_modules_at_possible_script_starts_stay_ambiguous() {
    let files = ["runner/start.py", "localmod.py", "runner/localmod.py"];
    unread(
        outputs(
            input(&files, &files, None),
            "runner/start.py",
            "localmod",
            None,
        ),
        super::imports::MODULE_SHADOWED,
    );
}

#[test]
fn declared_application_root_resolves_repository_modules_by_their_exact_paths() {
    for (module, target, parent) in [
        (
            "albumy.utils",
            "albumy/utils.py",
            Some("albumy/__init__.py"),
        ),
        ("config", "config.py", None),
        (
            "powerdnsadmin.decorators",
            "powerdnsadmin/decorators.py",
            Some("powerdnsadmin/__init__.py"),
        ),
        ("dribdat.app", "dribdat/app.py", Some("dribdat/__init__.py")),
    ] {
        let mut files = vec!["entry.py", target];
        files.extend(parent);
        let package_or_file = target.split('/').next().expect("source path");
        let roots = ["entry.py", package_or_file];
        local(
            outputs(
                input(&files, &roots, Some(&["."])),
                "entry.py",
                module,
                None,
            ),
            module,
            target,
        );
    }
    let files = ["web/entry.py", "web/app/__init__.py"];
    local(
        outputs(
            input(&files, &["web"], Some(&["web"])),
            "web/entry.py",
            "app",
            None,
        ),
        "app",
        "web/app/__init__.py",
    );
}
