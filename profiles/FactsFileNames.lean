import profiles.FactsFile
import grammar.OpsJsonNames
import grammar.K1JsonRound

/-! A facts file names one document: two readable documents (profiles/FactsFile.lean, `WrittenReadable`) that write
the same facts file (`factsFileBytes`) are the same document.

THE ROUTE. The rendering of such a document is a value the JSON reader returns (`readable_docJson`: every object's
keys distinct, every integer a text the reader returns for a number, containers four deep), so the reader reads the
ordered print of the rendering back as the rendering (`parse_ordered_docJson`, by grammar/K1JsonRound.lean's
`parse_ordered`). Two facts files with the same bytes have the same ordered print, so the same rendering, so they
write the same document (grammar/OpsJsonNames.lean, `docJson_injective`).

The statements are `intText_intDigits`, `readable_docJson`, `parse_ordered_docJson` and `factsFile_names_one`. Every
other theorem of this file is a step toward them.

NOT ESTABLISHED HERE: that the kernel's writer prints as grammar/K1Json.lean's `ordered` does, and that the driver
writes a fact as grammar/OpsJson.lean renders it (profiles/FactsFile.lean says the same of itself). -/

namespace Assure.RuleSet

open Assure.Ops Assure.OpsJson

/-! ## Characters and their code points -/

/-- The order on characters is the order on their code points. -/
theorem charLe_iff_toNat (a b : Char) : a ≤ b ↔ a.toNat ≤ b.toNat := by
  first
    | exact Iff.rfl
    | exact Char.le_def.trans UInt32.le_iff_toNat_le
    | (simp [Char.le_def, UInt32.le_iff_toNat_le, Char.toNat]; done)

/-- The code point of the character `1` is 49. -/
theorem oneChar_toNat : '1'.toNat = 49 := by
  first
    | rfl
    | decide
    | (simp; done)

/-- The code point of the character `9` is 57. -/
theorem nineChar_toNat : '9'.toNat = 57 := by
  first
    | rfl
    | decide
    | (simp; done)

/-- The digit character of a number from one to nine is a character from `1` to `9`. -/
theorem digitChar_one_nine {m : Nat} (h1 : 0 < m) (h10 : m < 10) : '1' ≤ m.digitChar ∧ m.digitChar ≤ '9' := by
  have e : m.digitChar.toNat = 48 + m := Nat.toNat_digitChar_of_lt_ten h10
  have a : '1'.toNat ≤ m.digitChar.toNat := by
    rw [oneChar_toNat, e]
    omega
  have b : m.digitChar.toNat ≤ '9'.toNat := by
    rw [nineChar_toNat, e]
    omega
  exact ⟨(charLe_iff_toNat '1' m.digitChar).mpr a, (charLe_iff_toNat m.digitChar '9').mpr b⟩

/-- A character the toolchain counts a digit is a digit of the JSON reader. -/
theorem jsonDigit_of_isDigit {c : Char} (h : c.isDigit = true) : K1Json.isDigit c = true := by
  have hr : '0'.toNat ≤ c.toNat ∧ c.toNat ≤ '9'.toNat := Char.isDigit_iff_toNat.mp h
  have h1 : '0' ≤ c := (charLe_iff_toNat '0' c).mpr hr.1
  have h2 : c ≤ '9' := (charLe_iff_toNat c '9').mpr hr.2
  first
    | (simp only [K1Json.isDigit, decide_eq_true_eq]; exact ⟨h1, h2⟩)
    | exact decide_eq_true ⟨h1, h2⟩

/-! ## The decimal digits of a natural number -/

/-- The decimal digits of a number below ten are its one digit character. -/
theorem toDigits_below_ten {n : Nat} (h : n < 10) : Nat.toDigits 10 n = [n.digitChar] := by
  first
    | exact Nat.toDigits_of_lt_base h
    | (rw [Nat.toDigits_eq_ite (by decide)]; simp [h]; done)

/-- The decimal digits of a number of ten or more are the digits of its tenth part and then its last digit. -/
theorem toDigits_from_ten {n : Nat} (h : ¬ n < 10) :
    Nat.toDigits 10 n = Nat.toDigits 10 (n / 10) ++ [(n % 10).digitChar] := by
  first
    | exact Nat.toDigits_of_base_le (by decide) (by omega)
    | (rw [Nat.toDigits_eq_ite (by decide)]; simp [h]; done)

