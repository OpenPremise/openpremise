import grammar.K1JsonRefuse

/-! `refusal_exact` for the JSON model (`grammar.K1Json`, json.rs `parse_with`), assembled.

`Reads md c o` is a fuel-free reading of json.rs's reader: `c` is a call of `Parser::value`, `Parser::object` (after
`{`) or `Parser::array` (after `[`) on a list of characters, `o` its outcome (a value and the rest, or the first
refusal), one constructor per branch of json.rs's tests in json.rs's order. `InGrammar md cs` (one value, then only
whitespace) and `FirstFail md cs e` (the first test that fails, with its `ParseError`) are stated over it. The two
character-level equivalences `inGrammar_iff` and `firstFail_iff` relate them to the fuelled `parseChars`, through
`reads_complete` (every fuelled run past `3 * length + 1` is a reading) and `reads_sound` (every reading is the fuelled
run at every fuel past some bound); `refusal_exact` is `refusal_exact_reader` rewritten by the two.

What `refusal_exact` is, and what it is not. It is the fuel-free, first-failing-test characterisation of json.rs's
reader with the UTF-8 byte frame: the fuel never binds, the reader is a function of its input (each call has one
outcome), refusals come in json.rs's order of tests, and `notUtf8` is exactly M-UTF8's ill-formedness. `InGrammar`
and `FirstFail` are stated through `Reads`, whose leaves call the model's own `strBody`, `number` and `literal`, so
`refusal_exact` does NOT state json.rs's refusal set independently of those functions. What pins the refusal classes
is `reader_err` (grammar/K1Json.lean: the reader's errors are within `ReaderErr`) and the clause theorems of
grammar/K1JsonRefuse.lean (each json.rs test reports its own refusal on the inputs it names); what pins acceptance of
canonical forms is `parse_canonical` (grammar/K1JsonRound.lean). The independent statement, "reader = RFC 8259
grammar ∩ Restrictions", is `Rfc.RefinementGoal md` in grammar/K1JsonRfc.lean, whose RFC 8259 grammar
`Rfc.Rfc8259Text` and narrowing `Rfc.Restrictions` are built without `strBody`, `number` or `literal`; its leaves are
proved there in both directions (`Rfc.ws_split`, `Rfc.ws_eq_nil_iff`, `Rfc.literal_ok_iff`, `Rfc.number_ok_rfc`,
`Rfc.number_of_rfc`, `Rfc.strBody_ok_rfc`, `Rfc.strBody_of_rfc`, `Rfc.scalar_ok_rfc`, `Rfc.scalar_of_rfc`) and the
goal itself, `∀ cs, InGrammar md cs ↔ Rfc.Rfc8259Text cs ∧ Rfc.Restrictions md cs`, is open.
RefinementGoal and InGrammar speak about acceptance only; the value the reader produces is pinned only on canonical
spellings (parse_canonical); a theorem relating a text's Tree to the produced Value (decoded escapes, `-0` as "0",
the position and value a duplicate key keeps) is not stated. -/

namespace Assure.K1Json

/-- A call of json.rs's reader: `Parser::value` at a depth, `Parser::object` after `{` with the entries read so far
and whether `}` may close the empty object, `Parser::array` after `[` with the elements read so far. -/
inductive Call where
  | value (d : Nat) (l : List Char)
  | members (d : Nat) (m : List (String × Value)) (first : Bool) (l : List Char)
  | elements (d : Nat) (a : List Value) (first : Bool) (l : List Char)

/-- What a call of the reader returns: a value and the rest of the input, or the first refusal. -/
abbrev Outcome := Except ParseError (Value × List Char)

/-- json.rs `Parser::value` after whitespace at a character `c` that opens no container: a string, the three
literals, `NaN`/`Infinity`/`-Infinity` (float), a number, else not JSON. -/
def scalar (c : Char) (r : List Char) : Outcome :=
  if c = '"' then
    match strBody [] r with
    | .error e => .error e
    | .ok (s, r) => .ok (.str s, r)
  else if c = 't' then literal "true".toList (.bool true) (c :: r)
  else if c = 'f' then literal "false".toList (.bool false) (c :: r)
  else if c = 'n' then literal "null".toList .null (c :: r)
  else if c = 'N' ∨ c = 'I' then .error .float
  else if c = '-' ∧ r.head? = some 'I' then .error .float
  else if c = '-' ∨ isDigit c then number (c :: r)
  else .error .notJson

