/-! G1a: the two pointer rules every declaration drafter of the old core shares, as their own functions state them
(Assure 668d7a3e3b6b06436abfd831dba606ce0061f5c2). A pointer token is decoded by `_tokens`
(assure/checkers/identity/proposal/python_flask.py:3342-3343 at 668d7a3e), which replaces `~1` by `/` and then `~0`
by `~`; a repair drop deletes a list item and rebases the drafted record's `sources` and `confirm` keys through `fix`
of `_drop` (assure/checkers/identity/proposal/python_flask.py:3352-3383 at 668d7a3e; Django's `_drop` is the same
algorithm at assure/checkers/identity/proposal/python_django.py:1799-1828 at 668d7a3e, and FastAPI calls Flask's).
The data each drafter carries is under grammar/proposers/<stack>/; this module states no schema. -/

namespace Assure.G1

/-! ## RFC 6901 token escapes -/

/-- RFC 6901 escape over one token's characters, one pass: `~` becomes `~0`, `/` becomes `~1`. -/
def escape : List Char → List Char
  | [] => []
  | c :: cs => if c = '~' then '~' :: '0' :: escape cs else if c = '/' then '~' :: '1' :: escape cs
    else c :: escape cs

/-- Python's `str.replace("~1", "/")`: one left-to-right pass over non-overlapping occurrences
(assure/checkers/identity/proposal/python_flask.py:3343 at 668d7a3e, the first replace). -/
def replace1 : List Char → List Char
  | [] => []
  | [c] => [c]
  | c :: d :: cs => if c = '~' ∧ d = '1' then '/' :: replace1 cs else c :: replace1 (d :: cs)

/-- Python's `str.replace("~0", "~")`: the second replace of
assure/checkers/identity/proposal/python_flask.py:3343 at 668d7a3e. -/
def replace0 : List Char → List Char
  | [] => []
  | [c] => [c]
  | c :: d :: cs => if c = '~' ∧ d = '0' then '~' :: replace0 cs else c :: replace0 (d :: cs)

/-- The old core's decode, in its order: `~1` to `/` first, then `~0` to `~`
(assure/checkers/identity/proposal/python_flask.py:3343 at 668d7a3e). -/
def unescape (t : List Char) : List Char := replace0 (replace1 t)

/-- `escape` with only the `~` rule: what `replace1` leaves of an escaped token. -/
def escapeTilde : List Char → List Char
  | [] => []
  | c :: cs => if c = '~' then '~' :: '0' :: escapeTilde cs else c :: escapeTilde cs

theorem replace1_cons {c : Char} (h : c ≠ '~') (cs : List Char) : replace1 (c :: cs) = c :: replace1 cs := by
  cases cs with
  | nil => rfl
  | cons d ds => simp [replace1, h]

theorem replace0_cons {c : Char} (h : c ≠ '~') (cs : List Char) : replace0 (c :: cs) = c :: replace0 cs := by
  cases cs with
  | nil => rfl
  | cons d ds => simp [replace0, h]

theorem replace1_escape (t : List Char) : replace1 (escape t) = escapeTilde t := by
  induction t with
  | nil => rfl
  | cons c cs ih =>
    by_cases ht : c = '~'
    · subst ht
      simp [escape, escapeTilde, replace1, replace1_cons (c := '0') (by decide), ih]
    · by_cases hs : c = '/'
      · subst hs
        simp [escape, escapeTilde, replace1, ih]
      · simp [escape, escapeTilde, ht, hs, replace1_cons ht, ih]

theorem replace0_escapeTilde (t : List Char) : replace0 (escapeTilde t) = t := by
  induction t with
  | nil => rfl
  | cons c cs ih =>
    by_cases ht : c = '~'
    · subst ht
      simp [escapeTilde, replace0, ih]
    · simp [escapeTilde, ht, replace0_cons ht, ih]

/-- Decoding a token undoes its RFC 6901 escape in the old core's order (`~1` first, then `~0`;
assure/checkers/identity/proposal/python_flask.py:3343 at 668d7a3e). -/
theorem pointer_escape_roundtrip : ∀ t : List Char, unescape (escape t) = t := by
  intro t
  simp [unescape, replace1_escape, replace0_escapeTilde]

/-! ## The repair drop's key map -/

