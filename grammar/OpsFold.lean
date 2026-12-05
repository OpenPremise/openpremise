import grammar.OpsEach

/-! The reference model's table for a fold, made from a profile's order of words, with its statements: added beside
the decision for each group of a key (grammar/OpsEach.lean) and changing nothing in it. A fold is a row of that form
whose members are answers, each carrying a word; its table is not written by hand but made by one function,
`orderTable`, from the order of words a profile declares. Here: the three readings a word can have, the words file
as a value (each word with its reading and its work, and the order), `orderTable` and `combine`, and the statements
of what the table does. `orderTable`'s rows are the rows of the one table a fold carries (grammar/OpsFoldPart.lean,
`partTable`, its rows and one last row for the no-case word); a statement here under `orderTable` alone is a statement
of those rows, and `fold_all_noCase` says what they give without the last row. What the load reads of a words file,
and its refusals of an order or of a fold whose table is not `partTable`'s, are not here. The statement that a group beside a bound fact reads the same when the capped
row's answers stand beside or in place of that fact is not proved here: it is written as a proposition,
`KnownBesideBound`, and taken as a hypothesis where it is used. -/

namespace Assure.Ops

open Assure.Vocab

namespace Fold

/-! ## The words file's fields, and the order -/

/-- The three readings a word can have. -/
inductive Reading where
  | holds | disproven | notEstablished
  deriving DecidableEq, Repr

/-- Every reading, once. -/
def Reading.all : List Reading := [.holds, .disproven, .notEstablished]

/-- **`verdict_card`**: there are exactly three readings. -/
theorem verdict_card : Reading.all.length = 3 ∧ (∀ r : Reading, r ∈ Reading.all) ∧ Reading.all.Nodup := by
  refine ⟨rfl, ?_, by decide⟩
  intro r; cases r <;> simp [Reading.all]

/-- One word of the words file with its fields: its reading under the three words (none for the no-case word,
which has no reading at all), and, for a not-established word, the work it names. -/
structure WordEntry where
  word : String
  reading : Option Reading
  work : Option String
  deriving DecidableEq, Repr

/-- The words file as a value: the no-case word's spelling, each word with its fields, and the profile's order of
words, as data. -/
structure WordsFile where
  noCase : String
  words : List WordEntry
  order : List String
  deriving DecidableEq, Repr

/-- A word's reading, by the file's entry for it. -/
def WordsFile.readingOf (wf : WordsFile) (w : String) : Option Reading :=
  (wf.words.find? (fun e => e.word == w)).bind (·.reading)

/-! ## `orderTable` -/

/-- The one predicate of a word's row: `word` equals the word. -/
def wordTest (w : String) : Predicate := ⟨.literal, ⟨"word"⟩, w, [], none⟩

/-- A word's row: at its rank, the one test of `word`, a selection whose `reason_ref` is the word. -/
def wordRow (rank : Nat) (w : String) : PrecedenceRow := ⟨rank, [wordTest w], .selection, some w⟩

/-- The rows of a list of words from a rank on, one a word, in the list's order. -/
def rowsFrom : Nat → List String → List PrecedenceRow
  | _, [] => []
  | i, w :: ws => wordRow i w :: rowsFrom (i + 1) ws

/-- The words of an order that have a row: every word but the no-case word, in the order's order. -/
def tableWords (noCase : String) (order : List String) : List String :=
  order.filter (fun w => w != noCase)

/-- **`orderTable`**: the one function that makes a fold's table from an order: one row for each word of the order but
the no-case word, in the order's rank, each testing `word` and nothing else. -/
def orderTable (noCase : String) (order : List String) : PrecedenceTable :=
  ⟨rowsFrom 0 (tableWords noCase order)⟩

/-! ## Each row tests `word` alone -/