/-- The decimal digits of a positive number begin with a character from `1` to `9`. -/
theorem toDigits_head_one_nine (n : Nat) :
    0 < n → ∃ c ds, Nat.toDigits 10 n = c :: ds ∧ '1' ≤ c ∧ c ≤ '9' := by
  induction n using Nat.strongRecOn with
  | _ n ih =>
    intro hn
    by_cases h : n < 10
    · exact ⟨n.digitChar, [], toDigits_below_ten h, digitChar_one_nine hn h⟩
    · have hlt : n / 10 < n := by omega
      have hpos : 0 < n / 10 := by omega
      obtain ⟨c, ds, hcs, hc⟩ := ih (n / 10) hlt hpos
      have e : Nat.toDigits 10 n = c :: (ds ++ [(n % 10).digitChar]) :=
        (toDigits_from_ten h).trans (congrArg (fun l : List Char => l ++ [(n % 10).digitChar]) hcs)
      exact ⟨c, ds ++ [(n % 10).digitChar], e, hc⟩

/-- Every decimal digit of a natural number is a digit of the JSON reader. -/
theorem jsonDigit_of_mem_toDigits {n : Nat} {x : Char} (hx : x ∈ Nat.toDigits 10 n) :
    K1Json.isDigit x = true := by
  have h0 : (0 : Nat) < 10 := by decide
  have h1 : (10 : Nat) ≤ 10 := Nat.le_refl 10
  exact jsonDigit_of_isDigit (Nat.isDigit_of_mem_toDigits h0 h1 hx)

/-- The decimal digits of a positive number are a character from `1` to `9` and then digits of the JSON reader. -/
theorem toDigits_pos_shape {m : Nat} (hm : 0 < m) :
    ∃ c ds, Nat.toDigits 10 m = c :: ds ∧ '1' ≤ c ∧ c ≤ '9' ∧ ∀ x ∈ ds, K1Json.isDigit x = true := by
  obtain ⟨c, ds, hcs, hc1, hc9⟩ := toDigits_head_one_nine m hm
  refine ⟨c, ds, hcs, hc1, hc9, ?_⟩
  intro x hx
  have hmem : x ∈ Nat.toDigits 10 m := by
    rw [hcs]
    first
      | exact List.Mem.tail c hx
      | (simp [hx]; done)
  exact jsonDigit_of_mem_toDigits hmem

/-! ## The canonical decimal digits of an integer -/

/-- The digits of an integer below zero are a minus sign and then the digits of its magnitude. -/
theorem intDigits_below_zero {n : Int} (h : n < 0) : intDigits n = '-' :: Nat.toDigits 10 n.natAbs := by
  first
    | (simp [intDigits, h]; done)
    | (unfold intDigits; split <;> first | rfl | contradiction)

/-- The digits of an integer not below zero are the digits of its magnitude. -/
theorem intDigits_from_zero {n : Int} (h : ¬ n < 0) : intDigits n = Nat.toDigits 10 n.natAbs := by
  first
    | (simp [intDigits, h]; done)
    | (unfold intDigits; split <;> first | rfl | contradiction)

/-- The canonical decimal digits of zero are the one character `0`. -/
theorem intDigits_zero_text : intDigits 0 = ['0'] := by
  have h0 : ¬ ((0 : Int) < 0) := by omega
  have z : Nat.toDigits 10 (0 : Int).natAbs = ['0'] := by
    first
      | exact Nat.toDigits_zero 10
      | rfl
      | decide
  exact (intDigits_from_zero h0).trans z

/-- A minus sign and then a text is the reader's form of a number below zero. -/
theorem signText_true (c : Char) (ds : List Char) :
    (if true then ['-'] else []) ++ c :: ds = '-' :: c :: ds := by
  first
    | rfl
    | (simp; done)

/-- A text with no sign before it is the reader's form of a number not below zero. -/
theorem signText_false (c : Char) (ds : List Char) :
    (if false then ['-'] else []) ++ c :: ds = c :: ds := by
  first
    | rfl
    | (simp; done)