/-- Python's `rest[0].isdigit()` over the tokens the drafter writes: not empty and every character a digit
(assure/checkers/identity/proposal/python_flask.py:3369 at 668d7a3e). `Char.isDigit` reads ASCII digits; Python's
`isdigit` also admits other Unicode digits, which no drafted index contains (`str(i)` writes ASCII). -/
def isDigits (t : String) : Bool := !t.toList.isEmpty && t.toList.all Char.isDigit

/-- Python's `int(rest[0])` of an all-digit token (assure/checkers/identity/proposal/python_flask.py:3369 at
668d7a3e). -/
def digitsToNat (t : String) : Nat := Nat.ofDigitChars 10 t.toList 0

/-- `fix` of `_drop` after deleting item `i` of the list at `head`, over decoded tokens
(assure/checkers/identity/proposal/python_flask.py:3364-3371 at 668d7a3e): `none` for the dropped item's own key
(`ptr`, or under `ptr/`), a later index under `head` decremented by one, every other key unchanged. -/
def fix : List String → Nat → List String → Option (List String)
  | [], _, [] => some []
  | [], i, t :: rest =>
    if t = toString i then none
    else if isDigits t && decide (digitsToNat t > i) then some (toString (digitsToNat t - 1) :: rest)
    else some (t :: rest)
  | _ :: _, _, [] => some []
  | h :: hs, i, t :: rest => if h = t then (fix hs i rest).map (h :: ·) else some (t :: rest)

theorem fix_append (head k : List String) (i : Nat) : fix head i (head ++ k) = (fix [] i k).map (head ++ ·) := by
  induction head with
  | nil => cases h : fix [] i k <;> simp [h]
  | cons h hs ih => simp [fix, ih, Option.map_map, Function.comp_def]

theorem digitsToNat_repr (n : Nat) : digitsToNat n.repr = n := by
  simp [digitsToNat]

theorem isDigits_repr (n : Nat) : isDigits n.repr = true := by
  simp only [isDigits, Nat.toList_repr, Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff,
    List.all_eq_true]
  exact ⟨Nat.toDigits_ne_nil, fun c hc => Nat.isDigit_of_mem_toDigits (by decide) (by decide) hc⟩

theorem repr_inj {m n : Nat} (h : m.repr = n.repr) : m = n := by
  rw [← digitsToNat_repr m, h, digitsToNat_repr]

/-- Deleting item `i` of the list at `head` rebases every later index by one, removes the item's own key and leaves
the earlier indices and every key not under `head` unchanged (`fix`,
assure/checkers/identity/proposal/python_flask.py:3364-3371 at 668d7a3e); with `List.eraseIdx` (`del parent[i]`,
:3362) the rebased index names the value it named before the drop, so sources and confirm move with the declaration. -/
theorem delete_rebases_later_indices (head rest : List String) (i j : Nat) :
    (j > i → fix head i (head ++ [toString j] ++ rest) = some (head ++ [toString (j - 1)] ++ rest)) ∧
    (j = i → fix head i (head ++ [toString j] ++ rest) = none) ∧
    (j < i → fix head i (head ++ [toString j] ++ rest) = some (head ++ [toString j] ++ rest)) ∧
    (∀ k, ¬ head <+: k → fix head i k = some k) ∧
    (∀ (l : List Nat) (k : Nat), i ≤ k → (l.eraseIdx i)[k]? = l[k + 1]?) := by
  have hne : j ≠ i → ¬ j.repr = i.repr := fun h e => h (repr_inj e)
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_, fun k hk => ?_, fun l k hk => List.getElem?_eraseIdx_of_ge hk⟩
  · rw [List.append_assoc, fix_append]
    simp [fix, hne (by omega), isDigits_repr, digitsToNat_repr, h]
  · subst h
    rw [List.append_assoc, fix_append]
    simp [fix]
  · rw [List.append_assoc, fix_append]
    simp [fix, hne (by omega), isDigits_repr, digitsToNat_repr, Nat.not_lt.mpr (Nat.le_of_lt h)]
  · induction head generalizing k with
    | nil => exact absurd List.nil_prefix hk
    | cons h hs ih =>
      cases k with
      | nil => rfl
      | cons t r =>
        by_cases e : h = t
        · subst e
          simp only [List.cons_prefix_cons, true_and] at hk
          simp [fix, ih r hk]
        · simp [fix, e]

end Assure.G1