/-- The fuelled reader on a call. -/
def runCall (md : Mode) (f : Nat) : Call → Outcome
  | .value d l => value md f d l
  | .members d m b l => members md f d m b l
  | .elements d a b l => elements md f d a b l

theorem value_succ (md : Mode) (f d : Nat) (l : List Char) :
    value md (f + 1) d l =
      if d > maxDepth then .error .depth else
      match ws l with
      | [] => .error .notJson
      | c :: r =>
        if (c = '{' ∨ c = '[') ∧ d ≥ md.nesting then .error .depth
        else if c = '{' then members md f d [] true r
        else if c = '[' then elements md f d [] true r
        else scalar c r := by
  rw [value]; rfl

/-- **The reader, fuel-free** (json.rs `Parser::value`, `object`, `array`), one constructor per branch, in json.rs's
order of tests. -/
inductive Reads (md : Mode) : Call → Outcome → Prop where
  /-- depth > MAX_DEPTH. -/
  | deep {d : Nat} {l : List Char} : maxDepth < d → Reads md (.value d l) (.error .depth)
  /-- End of input after whitespace. -/
  | empty {d : Nat} {l : List Char} : d ≤ maxDepth → ws l = [] → Reads md (.value d l) (.error .notJson)
  /-- A container at the nesting limit. -/
  | nest {d : Nat} {l r : List Char} {c : Char} : d ≤ maxDepth → ws l = c :: r → (c = '{' ∨ c = '[') →
      md.nesting ≤ d → Reads md (.value d l) (.error .depth)
  | obj {d : Nat} {l r : List Char} {o : Outcome} : d ≤ maxDepth → ws l = '{' :: r → d < md.nesting →
      Reads md (.members d [] true r) o → Reads md (.value d l) o
  | arr {d : Nat} {l r : List Char} {o : Outcome} : d ≤ maxDepth → ws l = '[' :: r → d < md.nesting →
      Reads md (.elements d [] true r) o → Reads md (.value d l) o
  | leaf {d : Nat} {l r : List Char} {c : Char} : d ≤ maxDepth → ws l = c :: r → c ≠ '{' → c ≠ '[' →
      Reads md (.value d l) (scalar c r)
  /-- `{}`. -/
  | close {d : Nat} {m : List (String × Value)} {l r : List Char} : ws l = '}' :: r →
      Reads md (.members d m true l) (.ok (.obj [], r))
  /-- `}` after a `,`. -/
  | closeLate {d : Nat} {m : List (String × Value)} {l r : List Char} : ws l = '}' :: r →
      Reads md (.members d m false l) (.error .notJson)
  | keyErr {d : Nat} {m : List (String × Value)} {b : Bool} {l r : List Char} {e : ParseError} :
      ws l = '"' :: r → strBody [] r = .error e → Reads md (.members d m b l) (.error e)
  | noColon {d : Nat} {m : List (String × Value)} {b : Bool} {l r r1 : List Char} {k : String} :
      ws l = '"' :: r → strBody [] r = .ok (k, r1) → (∀ r2, ws r1 ≠ ':' :: r2) →
      Reads md (.members d m b l) (.error .notJson)
  | memberErr {d : Nat} {m : List (String × Value)} {b : Bool} {l r r1 r2 : List Char} {k : String}
      {e : ParseError} : ws l = '"' :: r → strBody [] r = .ok (k, r1) → ws r1 = ':' :: r2 →
      Reads md (.value (d + 1) r2) (.error e) → Reads md (.members d m b l) (.error e)
  /-- A repeated key under `parse_unique`, after its value is read. -/
  | dup {d : Nat} {m : List (String × Value)} {b : Bool} {l r r1 r2 r3 : List Char} {k : String} {v : Value} :
      ws l = '"' :: r → strBody [] r = .ok (k, r1) → ws r1 = ':' :: r2 →
      Reads md (.value (d + 1) r2) (.ok (v, r3)) → insert md.unique m k v = none →
      Reads md (.members d m b l) (.error .duplicateKey)
  | next {d : Nat} {m m' : List (String × Value)} {b : Bool} {l r r1 r2 r3 r4 : List Char} {k : String}
      {v : Value} {o : Outcome} : ws l = '"' :: r → strBody [] r = .ok (k, r1) → ws r1 = ':' :: r2 →
      Reads md (.value (d + 1) r2) (.ok (v, r3)) → insert md.unique m k v = some m' → ws r3 = ',' :: r4 →
      Reads md (.members d m' false r4) o → Reads md (.members d m b l) o
  | last {d : Nat} {m m' : List (String × Value)} {b : Bool} {l r r1 r2 r3 r4 : List Char} {k : String}
      {v : Value} : ws l = '"' :: r → strBody [] r = .ok (k, r1) → ws r1 = ':' :: r2 →
      Reads md (.value (d + 1) r2) (.ok (v, r3)) → insert md.unique m k v = some m' → ws r3 = '}' :: r4 →
      Reads md (.members d m b l) (.ok (.obj m', r4))
  | badSep {d : Nat} {m m' : List (String × Value)} {b : Bool} {l r r1 r2 r3 : List Char} {k : String}
      {v : Value} : ws l = '"' :: r → strBody [] r = .ok (k, r1) → ws r1 = ':' :: r2 →
      Reads md (.value (d + 1) r2) (.ok (v, r3)) → insert md.unique m k v = some m' →
      (∀ r4, ws r3 ≠ ',' :: r4) → (∀ r4, ws r3 ≠ '}' :: r4) → Reads md (.members d m b l) (.error .notJson)
  | noKey {d : Nat} {m : List (String × Value)} {b : Bool} {l : List Char} :
      (∀ r, ws l ≠ '}' :: r) → (∀ r, ws l ≠ '"' :: r) → Reads md (.members d m b l) (.error .notJson)
  /-- `[]`. -/
  | arrEmpty {d : Nat} {a : List Value} {l r : List Char} : ws l = ']' :: r →
      Reads md (.elements d a true l) (.ok (.arr [], r))
  | elemErr {d : Nat} {a : List Value} {b : Bool} {l : List Char} {e : ParseError} :
      (∀ r, b = true → ws l ≠ ']' :: r) → Reads md (.value (d + 1) l) (.error e) →
      Reads md (.elements d a b l) (.error e)
  | elemNext {d : Nat} {a : List Value} {b : Bool} {l r r' : List Char} {v : Value} {o : Outcome} :
      (∀ r, b = true → ws l ≠ ']' :: r) → Reads md (.value (d + 1) l) (.ok (v, r)) → ws r = ',' :: r' →
      Reads md (.elements d (a ++ [v]) false r') o → Reads md (.elements d a b l) o
  | elemLast {d : Nat} {a : List Value} {b : Bool} {l r r' : List Char} {v : Value} :
      (∀ r, b = true → ws l ≠ ']' :: r) → Reads md (.value (d + 1) l) (.ok (v, r)) → ws r = ']' :: r' →
      Reads md (.elements d a b l) (.ok (.arr (a ++ [v]), r'))
  | elemBadSep {d : Nat} {a : List Value} {b : Bool} {l r : List Char} {v : Value} :
      (∀ r, b = true → ws l ≠ ']' :: r) → Reads md (.value (d + 1) l) (.ok (v, r)) →
      (∀ r', ws r ≠ ',' :: r') → (∀ r', ws r ≠ ']' :: r') → Reads md (.elements d a b l) (.error .notJson)

/-- **Every fuelled run past the bound is a reading**: at every fuel `n`, depth, mode and input with
`3 * length + 1 ≤ n` (`+ 2` for an array), the reader's result is the outcome `Reads` gives the call. -/
theorem reads_complete (md : Mode) (n : Nat) :
    (∀ d l, 3 * l.length + 1 ≤ n → Reads md (.value d l) (value md n d l)) ∧
    (∀ d m b l, 3 * l.length + 1 ≤ n → Reads md (.members d m b l) (members md n d m b l)) ∧
    (∀ d a b l, 3 * l.length + 2 ≤ n → Reads md (.elements d a b l) (elements md n d a b l)) := by
  induction n with
  | zero => exact ⟨fun _ _ h => by omega, fun _ _ _ _ h => by omega, fun _ _ _ _ h => by omega⟩
  | succ n ih =>
    refine ⟨fun d l hl => ?_, fun d m b l hl => ?_, fun d a b l hl => ?_⟩
    · rw [value_succ]
      by_cases hd : d > maxDepth
      · rw [ite_eq_left hd]; exact .deep hd
      rw [ite_eq_right hd]
      have hd' : d ≤ maxDepth := by omega
      cases hw : ws l with
      | nil => exact .empty hd' hw
      | cons c r =>
        dsimp only
        have hr := ws_cons_length hw
        by_cases hn : (c = '{' ∨ c = '[') ∧ d ≥ md.nesting
        · rw [ite_eq_left hn]; exact .nest hd' hw hn.1 hn.2
        rw [ite_eq_right hn]
        by_cases h1 : c = '{'
        · subst h1
          rw [ite_eq_left rfl]
          exact .obj hd' hw (by simp at hn; omega) (ih.2.1 _ _ _ _ (by omega))
        rw [ite_eq_right h1]
        by_cases h2 : c = '['
        · subst h2
          rw [ite_eq_left rfl]
          exact .arr hd' hw (by simp at hn; omega) (ih.2.2 _ _ _ _ (by omega))
        rw [ite_eq_right h2]
        exact .leaf hd' hw h1 h2
    · rw [members]
      split
      next r hw =>
        cases b
        · exact .closeLate hw
        · exact .close hw
      next r hw =>
        have hr := ws_cons_length hw
        split
        next e he => exact .keyErr hw he
        next k r1 hs =>
          have hr1 := strBody_length _ _ _ _ hs
          split
          next r2 hc =>
            have hr2 := ws_cons_length hc
            have IH := ih.1 (d + 1) r2 (by omega)
            split
            next e he => rw [he] at IH; exact .memberErr hw hs hc IH
            next v r3 hv =>
              rw [hv] at IH
              have hr3 := (reader_consumes md n).1 _ _ _ _ hv
              split
              next hi => exact .dup hw hs hc IH hi
              next m' hi =>
                split
                next r4 hs4 =>
                  have := ws_cons_length hs4
                  exact .next hw hs hc IH hi hs4 (ih.2.1 _ _ _ _ (by omega))
                next r4 hs4 => exact .last hw hs hc IH hi hs4
                next h1 h2 => exact .badSep hw hs hc IH hi h1 h2
          next hc => exact .noColon hw hs hc
      next h1 h2 => exact .noKey h1 h2
    · by_cases hb : ∃ r, b = true ∧ ws l = ']' :: r
      · obtain ⟨r, rfl, hw⟩ := hb
        rw [elements.eq_2 _ _ _ _ _ _ hw]; exact .arrEmpty hw
      have hne' : ∀ r, b = true → ws l ≠ ']' :: r := fun r hb' hw => hb ⟨r, hb', hw⟩
      rw [elements.eq_3 _ _ _ _ _ _ hne']
      have IH := ih.1 (d + 1) l (by omega)
      split
      next e he => rw [he] at IH; exact .elemErr hne' IH
      next v r hv =>
        rw [hv] at IH
        have hr := (reader_consumes md n).1 _ _ _ _ hv
        split
        next r' hs =>
          have := ws_cons_length hs
          exact .elemNext hne' IH hs (ih.2.2 _ _ _ _ (by omega))
        next r' hs => exact .elemLast hne' IH hs
        next h1 h2 => exact .elemBadSep hne' IH h1 h2

/-- **Every reading is the fuelled run**: past some fuel, at every fuel, the reader returns the reading's outcome. -/
theorem reads_sound (md : Mode) (c : Call) (o : Outcome) (h : Reads md c o) :
    ∃ N, ∀ n, N ≤ n → runCall md n c = o := by
  have succ_of : ∀ (P : Nat → Prop) (N : Nat), (∀ k, N ≤ k → P (k + 1)) → ∀ n, N + 1 ≤ n → P n := by
    intro P N hP n hn
    obtain ⟨k, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
    exact hP k (by omega)
  induction h with
  | deep hd =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [value_succ, ite_eq_left hd]
  | empty hd hw =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [value_succ, ite_eq_right (by omega), hw]
  | nest hd hw hc hn =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [value_succ, ite_eq_right (by omega), hw]; dsimp only; rw [ite_eq_left ⟨hc, hn⟩]
  | obj hd hw hn _ ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [value_succ, ite_eq_right (by omega), hw]; dsimp only
    rw [ite_eq_right (by simp; omega), ite_eq_left rfl]; exact hN k hk
  | arr hd hw hn _ ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [value_succ, ite_eq_right (by omega), hw]; dsimp only
    rw [ite_eq_right (by simp; omega), ite_eq_right (by simp), ite_eq_left rfl]; exact hN k hk
  | leaf hd hw h1 h2 =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [value_succ, ite_eq_right (by omega), hw]; dsimp only
    rw [ite_eq_right (by simp [h1, h2]), ite_eq_right h1, ite_eq_right h2]
  | close hw =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [members, hw]; simp
  | closeLate hw =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [members, hw]; simp
  | keyErr hw he =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [members, hw]; simp [he]
  | noColon hw hs hc =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [members, hw]; simp only [hs]
    all_goals split <;> first | rfl | (rename_i r2 h; exact absurd h (hc r2))
  | memberErr hw hs hc _ ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [members, hw]; simp [hs, hc, hN k hk]
  | dup hw hs hc _ hi ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [members, hw]; simp [hs, hc, hN k hk, hi]
  | next hw hs hc _ hi h4 _ ih1 ih2 =>
    obtain ⟨N1, hN1⟩ := ih1
    obtain ⟨N2, hN2⟩ := ih2
    refine ⟨N1 + N2 + 1, succ_of _ (N1 + N2) fun k hk => ?_⟩
    simp only [runCall] at hN1 hN2 ⊢; rw [members, hw]
    simp [hs, hc, hN1 k (by omega), hi, h4, hN2 k (by omega)]
  | last hw hs hc _ hi h4 ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [members, hw]; simp [hs, hc, hN k hk, hi, h4]
  | badSep hw hs hc _ hi h1 h2 ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [members, hw]; simp only [hs, hc, hN k hk, hi]
    all_goals split <;> first | rfl | (rename_i r4 h; exact absurd h (h1 r4)) | (rename_i r4 h; exact absurd h (h2 r4))
  | noKey h1 h2 =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [members]
    all_goals split <;> first | rfl | (rename_i r h; exact absurd h (h1 r)) | (rename_i r h; exact absurd h (h2 r))
  | arrEmpty hw =>
    refine ⟨1, succ_of _ 0 fun k _ => ?_⟩
    simp only [runCall]; rw [elements.eq_2 _ _ _ _ _ _ hw]
  | elemErr hne _ ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [elements.eq_3 _ _ _ _ _ _ hne]; simp [hN k hk]
  | elemNext hne _ h4 _ ih1 ih2 =>
    obtain ⟨N1, hN1⟩ := ih1
    obtain ⟨N2, hN2⟩ := ih2
    refine ⟨N1 + N2 + 1, succ_of _ (N1 + N2) fun k hk => ?_⟩
    simp only [runCall] at hN1 hN2 ⊢; rw [elements.eq_3 _ _ _ _ _ _ hne]
    simp [hN1 k (by omega), h4, hN2 k (by omega)]
  | elemLast hne _ h4 ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [elements.eq_3 _ _ _ _ _ _ hne]; simp [hN k hk, h4]
  | elemBadSep hne _ h1 h2 ih =>
    obtain ⟨N, hN⟩ := ih
    refine ⟨N + 1, succ_of _ N fun k hk => ?_⟩
    simp only [runCall] at hN ⊢; rw [elements.eq_3 _ _ _ _ _ _ hne]; simp only [hN k hk]
    all_goals split <;> first | rfl | (rename_i r' h; exact absurd h (h1 r')) | (rename_i r' h; exact absurd h (h2 r'))

/-- A call of `Parser::value` reads to `o` exactly when the fuelled reader returns `o` at the bound. -/
theorem reads_value_iff (md : Mode) (d : Nat) (l : List Char) (o : Outcome) :
    Reads md (.value d l) o ↔ value md (3 * l.length + 1) d l = o := by
  constructor
  · intro h
    obtain ⟨N, hN⟩ := reads_sound md _ _ h
    have h1 := hN (max N (3 * l.length + 1)) (Nat.le_max_left _ _)
    simp only [runCall] at h1
    rw [← h1, value_fuel_stable md d l (3 * l.length + 1) _ (Nat.le_refl _) (Nat.le_max_right _ _)]
  · rintro rfl
    exact (reads_complete md _).1 d l (Nat.le_refl _)

/-- RFC 8259 §2 `JSON-text = ws value ws` as json.rs reads it: one value at depth 0, then only whitespace. -/
inductive InGrammar (md : Mode) (cs : List Char) : Prop where
  | mk {v : Value} {r : List Char} : Reads md (.value 0 cs) (.ok (v, r)) → ws r = [] → InGrammar md cs

/-- The first of json.rs's tests that fails on the characters, with its `ParseError`: a refusal of the top value,
or text after it (not JSON). -/
inductive FirstFail (md : Mode) (cs : List Char) : ParseError → Prop where
  | value {e : ParseError} : Reads md (.value 0 cs) (.error e) → FirstFail md cs e
  | trailing {v : Value} {r : List Char} : Reads md (.value 0 cs) (.ok (v, r)) → ws r ≠ [] →
      FirstFail md cs .notJson

theorem parseChars_bound (md : Mode) (cs : List Char) :
    parseChars md cs = match value md (3 * cs.length + 1) 0 cs with
      | .error e => .error e
      | .ok (v, r) => if ws r = [] then .ok v else .error .notJson := by
  unfold parseChars
  rw [value_fuel_stable md 0 cs (3 * cs.length + 1) (3 * cs.length + 3) (Nat.le_refl _) (by omega)]
  try rfl

/-- **Acceptance is the grammar**: the characters are read exactly when they are in `InGrammar`. -/
theorem inGrammar_iff (md : Mode) (cs : List Char) : (∃ v, parseChars md cs = .ok v) ↔ InGrammar md cs := by
  rw [parseChars_bound]
  constructor
  · rintro ⟨v, hv⟩
    split at hv
    · simp at hv
    · next v' r heq =>
      split at hv
      · exact ⟨(reads_value_iff md 0 cs _).2 heq, ‹_›⟩
      · simp at hv
  · rintro ⟨h, hr⟩
    rw [(reads_value_iff md 0 cs _).1 h]
    simp [hr]

/-- **Refusal is the first failing test**: the characters are refused with `e` (an error of the reader's set)
exactly when `e` is `FirstFail`'s. -/
theorem firstFail_iff (md : Mode) (cs : List Char) (e : ParseError) :
    (parseChars md cs = .error e ∧ ReaderErr md e) ↔ FirstFail md cs e := by
  constructor
  · rintro ⟨h, _⟩
    rw [parseChars_bound] at h
    split at h
    · next e' heq =>
      simp only [Except.error.injEq] at h; subst h
      exact .value ((reads_value_iff md 0 cs _).2 heq)
    · next v r heq =>
      split at h
      · simp at h
      · simp only [Except.error.injEq] at h; subst h
        exact .trailing ((reads_value_iff md 0 cs _).2 heq) ‹_›
  · intro h
    have he : parseChars md cs = .error e := by
      rw [parseChars_bound]
      cases h with
      | value h => rw [(reads_value_iff md 0 cs _).1 h]; try rfl
      | trailing h hr => rw [(reads_value_iff md 0 cs _).1 h]; simp [hr]
    exact ⟨he, parseChars_err md cs e he⟩

/-- **`refusal_exact`**: on every byte string, the reader accepts exactly when the bytes are UTF-8 (M-UTF8) and their
characters are `InGrammar` (the fuel-free reading accepts them), and refuses with `e` exactly when the bytes are not
well-formed UTF-8 (`e = notUtf8`) or `e` is the first of json.rs's tests that fails on their characters. This is the
reader's fuel-free, first-failing-test characterisation, not an independent grammar (see the module header). -/
theorem refusal_exact (md : Mode) (d : ByteArray) :
    ((∃ v, parseWith md d = .ok v) ↔ ∃ s, String.fromUTF8? d = some s ∧ InGrammar md s.toList) ∧
    (∀ e, parseWith md d = .error e ↔ (e = .notUtf8 ∧ ¬ Utf8.WellFormed d.toList) ∨
      ∃ s, String.fromUTF8? d = some s ∧ FirstFail md s.toList e) := by
  have h := refusal_exact_reader md d
  simp only [inGrammar_iff, firstFail_iff] at h
  exact h

end Assure.K1Json