/-- The canonical decimal digits of an integer within the reader's bound are the text `0`, or an optional minus
sign, a character from `1` to `9` and then digits, within the bound. -/
theorem intDigits_shape {n : Int} (h : (Nat.toDigits 10 n.natAbs).length ≤ K1Json.maxIntDigits) :
    intDigits n = ['0'] ∨
    ∃ neg : Bool, ∃ c ds, intDigits n = (if neg then ['-'] else []) ++ c :: ds ∧ '1' ≤ c ∧ c ≤ '9' ∧
      (∀ x ∈ ds, K1Json.isDigit x = true) ∧ ds.length + 1 ≤ K1Json.maxIntDigits := by
  by_cases hz : n = 0
  · exact Or.inl ((congrArg intDigits hz).trans intDigits_zero_text)
  · have hpos : 0 < n.natAbs := by omega
    obtain ⟨c, ds, hcs, hc1, hc9, hds⟩ := toDigits_pos_shape hpos
    have hl : (Nat.toDigits 10 n.natAbs).length = ds.length + 1 := congrArg List.length hcs
    have hlen : ds.length + 1 ≤ K1Json.maxIntDigits := Nat.le_trans (Nat.le_of_eq hl.symm) h
    by_cases hneg : n < 0
    · have e : intDigits n = (if true then ['-'] else []) ++ c :: ds :=
        ((intDigits_below_zero hneg).trans (congrArg (List.cons '-') hcs)).trans (signText_true c ds).symm
      exact Or.inr ⟨true, c, ds, e, hc1, hc9, hds, hlen⟩
    · have e : intDigits n = (if false then ['-'] else []) ++ c :: ds :=
        ((intDigits_from_zero hneg).trans hcs).trans (signText_false c ds).symm
      exact Or.inr ⟨false, c, ds, e, hc1, hc9, hds, hlen⟩

/-- The canonical decimal of an integer of at most 4,300 digits is a text the JSON reader returns for a number. -/
theorem intText_intDigits {n : Int} (h : (Nat.toDigits 10 n.natAbs).length ≤ K1Json.maxIntDigits) :
    K1Json.IntText (String.ofList (intDigits n)) := by
  have e : (String.ofList (intDigits n)).toList = intDigits n := String.toList_ofList
  unfold K1Json.IntText
  rcases intDigits_shape h with h0 | ⟨neg, c, ds, hl, hc1, hc9, hds, hlen⟩
  · exact Or.inl (e.trans h0)
  · exact Or.inr ⟨neg, c, ds, e.trans hl, hc1, hc9, hds, hlen⟩

/-! ## The members of a rendering, each a value the JSON reader returns -/

/-- A text a fact may lack is rendered as a value the JSON reader returns, at every depth. -/
theorem readable_optText (k : Nat) (o : Option String) : K1Json.Readable k (optText o) := by
  cases o with
  | none => exact K1Json.Readable.null k
  | some s => exact K1Json.Readable.str k s

/-- One value of a fact within the reader's bound is rendered as a value the JSON reader returns, at every depth. -/
theorem readable_valueJson (k : Nat) (x : Ops.Value) (hx : valueReadable x = true) :
    K1Json.Readable k (valueJson x) := by
  cases x with
  | str s => exact K1Json.Readable.str k s
  | int n =>
    have hb : (Nat.toDigits 10 n.natAbs).length ≤ K1Json.maxIntDigits := by
      first
        | exact of_decide_eq_true hx
        | (simpa [valueReadable] using hx)
    exact K1Json.Readable.int k (String.ofList (intDigits n)) (intText_intDigits hb)
  | bool b => exact K1Json.Readable.bool k b
  | null => exact K1Json.Readable.null k

/-- The member names of a fact's rendered values are the names of its values. -/
theorem valuesJson_keys (vs : List (String × Ops.Value)) :
    (valuesJson vs).map Prod.fst = vs.map Prod.fst := by
  induction vs with
  | nil => rfl
  | cons p ps ih => exact congrArg (List.cons p.1) ih

/-- Every member of a fact's rendered values, each value within the reader's bound, is a value the JSON reader
returns, at every depth. -/
theorem readable_valuesJson (k : Nat) (vs : List (String × Ops.Value))
    (h : ∀ p ∈ vs, valueReadable p.2 = true) : ∀ q ∈ valuesJson vs, K1Json.Readable k q.2 := by
  intro q hq
  have hq' : q ∈ List.map (fun p : String × Ops.Value => (p.1, valueJson p.2)) vs := hq
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hq'
  exact readable_valueJson k p.2 (h p hp)

/-- The empty list of members holds only values the JSON reader returns, at every depth. -/
theorem readableMembers_nil (k : Nat) :
    ∀ p ∈ ([] : List (String × K1Json.Value)), K1Json.Readable k p.2 := by
  intro p hp
  cases hp

/-- A list of members one member longer holds only values the JSON reader returns where the member's value is one
and the shorter list holds only such values. -/
theorem readableMembers_cons {k : Nat} (key : String) {v : K1Json.Value} {m : List (String × K1Json.Value)}
    (hv : K1Json.Readable k v) (hm : ∀ p ∈ m, K1Json.Readable k p.2) :
    ∀ p ∈ (key, v) :: m, K1Json.Readable k p.2 := by
  intro p hp
  rcases List.mem_cons.mp hp with hpe | hpm
  · rw [hpe]
    exact hv
  · exact hm p hpm

