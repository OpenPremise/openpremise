import grammar.K1Spans

/-! A line-cited Lean transcription of the Rust kernel's K1 refusal texts: the table, `fill` and the row-12 variants
(kernel/src/k1/refusals.rs), Python's repr and type name (kernel/src/k1/pyrepr.rs), the text-carrying twins of
ingest's refusal path (kernel/src/k1/ingest.rs:76-113, :200-263, the file loop with each file's mode), of the parser
pins' refusals (kernel/src/k1/pins.rs:85-132) and of parse's failures, gate and split (kernel/src/k1/parse.rs:224-249,
:251-315), with the theorems that the twins return exactly where the rule-only transcriptions (grammar/K1Ingest.lean,
grammar/K1Parse.lean) do, and that on their domain their refusal objects and gap rows are K1Spec's `ingestTexts` and,
behind the pin gate, `parseTexts`. A Rust `?` is an `Option`. The table is a Lean constant of
kernel/vocab/K1-REFUSALS.json's seventeen rows (Table::load, refusals.rs:37-81, reads the file compiled in with
include_str!, refusals.rs:10, once per run, mod.rs:167; its panics are input-independent, not input shapes). The
UTF-8 decode error's text (`utf8_message`, ingest.rs:182-198) is transcribed as `utf8MessageT`, with std's
`Utf8Error` (what `from_utf8` returns: `valid_up_to`, `error_len`) as its only parameters; `utf8_message_eq` proves it
K1Spec's `utf8Message` under P-RUST-UTF8-ERROR's hypothesis. The pin refusals' JSON texts (`py_dumps_sorted`,
kernel/src/json.rs:426-430) are a parameter `dumps`, as grammar/K1Output.lean takes SHA-256 and canonical(); K1Spec
states no text for a pin refusal (its pin layer is rule and locator, `K1Spec.pinRefusals`), so behind a closed gate
the parse texts are the twin's pin texts. The correspondence is a premise (P-K1-OUTPUT-TRANSCRIPTION, re-keyed by
PREM-K1-003c). -/

namespace Assure.K1Texts

open Assure.K1Ingest (JVal get truthy asStr)
open Assure.K1Output (jv jvList jvObj)

/-! ## `jv`'s inverse

`K1Spec.Val` and `JVal` carry the same constructors, so `K1Output.jv` is a bijection; `unjv` rebuilds the `JVal`. It
is used only to read a `K1Spec.Val → String` dumps from the kernel's `JVal → String` `dumps`, so K1Spec's pin texts
(`K1Spec.pinTextsOf`, whose `dumps` is a `Val → String`) can be stated over the kernel's `dumps`. -/

mutual
/-- The inverse of `K1Output.jv`. -/
def unjv : K1Spec.Val → JVal
  | .null => .null
  | .bool b => .bool b
  | .int s => .int s
  | .str s => .str s
  | .arr a => .arr (unjvList a)
  | .obj m => .obj (unjvObj m)
def unjvList : List K1Spec.Val → List JVal
  | [] => []
  | x :: xs => unjv x :: unjvList xs
def unjvObj : List (String × K1Spec.Val) → List (String × JVal)
  | [] => []
  | (k, x) :: rest => (k, unjv x) :: unjvObj rest
end

mutual
theorem unjv_jv : ∀ v : JVal, unjv (jv v) = v
  | .null => rfl
  | .bool _ => rfl
  | .int _ => rfl
  | .str _ => rfl
  | .arr a => by simp only [jv, unjv, unjv_jvList a]
  | .obj m => by simp only [jv, unjv, unjv_jvObj m]
theorem unjv_jvList : ∀ a : List JVal, unjvList (jvList a) = a
  | [] => rfl
  | x :: xs => by simp only [jvList, unjvList, unjv_jv x, unjv_jvList xs]
theorem unjv_jvObj : ∀ m : List (String × JVal), unjvObj (jvObj m) = m
  | [] => rfl
  | (k, x) :: rest => by simp only [jvObj, unjvObj, unjv_jv x, unjv_jvObj rest]
end

/-! ## The table and `fill` (kernel/src/k1/refusals.rs) -/

/-- `Row`, refusals.rs:12-21. -/
structure Row where
  code : String
  cls : String
  rule : String
  stage : String
  expected : String
  actual : String
  locKey : String
  locator : String

/-- The rows of kernel/vocab/K1-REFUSALS.json, in their order (refusals.rs:37-81 reads them). This constant is tied to
the file by P-K1-REFUSALS-TABLE (the file's seventeen rows, in order, are this constant). -/
def table : List Row :=
  [⟨"declaration_type", "declaration_invalid", "type", "ingest", "object", "{type}", "pointer", ""⟩,
   ⟨"declaration_schema", "declaration_invalid", "const", "ingest", "assure.identity.declaration/v1", "{repr}", "pointer",
    "/schema"⟩,
   ⟨"declaration_stack", "declaration_invalid", "const", "ingest", "python/fastapi", "{repr}", "pointer", "/stack"⟩,
   ⟨"declaration_list_type", "declaration_invalid", "type", "ingest", "array", "{type}", "pointer", "/{key}"⟩,
   ⟨"declaration_required", "declaration_invalid", "required", "ingest", "{key}", "absent", "pointer", "/{key}"⟩,
   ⟨"declaration_flag", "declaration_invalid", "const", "ingest", "{want}", "{repr}", "pointer", "/{flag}"⟩,
   ⟨"declaration_sha256", "representation", "declaration_sha256", "ingest",
    "the stored raw/declaration.json digest (64 hex)", "{repr}", "pointer", "/declaration_sha256"⟩,
   ⟨"path", "representation", "path", "ingest", "a relative path with no `..`, leading `/` or NUL", "{path}", "path",
    "{path}"⟩,
   ⟨"symlink_entry", "representation", "unsupported_entry", "ingest", "mode 100644|100755", "mode 120000", "path",
    "{path}"⟩,
   ⟨"unsupported_mode", "representation", "unsupported_entry", "ingest", "mode 100644|100755", "mode {mode}", "path",
    "{path}"⟩,
   ⟨"size", "representation", "size", "ingest", "<= {bound} bytes", "{n} bytes", "path", "{path}"⟩,
   ⟨"utf8", "representation", "parse", "ingest", "UTF-8 source", "{msg}", "path", "{path}"⟩,
   ⟨"parser_pin", "parser_unavailable", "pin", "parse", "one pin for .py (grammar none) | a pin object | {want_json}",
    "no pin | {type} | {actual_json}", "pointer", "/parser_pins or /parser_pins/{i}"⟩,
   ⟨"syntax_error", "parse_error", "syntax", "parse", "a syntax tree", "{msg} at {path}:{line}", "path", "{path}"⟩,
   ⟨"value_error", "parse_error", "syntax", "parse", "a syntax tree", "{msg}", "path", "{path}"⟩,
   ⟨"recursion_error", "parse_error", "syntax", "parse", "a syntax tree", "{msg}", "path", "{path}"⟩,
   ⟨"outcome_word", "snapshot_outcome", "outcome", "parse", "{passing}", "{word}", "path", "{path}"⟩]

/-- `after.find('}')`, refusals.rs:135: the characters before the first "}" and those after it. -/
def findClose : List Char → Option (List Char × List Char)
  | [] => none
  | '}' :: r => some ([], r)
  | c :: r => (findClose r).map (fun p => (c :: p.1, p.2))

/-- `vars.iter().find(|(k, _)| *k == name)`, refusals.rs:138. -/
def lookup (vars : List (String × String)) (name : String) : Option String :=
  (vars.find? (fun kv => kv.1 == name)).map (·.2)

/-- `fill`'s loop, refusals.rs:132-153, over the template's characters (fuel: its length): text up to a "{" is copied
(:133); a "{name}" is the bound value, or itself when unbound (:135-147); an unclosed "{" copies the rest (:148-151);
the rest after the last placeholder (:154).
One pass: a value's own braces are never read. -/
def fillF (vars : List (String × String)) : Nat → List Char → List Char
  | 0, rest => rest
  | _ + 1, [] => []
  | k + 1, '{' :: r =>
    match findClose r with
    | some (name, rest) =>
      (match lookup vars (String.ofList name) with
       | some v => v.toList
       | none => '{' :: name ++ ['}']) ++ fillF vars k rest
    | none => '{' :: r
  | k + 1, c :: r => c :: fillF vars k r

/-- `fill`, refusals.rs:129-156. -/
def fill (template : String) (vars : List (String × String)) : String :=
  String.ofList (fillF vars template.toList.length template.toList)

/-- A template's segment: a literal character or a `{name}` placeholder. -/
inductive Seg where
  | lit (c : Char)
  | hole (name : List Char)

/-- A template's segments: none when a "{" is never closed (refusals.rs:148-151's case, which no reachable row
has). -/
def segsF : Nat → List Char → Option (List Seg)
  | _, [] => some []
  | 0, _ :: _ => none
  | k + 1, '{' :: r =>
    match findClose r with
    | some (name, rest) => (segsF k rest).map (Seg.hole name :: ·)
    | none => none
  | k + 1, c :: r => (segsF k r).map (Seg.lit c :: ·)

/-- The segments rendered: a literal as itself, a placeholder as its bound value, or as itself when unbound. -/
def render (vars : List (String × String)) : List Seg → List Char
  | [] => []
  | .lit c :: rest => c :: render vars rest
  | .hole name :: rest =>
    (match lookup vars (String.ofList name) with
     | some v => v.toList
     | none => '{' :: name ++ ['}']) ++ render vars rest

