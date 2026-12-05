import grammar.ItsdangerousUnsignRecord

/-! # What the statement of record of M-ITSDANGEROUS-UNSIGN gives

Four theorems about the proposition `LibraryUnsignAgrees`: first that it can fail, then that it can be met, then
what it gives. None says that the library meets it. -/

namespace Assure.ItsdangerousUnsign

/-- The proposition can fail: a function that always ends in `derivationError` does not meet it. Shown at one
    witness, by evaluation: the default separator, no base key and the empty bytes, where `unsign` ends in
    `noSeparator`. This shows that the proposition is not empty of content at that witness; it says nothing of how
    many wrong functions the proposition excludes. -/
theorem libraryUnsignAgrees_excludes :
    ¬ LibraryUnsignAgrees (fun _ _ _ _ _ _ _ _ _ _ _ => Outcome.derivationError) := by
  intro h
  have h0 := h (fun _ => none) (fun _ => none) (fun x => x) (fun k _ => k) (fun k _ => k)
    "" [] [46] [] none [] (by decide)
  revert h0
  decide

/-- The proposition can be met: the model's own function meets it. -/
theorem libraryUnsignAgrees_model :
    LibraryUnsignAgrees (fun utf8 dec dig hmacSalt mac name salt sep keys text bytes =>
      unsign utf8 dec dig hmacSalt mac name salt sep keys
        (match text with
         | some cps => Input.text cps
         | none => Input.bytes bytes)) :=
  fun _ _ _ _ _ _ _ _ _ _ _ _ => rfl

/-- What the proposition gives in the Prop's words: on an input in the domain, the call's outcome is one the
    clauses allow. -/
theorem libraryUnsignAgrees_unsigns
    (lib : (List Nat → Option (List UInt8)) → (List UInt8 → Option (List UInt8)) →
      (List UInt8 → List UInt8) → (List UInt8 → List UInt8 → List UInt8) →
      (List UInt8 → List UInt8 → List UInt8) →
      String → List UInt8 → List UInt8 → List (List UInt8) → Option (List Nat) → List UInt8 → Outcome)
    (h : LibraryUnsignAgrees lib)
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8) :
    inDomain name salt sep keys text bytes = true →
    Unsigns utf8 dec dig hmacSalt mac name salt sep keys
      (match text with
       | some cps => Input.text cps
       | none => Input.bytes bytes)
      (lib utf8 dec dig hmacSalt mac name salt sep keys text bytes) :=
  fun hd =>
    (unsign_iff utf8 dec dig hmacSalt mac name salt sep keys _ _
      (inDomain_sep name salt sep keys text bytes hd)).mp
      (h utf8 dec dig hmacSalt mac name salt sep keys text bytes hd).symm

/-- What the proposition gives for a run, on an input in the domain: where each of the five outside functions is
    the lookup in a case's recorded table, with that table's default where the table holds no row, the call ends
    as the entry point `unsignTable` says on those tables and defaults. This is the equation a replay writes for a
    case, with the library's side as `lib`. -/
theorem libraryUnsignAgrees_table
    (lib : (List Nat → Option (List UInt8)) → (List UInt8 → Option (List UInt8)) →
      (List UInt8 → List UInt8) → (List UInt8 → List UInt8 → List UInt8) →
      (List UInt8 → List UInt8 → List UInt8) →
      String → List UInt8 → List UInt8 → List (List UInt8) → Option (List Nat) → List UInt8 → Outcome)
    (h : LibraryUnsignAgrees lib)
    (utf8T : List (List Nat × Option (List UInt8))) (utf8D : Option (List UInt8))
    (decT : List (List UInt8 × Option (List UInt8))) (decD : Option (List UInt8))
    (digT : List (List UInt8 × List UInt8)) (digD : List UInt8)
    (hmacSaltT : List ((List UInt8 × List UInt8) × List UInt8)) (hmacSaltD : List UInt8)
    (macT : List ((List UInt8 × List UInt8) × List UInt8)) (macD : List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8) :
    inDomain name salt sep keys text bytes = true →
    lib (fun cps => (utf8T.lookup cps).getD utf8D) (fun s => (decT.lookup s).getD decD)
        (fun x => (digT.lookup x).getD digD) (fun k s => (hmacSaltT.lookup (k, s)).getD hmacSaltD)
        (fun k v => (macT.lookup (k, v)).getD macD) name salt sep keys text bytes =
      unsignTable utf8T utf8D decT decD digT digD hmacSaltT hmacSaltD macT macD name salt sep keys text bytes :=
  fun hd => h _ _ _ _ _ name salt sep keys text bytes hd

end Assure.ItsdangerousUnsign