/-- The one member name of an evidence entry's rendering is distinct. -/
theorem idKey_nodup : ["id"].Nodup := by
  first
    | (simp; done)
    | decide

/-- The eight member names of a fact's rendering are distinct. -/
theorem factKeys_nodup :
    ["certificate", "evidence", "id", "kind", "producer", "reason", "status", "values"].Nodup := by
  first
    | (simp; done)
    | decide

/-- One entry of a fact's evidence is rendered as a value the JSON reader returns, one container deep. -/
theorem readable_evidenceJson (k : Nat) (e : NodeRef) : K1Json.Readable (k + 1) (evidenceJson e) := by
  have hm : ∀ p ∈ [("id", K1Json.Value.str e.id)], K1Json.Readable k p.2 :=
    readableMembers_cons "id" (K1Json.Readable.str k e.id) (readableMembers_nil k)
  exact K1Json.Readable.obj k [("id", K1Json.Value.str e.id)] hm idKey_nodup

/-- A fact whose values' names are distinct and whose values are within the reader's bound is rendered as a value
the JSON reader returns, three containers deep. -/
theorem readable_factJson (k : Nat) (f : Fact) (hn : (f.values.map Prod.fst).Nodup)
    (hv : ∀ p ∈ f.values, valueReadable p.2 = true) :
    K1Json.Readable (k + 1 + 1 + 1) (factJson f) := by
  have hevs : ∀ x ∈ List.map evidenceJson f.evidence, K1Json.Readable (k + 1) x := by
    intro x hx
    obtain ⟨e, _, rfl⟩ := List.mem_map.mp hx
    exact readable_evidenceJson k e
  have hev : K1Json.Readable (k + 1 + 1) (K1Json.Value.arr (List.map evidenceJson f.evidence)) :=
    K1Json.Readable.arr (k + 1) (List.map evidenceJson f.evidence) hevs
  have hkeys : (List.map Prod.fst (valuesJson f.values)).Nodup := by
    rw [valuesJson_keys]
    exact hn
  have hvals : K1Json.Readable (k + 1 + 1) (K1Json.Value.obj (valuesJson f.values)) :=
    K1Json.Readable.obj (k + 1) (valuesJson f.values) (readable_valuesJson (k + 1) f.values hv) hkeys
  have hmem :
      ∀ p ∈ [("certificate", optText f.certificate),
             ("evidence", K1Json.Value.arr (List.map evidenceJson f.evidence)),
             ("id", K1Json.Value.str f.id),
             ("kind", K1Json.Value.str f.kind),
             ("producer", K1Json.Value.str f.producer),
             ("reason", optText (Option.map reasonText f.reason)),
             ("status", K1Json.Value.str (statusText f.status)),
             ("values", K1Json.Value.obj (valuesJson f.values))],
        K1Json.Readable (k + 1 + 1) p.2 :=
    readableMembers_cons "certificate" (readable_optText (k + 1 + 1) f.certificate)
      (readableMembers_cons "evidence" hev
        (readableMembers_cons "id" (K1Json.Readable.str (k + 1 + 1) f.id)
          (readableMembers_cons "kind" (K1Json.Readable.str (k + 1 + 1) f.kind)
            (readableMembers_cons "producer" (K1Json.Readable.str (k + 1 + 1) f.producer)
              (readableMembers_cons "reason" (readable_optText (k + 1 + 1) (Option.map reasonText f.reason))
                (readableMembers_cons "status" (K1Json.Readable.str (k + 1 + 1) (statusText f.status))
                  (readableMembers_cons "values" hvals (readableMembers_nil (k + 1 + 1)))))))))
  exact K1Json.Readable.obj (k + 1 + 1) _ hmem factKeys_nodup

/-- The rendering of a readable document is a value the JSON reader returns, four containers deep, at every depth
from four. -/
theorem readable_docJson_at (k : Nat) {d : List Fact} (h : WrittenReadable d) :
    K1Json.Readable (k + 1 + 1 + 1 + 1) (docJson d) := by
  have h' : ∀ f ∈ d, (f.values.map Prod.fst).Nodup ∧ ∀ p ∈ f.values, valueReadable p.2 = true := h
  have hall : ∀ x ∈ List.map factJson d, K1Json.Readable (k + 1 + 1 + 1) x := by
    intro x hx
    obtain ⟨f, hf, rfl⟩ := List.mem_map.mp hx
    exact readable_factJson k f (h' f hf).1 (h' f hf).2
  exact K1Json.Readable.arr (k + 1 + 1 + 1) (List.map factJson d) hall

