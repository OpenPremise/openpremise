import grammar.TsIngest

/-! What the reading says of a path is fixed by its predicate, and not only given by its function: two answers that
satisfy `IsAnswer` are equal, for every goal function, every input and every path, and two reasons of one code that
both satisfy `ArgsOf` are equal. For a path of the input the function's answer is then the predicate's only answer;
where the stop is none, a list whose paths are the input's paths in order and whose every answer satisfies
`IsAnswer` is the list `reading` gives; and what the permutation theorem says of the function holds of the
predicate, for every path. The definition of the line terminators (ECMA-262, the clause Line Terminators) is tied
to `startsFrom` and `terminatorCount`, which write its values out again. Nothing here is defined. -/

namespace Assure.TsIngest

/-- The first fault of a path is one (`FirstFault`). -/
theorem firstFault_unique (I : Input) (p : Path) (f f' : PathFault) (h : FirstFault I p f)
    (h' : FirstFault I p f') : f = f' := by
  apply pathFault_order_injective
  rcases Nat.lt_trichotomy f.order f'.order with hlt | heq | hgt
  · exact absurd h.1 (h'.2 f hlt)
  · exact heq
  · exact absurd h'.1 (h.2 f' hgt)

/-- The first record that meets a condition is one, place and record both (`FirstMeets`). -/
theorem firstMeets_unique (rs : Records) (C : ParseRecord → Prop) (pl pl' : Place) (r r' : ParseRecord)
    (h : FirstMeets rs C pl r) (h' : FirstMeets rs C pl' r') : pl = pl' ∧ r = r' := by
  obtain ⟨ha, hc, hf⟩ := h
  obtain ⟨ha', hc', hf'⟩ := h'
  cases pl <;> cases pl'
  · rw [ha] at ha'; exact ⟨rfl, Option.some.inj ha'⟩
  · exact absurd hc (hf' rfl r ha)
  · exact absurd hc' (hf rfl r' ha')
  · rw [ha] at ha'; exact ⟨rfl, Option.some.inj ha'⟩

/-- A least diagnostic is one (`IsLeastDiagnostic`). -/
theorem isLeastDiagnostic_unique (ds : List (Nat × Nat)) (d d' : Nat × Nat) (h : IsLeastDiagnostic ds d)
    (h' : IsLeastDiagnostic ds d') : d = d' := by
  obtain ⟨hm, hl⟩ := h
  obtain ⟨hm', hl'⟩ := h'
  have a := hl d' hm'
  have b := hl' d hm
  obtain ⟨d1, d2⟩ := d
  obtain ⟨e1, e2⟩ := d'
  simp only at a b
  have h2 : d2 = e2 := by omega
  have h1 : d1 = e1 := by omega
  rw [h1, h2]

/-- A least offset is one (`IsLeast`). -/
theorem isLeast_unique (l : List Nat) (n n' : Nat) (h : IsLeast l n) (h' : IsLeast l n') : n = n' :=
  Nat.le_antisymm (h.2 n' h'.1) (h'.2 n h.1)

/-- A least position without a byte offset, with its case, is one (`IsLeastNoOffset`). -/
theorem isLeastNoOffset_unique (cs qs : List Nat) (q q' : Nat) (w w' : NoByteOffset)
    (h : IsLeastNoOffset cs qs q w) (h' : IsLeastNoOffset cs qs q' w') : q = q' ∧ w = w' := by
  obtain ⟨hm, he, hl⟩ := h
  obtain ⟨hm', he', hl'⟩ := h'
  have hq : q = q' := Nat.le_antisymm (hl q' hm' ⟨w', he'⟩) (hl' q hm ⟨w, he⟩)
  subst hq
  rw [he] at he'
  exact ⟨rfl, Except.error.inj he'⟩

/-- Two reasons of one code that both satisfy `ArgsOf`, for the same goal function, input and path, are equal. -/
theorem argsOf_unique {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r r' : Reason G)
    (hc : r.code = r'.code) (h : ArgsOf g I p r) (h' : ArgsOf g I p r') : r = r' := by
  cases r <;> cases r' <;> simp only [Reason.code, reduceCtorEq] at hc
  · rename_i f f'
    exact congrArg _ (firstFault_unique I p f f' h h')
  · rename_i a a'
    cases a <;> cases a'
    · rfl
    · obtain ⟨m, b, he, _⟩ := h'
      rw [h] at he; cases he
    · obtain ⟨m, b, he, _⟩ := h
      rw [h'] at he; cases he
    · rfl
  · rfl
  · obtain ⟨⟨m, b, rs, he, hn⟩, hk⟩ := h
    obtain ⟨⟨m', b', rs', he', hn'⟩, hk'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    subst hn hk hn' hk'; rfl
  · rename_i o o'
    obtain ⟨m, b, rs, he, hs⟩ := h
    obtain ⟨m', b', rs', he', hs'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    rw [((scanStop_only b o o' hs).1 ((scanStop_iff b o').1 hs'))]
  · rename_i s s'
    obtain ⟨m, b, rs, he, hs⟩ := h
    obtain ⟨m', b', rs', he', hs'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    have := pkgReads_unique _ b _ _ hs hs'
    simp only [PkgOutcome.failed.injEq] at this
    rw [this]
  · rename_i c c'
    have h2 : g I p = some (GoalCase.outsideText c') := h'
    rw [h] at h2; simp only [Option.some.injEq, GoalCase.outsideText.injEq] at h2
    rw [h2]
  · rename_i c o pl c' o' pl'
    obtain ⟨m, b, rs, r, he, hf, hd⟩ := h
    obtain ⟨m', b', rs', r', he', hf', hd'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    obtain ⟨rfl, rfl⟩ := firstMeets_unique _ _ _ _ _ _ hf hf'
    have := isLeastDiagnostic_unique _ _ _ hd hd'
    simp only [Prod.mk.injEq] at this
    obtain ⟨rfl, rfl⟩ := this
    rfl
  · rename_i o pl o' pl'
    obtain ⟨m, b, rs, r, he, hf, hd⟩ := h
    obtain ⟨m', b', rs', r', he', hf', hd'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    obtain ⟨rfl, rfl⟩ := firstMeets_unique _ _ _ _ _ _ hf hf'
    rw [isLeast_unique _ _ _ hd hd']
  · rename_i o pl o' pl'
    obtain ⟨m, b, rs, r, he, hf, hd⟩ := h
    obtain ⟨m', b', rs', r', he', hf', hd'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    obtain ⟨rfl, rfl⟩ := firstMeets_unique _ _ _ _ _ _ hf hf'
    rw [isLeast_unique _ _ _ hd hd']
  · rename_i c c'
    have h2 : g I p = some (GoalCase.twoTrees c') := h'
    rw [h] at h2; simp only [Option.some.injEq, GoalCase.twoTrees.injEq] at h2
    rw [h2]
  · rename_i i pl i' pl'
    obtain ⟨m, b, rs, r, cs, he, ht, hf, hd⟩ := h
    obtain ⟨m', b', rs', r', cs', he', ht', hf', hd'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    obtain rfl := isText_unique b cs cs' ht ht'
    obtain ⟨rfl, rfl⟩ := firstMeets_unique _ _ _ _ _ _ hf hf'
    rw [hd] at hd'; simp only [Option.some.injEq] at hd'
    rw [hd']
  · rename_i q w pl q' w' pl'
    obtain ⟨m, b, rs, r, cs, he, ht, hf, hd⟩ := h
    obtain ⟨m', b', rs', r', cs', he', ht', hf', hd'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    obtain rfl := isText_unique b cs cs' ht ht'
    obtain ⟨rfl, rfl⟩ := firstMeets_unique _ _ _ _ _ _ hf hf'
    obtain ⟨rfl, rfl⟩ := isLeastNoOffset_unique _ _ _ _ _ _ hd hd'
    rfl
  · obtain ⟨⟨m, b, rs, r, he, hf, hd⟩, hk⟩ := h
    obtain ⟨⟨m', b', rs', r', he', hf', hd'⟩, hk'⟩ := h'
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    obtain ⟨rfl, rfl, rfl⟩ := he'
    obtain ⟨rfl, rfl⟩ := firstMeets_unique _ _ _ _ _ _ hf hf'
    subst hd hk hd' hk'; rfl

/-- For every goal function, every input and every path, two answers that both satisfy `IsAnswer` are equal. -/
theorem isAnswer_unique {G : Type} (g : GoalFn G) (I : Input) (p : Path) (a a' : Answer G)
    (h : IsAnswer g I p a) (h' : IsAnswer g I p a') : a = a' := by
  cases a <;> cases a'
  · rfl
  · exact absurd h.2 h'.2.1
  · rename_i r'
    exact absurd h'.1 (h.1 r'.code)
  · exact absurd h'.2 h.2.1
  · rename_i b b'
    obtain ⟨m, rs, he⟩ := h.2.2
    obtain ⟨m', rs', he'⟩ := h'.2.2
    rw [he] at he'; simp only [Option.some.injEq, Entry.file.injEq] at he'
    rw [he'.2.1]
  · rename_i b r'
    exact absurd h'.1 (h.1 r'.code)
  · rename_i r
    exact absurd h.1 (h'.1 r.code)
  · rename_i r _
    exact absurd h.1 (h'.1 r.code)
  · rename_i r r'
    obtain ⟨ha, hr, hl⟩ := h
    obtain ⟨ha', hr', hl'⟩ := h'
    have hc : r.code = r'.code := by
      apply reasonCode_order_injective
      rcases Nat.lt_trichotomy r.code.order r'.code.order with hlt | heq | hgt
      · exact absurd ha (hl' _ hlt)
      · exact heq
      · exact absurd ha' (hl _ hgt)
    rw [argsOf_unique g I p r r' hc hr hr']

/-- For a path of the input: an answer satisfies `IsAnswer` exactly when it is the answer `listing` gives. -/
theorem isAnswer_iff_listing {G : Type} (g : GoalFn G) (I : Input) (p : Path) (hp : p ∈ I.paths) (a : Answer G) :
    IsAnswer g I p a ↔ a = listing g I p := by
  constructor
  · intro h; exact isAnswer_unique g I p a _ h (listing_spec g I p hp)
  · intro h; rw [h]; exact listing_spec g I p hp

/-- A path and a reason are in the third list exactly when the path is of the input and the answer "listed with
that reason" satisfies `IsAnswer`. -/
theorem list3_iff_isAnswer {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r : Reason G) :
    (p, r) ∈ list3 g I ↔ p ∈ I.paths ∧ IsAnswer g I p (.listed r) := by
  rw [mem_list3]
  constructor
  · rintro ⟨hp, hl⟩; exact ⟨hp, hl ▸ listing_spec g I p hp⟩
  · rintro ⟨hp, ha⟩; exact ⟨hp, ((isAnswer_iff_listing g I p hp _).1 ha).symm⟩

/-- Where the stop is none, a list of paths with answers whose paths are the input's paths in order and whose every
answer satisfies `IsAnswer` is the list `reading` gives. -/
theorem reading_eq_of_isAnswer {G : Type} (g : GoalFn G) (I : Input) (hs : stop I = none)
    (ls : List (Path × Answer G)) (hp : ls.map Prod.fst = I.paths) (ha : ∀ e ∈ ls, IsAnswer g I e.1 e.2) :
    reading g I = .ok ls := by
  have hl : ∀ e ∈ ls, (e.1, listing g I e.1) = e := by
    intro e he
    have hm : e.1 ∈ I.paths := hp ▸ List.mem_map_of_mem he
    rw [← (isAnswer_iff_listing g I e.1 hm e.2).1 (ha e he)]
  rw [reading_of_no_stop g I hs, ← hp, List.map_map]
  exact congrArg Except.ok ((List.map_congr_left (g := id) hl).trans (List.map_id ls))

/-- Under exactly the hypotheses of `listing_perm` and no other, and for every path: an answer satisfies `IsAnswer`
on the first input exactly when it does on the second. -/
theorem isAnswer_perm {G : Type} (g : GoalFn G) (I J : Input) (p : Path) (hperm : I.entries.Perm J.entries)
    (hb : I.bounds = J.bounds) (hg : g I p = g J p) (a : Answer G) :
    IsAnswer g I p a ↔ IsAnswer g J p a := by
  have he : I.entry p = J.entry p := lookup_perm p hperm I.nodup
  have hpaths : ∀ q, q ∈ I.paths ↔ q ∈ J.paths := fun q => (hperm.map Prod.fst).mem_iff
  have hF : FaultHolds I p = FaultHolds J p := by
    funext f
    cases f with
    | prefixOfOther =>
      simp only [FaultHolds]
      exact propext ⟨fun ⟨q, hq, h⟩ => ⟨q, (hpaths q).1 hq, h⟩, fun ⟨q, hq, h⟩ => ⟨q, (hpaths q).2 hq, h⟩⟩
    | tooLong => simp only [FaultHolds, hb]
    | _ => rfl
  have hA : Applies g I p = Applies g J p := by
    funext k
    cases k <;> simp only [Applies, P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12, P13, P14, he, hb, hF, hg]
  have hR : ArgsOf g I p = ArgsOf g J p := by
    funext r
    cases r <;> simp only [ArgsOf, FirstFault, he, hb, hF, hg]
  cases a <;> simp only [IsAnswer, hA, hR, he]

/-- For a code unit that is not a carriage return directly followed by a line feed: where `IsTerminator` holds of
it, `startsFrom` takes the terminator's branch (a start is added); where it does not hold, the function takes the
other. -/
theorem startsFrom_isTerminator (pos c : Nat) (rest : List Nat) (hn : ¬ (c = 0x0D ∧ rest.head? = some 0x0A)) :
    (IsTerminator c → startsFrom pos (c :: rest) = (pos + u16 c) :: startsFrom (pos + u16 c) rest) ∧
    (¬ IsTerminator c → startsFrom pos (c :: rest) = startsFrom (pos + u16 c) rest) := by
  unfold IsTerminator
  by_cases hc : c = 0x0D
  · subst hc
    cases rest with
    | nil => simp [startsFrom]
    | cons d rest =>
      have hd : d ≠ 0x0A := fun e => hn ⟨rfl, by simp [e]⟩
      simp [startsFrom, hd]
  · simp [startsFrom, hc] <;> omega

/-- For a code unit that is not a carriage return directly followed by a line feed: where `IsTerminator` holds of
it, `terminatorCount` takes the terminator's branch (the count goes up by one); where it does not hold, the function
takes the other. -/
theorem terminatorCount_isTerminator (c : Nat) (rest : List Nat) (hn : ¬ (c = 0x0D ∧ rest.head? = some 0x0A)) :
    (IsTerminator c → terminatorCount (c :: rest) = 1 + terminatorCount rest) ∧
    (¬ IsTerminator c → terminatorCount (c :: rest) = terminatorCount rest) := by
  unfold IsTerminator
  by_cases hc : c = 0x0D
  · subst hc
    cases rest with
    | nil => simp [terminatorCount]
    | cons d rest =>
      have hd : d ≠ 0x0A := fun e => hn ⟨rfl, by simp [e]⟩
      simp [terminatorCount, hd]
  · simp [terminatorCount, hc] <;> omega

/-- A carriage return directly followed by a line feed adds one start and counts one. -/
theorem crlf_one_start_one_count (pos : Nat) (rest : List Nat) :
    startsFrom pos (0x0D :: 0x0A :: rest) = (pos + 2) :: startsFrom (pos + 2) rest ∧
    terminatorCount (0x0D :: 0x0A :: rest) = 1 + terminatorCount rest := by
  constructor <;> simp [startsFrom, terminatorCount]

end Assure.TsIngest
