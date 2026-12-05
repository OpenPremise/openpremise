import grammar.E1SchedLoad

/-! The fact-kind vocabulary handed in as a list of vocabulary files (kernel/src/eval/kinds.rs `check`): each entry a
file as its form reads it (its prefixes and its kinds' ids), the sha256 of its bytes, the digest its caller pins and
whether the caller opens its kinds to a row of a served claim. A list that loads has each file at its digest, no id
twice and no prefix twice, every kind of the pattern and under its own file's prefix, and no file under the frozen
file's eight prefixes but one at the frozen file's digest, which no entry opens to served claims; a file under a
reserved prefix is migration-only whatever its entry says. The schedule's statements, each over every `Vocabulary`, are
then over the list's.
The parse of a file in its form is not modelled: a file here is what its form gives. This is the statement the tie of
the Rust will be made against; no tie is made. -/

namespace Assure.E1Sched

/-- The frozen file's sha256 (kernel/src/eval/kinds.rs `FROZEN_SHA256`). -/
def frozenDigest : String := "d1201484adf3828c2025d8532092892d94d4ba6bf81705410541128f4ef06534"

/-- The frozen file's eight prefixes, reserved to it by name. -/
def reservedPrefixes : List String := ["f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8"]

/-- A vocabulary file as its form reads it: the sha256 of its bytes, its prefixes and its kinds' ids. -/
structure KindFile where
  digest : String
  prefixes : List String
  kinds : List String
  deriving DecidableEq, Repr

/-- An entry of the list: a file, the digest the caller pins, and whether the caller opens its kinds to a served claim. -/
structure ListEntry where
  file : KindFile
  pinned : String
  openToServed : Bool
  deriving DecidableEq, Repr

/-- A kind's prefix: its characters before the first full stop. -/
def prefixOf (k : String) : String := String.ofList (k.toList.takeWhile (· != '.'))

/-- Migration-only, decided at load: a kind under a reserved prefix, or an entry that does not open the file to served
claims. The entry's mark can add it, never remove it. -/
def migrationOnly (e : ListEntry) : Bool :=
  e.file.kinds.any (fun k => reservedPrefixes.contains (prefixOf k)) || !e.openToServed

/-- One entry's own conditions: the file is at the pinned digest; each kind meets the kind pattern and begins with one
of its file's prefixes; the prefixes are the reserved eight, the digest the frozen file's and the entry not open to
served claims (the frozen file), or one prefix that is none of them. -/
def entryOk (e : ListEntry) : Bool :=
  e.file.digest == e.pinned &&
  e.file.kinds.all (fun k => patFactKind.matches k && e.file.prefixes.contains (prefixOf k)) &&
  ((e.file.prefixes == reservedPrefixes && e.file.digest == frozenDigest && !e.openToServed) ||
    (e.file.prefixes.length == 1 &&
      e.file.prefixes.all (fun p => patPrefix.matches p && !reservedPrefixes.contains p)))

/-- The entries that stand: an entry equal to an earlier one stands once. -/
def standing (es : List ListEntry) : List ListEntry := es.eraseDups

/-- Every kind of the standing entries, in the list's order. -/
def listKinds (es : List ListEntry) : List String := (standing es).flatMap (·.file.kinds)

/-- Every prefix of the standing entries. -/
def listPrefixes (es : List ListEntry) : List String := (standing es).flatMap (·.file.prefixes)

/-- A list that loads: every standing entry is well formed, no digest stands twice (one file, one mark), and no kind
and no prefix stands in two places. The checks over the languages the files declare are later conjuncts here; they
are not made yet. -/
def listOk (es : List ListEntry) : Bool :=
  (standing es).all entryOk && distinctB ((standing es).map (·.file.digest)) && distinctB (listKinds es) &&
    distinctB (listPrefixes es)

/-- The vocabulary a list gives the schedule: its kinds, and OPERATORS.json's input names. -/
def listVocabulary (es : List ListEntry) : Vocabulary := ⟨listKinds es, opInputs⟩

/-- The check of a list, as `kinds.rs` makes it: the list's vocabulary, or a refusal. -/
def checkList (es : List ListEntry) : Except String Vocabulary :=
  if listOk es then .ok (listVocabulary es) else .error "the vocabulary list"

theorem checkList_ok (es : List ListEntry) (V : Vocabulary) (h : checkList es = .ok V) :
    V = listVocabulary es ∧ listOk es = true := by
  unfold checkList at h
  split at h
  · rename_i hok
    cases h
    exact ⟨rfl, hok⟩
  · cases h

/-- A list that loads has each file at its digest and no kind's id twice. -/
theorem checkList_digests_ids (es : List ListEntry) (V : Vocabulary) (h : checkList es = .ok V) :
    (∀ e ∈ standing es, e.file.digest = e.pinned) ∧ distinctB V.factKinds = true := by
  obtain ⟨hv, hok⟩ := checkList_ok es V h
  unfold listOk at hok
  simp only [Bool.and_eq_true, List.all_eq_true] at hok
  obtain ⟨⟨⟨hall, _⟩, hids⟩, _⟩ := hok
  refine ⟨fun e he => ?_, ?_⟩
  · have := hall e he
    unfold entryOk at this
    simp only [Bool.and_eq_true, beq_iff_eq] at this
    exact this.1.1
  · rw [hv]
    exact hids

/-- In a list that loads, every kind meets the kind pattern and begins with a prefix of its own file, and no prefix
stands in two files. -/
theorem checkList_kinds_prefixes (es : List ListEntry) (V : Vocabulary) (h : checkList es = .ok V) :
    (∀ e ∈ standing es, ∀ k ∈ e.file.kinds, patFactKind.matches k = true ∧ prefixOf k ∈ e.file.prefixes) ∧
    distinctB (listPrefixes es) = true := by
  obtain ⟨_, hok⟩ := checkList_ok es V h
  unfold listOk at hok
  simp only [Bool.and_eq_true, List.all_eq_true] at hok
  obtain ⟨⟨⟨hall, _⟩, _⟩, hpre⟩ := hok
  refine ⟨fun e he k hk => ?_, hpre⟩
  have := hall e he
  unfold entryOk at this
  simp only [Bool.and_eq_true, List.all_eq_true] at this
  have hk' := this.1.2 k hk
  simp only [List.contains_iff_mem] at hk'
  exact hk'

/-- In a list that loads, every standing entry either has the reserved eight, the frozen file's digest and is not
open to served claims, or has one prefix, and it is none of the eight. -/
theorem checkList_reserved (es : List ListEntry) (V : Vocabulary) (h : checkList es = .ok V) :
    ∀ e ∈ standing es,
      (e.file.prefixes = reservedPrefixes ∧ e.file.digest = frozenDigest ∧ e.openToServed = false) ∨
      (e.file.prefixes.length = 1 ∧ ∀ p ∈ e.file.prefixes, p ∉ reservedPrefixes) := by
  obtain ⟨_, hok⟩ := checkList_ok es V h
  unfold listOk at hok
  simp only [Bool.and_eq_true, List.all_eq_true] at hok
  obtain ⟨⟨⟨hall, _⟩, _⟩, _⟩ := hok
  intro e he
  have := hall e he
  unfold entryOk at this
  simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, List.all_eq_true, Bool.not_eq_true'] at this
  rcases this.2 with ⟨⟨hp, hd⟩, hs⟩ | ⟨hlen, hps⟩
  · exact Or.inl ⟨hp, hd, hs⟩
  · refine Or.inr ⟨by simpa using hlen, fun p hp => ?_⟩
    have := hps p hp
    simp at this
    exact this.2

/-- In a list that loads, an entry with a reserved prefix is the frozen file at its digest, is not open to served
claims, and is migration-only. -/
theorem checkList_reserved_migration_only (es : List ListEntry) (V : Vocabulary) (h : checkList es = .ok V) :
    ∀ e ∈ standing es, (∃ p ∈ e.file.prefixes, p ∈ reservedPrefixes) →
      e.file.digest = frozenDigest ∧ e.openToServed = false ∧ migrationOnly e = true := by
  intro e he ⟨p, hp, hr⟩
  rcases checkList_reserved es V h e he with ⟨_, hd, hs⟩ | ⟨_, hps⟩
  · exact ⟨hd, hs, by simp [migrationOnly, hs]⟩
  · exact absurd hr (hps p hp)

/-- The schedule's statements are over any list that loads: for one, `load_ok_iff` at the list's vocabulary. -/
theorem checkList_load_ok_iff (es : List ListEntry) (V : Vocabulary) (_h : checkList es = .ok V) (rs : List RawRow)
    (out : List Row) : load V rs = .ok out ↔ ∃ rows, readRows V rs = .ok rows ∧ scheduleRows rows = .ok out :=
  load_ok_iff V rs out

/-- Every id of the frozen file, as `Vocabulary.pinned` transcribes it, meets the widened pattern, under one of the
reserved eight prefixes. -/
theorem pinned_kinds_match :
    Vocabulary.pinned.factKinds.all (fun k => patFactKind.matches k && reservedPrefixes.contains (prefixOf k)) = true := by
  decide +kernel

/-- `Vocabulary.pinned` holds 35 ids. -/
theorem pinned_kinds_length : Vocabulary.pinned.factKinds.length = 35 := by decide +kernel

end Assure.E1Sched