/-- **`fill` is the one-pass rendering** (D-c3): for a template whose every "{" is closed, `fill`'s loop inserts each
placeholder's value verbatim (a value's own braces are never re-read) and copies every other character. Proved once,
for every template and every binding. -/
theorem fillF_eq_render (vars : List (String × String)) :
    ∀ (n : Nat) (t : List Char) (ss : List Seg), segsF n t = some ss → fillF vars n t = render vars ss
  | 0, [], ss, h => by simp [segsF] at h; subst h; rfl
  | 0, _ :: _, ss, h => by simp [segsF] at h
  | n + 1, [], ss, h => by simp [segsF] at h; subst h; rfl
  | n + 1, c :: r, ss, h => by
    by_cases hc : c = '{'
    · subst hc
      simp only [segsF] at h
      simp only [fillF]
      cases hf : findClose r with
      | none => simp [hf] at h
      | some nr =>
        obtain ⟨name, rest⟩ := nr
        simp only [hf] at h ⊢
        cases hs : segsF n rest with
        | none => simp [hs] at h
        | some ss' =>
          simp only [hs, Option.map_some, Option.some.injEq] at h
          subst h
          simp only [render, fillF_eq_render vars n rest ss' hs]
    · have h' : segsF (n + 1) (c :: r) = (segsF n r).map (Seg.lit c :: ·) := by
        conv => lhs; unfold segsF
        split <;> first | rfl | simp_all
      have hf' : fillF vars (n + 1) (c :: r) = c :: fillF vars n r := by
        conv => lhs; unfold fillF
        split <;> first | rfl | simp_all
      rw [h'] at h
      cases hs : segsF n r with
      | none => simp [hs] at h
      | some ss' =>
        simp only [hs, Option.map_some, Option.some.injEq] at h
        subst h
        rw [hf', fillF_eq_render vars n r ss' hs]
        rfl

/-- `fill` through its segments, for a template that parses. -/
theorem fill_eq (template : String) (vars : List (String × String)) (ss : List Seg)
    (h : segsF template.toList.length template.toList = some ss) :
    fill template vars = String.ofList (render vars ss) := by
  unfold fill
  rw [fillF_eq_render vars _ _ ss h]

theorem segsF_lit (k : Nat) (c : Char) (r : List Char) (hc : c ≠ '{') :
    segsF (k + 1) (c :: r) = (segsF k r).map (Seg.lit c :: ·) := by
  conv => lhs; unfold segsF
  split <;> first | rfl | simp_all

theorem segsF_open (k : Nat) (r : List Char) :
    segsF (k + 1) ('{' :: r) = match findClose r with
      | some (name, rest) => (segsF k rest).map (Seg.hole name :: ·)
      | none => none := by
  conv => lhs; unfold segsF
  rfl

theorem segsF_nil (k : Nat) : segsF k [] = some [] := by cases k <;> rfl

/-- `fill` through its segments, as simp applies it: the side condition is that the template parses. -/
theorem fill_segs (template : String) (vars : List (String × String))
    (h : (segsF template.toList.length template.toList).isSome = true) :
    fill template vars = String.ofList (render vars ((segsF template.toList.length template.toList).get h)) := by
  apply fill_eq
  simp

/-- `Table::refusal`, refusals.rs:85-98: the row's object, class, rule, expected and actual filled, stage, then the
locator under its key, filled. A code with no row panics (:86-89), whatever the input: every code a call site names has a row. -/
def refusal (code : String) (vars : List (String × String)) : Option JVal :=
  (table.find? (fun r => r.code == code)).map fun r =>
    .obj [("class", .str r.cls), ("rule", .str r.rule), ("expected", .str (fill r.expected vars)),
      ("actual", .str (fill r.actual vars)), ("stage", .str r.stage), (r.locKey, .str (fill r.locator vars))]

/-- `variant`, refusals.rs:124-127: the k-th `sep`-separated part of the text, clamped to the last part. -/
def variant (text sep : String) (k : Nat) : String :=
  let parts := text.splitOn sep
  parts.getD (min k (parts.length - 1)) ""

/-- `Table::refusal_variant`, refusals.rs:107-120: as `refusal`, with `expected` and `actual` their k-th " | " part and
the locator its k-th " or " part (clamped), each then filled. A code with no row panics (:108-111). -/
def refusalVariant (code : String) (k : Nat) (vars : List (String × String)) : Option JVal :=
  (table.find? (fun r => r.code == code)).map fun r =>
    .obj [("class", .str r.cls), ("rule", .str r.rule), ("expected", .str (fill (variant r.expected " | " k) vars)),
      ("actual", .str (fill (variant r.actual " | " k) vars)), ("stage", .str r.stage),
      (r.locKey, .str (fill (variant r.locator " or " k) vars))]

/-! ## repr and type names (kernel/src/k1/pyrepr.rs) -/

/-- `type_name`, pyrepr.rs:13-22. -/
def typeName : JVal → String
  | .null => "NoneType"
  | .bool _ => "bool"
  | .int _ => "int"
  | .str _ => "str"
  | .arr _ => "list"
  | .obj _ => "dict"

/-- `str_repr`, pyrepr.rs:26-49: exit 2 on a non-ASCII str (:27-29); the quote (:30); each character as the match at
:33-44 writes it, K1Spec's `reprChar` (`format!("\\x{:02x}")` is `hex2`). -/
def strRepr (s : String) : Option String :=
  if !K1Ingest.isAscii s then none
  else
    let q := if s.toList.contains '\'' && !s.toList.contains '"' then '"' else '\''
    some (String.ofList (q :: s.toList.flatMap (K1Spec.reprChar q) ++ [q]))

mutual
/-- `repr_value`, pyrepr.rs:60-82. -/
def reprValue : JVal → Option String
  | .null => some "None"
  | .bool b => some (if b then "True" else "False")
  | .int d => some d
  | .str s => strRepr s
  | .arr a => (reprList a).map (fun parts => "[" ++ ", ".intercalate parts ++ "]")
  | .obj m => (reprObj m).map (fun parts => "{" ++ ", ".intercalate parts ++ "}")

/-- The array loop, pyrepr.rs:67-71. -/
def reprList : List JVal → Option (List String)
  | [] => some []
  | x :: xs =>
    match reprValue x with
    | none => none
    | some p => (reprList xs).map (p :: ·)

/-- The object loop, pyrepr.rs:74-78. -/
def reprObj : List (String × JVal) → Option (List String)
  | [] => some []
  | (k, x) :: rest =>
    match strRepr k with
    | none => none
    | some kr =>
      match reprValue x with
      | none => none
      | some vr => (reprObj rest).map ((kr ++ ": " ++ vr) :: ·)
end

/-- `repr`, pyrepr.rs:53-58: an absent key is "None". -/
def repr : Option JVal → Option String
  | none => some "None"
  | some v => reprValue v

/-! ## The pieces against K1Spec's -/

theorem typeName_eq (v : JVal) : typeName v = K1Spec.pyTypeName (jv v) := by
  cases v <;> rfl

theorem strRepr_eq (s : String) : strRepr s = if K1Ingest.isAscii s then some (K1Spec.pyStrRepr s) else none := by
  unfold strRepr K1Spec.pyStrRepr
  cases K1Ingest.isAscii s <;> rfl

theorem strRepr_isSome (s : String) : (strRepr s).isSome = (K1Ingest.strReprOk s).isSome := by
  rw [strRepr_eq]; unfold K1Ingest.strReprOk; cases K1Ingest.isAscii s <;> rfl

mutual
theorem reprValue_eq : (v : JVal) → (r : String) → reprValue v = some r → r = K1Spec.pyReprV (jv v)
  | .null, r, h => by simp [reprValue] at h; subst h; rfl
  | .bool b, r, h => by simp [reprValue] at h; subst h; cases b <;> rfl
  | .int d, r, h => by simp [reprValue] at h; subst h; rfl
  | .str s, r, h => by
    rw [reprValue, strRepr_eq] at h
    cases ha : K1Ingest.isAscii s <;> simp [ha] at h
    subst h; rfl
  | .arr a, r, h => by
    simp only [reprValue] at h
    cases hl : reprList a with
    | none => simp [hl] at h
    | some parts =>
      simp only [hl, Option.map_some, Option.some.injEq] at h
      subst h
      simp only [jv, K1Spec.pyReprV]
      rw [reprList_eq a parts hl]
  | .obj m, r, h => by
    simp only [reprValue] at h
    cases hl : reprObj m with
    | none => simp [hl] at h
    | some parts =>
      simp only [hl, Option.map_some, Option.some.injEq] at h
      subst h
      simp only [jv, K1Spec.pyReprV]
      rw [reprObj_eq m parts hl]

theorem reprList_eq : (a : List JVal) → (parts : List String) → reprList a = some parts →
    parts = K1Spec.pyReprL (K1Output.jvList a)
  | [], parts, h => by simp [reprList] at h; subst h; rfl
  | x :: xs, parts, h => by
    simp only [reprList] at h
    cases hx : reprValue x with
    | none => simp [hx] at h
    | some p =>
      cases hl : reprList xs with
      | none => simp [hx, hl] at h
      | some ps =>
        simp only [hx, hl, Option.map_some, Option.some.injEq] at h
        subst h
        simp only [K1Output.jvList, K1Spec.pyReprL]
        rw [reprValue_eq x p hx, reprList_eq xs ps hl]

theorem reprObj_eq : (m : List (String × JVal)) → (parts : List String) → reprObj m = some parts →
    parts = K1Spec.pyReprO (K1Output.jvObj m)
  | [], parts, h => by simp [reprObj] at h; subst h; rfl
  | (k, x) :: rest, parts, h => by
    simp only [reprObj] at h
    rw [strRepr_eq] at h
    cases ha : K1Ingest.isAscii k with
    | false => simp [ha] at h
    | true =>
      simp only [ha, ↓reduceIte] at h
      cases hx : reprValue x with
      | none => simp [hx] at h
      | some vr =>
        cases hl : reprObj rest with
        | none => simp [hx, hl] at h
        | some ps =>
          simp only [hx, hl, Option.map_some, Option.some.injEq] at h
          subst h
          simp only [K1Output.jvObj, K1Spec.pyReprO]
          rw [reprValue_eq x vr hx, reprObj_eq rest ps hl]
end

mutual
theorem reprValue_isSome : (v : JVal) → (reprValue v).isSome = (K1Ingest.reprValueOk v).isSome
  | .null => rfl
  | .bool _ => rfl
  | .int _ => rfl
  | .str s => strRepr_isSome s
  | .arr a => by
    simp only [reprValue, K1Ingest.reprValueOk, Option.isSome_map]
    exact reprList_isSome a
  | .obj m => by
    simp only [reprValue, K1Ingest.reprValueOk, Option.isSome_map]
    exact reprObj_isSome m

theorem reprList_isSome : (a : List JVal) → (reprList a).isSome = (K1Ingest.reprListOk a).isSome
  | [] => rfl
  | x :: xs => by
    have h1 := reprValue_isSome x
    have h2 := reprList_isSome xs
    simp only [reprList, K1Ingest.reprListOk]
    cases hx : reprValue x <;> cases hy : K1Ingest.reprValueOk x <;> cases hl : reprList xs <;>
      cases hm : K1Ingest.reprListOk xs <;> simp_all

theorem reprObj_isSome : (m : List (String × JVal)) → (reprObj m).isSome = (K1Ingest.reprObjOk m).isSome
  | [] => rfl
  | (k, x) :: rest => by
    have h0 := strRepr_isSome k
    have h1 := reprValue_isSome x
    have h2 := reprObj_isSome rest
    simp only [reprObj, K1Ingest.reprObjOk]
    cases hk : strRepr k <;> cases hk' : K1Ingest.strReprOk k <;> cases hx : reprValue x <;>
      cases hy : K1Ingest.reprValueOk x <;> cases hl : reprObj rest <;> cases hm : K1Ingest.reprObjOk rest <;> simp_all
end

theorem repr_eq (v : Option JVal) (r : String) (h : repr v = some r) : r = K1Spec.pyRepr (v.map jv) := by
  cases v with
  | none => simp [repr] at h; subst h; rfl
  | some v => exact reprValue_eq v r h

theorem repr_isSome (v : Option JVal) : (repr v).isSome = (K1Ingest.reprOk v).isSome := by
  cases v with
  | none => rfl
  | some v => exact reprValue_isSome v

/-! ## Each row's refusal object -/

section rows
variable (r ty key want flag path bound n msg line mode : String)

theorem refusal_schema : (refusal "declaration_schema" [("repr", r)]).map jv = some (K1Spec.refusalVal
    "declaration_invalid" "const" "assure.identity.declaration/v1" r "ingest" (.pointer "/schema")) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_stack : (refusal "declaration_stack" [("repr", r)]).map jv = some (K1Spec.refusalVal
    "declaration_invalid" "const" "python/fastapi" r "ingest" (.pointer "/stack")) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_list : (refusal "declaration_list_type" [("type", ty), ("key", key)]).map jv = some (K1Spec.refusalVal
    "declaration_invalid" "type" "array" ty "ingest" (.pointer ("/" ++ key))) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_required : (refusal "declaration_required" [("key", key)]).map jv = some (K1Spec.refusalVal
    "declaration_invalid" "required" key "absent" "ingest" (.pointer ("/" ++ key))) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_flag : (refusal "declaration_flag" [("want", want), ("repr", r), ("flag", flag)]).map jv =
    some (K1Spec.refusalVal "declaration_invalid" "const" want r "ingest" (.pointer ("/" ++ flag))) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_digest : (refusal "declaration_sha256" [("repr", r)]).map jv = some (K1Spec.refusalVal
    "representation" "declaration_sha256" "the stored raw/declaration.json digest (64 hex)" r "ingest"
    (.pointer "/declaration_sha256")) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_path : (refusal "path" [("path", path)]).map jv = some (K1Spec.refusalVal "representation" "path"
    "a relative path with no `..`, leading `/` or NUL" path "ingest" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_symlink : (refusal "symlink_entry" [("path", path)]).map jv = some (K1Spec.refusalVal "representation"
    "unsupported_entry" ("mode " ++ "100644|100755") ("mode " ++ "120000") "ingest" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_mode : (refusal "unsupported_mode" [("mode", mode), ("path", path)]).map jv = some (K1Spec.refusalVal
    "representation" "unsupported_entry" ("mode " ++ "100644|100755") ("mode " ++ mode) "ingest" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]
  all_goals first
    | (apply String.toList_inj.mp; simp)
    | (rw [String.ext_iff]; simp)

theorem refusal_size : (refusal "size" [("bound", bound), ("n", n), ("path", path)]).map jv = some (K1Spec.refusalVal
    "representation" "size" ("<= " ++ bound ++ " bytes") (n ++ " bytes") "ingest" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]
  all_goals first
    | (apply String.toList_inj.mp; simp)
    | (rw [String.ext_iff]; simp)

theorem refusal_utf8 : (refusal "utf8" [("msg", msg), ("path", path)]).map jv = some (K1Spec.refusalVal
    "representation" "parse" "UTF-8 source" msg "ingest" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_syntax : (refusal "syntax_error" [("msg", msg), ("path", path), ("line", line)]).map jv =
    some (K1Spec.refusalVal "parse_error" "syntax" "a syntax tree" (msg ++ " at " ++ path ++ ":" ++ line) "parse"
      (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]
  all_goals first
    | (apply String.toList_inj.mp; simp)
    | (rw [String.ext_iff]; simp)

theorem refusal_value : (refusal "value_error" [("msg", msg), ("path", path)]).map jv = some (K1Spec.refusalVal
    "parse_error" "syntax" "a syntax tree" msg "parse" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

theorem refusal_recursion : (refusal "recursion_error" [("msg", msg), ("path", path)]).map jv = some (K1Spec.refusalVal
    "parse_error" "syntax" "a syntax tree" msg "parse" (.path path)) := by
  simp [refusal, table, fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal]

/-! The row-12 (`parser_pin`) texts split on ` | ` and ` or ` (refusals.rs:58-59, `variant`); the splits are closed
computations (the well-founded `String.splitOnAux` unfolded step by step, each step's byte positions kept ground). -/

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 1000000 in
set_option linter.unusedSimpArgs false in
theorem splitOn_pin_expected :
    "one pin for .py (grammar none) | a pin object | {want_json}".splitOn " | "
      = ["one pin for .py (grammar none)", "a pin object", "{want_json}"] := by
  rw [String.splitOn, ite_eq_right (by simp)] <;> try rfl
  repeat
    rw [String.splitOnAux.eq_def]
    simp (config := { decide := true }) only [String.Pos.Raw.next, String.Pos.Raw.get,
      String.Pos.Raw.extract, String.Pos.Raw.unoffsetBy, String.Pos.Raw.utf8GetAux, Nat.reduceAdd,
      reduceIte, String.Pos.Raw.extract.go₁]

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 1000000 in
set_option linter.unusedSimpArgs false in
theorem splitOn_pin_actual :
    "no pin | {type} | {actual_json}".splitOn " | " = ["no pin", "{type}", "{actual_json}"] := by
  rw [String.splitOn, ite_eq_right (by simp)] <;> try rfl
  repeat
    rw [String.splitOnAux.eq_def]
    simp (config := { decide := true }) only [String.Pos.Raw.next, String.Pos.Raw.get,
      String.Pos.Raw.extract, String.Pos.Raw.unoffsetBy, String.Pos.Raw.utf8GetAux, Nat.reduceAdd,
      reduceIte, String.Pos.Raw.extract.go₁]

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 1000000 in
set_option linter.unusedSimpArgs false in
theorem splitOn_pin_locator :
    "/parser_pins or /parser_pins/{i}".splitOn " or " = ["/parser_pins", "/parser_pins/{i}"] := by
  rw [String.splitOn, ite_eq_right (by simp)] <;> try rfl
  repeat
    rw [String.splitOnAux.eq_def]
    simp (config := { decide := true }) only [String.Pos.Raw.next, String.Pos.Raw.get,
      String.Pos.Raw.extract, String.Pos.Raw.unoffsetBy, String.Pos.Raw.utf8GetAux, Nat.reduceAdd,
      reduceIte, String.Pos.Raw.extract.go₁]

theorem refusalVariant_some (k : Nat) (vars : List (String × String)) :
    ∃ r, refusalVariant "parser_pin" k vars = some r := by
  simp [refusalVariant, table]

/-- `refusal_variant "parser_pin" 0 []`, refusals.rs:94-96: the "no pin" refusal at "/parser_pins". -/
theorem refusal_pin0 : (refusalVariant "parser_pin" 0 []).map jv = some (K1Spec.refusalVal
    "parser_unavailable" "pin" "one pin for .py (grammar none)" "no pin" "parse" (.pointer "/parser_pins")) := by
  simp [refusalVariant, table, variant, splitOn_pin_expected, splitOn_pin_actual, splitOn_pin_locator,
    fill_segs, segsF_lit, segsF_nil, render, jv, jvObj, K1Spec.refusalVal]

/-- `refusal_variant "parser_pin" 1 …`, refusals.rs:127-128: "a pin object" against the type name, at "/parser_pins/{i}". -/
theorem refusal_pin1 (tyName istr : String) : (refusalVariant "parser_pin" 1 [("type", tyName), ("i", istr)]).map jv =
    some (K1Spec.refusalVal "parser_unavailable" "pin" "a pin object" tyName "parse"
      (.pointer ("/parser_pins/" ++ istr))) := by
  simp [refusalVariant, table, variant, splitOn_pin_expected, splitOn_pin_actual, splitOn_pin_locator,
    fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal,
    ← String.append_assoc]

/-- `refusal_variant "parser_pin" 2 …`, refusals.rs:110-118: the two sorted-JSON texts, at "/parser_pins/{i}". -/
theorem refusal_pin2 (wantJson actualJson istr : String) :
    (refusalVariant "parser_pin" 2 [("want_json", wantJson), ("actual_json", actualJson), ("i", istr)]).map jv =
      some (K1Spec.refusalVal "parser_unavailable" "pin" wantJson actualJson "parse"
        (.pointer ("/parser_pins/" ++ istr))) := by
  simp [refusalVariant, table, variant, splitOn_pin_expected, splitOn_pin_actual, splitOn_pin_locator,
    fill_segs, segsF_lit, segsF_open, segsF_nil, findClose, render, lookup, jv, jvObj, K1Spec.refusalVal,
    ← String.append_assoc]

end rows

/-! ## Ingest's refusal objects (kernel/src/k1/ingest.rs) -/

/-- The schema rule, ingest.rs:80-84: when the value is not the str, its repr (`?`) fills row 1. -/
def schemaT (d : List (String × JVal)) : Option (List JVal) :=
  if (get d "schema").bind asStr == some K1Ingest.declarationSchema then some []
  else match repr (get d "schema") with
    | none => none
    | some r => (refusal "declaration_schema" [("repr", r)]).map ([·])

/-- The stack rule, ingest.rs:85-89 (row 2). -/
def stackT (d : List (String × JVal)) : Option (List JVal) :=
  if (get d "stack").bind asStr == some K1Ingest.stack then some []
  else match repr (get d "stack") with
    | none => none
    | some r => (refusal "declaration_stack" [("repr", r)]).map ([·])

/-- The list-key loop, ingest.rs:90-96 (row 3). -/
def listLoopT (d : List (String × JVal)) : List String → Option (List JVal)
  | [] => some []
  | k :: rest =>
    match (match get d k with
           | some v => if K1Ingest.isArr v then some [] else (refusal "declaration_list_type" [("type", typeName v), ("key", k)]).map ([·])
           | none => some []) with
    | none => none
    | some here => (listLoopT d rest).map (here ++ ·)

/-- The required-key loop, ingest.rs:97-101 (row 4). -/
def reqLoopT (d : List (String × JVal)) : List String → Option (List JVal)
  | [] => some []
  | k :: rest =>
    match (match get d k with
           | none => (refusal "declaration_required" [("key", k)]).map ([·])
           | some _ => some []) with
    | none => none
    | some here => (reqLoopT d rest).map (here ++ ·)

/-- The flag loop, ingest.rs:102-111 (row 5): a present flag that is not the JSON bool is refused after its repr. -/
def flagLoopT (d : List (String × JVal)) : List (String × Bool) → Option (List JVal)
  | [] => some []
  | (flag, want) :: rest =>
    match (match get d flag with
           | some v =>
             if K1Ingest.isBool want v then some []
             else match repr (some v) with
               | none => none
               | some r => (refusal "declaration_flag" [("want", if want then "True" else "False"), ("repr", r),
                   ("flag", flag)]).map ([·])
           | none => some []) with
    | none => none
    | some here => (flagLoopT d rest).map (here ++ ·)

/-- `declaration_problems`, ingest.rs:78-113, its refusal objects. -/
def declProblemsT (d : List (String × JVal)) : Option (List JVal) :=
  match schemaT d, stackT d, listLoopT d K1Ingest.listKeys, reqLoopT d K1Ingest.requiredKeys, flagLoopT d K1Ingest.flags with
  | some a, some b, some c, some e, some f => some (a ++ b ++ c ++ e ++ f)
  | _, _, _, _, _ => none

/-- The stored digest, ingest.rs:207-211 (row 6, after the str's repr). -/
def digestT (stored : String) : Option (List JVal) :=
  if K1Ingest.isDigest stored then some []
  else match strRepr stored with
    | none => none
    | some r => (refusal "declaration_sha256" [("repr", r)]).map ([·])

/-- One file's refusal object, ingest.rs:221-252, the file's mode `mode` (:220): row 7 for a bad path (:221-224); row 8
for the symlink mode (:227-230); row 9 for any other mode that is not a regular-file mode, the mode as the input gives
it (:231-234); row 10 for a `.py` file over the bound (:241-245, the bound and size as decimal); row 11 for a `.py` file
that is not UTF-8 (:246-251, its message `utf8Msg`, ingest.rs:182-198's `utf8_message`); none otherwise (a file that
is not `.py` over the bound is listed, :237-240). -/
def fileStepT (utf8Msg : ByteArray → String) (path mode : String) (src : K1Ingest.Source) : Option (List JVal) :=
  let isSource := path.endsWith ".py"
  let n := src.data.size
  if K1Ingest.badPath path then (refusal "path" [("path", path)]).map ([·])
  else if mode == "120000" then (refusal "symlink_entry" [("path", path)]).map ([·])
  else if !(mode == "100644" || mode == "100755") then
    (refusal "unsupported_mode" [("mode", mode), ("path", path)]).map ([·])
  else if decide (K1Refusals.fileBytesBound < n) && !isSource then some []
  else if decide (K1Refusals.fileBytesBound < n) then
    (refusal "size" [("bound", toString K1Refusals.fileBytesBound), ("n", toString n), ("path", path)]).map ([·])
  else if isSource && !ByteArray.validateUTF8 src.data then
    (refusal "utf8" [("msg", utf8Msg src.data), ("path", path)]).map ([·])
  else some []

/-- The file loop, ingest.rs:218-254, its refusal objects, each file's mode looked up per path (:220,
`K1Ingest.modeOf`, the regular mode for a path the repository does not list). -/
def fileLoopT (utf8Msg : ByteArray → String) (modes : List (String × String)) :
    List (String × K1Ingest.Source) → Option (List JVal)
  | [] => some []
  | (path, src) :: rest =>
    match fileStepT utf8Msg path (K1Ingest.modeOf modes path) src with
    | none => none
    | some here => (fileLoopT utf8Msg modes rest).map (here ++ ·)

/-- **Ingest's refusal objects**, ingest.rs:202-296: the `_accept_` keys dropped (:204), the declaration's (:205), the
stored digest's (:207-211), app_roots read (:212, its `?`), the repository's file modes (:214, `modes()`, its `?`), the
file loop's (:218-254), the requirements name (:257-263, its `?`). -/
def ingestTextsT (utf8Msg : ByteArray → String) (declaration : List (String × JVal)) (stored : String)
    (files : List (String × K1Ingest.Source)) (repository : Option JVal) : Option (List JVal) :=
  let decl := declaration.filter (fun kv => !kv.1.startsWith "_accept_")
  match declProblemsT decl, digestT stored, K1Ingest.rootsOk decl, K1Ingest.modesReader repository,
      K1Ingest.requirementsNameOk decl with
  | some a, some b, some _, some modes, some _ => (fileLoopT utf8Msg modes files).map (a ++ b ++ ·)
  | _, _, _, _, _ => none

/-! ## Ingest: the proofs -/

theorem some_of_map {α β : Type} {f : α → β} {o : Option α} {b : β} (h : o.map f = some b) : o.isSome = true := by
  cases o <;> simp_all

theorem isStrOf_eq (d : List (String × JVal)) (k s : String) :
    K1Spec.isStrOf s (K1Spec.valGet (jvObj d) k) = ((get d k).bind asStr == some s) := by
  rw [K1Output.valGet_jvObj]
  cases get d k with
  | none => rfl
  | some v => cases v <;> simp [K1Spec.isStrOf, jv, K1Ingest.asStr]

theorem schemaT_eq (d : List (String × JVal)) (xs : List JVal) (h : schemaT d = some xs) :
    jvList xs = K1Spec.schemaText (jvObj d) := by
  unfold schemaT at h
  unfold K1Spec.schemaText
  rw [isStrOf_eq]
  by_cases hc : ((get d "schema").bind asStr == some K1Ingest.declarationSchema) = true
  · simp only [hc, ↓reduceIte, Option.some.injEq] at h
    have : ((get d "schema").bind asStr == some "assure.identity.declaration/v1") = true := hc
    simp [this, ← h, jvList]
  · simp only [hc, Bool.false_eq_true, ↓reduceIte] at h
    have : ((get d "schema").bind asStr == some "assure.identity.declaration/v1") = false := by simpa [K1Ingest.declarationSchema] using hc
    simp only [this, Bool.false_eq_true, ↓reduceIte]
    cases hr : repr (get d "schema") with
    | none => simp [hr] at h
    | some r =>
      simp only [hr] at h
      have hv := refusal_schema r
      cases hx : refusal "declaration_schema" [("repr", r)] with
      | none => simp [hx] at h
      | some x =>
        simp only [hx, Option.map_some, Option.some.injEq] at h hv
        subst h
        rw [repr_eq _ r hr, ← K1Output.valGet_jvObj] at hv
        simp [jvList, hv]

theorem stackT_eq (d : List (String × JVal)) (xs : List JVal) (h : stackT d = some xs) :
    jvList xs = K1Spec.stackText (jvObj d) := by
  unfold stackT at h
  unfold K1Spec.stackText
  rw [isStrOf_eq]
  by_cases hc : ((get d "stack").bind asStr == some K1Ingest.stack) = true
  · simp only [hc, ↓reduceIte, Option.some.injEq] at h
    have : ((get d "stack").bind asStr == some "python/fastapi") = true := hc
    simp [this, ← h, jvList]
  · simp only [hc, Bool.false_eq_true, ↓reduceIte] at h
    have : ((get d "stack").bind asStr == some "python/fastapi") = false := by simpa [K1Ingest.stack] using hc
    simp only [this, Bool.false_eq_true, ↓reduceIte]
    cases hr : repr (get d "stack") with
    | none => simp [hr] at h
    | some r =>
      simp only [hr] at h
      have hv := refusal_stack r
      cases hx : refusal "declaration_stack" [("repr", r)] with
      | none => simp [hx] at h
      | some x =>
        simp only [hx, Option.map_some, Option.some.injEq] at h hv
        subst h
        rw [repr_eq _ r hr, ← K1Output.valGet_jvObj] at hv
        simp [jvList, hv]

theorem jvList_append (a b : List JVal) : jvList (a ++ b) = jvList a ++ jvList b := by
  simp [K1Output.jvList_eq]

theorem listLoopT_eq (d : List (String × JVal)) (ks : List String) (xs : List JVal) (h : listLoopT d ks = some xs) :
    jvList xs = ks.filterMap (K1Spec.listText (jvObj d)) := by
  induction ks generalizing xs with
  | nil => simp [listLoopT] at h; subst h; rfl
  | cons k rest ih =>
    simp only [listLoopT] at h
    simp only [List.filterMap_cons]
    have hl : K1Spec.listText (jvObj d) k = (match get d k with
        | some v => if K1Ingest.isArr v then none else
            some (K1Spec.refusalVal "declaration_invalid" "type" "array" (typeName v) "ingest" (.pointer ("/" ++ k)))
        | none => none) := by
      unfold K1Spec.listText
      rw [K1Output.valGet_jvObj]
      cases get d k with
      | none => rfl
      | some v => cases v <;> simp [jv, K1Ingest.isArr, typeName_eq]
    rw [hl]
    cases hg : get d k with
    | none =>
      simp only [hg] at h ⊢
      cases ht : listLoopT d rest with
      | none => simp [ht] at h
      | some ys => simp only [ht, Option.map_some, Option.some.injEq] at h; subst h; simpa using ih ys ht
    | some v =>
      simp only [hg] at h ⊢
      cases ha : K1Ingest.isArr v with
      | true =>
        simp only [ha, ↓reduceIte] at h ⊢
        cases ht : listLoopT d rest with
        | none => simp [ht] at h
        | some ys => simp only [ht, Option.map_some, Option.some.injEq] at h; subst h; simpa using ih ys ht
      | false =>
        simp only [ha, Bool.false_eq_true, ↓reduceIte] at h ⊢
        have hv := refusal_list (typeName v) k
        cases hx : refusal "declaration_list_type" [("type", typeName v), ("key", k)] with
        | none => simp [hx] at h
        | some x =>
          simp only [hx, Option.map_some, Option.some.injEq] at h hv
          cases ht : listLoopT d rest with
          | none => simp [ht] at h
          | some ys =>
            simp only [ht, Option.map_some, Option.some.injEq] at h
            subst h
            simp [jvList, hv, ih ys ht]

theorem reqLoopT_eq (d : List (String × JVal)) (ks : List String) (xs : List JVal) (h : reqLoopT d ks = some xs) :
    jvList xs = ks.filterMap (K1Spec.reqText (jvObj d)) := by
  induction ks generalizing xs with
  | nil => simp [reqLoopT] at h; subst h; rfl
  | cons k rest ih =>
    simp only [reqLoopT] at h
    simp only [List.filterMap_cons, K1Spec.reqText, K1Output.valGet_jvObj]
    cases hg : get d k with
    | some v =>
      simp only [hg, Option.map_some] at h ⊢
      cases ht : reqLoopT d rest with
      | none => simp [ht] at h
      | some ys => simp only [ht, Option.map_some, Option.some.injEq] at h; subst h; simpa using ih ys ht
    | none =>
      simp only [hg, Option.map_none] at h ⊢
      have hv := refusal_required k
      cases hx : refusal "declaration_required" [("key", k)] with
      | none => simp [hx] at h
      | some x =>
        simp only [hx, Option.map_some, Option.some.injEq] at h hv
        cases ht : reqLoopT d rest with
        | none => simp [ht] at h
        | some ys =>
          simp only [ht, Option.map_some, Option.some.injEq] at h
          subst h
          simp [jvList, hv, ih ys ht]

theorem flagLoopT_eq (d : List (String × JVal)) (fs : List (String × Bool)) (xs : List JVal)
    (h : flagLoopT d fs = some xs) :
    jvList xs = (fs.map (fun fw => (fw.1, K1Spec.Val.bool fw.2))).filterMap (K1Spec.flagText (jvObj d)) := by
  induction fs generalizing xs with
  | nil => simp [flagLoopT] at h; subst h; rfl
  | cons fw rest ih =>
    obtain ⟨flag, want⟩ := fw
    simp only [flagLoopT] at h
    simp only [List.map_cons, List.filterMap_cons, K1Spec.flagText, K1Output.valGet_jvObj]
    cases hg : get d flag with
    | none =>
      simp only [hg, Option.map_none] at h ⊢
      cases ht : flagLoopT d rest with
      | none => simp [ht] at h
      | some ys => simp only [ht, Option.map_some, Option.some.injEq] at h; subst h; simpa using ih ys ht
    | some v =>
      simp only [hg, Option.map_some] at h ⊢
      have hs : K1Spec.sameBool (jv v) (.bool want) = K1Ingest.isBool want v := by
        cases v <;> simp [K1Spec.sameBool, K1Ingest.isBool, jv]
      rw [hs]
      cases hb : K1Ingest.isBool want v with
      | true =>
        simp only [hb, ↓reduceIte] at h ⊢
        cases ht : flagLoopT d rest with
        | none => simp [ht] at h
        | some ys => simp only [ht, Option.map_some, Option.some.injEq] at h; subst h; simpa using ih ys ht
      | false =>
        simp only [hb, Bool.false_eq_true, ↓reduceIte] at h ⊢
        cases hr : repr (some v) with
        | none => simp [hr] at h
        | some r =>
          simp only [hr] at h
          have hv := refusal_flag r (if want then "True" else "False") flag
          cases hx : refusal "declaration_flag" [("want", if want then "True" else "False"), ("repr", r), ("flag", flag)] with
          | none => simp [hx] at h
          | some x =>
            have hv' : jv x = K1Spec.refusalVal "declaration_invalid" "const" (if want then "True" else "False") r "ingest"
                (.pointer ("/" ++ flag)) := by
              rw [hx] at hv; exact Option.some.inj hv
            simp only [hx, Option.map_some] at h
            cases ht : flagLoopT d rest with
            | none => simp [ht] at h
            | some ys =>
              simp only [ht, Option.map_some, Option.some.injEq] at h
              subst h
              have hrr := repr_eq (some v) r hr
              simp only [Option.map_some] at hrr
              have hw : K1Spec.pyRepr (some (K1Spec.Val.bool want)) = (if want then "True" else "False") := by
                cases want <;> rfl
              rw [hw]
              simp [jvList, hv', ih ys ht, hrr]

theorem declProblemsT_eq (d : List (String × JVal)) (xs : List JVal) (h : declProblemsT d = some xs) :
    jvList xs = K1Spec.declTexts (jvObj d) := by
  unfold declProblemsT at h
  cases ha : schemaT d <;> cases hb : stackT d <;> cases hc : listLoopT d K1Ingest.listKeys <;>
    cases he : reqLoopT d K1Ingest.requiredKeys <;> cases hf : flagLoopT d K1Ingest.flags <;>
    simp only [ha, hb, hc, he, hf, reduceCtorEq, Option.some.injEq] at h
  subst h
  have hfl : K1Spec.flagVals = K1Ingest.flags.map (fun fw => (fw.1, K1Spec.Val.bool fw.2)) := rfl
  have hlk : K1Spec.listKeyNames = K1Ingest.listKeys := rfl
  have hrk : (["app_roots", "credentials"] : List String) = K1Ingest.requiredKeys := rfl
  unfold K1Spec.declTexts
  rw [hfl, hlk, hrk, ← schemaT_eq d _ ha, ← stackT_eq d _ hb, ← listLoopT_eq d _ _ hc, ← reqLoopT_eq d _ _ he,
    ← flagLoopT_eq d _ _ hf]
  simp [jvList_append]

theorem digestT_eq (stored : String) (xs : List JVal) (h : digestT stored = some xs) :
    jvList xs = K1Spec.digestText stored := by
  unfold digestT at h
  unfold K1Spec.digestText
  rw [← K1Output.isDigest_eq]
  cases hd : K1Ingest.isDigest stored with
  | true => simp [hd] at h; subst h; rfl
  | false =>
    simp only [hd, Bool.false_eq_true, ↓reduceIte] at h ⊢
    rw [strRepr_eq] at h
    cases ha : K1Ingest.isAscii stored with
    | false => simp [ha] at h
    | true =>
      simp only [ha, ↓reduceIte] at h
      have hv := refusal_digest (K1Spec.pyStrRepr stored)
      cases hx : refusal "declaration_sha256" [("repr", K1Spec.pyStrRepr stored)] with
      | none => simp [hx] at h
      | some x =>
        rw [hx] at hv
        simp only [hx, Option.map_some, Option.some.injEq] at h
        subst h
        simp [jvList, Option.some.inj hv]

/-- An entry as K1Spec's input file, its mode the one `modeOf` looks up for its path (ingest.rs:220; its tree is not
read by the texts). -/
def textFile (modes : List (String × String)) (f : String × K1Ingest.Source) : K1Spec.ArtFile :=
  ⟨f.1, f.2.data, none, K1Ingest.modeOf modes f.1⟩

theorem single_of (o : Option JVal) (y : K1Spec.Val) (hv : o.map jv = some y) (xs : List JVal)
    (h : o.map ([·]) = some xs) : jvList xs = [y] := by
  cases o with
  | none => simp at h
  | some x => simp at h hv; subst h; simp [jvList, hv]

theorem single_of' (o : Option JVal) (y : K1Spec.Val) (hv : o.map jv = some y) (xs : List JVal)
    (h : ∃ a, o = some a ∧ [a] = xs) : jvList xs = [y] := by
  obtain ⟨a, ha, rfl⟩ := h
  subst ha
  simp at hv
  simp [jvList, hv]

theorem fileStepT_eq (utf8Msg : ByteArray → String) (path mode : String) (src : K1Ingest.Source) (xs : List JVal)
    (h : fileStepT utf8Msg path mode src = some xs) :
    jvList xs = (K1Spec.fileTextOf utf8Msg ⟨path, src.data, none, mode⟩).toList := by
  unfold fileStepT at h
  unfold K1Spec.fileTextOf
  dsimp only at h ⊢
  have hp := refusal_path path
  have hy := refusal_symlink path
  have hm := refusal_mode path mode
  have hs := refusal_size path (toString K1Refusals.fileBytesBound) (toString src.data.size)
  have hu := refusal_utf8 path (utf8Msg src.data)
  cases hb : K1Ingest.badPath path with
  | true =>
    have hb' : K1Spec.badPath path = true := hb
    simp only [hb, hb', ↓reduceIte] at h ⊢
    exact single_of _ _ hp xs h
  | false =>
    have hb' : K1Spec.badPath path = false := hb
    simp only [hb, hb', Bool.false_eq_true, ↓reduceIte] at h ⊢
    by_cases h1 : (mode == "120000") = true
    · simp only [h1, ↓reduceIte] at h ⊢
      exact single_of _ _ hy xs h
    · simp only [h1, Bool.false_eq_true, ↓reduceIte] at h ⊢
      by_cases h2 : (!(mode == "100644" || mode == "100755")) = true
      · simp only [h2, ↓reduceIte] at h ⊢
        exact single_of _ _ hm xs h
      · simp only [h2, Bool.false_eq_true, ↓reduceIte] at h ⊢
        by_cases hc : K1Refusals.fileBytesBound < src.data.size <;>
          by_cases hy : path.endsWith ".py" = true <;> by_cases hv : ByteArray.validateUTF8 src.data = true <;>
          simp [hc, hy, hv] at h ⊢ <;>
          first
          | (subst h; rfl)
          | exact single_of' _ _ hs xs h
          | exact single_of' _ _ hu xs h
          | exact single_of _ _ hs xs h
          | exact single_of _ _ hu xs h

theorem fileLoopT_eq (utf8Msg : ByteArray → String) (modes : List (String × String))
    (files : List (String × K1Ingest.Source)) (xs : List JVal) (h : fileLoopT utf8Msg modes files = some xs) :
    jvList xs = (files.map (textFile modes)).filterMap (K1Spec.fileTextOf utf8Msg) := by
  induction files generalizing xs with
  | nil => simp [fileLoopT] at h; subst h; rfl
  | cons f rest ih =>
    obtain ⟨path, src⟩ := f
    simp only [fileLoopT] at h
    cases hs : fileStepT utf8Msg path (K1Ingest.modeOf modes path) src with
    | none => simp [hs] at h
    | some here =>
      cases ht : fileLoopT utf8Msg modes rest with
      | none => simp [hs, ht] at h
      | some ys =>
        simp only [hs, ht, Option.map_some, Option.some.injEq] at h
        subst h
        have he := fileStepT_eq utf8Msg path (K1Ingest.modeOf modes path) src here hs
        rw [jvList_append, he, ih ys ht, List.map_cons, List.filterMap_cons]
        rw [show textFile modes (path, src) = ⟨path, src.data, none, K1Ingest.modeOf modes path⟩ from rfl]
        cases K1Spec.fileTextOf utf8Msg ⟨path, src.data, none, K1Ingest.modeOf modes path⟩ <;> rfl

theorem sortArt_textFile (modes : List (String × String)) (files : List (String × K1Ingest.Source))
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) :
    K1Spec.sortArt (files.map (textFile modes)) = files.map (textFile modes) := by
  apply K1Output.sortArt_of_sorted
  simpa [List.pairwise_map, textFile] using hsorted

/-- **Ingest's refusal objects are K1Spec's**: whenever the twin returns, with the files in BTreeMap order, each file
with the mode the repository gives it. -/
theorem ingestTextsT_eq (utf8Msg : ByteArray → String) (declaration : List (String × JVal)) (stored : String)
    (files : List (String × K1Ingest.Source)) (repository : Option JVal) (hsorted : (files.map (·.1)).Pairwise (· ≤ ·))
    (xs : List JVal) (h : ingestTextsT utf8Msg declaration stored files repository = some xs) :
    jvList xs = K1Spec.ingestTextsOf utf8Msg (.obj (jvObj declaration)) stored
      (files.map (textFile ((K1Ingest.modesReader repository).getD []))) := by
  unfold ingestTextsT at h
  cases ha : declProblemsT (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
    cases hb : digestT stored <;>
    cases hr : K1Ingest.rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
    cases hm : K1Ingest.modesReader repository <;>
    cases hq : K1Ingest.requirementsNameOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
    simp only [ha, hb, hr, hm, hq, reduceCtorEq] at h
  rename_i a b u modes v
  cases hc : fileLoopT utf8Msg modes files with
  | none => simp [hc] at h
  | some c =>
    simp only [hc, Option.map_some, Option.some.injEq] at h
    subst h
    unfold K1Spec.ingestTextsOf
    have hk : K1Spec.keptDecl (K1Spec.declOrEmpty (.obj (jvObj declaration))) =
        jvObj (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) :=
      (K1Output.jvObj_filter_key declaration (fun k => !k.startsWith "_accept_")).symm
    rw [Option.getD_some, hk, sortArt_textFile modes files hsorted, ← declProblemsT_eq _ _ ha, ← digestT_eq _ _ hb,
      ← fileLoopT_eq _ _ _ _ hc]
    simp [jvList_append]

/-! ## Ingest: where the twin returns -/

theorem refusal_some_list (ty key : String) : (refusal "declaration_list_type" [("type", ty), ("key", key)]).isSome = true :=
  some_of_map (refusal_list ty key)
theorem refusal_some_required (key : String) : (refusal "declaration_required" [("key", key)]).isSome = true :=
  some_of_map (refusal_required key)

theorem listLoopT_isSome (d : List (String × JVal)) (ks : List String) : (listLoopT d ks).isSome = true := by
  induction ks with
  | nil => rfl
  | cons k rest ih =>
    simp only [listLoopT]
    cases hg : get d k with
    | none => simp only []; cases ht : listLoopT d rest <;> simp_all
    | some v =>
      cases ha : K1Ingest.isArr v
      · have := refusal_some_list (typeName v) k
        cases hx : refusal "declaration_list_type" [("type", typeName v), ("key", k)] <;> simp_all
        all_goals (try (cases ht : listLoopT d rest <;> simp_all))
      · simp only [ha, ↓reduceIte]; cases ht : listLoopT d rest <;> simp_all

theorem reqLoopT_isSome (d : List (String × JVal)) (ks : List String) : (reqLoopT d ks).isSome = true := by
  induction ks with
  | nil => rfl
  | cons k rest ih =>
    simp only [reqLoopT]
    cases hg : get d k with
    | some v => simp only []; cases ht : reqLoopT d rest <;> simp_all
    | none =>
      have := refusal_some_required k
      cases hx : refusal "declaration_required" [("key", k)] <;> simp_all
      all_goals (try (cases ht : reqLoopT d rest <;> simp_all))

theorem flagLoopT_isSome (d : List (String × JVal)) (fs : List (String × Bool)) :
    (flagLoopT d fs).isSome = (K1Ingest.flagLoop d fs).isSome := by
  induction fs with
  | nil => rfl
  | cons fw rest ih =>
    obtain ⟨flag, want⟩ := fw
    simp only [flagLoopT, K1Ingest.flagLoop]
    cases hg : get d flag with
    | none =>
      simp only [Option.pure_def]
      cases ht : flagLoopT d rest <;> cases hu : K1Ingest.flagLoop d rest <;> simp_all
    | some v =>
      cases hb : K1Ingest.isBool want v with
      | true =>
        simp only [Option.pure_def]
        cases ht : flagLoopT d rest <;> cases hu : K1Ingest.flagLoop d rest <;> simp_all
      | false =>
        have hr := repr_isSome (some v)
        cases hrv : repr (some v) with
        | none => cases hro : K1Ingest.reprOk (some v) <;> simp_all
        | some r =>
          have hx := some_of_map (refusal_flag r (if want then "True" else "False") flag)
          cases hro : K1Ingest.reprOk (some v) with
          | none => simp_all
          | some u =>
            cases hxx : refusal "declaration_flag" [("want", if want then "True" else "False"), ("repr", r),
                ("flag", flag)] with
            | none => simp_all
            | some x => cases ht : flagLoopT d rest <;> cases hu : K1Ingest.flagLoop d rest <;> simp_all

theorem schemaT_isSome (d : List (String × JVal)) :
    (schemaT d).isSome = (if (get d "schema").bind asStr == some K1Ingest.declarationSchema then true
      else (K1Ingest.reprOk (get d "schema")).isSome) := by
  unfold schemaT
  have hr := repr_isSome (get d "schema")
  split
  · rfl
  · cases hrv : repr (get d "schema") with
    | none => simp_all
    | some r =>
      have := some_of_map (refusal_schema r)
      cases hx : refusal "declaration_schema" [("repr", r)] <;> simp_all

theorem stackT_isSome (d : List (String × JVal)) :
    (stackT d).isSome = (if (get d "stack").bind asStr == some K1Ingest.stack then true
      else (K1Ingest.reprOk (get d "stack")).isSome) := by
  unfold stackT
  have hr := repr_isSome (get d "stack")
  split
  · rfl
  · cases hrv : repr (get d "stack") with
    | none => simp_all
    | some r =>
      have := some_of_map (refusal_stack r)
      cases hx : refusal "declaration_stack" [("repr", r)] <;> simp_all

theorem declProblemsT_isSome (d : List (String × JVal)) :
    (declProblemsT d).isSome = (K1Ingest.declarationProblems d).isSome := by
  have h1 := schemaT_isSome d
  have h2 := stackT_isSome d
  have h3 := listLoopT_isSome d K1Ingest.listKeys
  have h4 := reqLoopT_isSome d K1Ingest.requiredKeys
  have h5 := flagLoopT_isSome d K1Ingest.flags
  unfold declProblemsT K1Ingest.declarationProblems
  cases hc1 : ((get d "schema").bind asStr == some K1Ingest.declarationSchema) <;>
  cases hc2 : ((get d "stack").bind asStr == some K1Ingest.stack) <;>
  cases hr1 : K1Ingest.reprOk (get d "schema") <;> cases hr2 : K1Ingest.reprOk (get d "stack") <;>
  cases ha : schemaT d <;> cases hb : stackT d <;> cases hc : listLoopT d K1Ingest.listKeys <;>
  cases he : reqLoopT d K1Ingest.requiredKeys <;> cases hf : flagLoopT d K1Ingest.flags <;>
  cases hg : K1Ingest.flagLoop d K1Ingest.flags <;> simp_all

theorem digestT_isSome (stored : String) :
    (digestT stored).isSome = (if K1Ingest.isDigest stored then true else (K1Ingest.strReprOk stored).isSome) := by
  unfold digestT
  have hr := strRepr_isSome stored
  split
  · rfl
  · cases hrv : strRepr stored with
    | none => simp_all
    | some r =>
      have := some_of_map (refusal_digest r)
      cases hx : refusal "declaration_sha256" [("repr", r)] <;> simp_all

theorem fileStepT_isSome (utf8Msg : ByteArray → String) (path mode : String) (src : K1Ingest.Source) :
    (fileStepT utf8Msg path mode src).isSome = true := by
  have hp := some_of_map (refusal_path path)
  have hy := some_of_map (refusal_symlink path)
  have hm := some_of_map (refusal_mode path mode)
  have hs := some_of_map (refusal_size path (toString K1Refusals.fileBytesBound) (toString src.data.size))
  have hu := some_of_map (refusal_utf8 path (utf8Msg src.data))
  unfold fileStepT
  dsimp only
  split
  · simp [hp]
  · split
    · simp [hy]
    · split
      · simp [hm]
      · split
        · rfl
        · split
          · rw [Option.isSome_map]; exact hs
          · split
            · simp [hu]
            · rfl

theorem fileLoopT_isSome (utf8Msg : ByteArray → String) (modes : List (String × String))
    (files : List (String × K1Ingest.Source)) : (fileLoopT utf8Msg modes files).isSome = true := by
  induction files with
  | nil => rfl
  | cons f rest ih =>
    obtain ⟨path, src⟩ := f
    have := fileStepT_isSome utf8Msg path (K1Ingest.modeOf modes path) src
    simp only [fileLoopT]
    cases hs : fileStepT utf8Msg path (K1Ingest.modeOf modes path) src <;>
      cases ht : fileLoopT utf8Msg modes rest <;> simp_all

/-- **Ingest's twin returns exactly on ingest's domain** (grammar/K1Ingest.lean's `inDomain`). -/
theorem ingestTextsT_isSome (utf8Msg : ByteArray → String) (declaration : List (String × JVal)) (stored : String)
    (files : List (String × K1Ingest.Source)) (repository : Option JVal) :
    (ingestTextsT utf8Msg declaration stored files repository).isSome =
      K1Ingest.inDomain declaration stored repository := by
  rw [← K1Ingest.ingest_isSome_iff declaration stored files repository]
  have h1 := declProblemsT_isSome (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))
  have h2 := digestT_isSome stored
  unfold ingestTextsT K1Ingest.ingest
  cases ha : declProblemsT (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases ha' : K1Ingest.declarationProblems (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases hb : digestT stored <;> cases hd : K1Ingest.isDigest stored <;> cases hs : K1Ingest.strReprOk stored <;>
  cases hr : K1Ingest.rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases hm : K1Ingest.modesReader repository <;>
  cases hq : K1Ingest.requirementsNameOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  simp_all [fileLoopT_isSome]

/-! ## The parser pins' refusal objects (kernel/src/k1/pins.rs) -/

/-- `want(version)`, pins.rs:36-44: the wanted pin's four keys in their source order. -/
def wantV (version : String) : JVal :=
  .obj [("grammar", .str "none"), ("package", .str "none"), ("version", .str version),
    ("grammar_sha256", .str K1Parse.emptySha256)]

/-- `want_keys`, pins.rs:97-100: `want`'s keys in order. -/
def wantKeys : List String := ["grammar", "package", "version", "grammar_sha256"]

/-- `actual`, pins.rs:106-108: `{k: pin.get(k) for k in want}`, an absent key as null. -/
def actualV (pm : List (String × JVal)) : JVal := .obj (wantKeys.map (fun k => (k, (get pm k).getD .null)))

/-! The pieces of `want`/`actual`/`wantOk` against K1Spec's pin-text pieces (`pinWantVal`, `pinActualVal`,
`pinFieldsOk`), so the twin's pin objects are K1Spec's `pinTextsOf`. -/

/-- A field's `?`-decoded str equals a wanted str exactly when K1Spec's `isStrOf` reads it so. -/
theorem bind_asStr_eq (o : Option JVal) (v : String) :
    (o.bind asStr == some v) = K1Spec.isStrOf v (o.map jv) := by
  cases o with
  | none => rfl
  | some w => cases w <;> simp [asStr, jv, K1Spec.isStrOf]

/-- `wantOk` is K1Spec's `pinFieldsOk` of the object read as a `K1Spec.Val`. -/
theorem wantOk_eq (version : String) (pm : List (String × JVal)) :
    K1Parse.wantOk version pm = K1Spec.pinFieldsOk version (jvObj pm) := by
  simp only [K1Parse.wantOk, K1Spec.pinFieldsOk, Assure.K1Output.valGet_jvObj, bind_asStr_eq,
    K1Parse.emptySha256, K1Spec.emptySha256]

/-- `unjv` of K1Spec's `want` is the twin's `want`. -/
theorem unjv_pinWant (version : String) : unjv (K1Spec.pinWantVal version) = wantV version := by
  simp [unjv, unjvObj, K1Spec.pinWantVal, wantV, K1Parse.emptySha256, K1Spec.emptySha256]

/-- `unjv` through `jv` under a `getD .null`. -/
theorem unjv_getD (o : Option JVal) : unjv ((o.map jv).getD .null) = o.getD .null := by
  cases o <;> simp [unjv, unjv_jv]

/-- `unjv` of K1Spec's `actual` is the twin's `actual`. -/
theorem unjv_pinActual (pm : List (String × JVal)) :
    unjv (K1Spec.pinActualVal (jvObj pm)) = actualV pm := by
  simp only [K1Spec.pinActualVal, K1Spec.pinKeys, actualV, wantKeys, List.map_cons, List.map_nil, unjv,
    unjvObj, Assure.K1Output.valGet_jvObj, unjv_getD]

/-- `pin_refusals`'s body for one pin at index `i`, pins.rs:101-129, its refusal objects: an object pin whose `want`
fields differ (`json_eq`, :109, as grammar/K1Parse.lean's `wantOk` reads it) fills row 12's variant 2 with the two
sorted-JSON texts (:110-118, `dumps` is `py_dumps_sorted`, json.rs:426-430) and the index; its str suffixes are those
of `(pin.get("suffixes") or [])` (:120-125, the `?`); a non-object pin fills variant 1 with its type name and the
index (:127-128). -/
def pinStepT (dumps : JVal → String) (version : String) (i : Nat) : JVal → Option (List JVal × List String)
  | .obj pm =>
    match (if K1Parse.wantOk version pm then some []
           else (refusalVariant "parser_pin" 2 [("want_json", dumps (wantV version)),
             ("actual_json", dumps (actualV pm)), ("i", toString i)]).map ([·])) with
    | none => none
    | some refs =>
      match K1Parse.pyIter (get pm "suffixes") with
      | none => none
      | some vs => some (refs, vs.filterMap (fun v => match v with | .str s => some s | _ => none))
  | .null => (refusalVariant "parser_pin" 1 [("type", typeName .null), ("i", toString i)]).map (fun r => ([r], []))
  | .bool b => (refusalVariant "parser_pin" 1 [("type", typeName (.bool b)), ("i", toString i)]).map (fun r => ([r], []))
  | .int n => (refusalVariant "parser_pin" 1 [("type", typeName (.int n)), ("i", toString i)]).map (fun r => ([r], []))
  | .str t => (refusalVariant "parser_pin" 1 [("type", typeName (.str t)), ("i", toString i)]).map (fun r => ([r], []))
  | .arr a => (refusalVariant "parser_pin" 1 [("type", typeName (.arr a)), ("i", toString i)]).map (fun r => ([r], []))

/-- The pin loop indexed from `i`, pins.rs:101-130, its refusal objects and suffixes in order. -/
def pinLoopFromT (dumps : JVal → String) (version : String) (i : Nat) : List JVal → Option (List JVal × List String)
  | [] => some ([], [])
  | pin :: rest =>
    match pinStepT dumps version i pin with
    | none => none
    | some (r, s) =>
      match pinLoopFromT dumps version (i + 1) rest with
      | none => none
      | some (rs, ss) => some (r ++ rs, s ++ ss)

/-- `pin_refusals`, pins.rs:90-132, its refusal objects: an empty pin list is row 12's variant 0 (:94-96, "no pin" at
"/parser_pins"); otherwise the indexed loop (:101-130). -/
def pinLoopT (dumps : JVal → String) (version : String) (pins : List JVal) : Option (List JVal × List String) :=
  if pins.isEmpty then (refusalVariant "parser_pin" 0 []).map (fun r => ([r], [])) else pinLoopFromT dumps version 0 pins

/-- The pin refusal objects the twin computes (none off the domain, where parse exits 2). -/
def pinTextsOf (dumps : JVal → String) (version : String) (pins : List JVal) : List JVal :=
  ((pinLoopT dumps version pins).map (·.1)).getD []

/-! The twin's pin objects are K1Spec's `pinTextsOf`, with the `dumps` read through `unjv` (D-c-pin): each refusal the
twin fills by `refusal_variant` (`refusal_pin0`/`refusal_pin1`/`refusal_pin2`) is K1Spec's `refusalVal`, and the
object/non-object and `wantOk`/`pinFieldsOk` splits line up. -/

/-- The non-object pin step: its one variant-1 object is K1Spec's `pinTextOne` (a non-object `jv pin`). -/
theorem pinStepT_text_nonobj (dumps : JVal → String) (version : String) (i : Nat) (pin : JVal) (r : List JVal)
    (s : List String)
    (hstep : pinStepT dumps version i pin
      = (refusalVariant "parser_pin" 1 [("type", typeName pin), ("i", toString i)]).map (fun r => ([r], [])))
    (hjv : K1Spec.pinTextOne (fun v => dumps (unjv v)) version i (jv pin)
      = [K1Spec.refusalVal "parser_unavailable" "pin" "a pin object" (K1Spec.pyTypeName (jv pin)) "parse"
          (.pointer ("/parser_pins/" ++ toString i))])
    (h : pinStepT dumps version i pin = some (r, s)) :
    jvList r = K1Spec.pinTextOne (fun v => dumps (unjv v)) version i (jv pin) := by
  obtain ⟨x, hx⟩ := refusalVariant_some 1 [("type", typeName pin), ("i", toString i)]
  rw [hstep, hx] at h
  simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
  obtain ⟨rfl, _⟩ := h
  have hp := refusal_pin1 (typeName pin) (toString i)
  rw [hx] at hp
  simp only [Option.map_some, Option.some.injEq] at hp
  rw [hjv, jvList, jvList, hp, ← typeName_eq]

/-- One pin step's refusal objects are K1Spec's `pinTextOne` of the pin read as a `K1Spec.Val`. -/
theorem pinStepT_text (dumps : JVal → String) (version : String) (i : Nat) (pin : JVal) (r : List JVal)
    (s : List String) (h : pinStepT dumps version i pin = some (r, s)) :
    jvList r = K1Spec.pinTextOne (fun v => dumps (unjv v)) version i (jv pin) := by
  cases pin with
  | obj pm =>
    simp only [pinStepT] at h
    rw [wantOk_eq] at h
    simp only [jv, K1Spec.pinTextOne]
    by_cases hw : K1Spec.pinFieldsOk version (jvObj pm) = true
    · simp only [hw, ↓reduceIte] at h ⊢
      cases hy : K1Parse.pyIter (get pm "suffixes") with
      | none => simp [hy] at h
      | some vs => simp only [hy, Option.some.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, _⟩ := h; rfl
    · simp only [hw, Bool.false_eq_true, ↓reduceIte] at h ⊢
      obtain ⟨x, hx⟩ := refusalVariant_some 2 [("want_json", dumps (wantV version)),
        ("actual_json", dumps (actualV pm)), ("i", toString i)]
      cases hy : K1Parse.pyIter (get pm "suffixes") with
      | none => rw [hx] at h; simp [hy] at h
      | some vs =>
        simp only [hx, hy, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, _⟩ := h
        have hp := refusal_pin2 (dumps (wantV version)) (dumps (actualV pm)) (toString i)
        rw [hx] at hp
        simp only [Option.map_some, Option.some.injEq] at hp
        simp only [jvList, hp, unjv_pinWant, unjv_pinActual]
  | null => exact pinStepT_text_nonobj dumps version i .null r s rfl rfl h
  | bool b => exact pinStepT_text_nonobj dumps version i (.bool b) r s rfl rfl h
  | int n => exact pinStepT_text_nonobj dumps version i (.int n) r s rfl rfl h
  | str t => exact pinStepT_text_nonobj dumps version i (.str t) r s rfl rfl h
  | arr a => exact pinStepT_text_nonobj dumps version i (.arr a) r s rfl rfl h

/-- The indexed pin loop's refusal objects are K1Spec's `pinTextsFrom`. -/
theorem pinLoopFromT_text (dumps : JVal → String) (version : String) : ∀ (i : Nat) (pins : List JVal)
    (rt : List JVal) (st : List String), pinLoopFromT dumps version i pins = some (rt, st) →
    jvList rt = K1Spec.pinTextsFrom (fun v => dumps (unjv v)) version i (jvList pins)
  | _, [], rt, st, h => by simp only [pinLoopFromT, Option.some.injEq, Prod.mk.injEq] at h;
                           obtain ⟨rfl, _⟩ := h; rfl
  | i, pin :: rest, rt, st, h => by
    simp only [pinLoopFromT] at h
    cases hs : pinStepT dumps version i pin with
    | none => simp [hs] at h
    | some rs =>
      obtain ⟨r, s⟩ := rs
      simp only [hs] at h
      cases hl : pinLoopFromT dumps version (i + 1) rest with
      | none => simp [hl] at h
      | some rsss =>
        obtain ⟨rs2, ss2⟩ := rsss
        simp only [hl, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, _⟩ := h
        rw [jvList_append, pinStepT_text dumps version i pin r s hs,
          pinLoopFromT_text dumps version (i + 1) rest rs2 ss2 hl]
        simp only [jvList, K1Spec.pinTextsFrom]

/-- **The twin's pin refusal objects are K1Spec's `pinTextsOf`**: whenever the twin returns, its row-12 objects, read as
`K1Spec.Val`s, are `K1Spec.pinTextsOf` of the pins (the `dumps` read through `unjv`). -/
theorem pinLoopT_text (dumps : JVal → String) (version : String) (pins : List JVal) (rt : List JVal)
    (st : List String) (h : pinLoopT dumps version pins = some (rt, st)) :
    jvList rt = K1Spec.pinTextsOf (fun v => dumps (unjv v)) version (jvList pins) := by
  unfold pinLoopT K1Spec.pinTextsOf at *
  by_cases he : pins.isEmpty
  · obtain ⟨x, hx⟩ := refusalVariant_some 0 ([] : List (String × String))
    simp only [he, hx, Option.map_some] at h
    obtain ⟨rfl, _⟩ := h
    have hje : (jvList pins).isEmpty = true := by
      cases pins with | nil => rfl | cons _ _ => simp at he
    have hp := refusal_pin0
    rw [hx] at hp
    simp only [Option.map_some, Option.some.injEq] at hp
    simp only [hje, ↓reduceIte, jvList, hp]
  · have hje : (jvList pins).isEmpty = false := by
      cases pins with | nil => simp at he | cons _ _ => rfl
    simp only [he, Bool.false_eq_true, ↓reduceIte, hje] at h ⊢
    exact pinLoopFromT_text dumps version 0 pins rt st h

/-! ## Parse's refusal objects and gap rows (kernel/src/k1/parse.rs) -/

/-- One failure with its refusal object, parse.rs:262: path, sort line, refusal. -/
structure FailV where
  path : String
  line : Int
  refusal : JVal

/-- `failure`, parse.rs:225-249, its refusal object: the kind (:226) and the msg (:227-230, the `?`); a SyntaxError
(:232-238) fills row 13 with the msg, the path and `lineno or 0` (`to_string`), and sorts at `lineno or 1`; a
ValueError or RecursionError (:240-241) fills row 14 or 15 and sorts at 1; any other kind, MemoryError included, is
exit 2 (:246-247). -/
def failureT (path : String) (err : JVal) : Option FailV :=
  let kind := (K1Parse.valueGet err "kind").bind asStr
  match (K1Parse.valueGet err "msg").bind asStr with
  | none => none
  | some msg =>
    if kind == some "SyntaxError" then
      match K1Parse.intOf (K1Parse.valueGet err "lineno") with
      | none => none
      | some ln =>
        (refusal "syntax_error" [("msg", msg), ("path", path), ("line", toString (ln.getD 0))]).map
          (fun r => ⟨path, if ln.getD 0 == 0 then 1 else ln.getD 0, r⟩)
    else if kind == some "ValueError" then (refusal "value_error" [("msg", msg), ("path", path)]).map (fun r => ⟨path, 1, r⟩)
    else if kind == some "RecursionError" then
      (refusal "recursion_error" [("msg", msg), ("path", path)]).map (fun r => ⟨path, 1, r⟩)
    else none

/-- The candidate loop's three vectors, parse.rs:260-262 and :266, its failures with their refusal objects. -/
structure PassV where
  trees : List (String × String)
  failures : List FailV
  candidates : List String

/-- The candidate loop, parse.rs:268-295 (as grammar/K1Parse.lean's `rowLoop`, its failures carrying their objects): a
row no active suffix selects is passed over (:269-271); a skipped candidate is the empty Module, a tree with the row's
sha (:276-279); a candidate without its entry is exit 2 (:281-284); a tree (:285-287), else a failure (:288-289), else
exit 2 (:290-294). -/
def rowLoopT (files : List (String × K1Parse.Source)) (suffixes : List String) : List K1Parse.Row → Option PassV
  | [] => some ⟨[], [], []⟩
  | row :: rest =>
    if !K1Parse.isCandidate suffixes row then rowLoopT files suffixes rest
    else if row.skipped then
      (rowLoopT files suffixes rest).map
        (fun p => ⟨(row.path, row.sha256) :: p.trees, p.failures, row.path :: p.candidates⟩)
    else match K1Parse.filesGet files row.path with
      | none => none
      | some src =>
        if src.tree.isSome then
          (rowLoopT files suffixes rest).map
            (fun p => ⟨(row.path, row.sha256) :: p.trees, p.failures, row.path :: p.candidates⟩)
        else match src.error with
          | none => none
          | some err =>
            match failureT row.path err with
            | none => none
            | some f => (rowLoopT files suffixes rest).map (fun p => ⟨p.trees, f :: p.failures, row.path :: p.candidates⟩)

/-- `(a.0, a.1) <= (b.0, b.1)`, parse.rs:300. -/
def keyLEV (a b : FailV) : Bool := decide (a.path < b.path) || (a.path == b.path && decide (a.line ≤ b.line))

def insertV (f : FailV) : List FailV → List FailV
  | [] => [f]
  | g :: gs => if keyLEV f g then f :: g :: gs else g :: insertV f gs

/-- `failures.sort_by(...)`, parse.rs:300, stable. -/
def sortV : List FailV → List FailV
  | [] => []
  | f :: fs => insertV f (sortV fs)

/-- The split, parse.rs:301-313: with no tree built (the empty Module counts, :304), or at a declared path, a
failure's refusal object; else its gap row `{path, line, class}` (:307-311). -/
def splitV (treesEmpty : Bool) (declared : List String) : List FailV → List JVal × List JVal
  | [] => ([], [])
  | f :: fs =>
    let rest := splitV treesEmpty declared fs
    if treesEmpty || declared.contains f.path then (f.refusal :: rest.1, rest.2)
    else (rest.1, .obj [("path", .str f.path), ("line", .int (toString f.line)), ("class", .str "parse_error")] :: rest.2)

/-- **Parse's refusal objects and gap rows**, parse.rs:253-317 (as grammar/K1Parse.lean's `parse`): the pins first
(:255-256, the `?`); with a pin refused the `:265` gate is closed, and the refusals are the pin refusals, with no gap;
otherwise the candidate loop over the collected suffixes (:266-295), the declared paths when a failure was pushed
(:296-298, the `?`), the sort (:300) and the split (:301-313). `hashed` (:317, the `?`) runs either way. -/
def parseTextsT (dumps : JVal → String) (files : List (String × K1Parse.Source)) (ing : K1Parse.Ingest)
    (pins : List JVal) (version : String) : Option (List JVal × List JVal) :=
  match pinLoopT dumps version pins with
  | none => none
  | some (pinRefs, suffixes) =>
    if pinRefs.isEmpty then
      match rowLoopT files suffixes ing.rows with
      | none => none
      | some p =>
        let split : Option (List JVal × List JVal) :=
          if p.failures.isEmpty then some ([], [])
          else match K1Parse.declaredPaths ing.decl p.candidates with
            | none => none
            | some declared => some (splitV p.trees.isEmpty declared (sortV p.failures))
        match split, K1Parse.hashedOk ing with
        | some rg, some _ => some rg
        | _, _ => none
    else
      match K1Parse.hashedOk ing with
      | none => none
      | some _ => some (pinRefs, [])

/-! ## Parse: the abstraction -/

/-- A failure as K1Spec's `FailT`: the error's kind, msg and lineno as the snapshot gives them. -/
def failT (path : String) (err : JVal) : K1Spec.FailT :=
  ⟨path, ((K1Parse.valueGet err "kind").bind asStr).getD "", ((K1Parse.valueGet err "msg").bind asStr).getD "",
    (K1Parse.intOf (K1Parse.valueGet err "lineno")).getD none⟩

/-- The failures as K1Spec's, in source_files order: each candidate that is not skipped whose entry has no tree, from
its error. -/
def failTs (files : List (String × K1Parse.Source)) (suffixes : List String) (rows : List K1Parse.Row) :
    List K1Spec.FailT :=
  rows.filterMap fun row =>
    if !K1Parse.isCandidate suffixes row then none
    else if row.skipped then none
    else match K1Parse.filesGet files row.path with
      | some src => if src.tree.isSome then none else src.error.map (failT row.path)
      | none => none

/-- K1Spec's parse texts behind the pin gate (K1Spec's `parseRefusalsP`/`parseGapsP` gate, pipeline.py:898): with no
pin refused, `parseTexts`; with one refused, K1Spec's own pin refusal objects `K1Spec.pinTextsOf` and no gap
(pipeline.py:878-893, no longer a given). `dumps` is the kernel's sorted-JSON text read through `unjv`, and `version`
and `pins` the pins the twin reads. -/
def parseTextsG (dumps : K1Spec.Val → String) (version : String) (pins : List K1Spec.Val)
    (ps : List K1Spec.PinIn) (names located cands : List String)
    (treesEmpty : Bool) (fails : List K1Spec.FailT) : List K1Spec.Val × List K1Spec.Val :=
  if K1Spec.pinRefusals ps = [] then K1Spec.parseTexts names located cands treesEmpty fails
  else (K1Spec.pinTextsOf dumps version pins, [])

/-! ## Parse: the pins -/

/-- The twin's pin step returns where the rule-only one does, with as many refusals and the same suffixes. -/
theorem pinStepT_rel (dumps : JVal → String) (version : String) (i : Nat) (pin : JVal) :
    (pinStepT dumps version i pin).map (fun p => (p.1.length, p.2)) =
      (K1Parse.pinStep version i pin).map (fun p => (p.1.length, p.2)) := by
  cases pin with
  | obj pm =>
    simp only [pinStepT, K1Parse.pinStep]
    obtain ⟨x, hx⟩ := refusalVariant_some 2 [("want_json", dumps (wantV version)), ("actual_json", dumps (actualV pm)),
      ("i", toString i)]
    cases hw : K1Parse.wantOk version pm <;> simp only [hx, ↓reduceIte, Bool.false_eq_true, Option.map_some] <;>
      cases K1Parse.pyIter (get pm "suffixes") <;> simp <;> (try congr 1) <;> (try (funext v; cases v <;> rfl))
  | null =>
    obtain ⟨x, hx⟩ := refusalVariant_some 1 [("type", typeName .null), ("i", toString i)]
    simp only [pinStepT, K1Parse.pinStep, hx, Option.map_some]
    simp
  | bool b =>
    obtain ⟨x, hx⟩ := refusalVariant_some 1 [("type", typeName (.bool b)), ("i", toString i)]
    simp only [pinStepT, K1Parse.pinStep, hx, Option.map_some]
    simp
  | int n =>
    obtain ⟨x, hx⟩ := refusalVariant_some 1 [("type", typeName (.int n)), ("i", toString i)]
    simp only [pinStepT, K1Parse.pinStep, hx, Option.map_some]
    simp
  | str t =>
    obtain ⟨x, hx⟩ := refusalVariant_some 1 [("type", typeName (.str t)), ("i", toString i)]
    simp only [pinStepT, K1Parse.pinStep, hx, Option.map_some]
    simp
  | arr l =>
    obtain ⟨x, hx⟩ := refusalVariant_some 1 [("type", typeName (.arr l)), ("i", toString i)]
    simp only [pinStepT, K1Parse.pinStep, hx, Option.map_some]
    simp

theorem pinLoopFromT_rel (dumps : JVal → String) (version : String) (i : Nat) (pins : List JVal) :
    (pinLoopFromT dumps version i pins).map (fun p => (p.1.length, p.2)) =
      (K1Parse.pinLoopFrom version i pins).map (fun p => (p.1.length, p.2)) := by
  induction pins generalizing i with
  | nil => rfl
  | cons pin rest ih =>
    have h1 := pinStepT_rel dumps version i pin
    have h2 := ih (i + 1)
    simp only [pinLoopFromT, K1Parse.pinLoopFrom]
    cases hs : pinStepT dumps version i pin with
    | none =>
      cases ht : K1Parse.pinStep version i pin with
      | none => rfl
      | some b => rw [hs, ht] at h1; simp at h1
    | some a =>
      cases ht : K1Parse.pinStep version i pin with
      | none => rw [hs, ht] at h1; simp at h1
      | some b =>
        obtain ⟨r, s⟩ := a
        obtain ⟨r', s'⟩ := b
        rw [hs, ht] at h1
        simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at h1
        cases hl : pinLoopFromT dumps version (i + 1) rest with
        | none =>
          cases hm : K1Parse.pinLoopFrom version (i + 1) rest with
          | none => rfl
          | some d => rw [hl, hm] at h2; simp at h2
        | some c =>
          cases hm : K1Parse.pinLoopFrom version (i + 1) rest with
          | none => rw [hl, hm] at h2; simp at h2
          | some d =>
            obtain ⟨rs, ss⟩ := c
            obtain ⟨rs', ss'⟩ := d
            rw [hl, hm] at h2
            simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at h2
            simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq, List.length_append]
            exact ⟨by omega, by rw [h1.2, h2.2]⟩

/-- **The pin twin returns where `pinLoop` does**, with as many refusals (so the gate is the same) and the same
suffixes. -/
theorem pinLoopT_rel (dumps : JVal → String) (version : String) (pins : List JVal) :
    (pinLoopT dumps version pins).map (fun p => (p.1.length, p.2)) =
      (K1Parse.pinLoop version pins).map (fun p => (p.1.length, p.2)) := by
  unfold pinLoopT K1Parse.pinLoop
  cases pins with
  | nil => obtain ⟨x, hx⟩ := refusalVariant_some 0 []; simp [hx]
  | cons p ps =>
    simp only [List.isEmpty_cons, Bool.false_eq_true, ↓reduceIte]
    exact pinLoopFromT_rel dumps version 0 _

/-! ## Parse: the proofs -/

theorem failureT_eq (path : String) (err : JVal) (f : FailV) (h : failureT path err = some f) :
    f.path = path ∧ f.line = K1Spec.failSortLine (failT path err) ∧ jv f.refusal = K1Spec.failText (failT path err) := by
  unfold failureT at h
  unfold K1Spec.failSortLine K1Spec.failText failT
  cases hm : (K1Parse.valueGet err "msg").bind asStr with
  | none => simp [hm] at h
  | some msg =>
    simp only [hm, Option.getD_some] at h ⊢
    cases hk : (K1Parse.valueGet err "kind").bind asStr with
    | none => simp [hk] at h
    | some kind =>
      simp only [hk, Option.getD_some] at h ⊢
      by_cases hs : kind = "SyntaxError"
      · subst hs
        simp only [↓reduceIte, beq_self_eq_true] at h ⊢
        cases hl : K1Parse.intOf (K1Parse.valueGet err "lineno") with
        | none => simp [hl] at h
        | some ln =>
          simp only [hl, Option.getD_some] at h ⊢
          have hv := refusal_syntax path msg (toString (ln.getD 0))
          cases hx : refusal "syntax_error" [("msg", msg), ("path", path), ("line", toString (ln.getD 0))] with
          | none => rw [hx] at h; simp at h
          | some x =>
            rw [hx] at hv
            simp only [hx, Option.map_some, Option.some.injEq] at h hv
            subst h
            refine ⟨rfl, ?_, hv⟩
            cases ln with
            | none => simp
            | some n => by_cases hn : n = 0 <;> simp [hn]
      · have hs' : (some kind == some "SyntaxError") = false := by simpa using hs
        simp only [hs', Bool.false_eq_true, ↓reduceIte] at h ⊢
        by_cases hvk : kind = "ValueError"
        · subst hvk
          simp only [beq_self_eq_true, ↓reduceIte] at h
          have hv := refusal_value path msg
          cases hx : refusal "value_error" [("msg", msg), ("path", path)] with
          | none => simp [hx] at h
          | some x =>
            rw [hx] at hv
            simp only [hx, Option.map_some, Option.some.injEq] at h hv
            subst h; exact ⟨rfl, rfl, hv⟩
        · have hv' : (some kind == some "ValueError") = false := by simpa using hvk
          simp only [hv', Bool.false_eq_true, ↓reduceIte] at h
          by_cases hrk : kind = "RecursionError"
          · subst hrk
            simp only [beq_self_eq_true, ↓reduceIte] at h
            have hv := refusal_recursion path msg
            cases hx : refusal "recursion_error" [("msg", msg), ("path", path)] with
            | none => simp [hx] at h
            | some x =>
              rw [hx] at hv
              simp only [hx, Option.map_some, Option.some.injEq] at h hv
              subst h; exact ⟨rfl, rfl, hv⟩
          · have hr' : (some kind == some "RecursionError") = false := by simpa using hrk
            simp [hr'] at h

theorem failureT_isSome (path : String) (err : JVal) : (failureT path err).isSome = (K1Parse.failure path err).isSome := by
  unfold failureT K1Parse.failure
  cases hm : (K1Parse.valueGet err "msg").bind asStr with
  | none => rfl
  | some msg =>
    simp only []
    cases hk : (K1Parse.valueGet err "kind").bind asStr with
    | none => simp
    | some kind =>
      by_cases hs : kind = "SyntaxError"
      · subst hs
        simp only [beq_self_eq_true, ↓reduceIte]
        cases hl : K1Parse.intOf (K1Parse.valueGet err "lineno") with
        | none => rfl
        | some ln =>
          have := some_of_map (refusal_syntax path msg (toString (ln.getD 0)))
          simp only [Option.isSome_map, Option.isSome_some]
          exact this
      · have hs' : (some kind == some "SyntaxError") = false := by simpa using hs
        simp only [hs', Bool.false_eq_true, ↓reduceIte]
        by_cases hvk : kind = "ValueError"
        · subst hvk
          simp only [beq_self_eq_true, ↓reduceIte, Option.isSome_map, Option.isSome_some]
          exact some_of_map (refusal_value path msg)
        · have hv' : (some kind == some "ValueError") = false := by simpa using hvk
          simp only [hv', Bool.false_eq_true, ↓reduceIte]
          by_cases hrk : kind = "RecursionError"
          · subst hrk
            simp only [beq_self_eq_true, ↓reduceIte, Option.isSome_map, Option.isSome_some]
            exact some_of_map (refusal_recursion path msg)
          · have hr' : (some kind == some "RecursionError") = false := by simpa using hrk
            simp [hr']

/-- A failure as the triple the split reads: path, sort line, refusal object (read as K1Spec's). -/
def projV (f : FailV) : String × Int × K1Spec.Val := (f.path, f.line, jv f.refusal)

/-- K1Spec's failure as the same triple. -/
def projT (t : K1Spec.FailT) : String × Int × K1Spec.Val := (t.path, K1Spec.failSortLine t, K1Spec.failText t)

theorem rowLoopT_isSome (files : List (String × K1Parse.Source)) (suffixes : List String) (rows : List K1Parse.Row) :
    (rowLoopT files suffixes rows).isSome = (K1Parse.rowLoop files suffixes rows).isSome := by
  induction rows with
  | nil => rfl
  | cons row rest ih =>
    simp only [rowLoopT, K1Parse.rowLoop]
    by_cases hc : K1Parse.isCandidate suffixes row = true
    · simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      by_cases hsk : row.skipped = true
      · simp only [hsk, ↓reduceIte, Option.isSome_map]
        rw [ih]; cases K1Parse.rowLoop files suffixes rest <;> rfl
      · simp only [hsk, Bool.false_eq_true, ↓reduceIte]
        cases hg : K1Parse.filesGet files row.path with
        | none => rfl
        | some src =>
          simp only [K1Parse.rowOutcome]
          cases ht : src.tree.isSome with
          | true =>
            simp only [↓reduceIte, Option.isSome_map]
            rw [ih]; cases K1Parse.rowLoop files suffixes rest <;> rfl
          | false =>
            simp only [Bool.false_eq_true, ↓reduceIte]
            cases he : src.error with
            | none => rfl
            | some err =>
              have hf := failureT_isSome row.path err
              cases hx : failureT row.path err <;> cases hy : K1Parse.failure row.path err <;>
                simp only [hx, hy, Option.isSome_none, Option.isSome_some, Option.map_none, Option.map_some,
                  Bool.false_eq_true, Bool.true_eq_false] at hf ⊢
              all_goals (cases hl : rowLoopT files suffixes rest <;> cases hm : K1Parse.rowLoop files suffixes rest <;>
                simp_all)
    · simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte]
      exact ih

theorem rowLoopT_eq (files : List (String × K1Parse.Source)) (suffixes : List String) (rows : List K1Parse.Row)
    (p : PassV) (h : rowLoopT files suffixes rows = some p) :
    p.candidates = K1Parse.candidates suffixes rows ∧ p.trees.isEmpty = K1Parse.treesEmpty files suffixes rows ∧
      p.failures.map projV = (failTs files suffixes rows).map projT := by
  induction rows generalizing p with
  | nil =>
    simp only [rowLoopT, Option.some.injEq] at h
    subst h
    simp [K1Parse.candidates, K1Parse.treesEmpty, failTs]
  | cons row rest ih =>
    simp only [rowLoopT] at h
    simp only [K1Parse.candidates, K1Parse.treesEmpty, failTs, List.filter_cons, List.any_cons, List.filterMap_cons]
      at ih ⊢
    by_cases hc : K1Parse.isCandidate suffixes row = true
    · simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
      simp only [hc, ↓reduceIte, Bool.not_true, Bool.true_and, List.map_cons, Bool.false_eq_true]
      by_cases hsk : row.skipped = true
      · simp only [hsk, ↓reduceIte, Bool.true_or] at h ⊢
        cases hl : rowLoopT files suffixes rest with
        | none => simp [hl] at h
        | some q =>
          simp only [hl, Option.map_some, Option.some.injEq] at h
          subst h
          obtain ⟨h1, h2, h3⟩ := ih q hl
          simp [h1, h3]
      · simp only [hsk, Bool.false_eq_true, ↓reduceIte, Bool.false_or] at h ⊢
        cases hg : K1Parse.filesGet files row.path with
        | none => simp [hg] at h
        | some src =>
          simp only [hg] at h ⊢
          cases ht : src.tree.isSome with
          | true =>
            simp only [ht, ↓reduceIte] at h ⊢
            cases hl : rowLoopT files suffixes rest with
            | none => simp [hl] at h
            | some q =>
              simp only [hl, Option.map_some, Option.some.injEq] at h
              subst h
              obtain ⟨h1, h2, h3⟩ := ih q hl
              simp [h1, h3]
          | false =>
            simp only [ht, Bool.false_eq_true, ↓reduceIte] at h ⊢
            cases he : src.error with
            | none => simp [he] at h
            | some err =>
              simp only [he] at h ⊢
              cases hx : failureT row.path err with
              | none => simp [hx] at h
              | some f =>
                simp only [hx] at h
                cases hl : rowLoopT files suffixes rest with
                | none => simp [hl] at h
                | some q =>
                  simp only [hl, Option.map_some, Option.some.injEq] at h
                  subst h
                  obtain ⟨h1, h2, h3⟩ := ih q hl
                  obtain ⟨e1, e2, e3⟩ := failureT_eq row.path err f hx
                  refine ⟨by simp [h1], by simpa using h2, ?_⟩
                  simp [h3, projV, projT, e1, e2, e3, failT]
    · simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte] at h
      simp only [hc, Bool.not_false, Bool.false_eq_true, ↓reduceIte, Bool.false_and, Bool.false_or]
      exact ih p h

theorem keyLE_eq (f g : FailV) (t u : K1Spec.FailT) (hf : projV f = projT t) (hg : projV g = projT u) :
    keyLEV f g = K1Spec.failKeyLE t u := by
  simp only [projV, projT, Prod.mk.injEq] at hf hg
  simp [keyLEV, K1Spec.failKeyLE, hf.1, hf.2.1, hg.1, hg.2.1]

theorem insert_comm (f : FailV) (t : K1Spec.FailT) (hft : projV f = projT t) :
    ∀ (fs : List FailV) (ts : List K1Spec.FailT), fs.map projV = ts.map projT →
      (insertV f fs).map projV = (K1Spec.insertFailT t ts).map projT
  | [], [], _ => by simp [insertV, K1Spec.insertFailT, hft]
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | g :: gs, u :: us, h => by
    simp only [List.map_cons, List.cons.injEq] at h
    simp only [insertV, K1Spec.insertFailT]
    rw [keyLE_eq f g t u hft h.1]
    split
    · simp [hft, h.1, h.2]
    · simp [h.1, insert_comm f t hft gs us h.2]

theorem sort_comm : ∀ (fs : List FailV) (ts : List K1Spec.FailT), fs.map projV = ts.map projT →
    (sortV fs).map projV = (K1Spec.sortFailT ts).map projT
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | f :: fs, t :: ts, h => by
    simp only [List.map_cons, List.cons.injEq] at h
    simp only [sortV, K1Spec.sortFailT]
    exact insert_comm f t h.1 (sortV fs) (K1Spec.sortFailT ts) (sort_comm fs ts h.2)

theorem split_comm (te : Bool) (D S : List String) (hD : ∀ x, D.contains x = S.contains x) :
    ∀ (fs : List FailV) (ts : List K1Spec.FailT), fs.map projV = ts.map projT →
      (jvList (splitV te D fs).1, jvList (splitV te D fs).2) =
        ((ts.filter (fun t => K1Spec.keepsRefusal te (S.contains t.path))).map K1Spec.failText,
         (ts.filter (fun t => !K1Spec.keepsRefusal te (S.contains t.path))).map K1Spec.gapRow)
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | f :: fs, t :: ts, h => by
    simp only [List.map_cons, List.cons.injEq, projV, projT, Prod.mk.injEq] at h
    obtain ⟨⟨hp, hl, hr⟩, hrest⟩ := h
    have ih := split_comm te D S hD fs ts hrest
    simp only [Prod.mk.injEq] at ih
    have hk : (te || D.contains f.path) = K1Spec.keepsRefusal te (S.contains t.path) := by
      rw [hD, hp]; rfl
    simp only [splitV, List.filter_cons, hk]
    cases K1Spec.keepsRefusal te (S.contains t.path) <;>
      simp [jvList, ih.1, ih.2, hr, K1Spec.gapRow, jv, K1Output.jvObj, hp, hl]

theorem rowLoop_len (files : List (String × K1Parse.Source)) (suffixes : List String) (rows : List K1Parse.Row)
    (p : PassV) (q : K1Parse.Pass) (hp : rowLoopT files suffixes rows = some p)
    (hq : K1Parse.rowLoop files suffixes rows = some q) : p.failures.length = q.failures.length := by
  induction rows generalizing p q with
  | nil => simp [rowLoopT] at hp; simp [K1Parse.rowLoop] at hq; subst hp; subst hq; rfl
  | cons row rest ih =>
    simp only [rowLoopT] at hp
    simp only [K1Parse.rowLoop] at hq
    by_cases hc : K1Parse.isCandidate suffixes row = true
    · simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hp hq
      by_cases hsk : row.skipped = true
      · simp only [hsk, ↓reduceIte] at hp hq
        cases hl : rowLoopT files suffixes rest <;> cases hm : K1Parse.rowLoop files suffixes rest <;>
          simp [hl, hm] at hp hq
        subst hp; subst hq; simpa using ih _ _ hl hm
      · simp only [hsk, Bool.false_eq_true, ↓reduceIte] at hp hq
        cases hg : K1Parse.filesGet files row.path with
        | none => simp [hg] at hp
        | some src =>
          simp only [hg, K1Parse.rowOutcome] at hp hq
          cases ht : src.tree.isSome with
          | true =>
            simp only [ht, ↓reduceIte] at hp hq
            cases hl : rowLoopT files suffixes rest <;> cases hm : K1Parse.rowLoop files suffixes rest <;>
              simp [hl, hm] at hp hq
            subst hp; subst hq; simpa using ih _ _ hl hm
          | false =>
            simp only [ht, Bool.false_eq_true, ↓reduceIte] at hp hq
            cases he : src.error with
            | none => simp [he] at hp
            | some err =>
              simp only [he] at hp hq
              cases hx : failureT row.path err <;> cases hy : K1Parse.failure row.path err <;> simp [hx, hy] at hp hq
              cases hl : rowLoopT files suffixes rest <;> cases hm : K1Parse.rowLoop files suffixes rest <;>
                simp [hl, hm] at hp hq
              subst hp; subst hq; simpa using ih _ _ hl hm
    · simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte] at hp hq
      exact ih p q hp hq

/-- **Parse's twin returns exactly on parse's domain** (grammar/K1Parse.lean's `inParseDomain`, the pins included). -/
theorem parseTextsT_isSome (dumps : JVal → String) (files : List (String × K1Parse.Source)) (ing : K1Parse.Ingest)
    (pins : List JVal) (version : String) :
    (parseTextsT dumps files ing pins version).isSome = K1Parse.inParseDomain files ing pins version := by
  rw [← K1Parse.parse_isSome_iff]
  unfold parseTextsT K1Parse.parse
  have hrel := pinLoopT_rel dumps version pins
  cases hpt : pinLoopT dumps version pins with
  | none =>
    cases hpl : K1Parse.pinLoop version pins with
    | none => rfl
    | some b => rw [hpt, hpl] at hrel; simp at hrel
  | some a =>
    cases hpl : K1Parse.pinLoop version pins with
    | none => rw [hpt, hpl] at hrel; simp at hrel
    | some b =>
      obtain ⟨rt, st⟩ := a
      obtain ⟨pinRefs, suffixes⟩ := b
      rw [hpt, hpl] at hrel
      simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at hrel
      obtain ⟨hlen, hsuf⟩ := hrel
      subst st
      have hem : rt.isEmpty = pinRefs.isEmpty := by
        cases rt <;> cases pinRefs <;> simp_all
      simp only [hem]
      cases hpe : pinRefs.isEmpty
      · simp only [Bool.false_eq_true, ↓reduceIte]
        cases K1Parse.hashedOk ing <;> rfl
      · simp only [↓reduceIte]
        have hr := rowLoopT_isSome files suffixes ing.rows
        cases hp : rowLoopT files suffixes ing.rows with
        | none =>
          cases hq : K1Parse.rowLoop files suffixes ing.rows with
          | none => rfl
          | some q => simp [hp, hq] at hr
        | some p =>
          cases hq : K1Parse.rowLoop files suffixes ing.rows with
          | none => simp [hp, hq] at hr
          | some q =>
            have hlen := rowLoop_len files suffixes ing.rows p q hp hq
            have hc1 := (rowLoopT_eq files suffixes ing.rows p hp).1
            have hc2 := (K1Parse.rowLoop_eq files suffixes ing.rows q hq).1
            have he : p.failures.isEmpty = q.failures.isEmpty := by
              cases hpf : p.failures <;> cases hqf : q.failures <;> simp_all
            simp only []
            rw [he, hc1, ← hc2]
            cases hqe : q.failures.isEmpty
            · simp only [Bool.false_eq_true, ↓reduceIte]
              cases hd : K1Parse.declaredPaths ing.decl q.candidates <;> cases hh : K1Parse.hashedOk ing <;> rfl
            · simp only [↓reduceIte]
              cases hh : K1Parse.hashedOk ing <;> rfl

/-- **Parse's refusal objects and gap rows are K1Spec's behind the gate**: whenever the twin returns, with no pin
refused they are K1Spec's `parseTexts` of the input's abstraction over the collected suffixes; with a pin refused they
are the pin refusal objects and no gap. -/
theorem parseTextsT_eq (dumps : JVal → String) (files : List (String × K1Parse.Source)) (ing : K1Parse.Ingest)
    (pins : List JVal) (version : String) (pinRefs : List K1Spec.Refusal) (suffixes : List String)
    (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes)) (rs gs : List JVal)
    (h : parseTextsT dumps files ing pins version = some (rs, gs)) :
    (jvList rs, jvList gs) = parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
      (K1Parse.abstractInput ing).names (K1Parse.abstractInput ing).located (K1Parse.candidates suffixes ing.rows)
      (K1Parse.treesEmpty files suffixes ing.rows) (failTs files suffixes ing.rows) := by
  have hpref := K1Parse.pinLoop_eq version pins pinRefs suffixes hpl
  have hrel := pinLoopT_rel dumps version pins
  rw [hpl] at hrel
  cases hpt : pinLoopT dumps version pins with
  | none => rw [hpt] at hrel; simp at hrel
  | some a =>
    obtain ⟨rt, st⟩ := a
    rw [hpt] at hrel
    simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at hrel
    obtain ⟨hlen, hsuf⟩ := hrel
    subst st
    unfold parseTextsT at h
    rw [hpt] at h
    unfold parseTextsG
    rw [← hpref]
    by_cases hpe : pinRefs = []
    · have hrt : rt = [] := List.eq_nil_of_length_eq_zero (by rw [hlen, hpe]; rfl)
      subst hrt
      simp only [hpe, ↓reduceIte, List.isEmpty_nil] at h ⊢
      cases hp : rowLoopT files suffixes ing.rows with
      | none => simp [hp] at h
      | some p =>
        simp only [hp] at h
        obtain ⟨h1, h2, h3⟩ := rowLoopT_eq files suffixes ing.rows p hp
        unfold K1Spec.parseTexts
        simp only []
        cases hfe : p.failures.isEmpty with
        | true =>
          have hf0 : p.failures = [] := List.isEmpty_iff.1 hfe
          have hft : failTs files suffixes ing.rows = [] := by
            rw [hf0] at h3; simpa using h3.symm
          simp only [hfe, ↓reduceIte] at h
          cases hh : K1Parse.hashedOk ing with
          | none => simp [hh] at h
          | some u =>
            simp only [hh, Option.some.injEq, Prod.mk.injEq] at h
            obtain ⟨rfl, rfl⟩ := h
            simp [hft, K1Spec.sortFailT, jvList]
        | false =>
          simp only [hfe, Bool.false_eq_true, ↓reduceIte] at h
          cases hdp : K1Parse.declaredPaths ing.decl p.candidates with
          | none => simp [hdp] at h
          | some D =>
            simp only [hdp] at h
            cases hh : K1Parse.hashedOk ing with
            | none => simp [hh] at h
            | some u =>
              simp only [hh, Option.some.injEq] at h
              have hD : ∀ x, D.contains x = (K1Spec.declaredPaths (K1Parse.abstractInput ing).names
                  (K1Parse.abstractInput ing).located (K1Parse.candidates suffixes ing.rows)).contains x := by
                intro x
                unfold K1Parse.declaredPaths at hdp
                cases hn : K1Parse.declaredNames ing.decl with
                | none => simp [hn] at hdp
                | some names =>
                  simp only [hn, Option.some.injEq] at hdp
                  subst hdp
                  simp only [K1Parse.abstractInput, hn, Option.getD_some, h1]
                  exact K1Parse.declaredLoop_contains names _ (K1Parse.candidates suffixes ing.rows) x
              have hs := sort_comm p.failures (failTs files suffixes ing.rows) h3
              have hsp := split_comm p.trees.isEmpty D _ hD (sortV p.failures)
                (K1Spec.sortFailT (failTs files suffixes ing.rows)) hs
              rw [← h2, ← hsp, h]
    · have hrt : rt.isEmpty = false := by
        cases rt with
        | nil => exact absurd (List.eq_nil_of_length_eq_zero (by rw [← hlen]; rfl)) hpe
        | cons _ _ => rfl
      simp only [hpe, ↓reduceIte, hrt, Bool.false_eq_true] at h ⊢
      cases hh : K1Parse.hashedOk ing with
      | none => simp [hh] at h
      | some u =>
        simp only [hh, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        simp only [jvList]
        rw [pinLoopT_text dumps version pins rt suffixes hpt]

/-! ## The theorems -/

/-- **Exit 2 is exactly off the domain**: the text-carrying twins return exactly where ingest's and parse's refusal
paths do, so 003c adds no exit-2 shape (D-c4). -/
theorem texts_isSome_iff_of (utf8Msg : ByteArray → String) (dumps : JVal → String) (declaration : List (String × JVal))
    (stored : String) (files : List (String × K1Ingest.Source)) (repository : Option JVal)
    (pfiles : List (String × K1Parse.Source)) (ing : K1Parse.Ingest) (pins : List JVal) (version : String) :
    ((ingestTextsT utf8Msg declaration stored files repository).isSome &&
        (parseTextsT dumps pfiles ing pins version).isSome) =
      (K1Ingest.inDomain declaration stored repository && K1Parse.inParseDomain pfiles ing pins version) := by
  rw [ingestTextsT_isSome, parseTextsT_isSome]

/-- **The refusal texts agree with K1Spec on the whole domain**: on every input in ingest's and parse's domains, with
the files in BTreeMap order, the kernel's ingest refusal objects are K1Spec's `ingestTexts` (each file with the mode the
repository gives it), and its parse refusal objects and gap rows (lines included, D-c7) are, with no pin refused,
K1Spec's `parseTexts` of the input's abstraction over the suffixes the pins collect, and with a pin refused the pin
refusal objects and no gap (the `:898` gate), for every UTF-8 decode-error text `utf8Msg` and every sorted-JSON text
`dumps`. -/
theorem texts_agree_on_domain_of (utf8Msg : ByteArray → String) (dumps : JVal → String)
    (declaration : List (String × JVal)) (stored : String) (files : List (String × K1Ingest.Source))
    (repository : Option JVal) (pfiles : List (String × K1Parse.Source)) (ing : K1Parse.Ingest) (pins : List JVal)
    (version : String) (pinRefs : List K1Spec.Refusal) (suffixes : List String)
    (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes))
    (hdom : (K1Ingest.inDomain declaration stored repository && K1Parse.inParseDomain pfiles ing pins version) = true)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) :
    (ingestTextsT utf8Msg declaration stored files repository).map jvList =
        some (K1Spec.ingestTextsOf utf8Msg (.obj (jvObj declaration)) stored
          (files.map (textFile ((K1Ingest.modesReader repository).getD [])))) ∧
      (parseTextsT dumps pfiles ing pins version).map (fun rg => (jvList rg.1, jvList rg.2)) =
        some (parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
          (K1Parse.abstractInput ing).names (K1Parse.abstractInput ing).located (K1Parse.candidates suffixes ing.rows)
          (K1Parse.treesEmpty pfiles suffixes ing.rows) (failTs pfiles suffixes ing.rows)) := by
  have hi := ingestTextsT_isSome utf8Msg declaration stored files repository
  have hp := parseTextsT_isSome dumps pfiles ing pins version
  simp only [Bool.and_eq_true] at hdom
  rw [hdom.1] at hi
  rw [hdom.2] at hp
  constructor
  · cases hx : ingestTextsT utf8Msg declaration stored files repository with
    | none => simp [hx] at hi
    | some xs => simp [ingestTextsT_eq utf8Msg declaration stored files repository hsorted xs hx]
  · cases hx : parseTextsT dumps pfiles ing pins version with
    | none => simp [hx] at hp
    | some rg =>
      obtain ⟨rs, gs⟩ := rg
      simp [parseTextsT_eq dumps pfiles ing pins version pinRefs suffixes hpl rs gs hx]

/-! ## The whole K1 artifact (D-c8)

`K1Output.run` takes the refusal objects and gap rows as parameters: grammar/K1Output.lean transcribes the output
path, not the text path. The kernel's own run fills them from the same ingest and parse calls (ingest.rs:205-254,
parse.rs:255-313), which this file transcribes as `ingestTextsT` and `parseTextsT`. `runK1Of` is `run` with its three
parameters instantiated by those twins over the same input: the declaration's entries, the file map and the repository
for ingest, and the rows and kept declaration ingest builds, the pins and the version for parse (as
`K1Output.inDomain` names them). The composition below is a statement about that instantiation. That the Rust's refusal
and gap values are what the twins compute is P-K1-OUTPUT-TRANSCRIPTION's (as re-keyed by PREM-K1-003c), read citation
by citation. -/

/-- The parse input ingest hands parse (ingest.rs:204, :212-254): the rows and the kept declaration. -/
def parseIng (sha : ByteArray → String) (declaration : JVal) (files : List (String × K1Parse.Source)) : K1Parse.Ingest :=
  let d := (K1Output.declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_")
  ⟨K1Output.rowLoop sha ((K1Output.roots d).getD []) files, d⟩

/-- The kernel's run with its refusal objects and gap rows those the text twins compute. -/
def runK1Of (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (utf8Msg : ByteArray → String)
    (dumps : JVal → String) (declaration : JVal) (stored : String) (files : List (String × K1Parse.Source))
    (pins : List JVal) (version : String) (repository : Option JVal) : Option JVal :=
  let ingestRefs := (ingestTextsT utf8Msg (K1Output.declarationEntries declaration) stored
    (K1Output.ingestSources files) repository).getD []
  let pg := (parseTextsT dumps files (parseIng sha declaration files) pins version).getD ([], [])
  K1Output.run sha canon (K1Spans.spans sha) declaration stored files ingestRefs pg.1 pg.2 pins version repository

instance (t : JVal) : Decidable (K1Spans.noMinLine t) := by
  unfold K1Spans.noMinLine; infer_instance

/-- The spans with the hypothesis made a guard: none for a tree some target of which has lineno i64::MIN. -/
def spansGuard (sha : ByteArray → String) (t : JVal) (d : ByteArray) : Option JVal :=
  if K1Spans.noMinLine t then K1Spans.spans sha t d else none

theorem spansGuard_agree (sha : ByteArray → String) (t : JVal) (d : ByteArray) (h : (spansGuard sha t d).isSome) :
    (spansGuard sha t d).map jv = some (K1Spec.spans sha (jv t) d) := by
  unfold spansGuard at h ⊢
  by_cases hm : K1Spans.noMinLine t
  · simp only [hm, ↓reduceIte] at h ⊢
    exact K1Spans.spans_agree sha t d hm h
  · simp [hm] at h

theorem filesGet_mem (files : List (String × K1Parse.Source)) (p : String) (src : K1Parse.Source)
    (h : K1Parse.filesGet files p = some src) : ∃ k, (k, src) ∈ files := by
  induction files with
  | nil => simp [K1Parse.filesGet] at h
  | cons f rest ih =>
    obtain ⟨k, v⟩ := f
    simp only [K1Parse.filesGet] at h
    split at h
    · simp only [Option.some.injEq] at h; subst h; exact ⟨k, by simp⟩
    · obtain ⟨k', hk'⟩ := ih h; exact ⟨k', by simp [hk']⟩

/-- Every candidate tree is the synthesized empty `Module` or an input tree, so, where no input tree has a target at
i64::MIN, the guard is the spans on it. -/
theorem parsedK_min (files : List (String × K1Parse.Source))
    (hmin : ∀ f ∈ files, ∀ t, f.2.tree = some t → K1Spans.noMinLine t) (suffixes : List String) :
    ∀ (rows : List K1Parse.Row), ∀ t ∈ K1Output.parsedK files suffixes rows, t.synth = true ∨ K1Spans.noMinLine t.tree
  | [] => by simp [K1Output.parsedK]
  | row :: rest => by
    intro t ht
    have ih := parsedK_min files hmin suffixes rest
    unfold K1Output.parsedK at ht
    by_cases hc : K1Parse.isCandidate suffixes row = true
    · simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at ht
      by_cases hsk : row.skipped = true
      · simp only [hsk, ↓reduceIte, List.mem_cons] at ht
        rcases ht with rfl | ht
        · left; rfl
        · exact ih t ht
      · simp only [hsk, Bool.false_eq_true, ↓reduceIte] at ht
        cases hg : K1Parse.filesGet files row.path with
        | none => rw [hg] at ht; exact ih t ht
        | some src =>
          rw [hg] at ht
          dsimp only at ht
          cases htr : src.tree with
          | none => rw [htr] at ht; exact ih t ht
          | some tr =>
            rw [htr] at ht
            simp only [List.mem_cons] at ht
            rcases ht with rfl | ht
            · right
              obtain ⟨k, hk⟩ := filesGet_mem files row.path src hg
              exact hmin (k, src) hk tr htr
            · exact ih t ht
    · simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte] at ht
      exact ih t ht

theorem parsedG_min (files : List (String × K1Parse.Source))
    (hmin : ∀ f ∈ files, ∀ t, f.2.tree = some t → K1Spans.noMinLine t) (pins : List JVal) (version : String)
    (rows : List K1Parse.Row) :
    ∀ t ∈ K1Output.parsedG files pins version rows, t.synth = true ∨ K1Spans.noMinLine t.tree := by
  intro t ht
  unfold K1Output.parsedG at ht
  cases hpl : K1Parse.pinLoop version pins with
  | none => rw [hpl] at ht; simp at ht
  | some ps =>
    obtain ⟨r, s⟩ := ps
    rw [hpl] at ht
    by_cases he : r.isEmpty = true
    · simp only [he, ↓reduceIte] at ht
      exact parsedK_min files hmin s rows t ht
    · simp only [he, Bool.false_eq_true, ↓reduceIte] at ht
      simp at ht

theorem spansLoop_congr (sha : ByteArray → String) (parsed : List K1Output.Tree)
    (h : ∀ t ∈ parsed, t.synth = true ∨ K1Spans.noMinLine t.tree) :
    K1Output.spansLoop (spansGuard sha) parsed = K1Output.spansLoop (K1Spans.spans sha) parsed := by
  induction parsed with
  | nil => rfl
  | cons t rest ih =>
    have ih' := ih (fun u hu => h u (List.mem_cons_of_mem t hu))
    by_cases hs : t.synth = true
    · simp only [K1Output.spansLoop, hs, ↓reduceIte, ih']
    · have hm : K1Spans.noMinLine t.tree := by
        rcases h t (List.mem_cons_self) with h1 | h1
        · exact absurd h1 hs
        · exact h1
      simp only [K1Output.spansLoop, hs, Bool.false_eq_true, ↓reduceIte, spansGuard, hm, ih']

theorem spansAll_congr (sha : ByteArray → String) (parsed : List K1Output.Tree)
    (h : ∀ t ∈ parsed, t.synth = true ∨ K1Spans.noMinLine t.tree) :
    parsed.all (K1Output.spansRowOk (spansGuard sha)) = parsed.all (K1Output.spansRowOk (K1Spans.spans sha)) := by
  induction parsed with
  | nil => rfl
  | cons t rest ih =>
    have ih' := ih (fun u hu => h u (List.mem_cons_of_mem t hu))
    simp only [List.all_cons, ih']
    by_cases hs : t.synth = true
    · simp [K1Output.spansRowOk, hs]
    · have hm : K1Spans.noMinLine t.tree := by
        rcases h t (List.mem_cons_self) with h1 | h1
        · exact absurd h1 hs
        · exact h1
      simp [K1Output.spansRowOk, spansGuard, hm]

theorem run_guard (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (declaration : JVal) (stored : String)
    (files : List (String × K1Parse.Source)) (hmin : ∀ f ∈ files, ∀ t, f.2.tree = some t → K1Spans.noMinLine t)
    (i p g : List JVal) (pins : List JVal) (version : String) (repository : Option JVal) :
    K1Output.run sha canon (spansGuard sha) declaration stored files i p g pins version repository =
      K1Output.run sha canon (K1Spans.spans sha) declaration stored files i p g pins version repository := by
  unfold K1Output.run
  cases K1Output.declarationObject declaration with
  | none => rfl
  | some d =>
    simp only []
    cases K1Output.ingest sha canon d stored files i repository with
    | none => rfl
    | some out =>
      obtain ⟨fields, rows, decl⟩ := out
      simp only []
      cases hpo : K1Output.parse sha canon files fields ((K1Ingest.modesReader repository).getD []) rows decl pins
          version p g with
      | none => rfl
      | some pout =>
        obtain ⟨pf, parsed⟩ := pout
        obtain ⟨hv, hh, he⟩ := K1Output.parse_eq _ _ _ _ _ _ _ _ _ _ _ _ hpo
        simp only [Prod.mk.injEq] at he
        simp only []
        rw [spansLoop_congr sha parsed (by rw [he.2]; exact parsedG_min files hmin pins version rows)]

theorem inDomain_guard (sha : ByteArray → String) (declaration : JVal) (stored : String)
    (files : List (String × K1Parse.Source)) (hmin : ∀ f ∈ files, ∀ t, f.2.tree = some t → K1Spans.noMinLine t)
    (pins : List JVal) (version : String) (repository : Option JVal) :
    K1Output.inDomain sha (spansGuard sha) declaration stored files pins version repository =
      K1Output.inDomain sha (K1Spans.spans sha) declaration stored files pins version repository := by
  unfold K1Output.inDomain
  dsimp only
  rw [spansAll_congr sha _ (parsedG_min files hmin pins version _)]

/-- Ingest's texts read only each file's path, bytes and mode, not its tree. -/
theorem ingestTexts_artFile (utf8Msg : ByteArray → String) (d : K1Spec.Val) (stored : String)
    (modes : List (String × String)) (files : List (String × K1Parse.Source))
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) :
    K1Spec.ingestTextsOf utf8Msg d stored ((K1Output.ingestSources files).map (textFile modes)) =
      K1Spec.ingestTextsOf utf8Msg d stored (files.map (K1Output.artFile modes)) := by
  have h1 : K1Spec.sortArt ((K1Output.ingestSources files).map (textFile modes)) =
      (K1Output.ingestSources files).map (textFile modes) := by
    apply K1Output.sortArt_of_sorted
    simpa [List.pairwise_map, textFile, K1Output.ingestSources] using hsorted
  have h2 : K1Spec.sortArt (files.map (K1Output.artFile modes)) = files.map (K1Output.artFile modes) := by
    apply K1Output.sortArt_of_sorted
    simpa [List.pairwise_map, K1Output.artFile] using hsorted
  have hf : ∀ f : String × K1Parse.Source,
      K1Spec.fileTextOf utf8Msg (textFile modes (f.1, ⟨f.2.data⟩)) = K1Spec.fileTextOf utf8Msg (K1Output.artFile modes f) :=
    fun _ => rfl
  simp only [K1Spec.ingestTextsOf]
  rw [h1, h2]
  simp only [K1Output.ingestSources, List.map_map, List.filterMap_map, Function.comp_def, hf]

theorem ingestTexts_decl (utf8Msg : ByteArray → String) (declaration : JVal) (stored : String)
    (files : List K1Spec.ArtFile) :
    K1Spec.ingestTextsOf utf8Msg (jv declaration) stored files =
      K1Spec.ingestTextsOf utf8Msg (.obj (jvObj (K1Output.declarationEntries declaration))) stored files := by
  have h : K1Spec.declOrEmpty (jv declaration) =
      K1Spec.declOrEmpty (.obj (jvObj (K1Output.declarationEntries declaration))) := by
    cases declaration <;> rfl
  simp only [K1Spec.ingestTextsOf, h]

/-- **The whole K1 artifact agrees with K1Spec on its domain** (D-c8). On every input in the kernel's domain (the
declaration, ingest, parse and spans shapes, `K1Output.inDomain` with the kernel's spans, the call-time pins and the
repository), with the files in BTreeMap order and no input tree holding a target whose lineno is i64::MIN
(P-PY-AST-SNAPSHOT supplies it), the kernel's run with its refusal objects and gap rows those its text path computes
(`runK1Of`) returns, and its artifact, read as K1Spec's value, is `K1Spec.artifact` over the pins' abstraction and the
suffixes they collect, with K1Spec's spans, K1Spec's ingest refusal texts (each file with its mode) and, behind the
pin gate, K1Spec's parse refusal texts and gap rows (with a pin refused, the pin refusal objects and no gap). The parse
texts are of the input's abstraction: the declared names and located paths are the givens K1Spec's Input takes
(P-K1-DECLARED-GIVENS), and the candidates, whether a tree was built and the failures are read off the rows ingest
lists and the snapshot's entries (P-PY-AST-SNAPSHOT). For every SHA-256, canonical(), UTF-8 decode-error text and
sorted-JSON text. -/
theorem k1_agree_of (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (utf8Msg : ByteArray → String)
    (dumps : JVal → String) (declaration : JVal) (stored : String) (files : List (String × K1Parse.Source))
    (pins : List JVal) (version : String) (repository : Option JVal) (pinRefs : List K1Spec.Refusal)
    (suffixes : List String) (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes))
    (hdom : K1Output.inDomain sha (K1Spans.spans sha) declaration stored files pins version repository = true)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·))
    (hmin : ∀ f ∈ files, ∀ t, f.2.tree = some t → K1Spans.noMinLine t) :
    (runK1Of sha canon utf8Msg dumps declaration stored files pins version repository).map jv =
      some (K1Spec.artifact sha canon (K1Spec.spans sha) (pins.map (K1Parse.abstractPin version)) suffixes
        (jv declaration) stored (files.map (K1Output.artFile ((K1Ingest.modesReader repository).getD [])))
        (K1Spec.ingestTextsOf utf8Msg (jv declaration) stored
          (files.map (K1Output.artFile ((K1Ingest.modesReader repository).getD []))))
        (parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
          (K1Parse.abstractInput (parseIng sha declaration files)).names
          (K1Parse.abstractInput (parseIng sha declaration files)).located
          (K1Parse.candidates suffixes (parseIng sha declaration files).rows)
          (K1Parse.treesEmpty files suffixes (parseIng sha declaration files).rows)
          (failTs files suffixes (parseIng sha declaration files).rows)).1
        (parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
          (K1Parse.abstractInput (parseIng sha declaration files)).names
          (K1Parse.abstractInput (parseIng sha declaration files)).located
          (K1Parse.candidates suffixes (parseIng sha declaration files).rows)
          (K1Parse.treesEmpty files suffixes (parseIng sha declaration files).rows)
          (failTs files suffixes (parseIng sha declaration files).rows)).2) := by
  have hd' : K1Output.inDomain sha (spansGuard sha) declaration stored files pins version repository = true := by
    rw [inDomain_guard sha declaration stored files hmin pins version repository]; exact hdom
  have hparts := hdom
  unfold K1Output.inDomain at hparts
  simp only [Bool.and_eq_true] at hparts
  have hsorted' : ((K1Output.ingestSources files).map (·.1)).Pairwise (· ≤ ·) := by
    have : (K1Output.ingestSources files).map (·.1) = files.map (·.1) := by simp [K1Output.ingestSources]
    rw [this]; exact hsorted
  have ht := texts_agree_on_domain_of utf8Msg dumps (K1Output.declarationEntries declaration) stored
    (K1Output.ingestSources files) repository files (parseIng sha declaration files) pins version pinRefs suffixes hpl
    (by simp only [Bool.and_eq_true]; exact ⟨hparts.1.1.2, hparts.1.2⟩) hsorted'
  obtain ⟨hi, hp⟩ := ht
  cases hix : ingestTextsT utf8Msg (K1Output.declarationEntries declaration) stored (K1Output.ingestSources files)
      repository with
  | none => simp [hix] at hi
  | some xs =>
    cases hpx : parseTextsT dumps files (parseIng sha declaration files) pins version with
    | none => simp [hpx] at hp
    | some rg =>
      obtain ⟨rs, gs⟩ := rg
      simp only [hix, hpx, Option.map_some, Option.some.injEq] at hi hp
      have ha := K1Output.artifact_agree_on_domain sha canon (spansGuard sha) (K1Spec.spans sha) declaration stored
        files xs rs gs pins version pinRefs suffixes repository hpl hd' hsorted (spansGuard_agree sha)
      rw [run_guard sha canon declaration stored files hmin] at ha
      unfold runK1Of
      simp only [hix, hpx, Option.getD_some]
      rw [ha, hi, ingestTexts_artFile utf8Msg _ stored _ files hsorted, ← ingestTexts_decl, ← hp]

/-! ## The UTF-8 decode error's text (ingest.rs:182-198) -/

/-- `(0x80..=0xC1).contains(&b) || b >= 0xF5`, ingest.rs:188, over the byte's value. -/
def badStartN (n : Nat) : Bool := (decide (0x80 ≤ n) && decide (n ≤ 0xC1)) || decide (0xF5 ≤ n)

/-- `utf8_message`, ingest.rs:182-198: from std's `Utf8Error` for the bytes, `valid_up_to` (:183) and `error_len`
(:184), the error's end and reason (:184-191: the end of data, or the start byte's test at `data[p]`, :187-188), the
text (:192-196, `{:02x}` as `hex2`, a position as its decimal digits) and its first 120 characters (:197). -/
def utf8MessageT (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat) (data : ByteArray) : String :=
  let p := validUpTo data
  let er : Nat × String :=
    match errorLen data with
    | none => (data.size, "unexpected end of data")
    | some k =>
      let b := K1Spec.byteAt data p
      (p + k, if k == 1 && badStartN b.toNat then "invalid start byte" else "invalid continuation byte")
  String.ofList ((if er.1 - p == 1 then
      "'utf-8' codec can't decode byte 0x" ++ String.ofList (K1Spec.hex2 (K1Spec.byteAt data p).toNat) ++ " in position " ++
        toString p ++ ": " ++ er.2
    else "'utf-8' codec can't decode bytes in position " ++ toString p ++ "-" ++ toString (er.1 - 1) ++ ": " ++
      er.2).toList.take 120)

/-- **P-RUST-UTF8-ERROR's hypothesis**: on bytes that are not UTF-8, std's `valid_up_to` and `error_len` are the start
and the length (none: the data ends inside a sequence) of the first error CPython's 'utf-8' decoder reports.
`utf8ErrorMatches_spec` shows it satisfiable. -/
def utf8ErrorMatches (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat) : Prop :=
  ∀ d : ByteArray, ByteArray.validateUTF8 d = false →
    (K1Spec.utf8DecodeError d).map (fun e => (e.1, e.2.1)) = some (validUpTo d, errorLen d)

/-- The reason CPython gives, as the start byte and the error's length determine it. -/
def reasonOk (b : UInt8) (len : Option Nat) (r : String) : Prop :=
  match len with
  | none => r = "unexpected end of data"
  | some k => r = (if k == 1 && badStartN b.toNat then "invalid start byte" else "invalid continuation byte")

theorem contRanges_none (n : Nat) (h : K1Spec.contRanges n = none) : badStartN n = true := by
  unfold K1Spec.contRanges at h
  simp only [badStartN, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
  repeat' split at h
  all_goals first | omega | simp at h

theorem contRanges_some (n : Nat) (rs : List (Nat × Nat)) (h : K1Spec.contRanges n = some rs) : badStartN n = false := by
  unfold K1Spec.contRanges at h
  simp only [badStartN, Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  repeat' split at h
  all_goals first | omega | simp at h

theorem contMatch_ok (rs : List (Nat × Nat)) (l : List UInt8) (i : Nat) (rest : List UInt8)
    (h : K1Spec.contMatch rs l i = .ok rest) : rest = l.drop rs.length := by
  induction rs generalizing l i with
  | nil => simp [K1Spec.contMatch] at h; simp [h]
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases l with
    | nil => simp [K1Spec.contMatch] at h
    | cons x xs =>
      simp only [K1Spec.contMatch] at h
      split at h
      · simpa using ih xs (i + 1) h
      · simp at h

theorem decodeScan_reason (d : ByteArray) : ∀ (f : Nat) (l : List UInt8) (p : Nat), l = d.toList.drop p →
    ∀ q len r, K1Spec.decodeScan f l p = some (q, len, r) → reasonOk (K1Spec.byteAt d q) len r := by
  intro f
  induction f with
  | zero => intro l p _ q len r h; simp [K1Spec.decodeScan] at h
  | succ f ih =>
    intro l p hl q len r h
    cases l with
    | nil => simp [K1Spec.decodeScan] at h
    | cons b bs =>
      have hb : K1Spec.byteAt d p = b := by simp [K1Spec.byteAt, ← hl]
      have hbs : bs = d.toList.drop (p + 1) := by
        have := congrArg List.tail hl
        simpa [List.tail_drop] using this
      simp only [K1Spec.decodeScan] at h
      cases hc : K1Spec.contRanges b.toNat with
      | none =>
        simp only [hc, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl, rfl⟩ := h
        simp [reasonOk, hb, contRanges_none _ hc]
      | some rs =>
        simp only [hc] at h
        cases hm : K1Spec.contMatch rs bs 1 with
        | ok rest =>
          simp only [hm] at h
          refine ih rest (p + 1 + rs.length) ?_ q len r h
          rw [contMatch_ok rs bs 1 rest hm, hbs, List.drop_drop]
        | short =>
          simp only [hm, Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl, rfl⟩ := h
          simp [reasonOk]
        | bad i =>
          simp only [hm, Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl, rfl⟩ := h
          simp [reasonOk, hb, contRanges_some _ _ hc]

/-- **The transcription's text is CPython's**: under P-RUST-UTF8-ERROR's hypothesis, `utf8_message` of bytes that are
not UTF-8 is K1Spec's `utf8Message`. -/
theorem utf8_message_eq (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat)
    (H : utf8ErrorMatches validUpTo errorLen) (d : ByteArray) (hd : ByteArray.validateUTF8 d = false) :
    utf8MessageT validUpTo errorLen d = K1Spec.utf8Message d := by
  have h := H d hd
  cases he : K1Spec.utf8DecodeError d with
  | none => simp [he] at h
  | some e =>
    obtain ⟨q, len, r⟩ := e
    simp only [he, Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨hq, hl⟩ := h
    have hr := decodeScan_reason d d.size d.toList 0 (by simp) q len r (by simpa [K1Spec.utf8DecodeError] using he)
    unfold utf8MessageT K1Spec.utf8Message
    rw [he, ← hq, ← hl]
    cases len with
    | none => simp only [reasonOk] at hr; subst hr; rfl
    | some k => simp only [reasonOk] at hr; subst hr; rfl

/-! ## Lean's UTF-8 validity is Table 3-7's -/

section
open ByteArray.utf8DecodeChar?

/-- A byte under a mask of its high bits is a value exactly when those bits are (the BitVec form of the masks
`parseFirstByte` and `isInvalidContinuationByte` test, Init/Data/String/Decode.lean). -/
theorem hiMask {w' : Nat} (w : Nat) (b : BitVec (w' + w)) (v : BitVec w') :
    b &&& (BitVec.allOnes w' ++ 0#w) = v ++ 0#w ↔ b.extractLsb' w w' = v := by
  have h : b = b.extractLsb' w w' ++ b.extractLsb' 0 w := by
    rw [BitVec.extractLsb'_append_extractLsb'_eq_extractLsb'] <;> simp
  conv => lhs; rw [h]
  rw [BitVec.and_append, BitVec.and_allOnes, BitVec.and_zero, BitVec.append_left_inj]

/-! The masks of Decode.lean's `parseFirstByte`, `isInvalidContinuationByte` and `UInt8.utf8ByteSize`, as the byte's value. -/

theorem and80_iff (b : UInt8) : (b &&& 0x80 = 0) ↔ b.toNat < 128 := by
  have h : (b &&& 0x80 = 0) ↔ b.toBitVec.extractLsb' 7 1 = 0#1 := by
    simp only [← UInt8.toBitVec_inj, UInt8.toBitVec_and, UInt8.toBitVec_ofNat]
    exact hiMask 7 b.toBitVec 0#1
  rw [h, ← BitVec.toNat_inj]
  have := b.toNat_lt; simp [Nat.shiftRight_eq_div_pow]; omega

theorem andE0_iff (b : UInt8) : (b &&& 0xe0 = 0xc0) ↔ b.toNat / 32 = 6 := by
  have h : (b &&& 0xe0 = 0xc0) ↔ b.toBitVec.extractLsb' 5 3 = 0b110#3 := by
    simp only [← UInt8.toBitVec_inj, UInt8.toBitVec_and, UInt8.toBitVec_ofNat]
    exact hiMask 5 b.toBitVec 0b110#3
  rw [h, ← BitVec.toNat_inj]
  have := b.toNat_lt; simp [Nat.shiftRight_eq_div_pow]; omega

theorem andF0_iff (b : UInt8) : (b &&& 0xf0 = 0xe0) ↔ b.toNat / 16 = 14 := by
  have h : (b &&& 0xf0 = 0xe0) ↔ b.toBitVec.extractLsb' 4 4 = 0b1110#4 := by
    simp only [← UInt8.toBitVec_inj, UInt8.toBitVec_and, UInt8.toBitVec_ofNat]
    exact hiMask 4 b.toBitVec 0b1110#4
  rw [h, ← BitVec.toNat_inj]
  have := b.toNat_lt; simp [Nat.shiftRight_eq_div_pow]; omega

theorem andF8_iff (b : UInt8) : (b &&& 0xf8 = 0xf0) ↔ b.toNat / 8 = 30 := by
  have h : (b &&& 0xf8 = 0xf0) ↔ b.toBitVec.extractLsb' 3 5 = 0b11110#5 := by
    simp only [← UInt8.toBitVec_inj, UInt8.toBitVec_and, UInt8.toBitVec_ofNat]
    exact hiMask 3 b.toBitVec 0b11110#5
  rw [h, ← BitVec.toNat_inj]
  have := b.toNat_lt; simp [Nat.shiftRight_eq_div_pow]; omega

theorem andC0_iff (b : UInt8) : (b &&& 0xc0 = 0x80) ↔ b.toNat / 64 = 2 := by
  have h : (b &&& 0xc0 = 0x80) ↔ b.toBitVec.extractLsb' 6 2 = 0b10#2 := by
    simp only [← UInt8.toBitVec_inj, UInt8.toBitVec_and, UInt8.toBitVec_ofNat]
    exact hiMask 6 b.toBitVec 0b10#2
  rw [h, ← BitVec.toNat_inj]
  have := b.toNat_lt; simp [Nat.shiftRight_eq_div_pow]; omega

/-! `assemble₂Unchecked`..`assemble₄Unchecked` (Decode.lean) as the code point's value. -/

theorem asm2 (w x : UInt8) : (assemble₂Unchecked w x).toNat = w.toNat % 32 * 64 + x.toNat % 64 := by
  have hw := w.toNat_lt; have hx := x.toNat_lt
  simp only [assemble₂Unchecked, UInt32.toNat_or, UInt32.toNat_shiftLeft, UInt8.toNat_toUInt32, UInt8.toNat_and,
    UInt32.reduceToNat, UInt8.reduceToNat, Nat.reduceMod, Nat.reducePow]
  rw [show (31 : Nat) = 2 ^ 5 - 1 from rfl, show (63 : Nat) = 2 ^ 6 - 1 from rfl, Nat.and_two_pow_sub_one_eq_mod,
    Nat.and_two_pow_sub_one_eq_mod, Nat.shiftLeft_eq, Nat.mod_eq_of_lt (by omega), Nat.mul_comm,
    ← Nat.two_pow_add_eq_or_of_lt (by omega)]

theorem and7 (n : Nat) : n &&& 7 = n % 8 := Nat.and_two_pow_sub_one_eq_mod n 3
theorem and15 (n : Nat) : n &&& 15 = n % 16 := Nat.and_two_pow_sub_one_eq_mod n 4
theorem and63 (n : Nat) : n &&& 63 = n % 64 := Nat.and_two_pow_sub_one_eq_mod n 6

theorem orAdd (k a q : Nat) (h : q < 2 ^ k) : a * 2 ^ k ||| q = a * 2 ^ k + q := by
  rw [Nat.mul_comm]; exact (Nat.two_pow_add_eq_or_of_lt h a).symm

theorem asm3 (w x y : UInt8) :
    (assemble₃Unchecked w x y).toNat = w.toNat % 16 * 4096 + x.toNat % 64 * 64 + y.toNat % 64 := by
  have hw := w.toNat_lt; have hx := x.toNat_lt; have hy := y.toNat_lt
  simp only [assemble₃Unchecked, UInt32.toNat_or, UInt32.toNat_shiftLeft, UInt8.toNat_toUInt32, UInt8.toNat_and,
    UInt32.reduceToNat, UInt8.reduceToNat, Nat.reduceMod, Nat.shiftLeft_eq, and15, and63]
  rw [Nat.mod_eq_of_lt (a := w.toNat % 16 * 2 ^ 12) (by omega), Nat.mod_eq_of_lt (a := x.toNat % 64 * 2 ^ 6) (by omega),
    Nat.or_assoc, orAdd 6 _ _ (by omega), orAdd 12 _ _ (by omega)]
  omega

theorem asm4 (w x y z : UInt8) :
    (assemble₄Unchecked w x y z).toNat =
      w.toNat % 8 * 262144 + x.toNat % 64 * 4096 + y.toNat % 64 * 64 + z.toNat % 64 := by
  have hw := w.toNat_lt; have hx := x.toNat_lt; have hy := y.toNat_lt; have hz := z.toNat_lt
  simp only [assemble₄Unchecked, UInt32.toNat_or, UInt32.toNat_shiftLeft, UInt8.toNat_toUInt32, UInt8.toNat_and,
    UInt32.reduceToNat, UInt8.reduceToNat, Nat.reduceMod, Nat.shiftLeft_eq, and7, and63]
  rw [Nat.mod_eq_of_lt (a := w.toNat % 8 * 2 ^ 18) (by omega), Nat.mod_eq_of_lt (a := x.toNat % 64 * 2 ^ 12) (by omega),
    Nat.mod_eq_of_lt (a := y.toNat % 64 * 2 ^ 6) (by omega),
    Nat.or_assoc, Nat.or_assoc, orAdd 6 _ _ (by omega), orAdd 12 _ _ (by omega), orAdd 18 _ _ (by omega)]
  omega

/-- What `parseFirstByte` (Decode.lean) says of the byte's value. -/
def fbOk : FirstByte → Nat → Prop
  | .done, n => n < 128
  | .oneMore, n => n / 32 = 6
  | .twoMore, n => n / 16 = 14
  | .threeMore, n => n / 8 = 30
  | .invalid, n => 128 ≤ n ∧ n / 32 ≠ 6 ∧ n / 16 ≠ 14 ∧ n / 8 ≠ 30

theorem fb_ok (w : UInt8) : fbOk (parseFirstByte w) w.toNat := by
  unfold parseFirstByte
  simp only [beq_iff_eq, and80_iff, andE0_iff, andF0_iff, andF8_iff]
  repeat' split
  all_goals (simp only [fbOk]; omega)

theorem icb (x : UInt8) : isInvalidContinuationByte x = !decide (x.toNat / 64 = 2) := by
  by_cases h : x &&& 0xc0 = 0x80 <;> simp [isInvalidContinuationByte, h, ← andC0_iff]

/-! `verify₂`..`verify₄` (Decode.lean), what `validateUTF8At` checks once the first byte is read, over the values. -/

theorem ver2 (w x : UInt8) :
    verify₂ w x = true ↔ x.toNat / 64 = 2 ∧ 128 ≤ w.toNat % 32 * 64 + x.toNat % 64 := by
  unfold verify₂; rw [icb]
  by_cases h : x.toNat / 64 = 2 <;> simp [h, UInt32.le_iff_toNat_le, asm2]

theorem ver3 (w x y : UInt8) :
    verify₃ w x y = true ↔ x.toNat / 64 = 2 ∧ y.toNat / 64 = 2 ∧
      2048 ≤ w.toNat % 16 * 4096 + x.toNat % 64 * 64 + y.toNat % 64 ∧
      (w.toNat % 16 * 4096 + x.toNat % 64 * 64 + y.toNat % 64 < 0xd800 ∨
        0xdfff < w.toNat % 16 * 4096 + x.toNat % 64 * 64 + y.toNat % 64) := by
  unfold verify₃; rw [icb, icb]
  by_cases h : x.toNat / 64 = 2 <;> by_cases h' : y.toNat / 64 = 2 <;>
    simp [h, h', UInt32.le_iff_toNat_le, UInt32.lt_iff_toNat_lt, asm3]

theorem ver4 (w x y z : UInt8) :
    verify₄ w x y z = true ↔ x.toNat / 64 = 2 ∧ y.toNat / 64 = 2 ∧ z.toNat / 64 = 2 ∧
      65536 ≤ w.toNat % 8 * 262144 + x.toNat % 64 * 4096 + y.toNat % 64 * 64 + z.toNat % 64 ∧
      w.toNat % 8 * 262144 + x.toNat % 64 * 4096 + y.toNat % 64 * 64 + z.toNat % 64 ≤ 0x10ffff := by
  unfold verify₄; rw [icb, icb, icb]
  by_cases h : x.toNat / 64 = 2 <;> by_cases h' : y.toNat / 64 = 2 <;> by_cases h'' : z.toNat / 64 = 2 <;>
    simp [h, h', h'', UInt32.le_iff_toNat_le, asm4]

/-! `ByteArray.toList` (Init/Data/ByteArray/Basic.lean) is the array's list. -/

theorem toList_loop_eq (b : ByteArray) : ∀ n i r, b.size - i = n →
    ByteArray.toList.loop b i r = r.reverse ++ b.data.toList.drop i := by
  intro n
  induction n with
  | zero =>
    intro i r h
    rw [ByteArray.toList.loop]
    split
    · omega
    · rw [List.drop_eq_nil_of_le (by simpa using (show b.size ≤ i by omega))]; simp
  | succ n ih =>
    intro i r h
    rw [ByteArray.toList.loop]
    split
    · next hi =>
      rw [ih (i + 1) _ (by omega), List.drop_eq_getElem_cons (i := i) (by simpa using hi)]
      simp [ByteArray.get!]
      exact getElem!_pos b.data i (by simpa using hi)
    · omega

theorem toList_eq_data (b : ByteArray) : b.toList = b.data.toList := by
  rw [ByteArray.toList, toList_loop_eq b _ 0 [] rfl]; simp

theorem toList_drop_lt (b : ByteArray) (j : Nat) (h : j < b.size) : b.toList.drop j = b[j] :: b.toList.drop (j + 1) := by
  rw [toList_eq_data]; exact List.drop_eq_getElem_cons (by simpa using h)

theorem toList_drop_ge (b : ByteArray) (j : Nat) (h : b.size ≤ j) : b.toList.drop j = [] := by
  rw [toList_eq_data]; apply List.drop_eq_nil_of_le; simpa using h

/-- The continuation bytes are in K1Spec's ranges (`contMatch` returns `.ok`). -/
def contOk : List (Nat × Nat) → List UInt8 → Bool
  | [], _ => true
  | _ :: _, [] => false
  | (lo, hi) :: rs, x :: xs => decide (lo ≤ x.toNat ∧ x.toNat ≤ hi) && contOk rs xs

theorem contMatch_ok_iff (rs : List (Nat × Nat)) (l : List UInt8) (i : Nat) :
    (∃ r, K1Spec.contMatch rs l i = .ok r) ↔ contOk rs l = true := by
  induction rs generalizing l i with
  | nil => simp [K1Spec.contMatch, contOk]
  | cons r rs ih =>
    obtain ⟨lo, hi⟩ := r
    cases l with
    | nil => simp [K1Spec.contMatch, contOk]
    | cons x xs =>
      simp only [K1Spec.contMatch, contOk, Bool.and_eq_true, decide_eq_true_eq]
      split
      · next h => rw [ih]; simp [h]
      · next h => simp [h]

theorem contMatch_len (rs : List (Nat × Nat)) (l : List UInt8) (i : Nat) (r : List UInt8)
    (h : K1Spec.contMatch rs l i = .ok r) : rs.length ≤ l.length := by
  induction rs generalizing l i with
  | nil => simp
  | cons q rs ih =>
    obtain ⟨lo, hi⟩ := q
    cases l with
    | nil => simp [K1Spec.contMatch] at h
    | cons x xs =>
      simp only [K1Spec.contMatch] at h
      split at h
      · have := ih xs (i + 1) h; simp; omega
      · simp at h

/-- The sequence at the head of the bytes is well-formed by Table 3-7 (K1Spec's `decodeScan` steps past it). -/
def specOk : List UInt8 → Bool
  | [] => false
  | w :: rest =>
    match K1Spec.contRanges w.toNat with
    | none => false
    | some rs => contOk rs rest

theorem byteSize_eq (w : UInt8) (rs : List (Nat × Nat)) (hc : K1Spec.contRanges w.toNat = some rs) (hp) :
    w.utf8ByteSize hp = rs.length + 1 := by
  have := w.toNat_lt
  simp only [UInt8.utf8ByteSize, and80_iff, andE0_iff, andF0_iff]
  unfold K1Spec.contRanges at hc
  repeat' split at hc
  all_goals first
    | (simp at hc; done)
    | (simp only [Option.some.injEq] at hc; subst hc; repeat' split) <;> first | omega | simp

/-- `contRanges` by the lead byte's value. -/
theorem cr_spec (n : Nat) :
    (n < 0x80 ∧ K1Spec.contRanges n = some []) ∨
    ((0x80 ≤ n ∧ n < 0xC2 ∨ 0xF5 ≤ n) ∧ K1Spec.contRanges n = none) ∨
    ((0xC2 ≤ n ∧ n < 0xE0) ∧ K1Spec.contRanges n = some [(0x80, 0xBF)]) ∨
    (n = 0xE0 ∧ K1Spec.contRanges n = some [(0xA0, 0xBF), (0x80, 0xBF)]) ∨
    ((0xE0 < n ∧ n < 0xF0 ∧ n ≠ 0xED) ∧ K1Spec.contRanges n = some [(0x80, 0xBF), (0x80, 0xBF)]) ∨
    (n = 0xED ∧ K1Spec.contRanges n = some [(0x80, 0x9F), (0x80, 0xBF)]) ∨
    (n = 0xF0 ∧ K1Spec.contRanges n = some [(0x90, 0xBF), (0x80, 0xBF), (0x80, 0xBF)]) ∨
    ((0xF0 < n ∧ n < 0xF4) ∧ K1Spec.contRanges n = some [(0x80, 0xBF), (0x80, 0xBF), (0x80, 0xBF)]) ∨
    (n = 0xF4 ∧ K1Spec.contRanges n = some [(0x80, 0x8F), (0x80, 0xBF), (0x80, 0xBF)]) := by
  unfold K1Spec.contRanges
  repeat' split
  all_goals simp
  all_goals omega

/-- **One position**: core's `validateUTF8At` (Decode.lean) accepts exactly the sequences Table 3-7 does. -/
theorem atOk (b : ByteArray) (i : Nat) (hi : i < b.size) :
    b.validateUTF8At i = specOk (b.toList.drop i) := by
  rw [toList_drop_lt b i hi]
  have ha := b[i].toNat_lt
  simp only [specOk]
  unfold ByteArray.validateUTF8At
  simp only [hi, ↓reduceDIte]
  have hf := fb_ok b[i]
  rcases cr_spec b[i].toNat with ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ | ⟨hr, hc⟩ |
    ⟨hr, hc⟩ | ⟨hr, hc⟩
  all_goals rw [hc]
  all_goals split
  all_goals rename_i hpf
  all_goals rw [hpf] at hf
  all_goals simp only [fbOk] at hf
  all_goals first | omega | skip
  all_goals by_cases h1 : i + 1 < b.size <;> by_cases h2 : i + 2 < b.size <;> by_cases h3 : i + 3 < b.size
  all_goals first | omega | skip
  all_goals simp only [h1, h2, h3, ↓reduceDIte]
  all_goals try simp (disch := omega) only [toList_drop_lt, toList_drop_ge, Nat.add_assoc, Nat.reduceAdd]
  all_goals rw [Bool.eq_iff_iff]
  all_goals try simp only [ver2, ver3, ver4, verify₁, contOk, Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true,
    and_true, and_false, iff_false]
  all_goals omega

theorem go_congr (b : ByteArray) {i j : Nat} (hi : i ≤ b.size) (hj : j ≤ b.size) (h : i = j) :
    ByteArray.validateUTF8.go b i hi = ByteArray.validateUTF8.go b j hj := by
  subst h; rfl

/-- **The scans agree**: from any position, K1Spec's `decodeScan` (with enough fuel) finds an error exactly when core's
`validateUTF8.go` (Init/Data/String/Basic.lean) rejects. -/
theorem scan_go (b : ByteArray) (n : Nat) : ∀ i (hi : i ≤ b.size) f, b.size - i ≤ n → b.size - i ≤ f →
    (K1Spec.decodeScan f (b.toList.drop i) i).isSome = !ByteArray.validateUTF8.go b i hi := by
  induction n with
  | zero =>
    intro i hi f hn hf
    rw [toList_drop_ge b i (by omega), ByteArray.validateUTF8.go]
    simp only [show ¬ i < b.size by omega, ↓reduceDIte]
    cases f <;> simp [K1Spec.decodeScan]
  | succ n ih =>
    intro i hi f hn hf
    by_cases hlt : i < b.size
    · obtain ⟨f, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
      have hat := atOk b i hlt
      rw [toList_drop_lt b i hlt] at hat ⊢
      rw [ByteArray.validateUTF8.go]
      simp only [hlt, ↓reduceDIte]
      simp only [specOk] at hat
      split
      · next hv =>
        rw [hv] at hat
        simp only [K1Spec.decodeScan]
        cases hc : K1Spec.contRanges b[i].toNat with
        | none => simp
        | some rs =>
          rw [hc] at hat
          cases hm : K1Spec.contMatch rs (b.toList.drop (i + 1)) 1 with
          | ok r =>
            have := (contMatch_ok_iff rs _ 1).1 ⟨r, hm⟩
            simp [this] at hat
          | short => simp [hm]
          | bad k => simp [hm]
      · next hv =>
        rw [hv] at hat
        cases hc : K1Spec.contRanges b[i].toNat with
        | none => simp [hc] at hat
        | some rs =>
          rw [hc] at hat
          obtain ⟨r, hm⟩ := (contMatch_ok_iff rs _ 1).2 hat.symm
          have hlen := contMatch_len rs _ 1 r hm
          have hr := contMatch_ok rs _ 1 r hm
          rw [List.drop_drop] at hr
          simp only [List.length_drop] at hlen
          have hL : b.toList.length = b.size := by rw [toList_eq_data]; simp
          simp only [K1Spec.decodeScan, hc, hm]
          rw [go_congr b _ (show i + 1 + rs.length ≤ b.size by omega)
            (by rw [byteSize_eq b[i] rs hc]; omega), hr]
          exact ih _ _ f (by omega) (by omega)
    · rw [toList_drop_ge b i (by omega), ByteArray.validateUTF8.go]
      simp only [hlt, ↓reduceDIte]
      cases f <;> simp [K1Spec.decodeScan]

/-- **K1Spec's decode error is Lean's validity**: `utf8DecodeError` reports an error exactly when
`ByteArray.validateUTF8` rejects the bytes. -/
theorem utf8DecodeError_isSome_iff (d : ByteArray) :
    (K1Spec.utf8DecodeError d).isSome = !ByteArray.validateUTF8 d := by
  have h := scan_go d d.size 0 (Nat.zero_le _) d.size (by omega) (by omega)
  simpa [K1Spec.utf8DecodeError, ByteArray.validateUTF8] using h

/-- **P-RUST-UTF8-ERROR's hypothesis is satisfiable**: K1Spec's own start and length meet it, so the theorems that
assume it are not vacuous. -/
theorem utf8ErrorMatches_spec :
    utf8ErrorMatches (fun d => ((K1Spec.utf8DecodeError d).map (·.1)).getD 0)
      (fun d => (K1Spec.utf8DecodeError d).bind (·.2.1)) := by
  intro d hd
  have h := utf8DecodeError_isSome_iff d
  rw [hd] at h
  cases he : K1Spec.utf8DecodeError d with
  | none => simp [he] at h
  | some e => simp [he]

end

theorem fileTextOf_congr (m1 m2 : ByteArray → String) (h : ∀ d, ByteArray.validateUTF8 d = false → m1 d = m2 d) :
    K1Spec.fileTextOf m1 = K1Spec.fileTextOf m2 := by
  funext f
  unfold K1Spec.fileTextOf
  cases hv : ByteArray.validateUTF8 f.data
  · rw [h f.data hv]
  · simp

theorem ingestTextsOf_congr (m1 m2 : ByteArray → String) (h : ∀ d, ByteArray.validateUTF8 d = false → m1 d = m2 d) :
    K1Spec.ingestTextsOf m1 = K1Spec.ingestTextsOf m2 := by
  funext decl stored files
  unfold K1Spec.ingestTextsOf
  rw [fileTextOf_congr m1 m2 h]

theorem ingestTexts_eq (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat)
    (H : utf8ErrorMatches validUpTo errorLen) :
    K1Spec.ingestTextsOf (utf8MessageT validUpTo errorLen) = K1Spec.ingestTexts := by
  funext decl stored files
  unfold K1Spec.ingestTexts
  rw [ingestTextsOf_congr _ _ (fun d hd => utf8_message_eq validUpTo errorLen H d hd)]

/-! ## The certified theorems, with the decode error's text transcribed -/

/-- **Exit 2 is exactly off the domain**: the text-carrying twins, with `utf8_message` transcribed, return exactly where
ingest's and parse's refusal paths do (the repository's modes and the call-time pins included), so 003c adds no exit-2
shape (D-c4). -/
theorem texts_isSome_iff (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat) (dumps : JVal → String)
    (declaration : List (String × JVal)) (stored : String) (files : List (String × K1Ingest.Source))
    (repository : Option JVal) (pfiles : List (String × K1Parse.Source)) (ing : K1Parse.Ingest) (pins : List JVal)
    (version : String) :
    ((ingestTextsT (utf8MessageT validUpTo errorLen) declaration stored files repository).isSome &&
        (parseTextsT dumps pfiles ing pins version).isSome) =
      (K1Ingest.inDomain declaration stored repository && K1Parse.inParseDomain pfiles ing pins version) :=
  texts_isSome_iff_of _ dumps declaration stored files repository pfiles ing pins version

/-- **The refusal texts agree with K1Spec on the whole domain**: on every input in ingest's and parse's domains, with
the files in BTreeMap order, and under P-RUST-UTF8-ERROR's hypothesis on std's `Utf8Error`, the kernel's ingest refusal
objects are K1Spec's `ingestTexts` (the decode error's text CPython's `utf8Message`, each file with the mode the
repository gives it), and its parse refusal objects and gap rows (lines included, D-c7) are, with no pin refused,
K1Spec's `parseTexts` of the input's abstraction over the suffixes the pins collect, and with a pin refused the pin
refusal objects and no gap (the `:898` gate), for every sorted-JSON text `dumps`. -/
theorem texts_agree_on_domain (validUpTo : ByteArray → Nat) (errorLen : ByteArray → Option Nat)
    (H : utf8ErrorMatches validUpTo errorLen) (dumps : JVal → String) (declaration : List (String × JVal))
    (stored : String) (files : List (String × K1Ingest.Source)) (repository : Option JVal)
    (pfiles : List (String × K1Parse.Source)) (ing : K1Parse.Ingest) (pins : List JVal) (version : String)
    (pinRefs : List K1Spec.Refusal) (suffixes : List String)
    (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes))
    (hdom : (K1Ingest.inDomain declaration stored repository && K1Parse.inParseDomain pfiles ing pins version) = true)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) :
    (ingestTextsT (utf8MessageT validUpTo errorLen) declaration stored files repository).map jvList =
        some (K1Spec.ingestTexts (.obj (jvObj declaration)) stored
          (files.map (textFile ((K1Ingest.modesReader repository).getD [])))) ∧
      (parseTextsT dumps pfiles ing pins version).map (fun rg => (jvList rg.1, jvList rg.2)) =
        some (parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
          (K1Parse.abstractInput ing).names (K1Parse.abstractInput ing).located (K1Parse.candidates suffixes ing.rows)
          (K1Parse.treesEmpty pfiles suffixes ing.rows) (failTs pfiles suffixes ing.rows)) := by
  obtain ⟨h1, h2⟩ := texts_agree_on_domain_of (utf8MessageT validUpTo errorLen) dumps declaration stored files
    repository pfiles ing pins version pinRefs suffixes hpl hdom hsorted
  refine ⟨?_, h2⟩
  rw [h1, ← ingestTexts_eq validUpTo errorLen H]

/-- The kernel's run with its refusal objects and gap rows those the text twins compute, `utf8_message` transcribed. -/
def runK1 (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (validUpTo : ByteArray → Nat)
    (errorLen : ByteArray → Option Nat) (dumps : JVal → String) (declaration : JVal) (stored : String)
    (files : List (String × K1Parse.Source)) (pins : List JVal) (version : String) (repository : Option JVal) :
    Option JVal :=
  runK1Of sha canon (utf8MessageT validUpTo errorLen) dumps declaration stored files pins version repository

/-- **The whole K1 artifact agrees with K1Spec on its domain** (D-c8). On every input in the kernel's domain (the
declaration, ingest, parse and spans shapes, `K1Output.inDomain` with the kernel's spans, the call-time pins and the
repository), with the files in BTreeMap order, no input tree holding a target whose lineno is i64::MIN
(P-PY-AST-SNAPSHOT supplies it), and std's `Utf8Error` as P-RUST-UTF8-ERROR states, the kernel's run with its refusal
objects and gap rows those its text path computes (`runK1`) returns, and its artifact, read as K1Spec's value, is
`K1Spec.artifact` over the pins' abstraction and the suffixes they collect, with K1Spec's spans, K1Spec's ingest refusal
texts (the decode error's text CPython's, each file with its mode) and, behind the pin gate, K1Spec's parse refusal
texts and gap rows (with a pin refused, the pin refusal objects and no gap). The parse texts are of the input's
abstraction: the declared names and located paths are the givens K1Spec's Input takes (P-K1-DECLARED-GIVENS), and the
candidates, whether a tree was built and the failures are read off the rows ingest lists and the snapshot's entries
(P-PY-AST-SNAPSHOT). For every SHA-256, canonical() and sorted-JSON text. -/
theorem k1_agree_on_domain (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (validUpTo : ByteArray → Nat)
    (errorLen : ByteArray → Option Nat) (H : utf8ErrorMatches validUpTo errorLen) (dumps : JVal → String)
    (declaration : JVal) (stored : String) (files : List (String × K1Parse.Source)) (pins : List JVal)
    (version : String) (repository : Option JVal) (pinRefs : List K1Spec.Refusal) (suffixes : List String)
    (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes))
    (hdom : K1Output.inDomain sha (K1Spans.spans sha) declaration stored files pins version repository = true)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·))
    (hmin : ∀ f ∈ files, ∀ t, f.2.tree = some t → K1Spans.noMinLine t) :
    (runK1 sha canon validUpTo errorLen dumps declaration stored files pins version repository).map jv =
      some (K1Spec.artifact sha canon (K1Spec.spans sha) (pins.map (K1Parse.abstractPin version)) suffixes
        (jv declaration) stored (files.map (K1Output.artFile ((K1Ingest.modesReader repository).getD [])))
        (K1Spec.ingestTexts (jv declaration) stored
          (files.map (K1Output.artFile ((K1Ingest.modesReader repository).getD []))))
        (parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
          (K1Parse.abstractInput (parseIng sha declaration files)).names
          (K1Parse.abstractInput (parseIng sha declaration files)).located
          (K1Parse.candidates suffixes (parseIng sha declaration files).rows)
          (K1Parse.treesEmpty files suffixes (parseIng sha declaration files).rows)
          (failTs files suffixes (parseIng sha declaration files).rows)).1
        (parseTextsG (fun v => dumps (unjv v)) version (jvList pins) (pins.map (K1Parse.abstractPin version))
          (K1Parse.abstractInput (parseIng sha declaration files)).names
          (K1Parse.abstractInput (parseIng sha declaration files)).located
          (K1Parse.candidates suffixes (parseIng sha declaration files).rows)
          (K1Parse.treesEmpty files suffixes (parseIng sha declaration files).rows)
          (failTs files suffixes (parseIng sha declaration files).rows)).2) := by
  have h := k1_agree_of sha canon (utf8MessageT validUpTo errorLen) dumps declaration stored files pins version
    repository pinRefs suffixes hpl hdom hsorted hmin
  unfold runK1
  rw [h, ← ingestTexts_eq validUpTo errorLen H]

end Assure.K1Texts