/-- The rendering of a readable document is a value the JSON reader returns. -/
theorem readable_docJson {d : List Fact} (h : WrittenReadable d) :
    K1Json.Readable K1Json.maxDepth (docJson d) := by
  have e : K1Json.maxDepth = 65532 + 1 + 1 + 1 + 1 := by
    first
      | rfl
      | decide
  rw [e]
  exact readable_docJson_at 65532 h

/-- THE JSON READER READS THE ORDERED PRINT OF SUCH A DOCUMENT's RENDERING BACK AS THAT RENDERING. -/
theorem parse_ordered_docJson {d : List Fact} (h : WrittenReadable d) :
    K1Json.parse (K1Json.ordered (docJson d)) = .ok (docJson d) :=
  K1Json.parse_ordered (docJson d) (readable_docJson h)

/-! ## One byte put at the end -/

/-- A list with an entry put at its end is not the empty list. -/
theorem listConcat_ne_nil {α : Type} (x : α) (l : List α) : l.concat x ≠ [] := by
  intro h
  cases l with
  | nil =>
    have h' : [x] = ([] : List α) := h
    cases h'
  | cons y ys =>
    have h' : y :: ys.concat x = ([] : List α) := h
    cases h'

/-- Two lists with one entry put at the end of each, the same entry and the same result, are one list. -/
theorem listConcat_cancel {α : Type} (x : α) : ∀ (a b : List α), a.concat x = b.concat x → a = b := by
  intro a
  induction a with
  | nil =>
    intro b h
    cases b with
    | nil => rfl
    | cons y ys =>
      have h1 : [x] = y :: ys.concat x := h
      exact absurd (List.cons.inj h1).2.symm (listConcat_ne_nil x ys)
  | cons c cs ih =>
    intro b h
    cases b with
    | nil =>
      have h1 : c :: cs.concat x = [x] := h
      exact absurd (List.cons.inj h1).2 (listConcat_ne_nil x cs)
    | cons y ys =>
      have h1 : c :: cs.concat x = y :: ys.concat x := h
      have hc := List.cons.inj h1
      have e1 : c = y := hc.1
      have e2 : cs = ys := ih ys hc.2
      subst e1
      subst e2
      rfl

/-- Two arrays with one entry pushed onto each, the same entry and the same result, are one array. -/
theorem arrayPush_cancel {α : Type} (x : α) (a b : Array α) (h : a.push x = b.push x) : a = b := by
  cases a with
  | mk la =>
    cases b with
    | mk lb =>
      have e : la = lb := by
        first
          | exact listConcat_cancel x la lb (congrArg Array.toList h)
          | (have h2 := congrArg Array.toList h; simp at h2; exact h2)
      exact congrArg Array.mk e

/-- Two byte arrays with one byte pushed onto each, the same byte and the same result, are one byte array. -/
theorem byteArrayPush_cancel (x : UInt8) (a b : ByteArray) (h : a.push x = b.push x) : a = b := by
  cases a with
  | mk da =>
    cases b with
    | mk db =>
      have h1 : da.push x = db.push x := congrArg ByteArray.data h
      exact congrArg ByteArray.mk (arrayPush_cancel x da db h1)

/-! ## The facts file -/

/-- A FACTS FILE NAMES ONE DOCUMENT: two readable documents with the same facts file are the same document. -/
theorem factsFile_names_one {d e : List Fact} (hd : WrittenReadable d) (he : WrittenReadable e)
    (h : factsFileBytes d = factsFileBytes e) : d = e := by
  have h1 : (K1Json.ordered (docJson d)).push 10 = (K1Json.ordered (docJson e)).push 10 := h
  have h2 : K1Json.ordered (docJson d) = K1Json.ordered (docJson e) := byteArrayPush_cancel 10 _ _ h1
  have pd : K1Json.parse (K1Json.ordered (docJson d)) = .ok (docJson d) := parse_ordered_docJson hd
  have pe : K1Json.parse (K1Json.ordered (docJson e)) = .ok (docJson e) := parse_ordered_docJson he
  have h3 := pd.symm.trans ((congrArg K1Json.parse h2).trans pe)
  exact docJson_injective (Except.ok.inj h3)

end Assure.RuleSet