theorem mem_rowsFrom : ∀ (i : Nat) (ws : List String) (r : PrecedenceRow), r ∈ rowsFrom i ws →
    ∃ j w, w ∈ ws ∧ r = wordRow j w
  | _, [], r, h => by simp [rowsFrom] at h
  | i, w :: ws, r, h => by
    simp only [rowsFrom, List.mem_cons] at h
    rcases h with h | h
    · exact ⟨i, w, by simp, h⟩
    · obtain ⟨j, w', hw', hr⟩ := mem_rowsFrom (i + 1) ws r h
      exact ⟨j, w', by simp [hw'], hr⟩

/-- The second read of `word` is the rendering of the value a fact carries under that name: `word` is no fixed name. -/
theorem getV_word (f : Fact) : f.getV "word" = (f.value? "word").bind Value.render := by
  simp [Fact.getV, fixedNames]

/-- A word's row reads, on a fact, only that fact's `word`: yes where it is the word, no where it is another word,
unknown where it is null or not carried. -/
theorem allHold_wordRow (i : Nat) (w : String) (f : Fact) :
    allHold (wordRow i w).«when» f =
      match f.getV "word" with
      | some v => if v = w then .yes else .no
      | none => .unknown := by
  have hh : (wordTest w).holds f =
      (match f.getV "word" with
       | some v => if v = w then .yes else .no
       | none => .unknown) := rfl
  simp only [wordRow, allHold, List.any_cons, List.any_nil, List.all_cons, List.all_nil, Bool.or_false,
    Bool.and_true, hh]
  cases h : f.getV "word" with
  | none => simp
  | some v => by_cases hv : v = w <;> simp [hv]

/-- **`orderTable_rows_test_word_alone`**: each row of `orderTable` tests `word` and nothing else: its conditions are
the one literal test of `word` against a word of the order that is not the no-case word, its outcome is a selection
and its `reason_ref` is that word; and so two facts that carry one value under `word` read alike on every row. -/
theorem orderTable_rows_test_word_alone (noCase : String) (order : List String) :
    ∀ r ∈ (orderTable noCase order).rows,
      (∃ w, w ∈ order ∧ w ≠ noCase ∧ r.«when» = [wordTest w] ∧ r.outcome = .selection ∧ r.reason_ref = some w) ∧
      (∀ p ∈ r.«when», p.field.name = "word") ∧
      (∀ f f' : Fact, f.value? "word" = f'.value? "word" → allHold r.«when» f = allHold r.«when» f') := by
  intro r hr
  obtain ⟨j, w, hw, rfl⟩ := mem_rowsFrom 0 _ r hr
  simp only [tableWords, List.mem_filter, bne_iff_ne, ne_eq] at hw
  refine ⟨⟨w, hw.1, hw.2, rfl, rfl, rfl⟩, ?_, ?_⟩
  · intro p hp; simp [wordRow, wordTest] at hp; subst hp; rfl
  · intro f f' h
    rw [allHold_wordRow, allHold_wordRow, getV_word, getV_word, h]

/-- **`orderTable_admits`**: the table `orderTable` makes is one the form admits (`EachTableAdmits`). -/
theorem orderTable_admits (noCase : String) (order : List String) : EachTableAdmits (orderTable noCase order) := by
  intro r hr
  obtain ⟨⟨w, _, _, hwhen, hout, hreason⟩, hname, _⟩ := orderTable_rows_test_word_alone noCase order r hr
  refine ⟨hout, by simp [hreason], ?_⟩
  intro p hp
  rw [hwhen] at hp
  simp at hp; subst hp
  exact ⟨by simp [wordTest, reservedNames], by simp [wordTest]⟩

/-! ## `orderTable_names_every_word` -/

theorem rowsFrom_reasons : ∀ (i : Nat) (ws : List String),
    (rowsFrom i ws).map (·.reason_ref) = ws.map some
  | _, [] => rfl
  | i, w :: ws => by simp [rowsFrom, wordRow, rowsFrom_reasons (i + 1) ws]

theorem rowsFrom_ranks : ∀ (i : Nat) (ws : List String),
    (rowsFrom i ws).map (·.rank) = (List.range ws.length).map (· + i)
  | _, [] => rfl
  | i, w :: ws => by
    simp only [rowsFrom, List.map_cons, wordRow, List.length_cons, List.range_succ_eq_map, List.map_map]
    rw [rowsFrom_ranks (i + 1) ws]
    simp [Function.comp_def, Nat.add_comm, Nat.add_left_comm]

theorem count_some_map : ∀ (l : List String) (w : String), (l.map some).count (some w) = l.count w
  | [], _ => rfl
  | x :: xs, w => by
    simp only [List.map_cons, List.count_cons, count_some_map xs w]
    by_cases h : x = w <;> simp [h]

/-- **`orderTable_names_every_word`**: the table's words, row by row, are the order's words but the no-case word, in
the order's order, the row of rank `j` being the `j`-th of them; the no-case word has no row; and in an order with
no word twice, every word of the order but the no-case word has exactly one row. -/
theorem orderTable_names_every_word (noCase : String) (order : List String) :
    (orderTable noCase order).rows.map (·.reason_ref) = (tableWords noCase order).map some ∧
    (orderTable noCase order).rows.map (·.rank) = List.range (tableWords noCase order).length ∧
    (∀ r ∈ (orderTable noCase order).rows, r.reason_ref ≠ some noCase) ∧
    (order.Nodup → ∀ w ∈ order, w ≠ noCase →
      ((orderTable noCase order).rows.map (·.reason_ref)).count (some w) = 1) := by
  refine ⟨rowsFrom_reasons 0 _, by simpa [orderTable] using rowsFrom_ranks 0 (tableWords noCase order), ?_, ?_⟩
  · intro r hr
    obtain ⟨⟨w, _, hne, _, _, hreason⟩, _, _⟩ := orderTable_rows_test_word_alone noCase order r hr
    rw [hreason]; simpa using hne
  · intro hnd w hw hne
    show ((rowsFrom 0 (tableWords noCase order)).map (·.reason_ref)).count (some w) = 1
    rw [rowsFrom_reasons]
    have hnd' : (tableWords noCase order).Nodup := hnd.filter _
    have hmem : w ∈ tableWords noCase order := by simp [tableWords, hw, hne]
    rw [count_some_map]
    exact List.nodup_iff_count_of_mem.mp hnd' w hmem

/-! ## How the rows of `orderTable` fire -/

/-- Where every member carries a word, the first row of a list of word rows that does not read no is the row of the
first word some member carries, and it fires yes; where no member carries any word of the list, no row fires. -/
theorem firingRow_words (ms : List Fact) (hall : ∀ m ∈ ms, ∃ v, m.getV "word" = some v) :
    ∀ (i : Nat) (ws : List String),
      (∀ w, ws.find? (fun w => (ms.filterMap (·.getV "word")).contains w) = some w →
        ∃ j, firingRow ms (rowsFrom i ws) = some (wordRow j w)) ∧
      (ws.find? (fun w => (ms.filterMap (·.getV "word")).contains w) = none → firingRow ms (rowsFrom i ws) = none)
  | _, [] => by simp [rowsFrom, firingRow]
  | i, w :: ws => by
    have ih := firingRow_words ms hall (i + 1) ws
    by_cases hc : (ms.filterMap (·.getV "word")).contains w = true
    · have hex : ∃ m ∈ ms, m.getV "word" = some w := by
        simpa [List.contains_iff_mem, List.mem_filterMap] using hc
      obtain ⟨m, hm, hmw⟩ := hex
      have hy : (wordRow i w).fires ms = .yes :=
        fires_yes_of_mem hm (by rw [allHold_wordRow, hmw]; simp)
      refine ⟨?_, ?_⟩
      · intro w' hf
        simp only [List.find?_cons, hc] at hf
        cases hf
        exact ⟨i, by simp [rowsFrom, firingRow, hy]⟩
      · intro hf
        rw [List.find?_cons, hc] at hf
        cases hf
    · have hno : (wordRow i w).fires ms = .no := by
        have hnot : ∀ m ∈ ms, m.getV "word" ≠ some w := by
          intro m hm h
          apply hc
          simpa [List.contains_iff_mem, List.mem_filterMap] using ⟨m, hm, h⟩
        unfold PrecedenceRow.fires
        have h1 : ∀ m ∈ ms, allHold (wordRow i w).«when» m = .no := by
          intro m hm
          obtain ⟨v, hv⟩ := hall m hm
          rw [allHold_wordRow, hv]
          have : v ≠ w := fun h => hnot m hm (by rw [hv, h])
          simp [this]
        have ha : (ms.any (fun f => allHold (wordRow i w).«when» f == .yes)) = false := by
          rw [List.any_eq_false]; intro m hm; simp [h1 m hm]
        have hb : (ms.any (fun f => allHold (wordRow i w).«when» f != .no)) = false := by
          rw [List.any_eq_false]; intro m hm; simp [h1 m hm]
        simp [ha, hb]
      have hstep : firingRow ms (rowsFrom i (w :: ws)) = firingRow ms (rowsFrom (i + 1) ws) := by
        simp [rowsFrom, firingRow, hno]
      have hfind : (w :: ws).find? (fun w => (ms.filterMap (·.getV "word")).contains w) =
          ws.find? (fun w => (ms.filterMap (·.getV "word")).contains w) := by
        rw [List.find?_cons]
        simp only [Bool.not_eq_true] at hc
        rw [hc]
      rw [hstep, hfind]
      exact ih

/-- Where some member reads unknown on every word row (its `word` null or not carried), the table's first row is the
row that fires first, whatever the other members carry. -/
theorem firingRow_first_of_gap (ms : List Fact) (b : Fact) (hb : b ∈ ms) (hbw : b.getV "word" = none) :
    ∀ (i : Nat) (w : String) (ws : List String), firingRow ms (rowsFrom i (w :: ws)) = some (wordRow i w) := by
  intro i w ws
  have hne : (wordRow i w).fires ms ≠ .no := by
    intro h
    have := fires_no h b hb
    rw [allHold_wordRow, hbw] at this
    cases this
  show (match (wordRow i w).fires ms with
    | .no => firingRow ms (rowsFrom (i + 1) ws)
    | _ => some (wordRow i w)) = some (wordRow i w)
  cases h : (wordRow i w).fires ms with
  | no => exact absurd h hne
  | yes => rfl
  | unknown => rfl

/-! ## `fold_reads_as_combine` -/

/-- **`combine`**: the first word of the order, the no-case word set aside, that some member carries; none where the
members carry no such word (no member, or every member at the no-case word). -/
def combine (noCase : String) (order : List String) (words : List String) : Option String :=
  (tableWords noCase order).find? (fun w => words.contains w)

/-- **`fold_reads_as_combine`**, of the table `orderTable` makes, for every order, over a group whose members are
all known and each carry a word (the no-case word among them). Past the form's first two cases (no null key; every
agreeing entry matched): where `combine` gives `w`, the group's case is known with word `w`, resting on a member that
carries `w`; where `combine` gives none, it is the fourth case (not known). -/
theorem fold_reads_as_combine (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (hkey : g.nullKey = false) (hexp : firstUnmatched expects g = none)
    (hcases : ∀ m ∈ g.members, m.status = .known ∧ ∃ v, m.getV "word" = some v) :
    (∀ w, combine noCase order (g.members.filterMap (·.getV "word")) = some w →
      ∃ r m, eachCase (orderTable noCase order) expects g = .known r m ∧ r.reason_ref = some w ∧
        m ∈ g.members ∧ m.getV "word" = some w) ∧
    (combine noCase order (g.members.filterMap (·.getV "word")) = none →
      eachCase (orderTable noCase order) expects g = .notKnown) := by
  have hall : ∀ m ∈ g.members, ∃ v, m.getV "word" = some v := fun m hm => (hcases m hm).2
  have hf := firingRow_words g.members hall 0 (tableWords noCase order)
  refine ⟨?_, ?_⟩
  · intro w hw
    obtain ⟨j, hj⟩ := hf.1 w hw
    have hex : ∃ m ∈ g.members, m.getV "word" = some w := by
      have := List.find?_some hw
      simpa [List.contains_iff_mem, List.mem_filterMap] using this
    obtain ⟨m0, hm0, hm0w⟩ := hex
    have hsome : (restsOn (wordRow j w) g.members).isSome := by
      rw [restsOn_isSome_iff]
      exact ⟨m0, hm0, (hcases m0 hm0).1, by rw [allHold_wordRow, hm0w]; simp⟩
    obtain ⟨m, hm⟩ := Option.isSome_iff_exists.mp hsome
    obtain ⟨hmem, _, hmeet, _⟩ := restsOn_spec hm
    have hmw : m.getV "word" = some w := by
      rw [allHold_wordRow] at hmeet
      cases hv : m.getV "word" with
      | none => rw [hv] at hmeet; cases hmeet
      | some v =>
        rw [hv] at hmeet
        by_cases h : v = w
        · rw [h]
        · simp [h] at hmeet
    refine ⟨wordRow j w, m, ?_, rfl, hmem, hmw⟩
    unfold eachCase
    simp only [hkey, hexp, orderTable, hj, hm]
    rfl
  · intro hn
    have := hf.2 hn
    unfold eachCase
    simp only [hkey, hexp, orderTable, this]
    rfl

/-- **`fold_all_noCase`**: past the form's first two cases (no null key; every agreeing entry matched), a group whose
members are known and all carry the no-case word (or a group with no member) is the fourth case (not known) and
reads no word: members at the no-case word meet no row. -/
theorem fold_all_noCase (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (hkey : g.nullKey = false) (hexp : firstUnmatched expects g = none)
    (hnc : ∀ m ∈ g.members, m.status = .known ∧ m.getV "word" = some noCase) :
    eachCase (orderTable noCase order) expects g = .notKnown := by
  apply (fold_reads_as_combine noCase order expects g hkey hexp
    (fun m hm => ⟨(hnc m hm).1, noCase, (hnc m hm).2⟩)).2
  unfold combine
  rw [List.find?_eq_none]
  intro w hw hc
  simp only [tableWords, List.mem_filter, bne_iff_ne, ne_eq] at hw
  have : ∃ m ∈ g.members, m.getV "word" = some w := by
    simpa [List.contains_iff_mem, List.mem_filterMap] using hc
  obtain ⟨m, hm, hmw⟩ := this
  rw [(hnc m hm).2] at hmw
  exact hw.2 (Option.some.inj hmw).symm

/-! ## The bound fact beside `orderTable` -/

/-- A row's over-cap fact carries `word` as null, where the row's stamp names no field `word` (the landed
`AnswerNamesDistinct` of that row is more than enough). -/
theorem overCap_word_null (c : Row) (ckeys : List IdentityKey) (cstamp : FieldMap) (cexpects : List Expected)
    (hw : "word" ∉ (stampValues cstamp).map (·.1)) :
    (overCapFact c ckeys cstamp cexpects).getV "word" = none := by
  rw [getV_word]
  unfold overCapFact Fact.value?
  simp only
  by_cases hc : "word" ∈ copiedKeys ckeys cexpects
  · rw [List.append_assoc, List.lookup_append, lookup_map_null _ _ hc]
    rfl
  · have h1 : "word" ∉ ((copiedKeys ckeys cexpects).map (fun n => (n, Value.null))).map (·.1) := by
      simpa [List.map_map, Function.comp_def] using hc
    rw [List.append_assoc, lookup_append_right _ _ _ h1, lookup_append_right _ _ _ hw]
    rfl

/-- **`first_row_beside_bound`**: in a table made by `orderTable`, a group that holds a row's over-cap fact (that
row's stamp naming no field `word`) can be known only with the table's FIRST row, the first word of the order that
is not the no-case word; and then the member it rests on is known and carries that word. -/
theorem first_row_beside_bound (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (c : Row) (ckeys : List IdentityKey) (cstamp : FieldMap) (cexpects : List Expected)
    (hw : "word" ∉ (stampValues cstamp).map (·.1))
    (hb : overCapFact c ckeys cstamp cexpects ∈ g.members) :
    ∀ r m, eachCase (orderTable noCase order) expects g = .known r m →
      ∃ w, (tableWords noCase order).head? = some w ∧ r = wordRow 0 w ∧ r.reason_ref = some w ∧
        m.status = .known ∧ m.getV "word" = some w := by
  intro r m h
  have hbw := overCap_word_null c ckeys cstamp cexpects hw
  unfold eachCase at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · rename_i r' hfr
        split at h
        · rename_i m' hm'
          cases h
          cases hws : tableWords noCase order with
          | nil =>
            simp [orderTable, hws, rowsFrom, firingRow] at hfr
          | cons w ws =>
            have := firingRow_first_of_gap g.members _ hb hbw 0 w ws
            simp only [orderTable, hws] at hfr
            rw [this] at hfr
            cases hfr
            obtain ⟨_, hk, hmeet, _⟩ := restsOn_spec hm'
            refine ⟨w, rfl, rfl, rfl, hk, ?_⟩
            rw [allHold_wordRow] at hmeet
            cases hv : m.getV "word" with
            | none => rw [hv] at hmeet; cases hmeet
            | some v =>
              rw [hv] at hmeet
              by_cases hvw : v = w
              · rw [hvw]
              · simp [hvw] at hmeet
        · cases h
      · cases h

/-! ## An order's first word does not read holds -/

/-- **`OrderAdmits`**: an order a words file may carry: no word twice; closed over the file's words (each word of
the order is a word of the file); total (each word of the file is in the order); its first word does not read holds;
and it does not begin with the no-case word, which has no row, so that the order's first word is the table's first
row's. -/
def OrderAdmits (wf : WordsFile) : Prop :=
  wf.order.Nodup ∧ (∀ w ∈ wf.order, ∃ e ∈ wf.words, e.word = w) ∧ (∀ e ∈ wf.words, e.word ∈ wf.order) ∧
    (∀ w, wf.order.head? = some w → wf.readingOf w ≠ some .holds) ∧ wf.order.head? ≠ some wf.noCase

theorem tableWords_head (noCase : String) (order : List String) (h : order.head? ≠ some noCase) :
    (tableWords noCase order).head? = order.head? := by
  cases order with
  | nil => rfl
  | cons w ws =>
    have : w ≠ noCase := fun e => h (by simp [e])
    simp [tableWords, this]

/-- **`line_known_beside_bound_not_holds`**: in a table made by `orderTable` from an order `OrderAdmits` admits, a
group that holds a row's over-cap fact (that row's stamp naming no field `word`) is known only with the order's first
word, which does not read holds. -/
theorem line_known_beside_bound_not_holds (wf : WordsFile) (hadm : OrderAdmits wf) (expects : List Expected)
    (g : EachGroup) (c : Row) (ckeys : List IdentityKey) (cstamp : FieldMap) (cexpects : List Expected)
    (hw : "word" ∉ (stampValues cstamp).map (·.1))
    (hb : overCapFact c ckeys cstamp cexpects ∈ g.members) :
    ∀ r m, eachCase (orderTable wf.noCase wf.order) expects g = .known r m →
      ∃ w, wf.order.head? = some w ∧ r.reason_ref = some w ∧ wf.readingOf w ≠ some .holds := by
  intro r m h
  obtain ⟨w, hhead, _, hr, _, _⟩ := first_row_beside_bound wf.noCase wf.order expects g c ckeys cstamp cexpects hw hb r m h
  rw [tableWords_head _ _ hadm.2.2.2.2] at hhead
  exact ⟨w, hhead, hr, hadm.2.2.2.1 w hhead⟩

/-! ## The statement on the whole, TAKEN AS A HYPOTHESIS -/

/-- The statement that a group beside a bound fact reads the same when the capped row's answers stand beside or in
place of that fact, written as a proposition. NOT PROVED HERE: it is taken as a hypothesis where it is used. -/
def KnownBesideBound : Prop :=
  ∀ (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap) (expects : List Expected)
    (c : Row) (ckeys : List IdentityKey) (cstamp : FieldMap) (cexpects : List Expected)
    (g : EachGroup) (ms' : List Fact) (w : Value),
    let b := overCapFact c ckeys cstamp cexpects
    EachTableAdmits table →                                                     -- (h1)
    (∀ e ∈ expects, ∀ p ∈ e.stamp, p.1 ∉ fixedNames) →                          -- (h2)
    b ∈ g.members →                                                             -- (h3)
    (answerOf row keys table stamp expects g).status = .known →                 -- (h4)
    (eachCase table expects g).word = w →                                       -- (h5)
    (∀ m ∈ g.members, m ≠ b → m ∈ ms') →                                        -- (i)
    (∀ f ∈ ms', f ∈ g.members ∨ CarriesStamp b f) →                             -- (ii)
    (b ∈ ms' ∨ ∃ f ∈ ms', CarriesStamp b f) →                                   -- (iii)
    (answerOf row keys table stamp expects { g with members := ms' }).status = .known ∧
      (eachCase table expects { g with members := ms' }).word = w

/-- **`line_whole_given_known_beside_bound`**, with `KnownBesideBound` TAKEN AS A HYPOTHESIS: for a group that holds
a row's over-cap fact and whose answer under `orderTable` of an order `OrderAdmits` admits is known, its word is the
order's first, which does not read holds; and every group made of it as (i) to (iii) say (the capped row's answers
beside the bound fact, or in its place) reads known with that same word. -/
theorem line_whole_given_known_beside_bound (hkbb : KnownBesideBound) (wf : WordsFile) (hadm : OrderAdmits wf)
    (row : Row) (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected)
    (hfx : ∀ e ∈ expects, ∀ p ∈ e.stamp, p.1 ∉ fixedNames)
    (c : Row) (ckeys : List IdentityKey) (cstamp : FieldMap) (cexpects : List Expected)
    (hw : "word" ∉ (stampValues cstamp).map (·.1))
    (g : EachGroup) (hb : overCapFact c ckeys cstamp cexpects ∈ g.members)
    (hk : (answerOf row keys (orderTable wf.noCase wf.order) stamp expects g).status = .known)
    (ms' : List Fact)
    (hi : ∀ m ∈ g.members, m ≠ overCapFact c ckeys cstamp cexpects → m ∈ ms')
    (hii : ∀ f ∈ ms', f ∈ g.members ∨ CarriesStamp (overCapFact c ckeys cstamp cexpects) f)
    (hiii : overCapFact c ckeys cstamp cexpects ∈ ms' ∨ ∃ f ∈ ms', CarriesStamp (overCapFact c ckeys cstamp cexpects) f) :
    ∃ w, wf.order.head? = some w ∧ wf.readingOf w ≠ some .holds ∧
      (eachCase (orderTable wf.noCase wf.order) expects g).word = .str w ∧
      (answerOf row keys (orderTable wf.noCase wf.order) stamp expects { g with members := ms' }).status = .known ∧
      (eachCase (orderTable wf.noCase wf.order) expects { g with members := ms' }).word = .str w := by
  obtain ⟨r, m, hc⟩ := (answer_known_iff row keys _ stamp expects g).mp hk
  obtain ⟨w, hhead, hr, hnh⟩ :=
    line_known_beside_bound_not_holds wf hadm expects g c ckeys cstamp cexpects hw hb r m hc
  have hword : (eachCase (orderTable wf.noCase wf.order) expects g).word = .str w := by
    rw [hc]; simp [EachCase.word, hr]
  have := hkbb row keys (orderTable wf.noCase wf.order) stamp expects c ckeys cstamp cexpects g ms' (.str w)
    (orderTable_admits _ _) hfx hb hk hword hi hii hiii
  exact ⟨w, hhead, hnh, hword, this.1, this.2⟩

end Fold

end Assure.Ops
