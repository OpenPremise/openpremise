/-
M-EXPRESS-REQ-PROTOCOL: express 5.2.1, the getter `protocol` of the request prototype (`req.protocol`), under a
`trust proxy` setting that is a function the caller gave.

A string is its list of UTF-16 code units; an absent value is `none`. The one function the getter hands a decision
to, the caller's trust function, is the field of `Params`. `Protocol` is written from the statement's clauses;
`protocol` is written from the getter's control flow; `protocol_iff` joins them.
-/

namespace Assure.ExpressReqProtocol

/-- Clause 1: the UTF-16 code units of the text https. -/
def httpsUnits : List Nat := [104, 116, 116, 112, 115]

/-- Clause 1: the UTF-16 code units of the text http. -/
def httpUnits : List Nat := [104, 116, 116, 112]

/-- Clauses 5 and 6: the code unit of the comma. -/
def comma : Nat := 44

/-- Clause 7: the code units the runtime's trim removes at either end: ECMA-262's WhiteSpace and LineTerminator. -/
def jsSpace : List Nat :=
  [9, 10, 11, 12, 13, 32, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202,
   8232, 8233, 8239, 8287, 12288, 65279]

/-- The parameter: the caller's trust function. -/
structure Params where
  /-- the truth value of the trust function's answer, for the remote address and the hop index -/
  trust : Option (List Nat) → Nat → Bool

/-- The parameter over answers that may be absent. -/
structure Asks where
  /-- the answer, or none where it was not recorded -/
  trust : Option (List Nat) → Nat → Option Bool

/-- The outcome of one read of the getter. -/
inductive Outcome where
  /-- clauses 3, 5 and 6: the string the getter returns, by its UTF-16 code units -/
  | returned (s : List Nat)
  deriving Repr, DecidableEq

/-! ## The statement as a Prop -/

/-- Clause 7: `t` is `s` trimmed. `s` is `a ++ t ++ b`, every code unit of `a` and of `b` is in `jsSpace`, and
    neither the first nor the last code unit of `t`, where it has one, is in `jsSpace`. -/
def Trimmed (s t : List Nat) : Prop :=
  ∃ a b, s = a ++ t ++ b ∧ (∀ c, c ∈ a → c ∈ jsSpace) ∧ (∀ c, c ∈ b → c ∈ jsSpace) ∧
    (∀ x r, t = x :: r → x ∉ jsSpace) ∧ (∀ r x, t = r ++ [x] → x ∉ jsSpace)

/-- Clause 4: the working value `h` of the forwarded value `xfp`, with the fallback `proto`: the value itself where
    it is given and not empty, and `proto` where it is absent or empty. -/
def Working (proto : List Nat) (xfp : Option (List Nat)) (h : List Nat) : Prop :=
  (∃ s, xfp = some s ∧ s ≠ [] ∧ h = s) ∨ ((xfp = none ∨ xfp = some []) ∧ h = proto)

/-- The statement: one case per exit of the getter, in the order the statement gives. -/
inductive Protocol (P : Params) (enc : Bool) (addr xfp : Option (List Nat)) : Outcome → Prop
  /-- Clauses 1, 2 and 3: the answer at the address and the hop index 0 is false, and the getter returns proto,
      https on an encrypted socket and http otherwise. -/
  | untrusted (hT : P.trust addr 0 = false) :
      Protocol P enc addr xfp (Outcome.returned (if enc = true then httpsUnits else httpUnits))
  /-- Clauses 1 to 5 and 7: the answer is true, the working value of clause 4 holds a comma, and the getter returns
      the part before the first comma, trimmed. -/
  | beforeComma (h pre post t : List Nat) (hT : P.trust addr 0 = true)
      (hW : Working (if enc = true then httpsUnits else httpUnits) xfp h)
      (hS : h = pre ++ comma :: post) (hF : comma ∉ pre) (hR : Trimmed pre t) :
      Protocol P enc addr xfp (Outcome.returned t)
  /-- Clauses 1 to 4, 6 and 7: the answer is true, the working value of clause 4 holds no comma, and the getter
      returns the whole working value, trimmed. -/
  | whole (h t : List Nat) (hT : P.trust addr 0 = true)
      (hW : Working (if enc = true then httpsUnits else httpUnits) xfp h)
      (hN : comma ∉ h) (hR : Trimmed h t) :
      Protocol P enc addr xfp (Outcome.returned t)

/-! ## The program, from lines 285-301 of lib/request.js -/

/-- The truth test of a code unit against the runtime's white space. -/
def isJsSpace (c : Nat) : Bool := jsSpace.contains c

/-- `trim`: drop a leading run of white space, then a trailing one. -/
def trimUnits (s : List Nat) : List Nat :=
  ((s.dropWhile isJsSpace).reverse.dropWhile isJsSpace).reverse

/-- `header.indexOf(',')` and `header.substring(0, index)`: the part before the first comma, or none where the
    value holds no comma. -/
def splitComma : List Nat → Option (List Nat)
  | [] => none
  | c :: r => if c = comma then some [] else (splitComma r).map (fun p => c :: p)

/-- `this.get('X-Forwarded-Proto') || proto`. -/
def headerOr (proto : List Nat) : Option (List Nat) → List Nat
  | none => proto
  | some [] => proto
  | some (c :: r) => c :: r

/-- The getter. -/
def protocol (P : Params) (enc : Bool) (addr xfp : Option (List Nat)) : Outcome :=
  let proto := if enc then httpsUnits else httpUnits
  match P.trust addr 0 with
  | false => Outcome.returned proto
  | true =>
    let header := headerOr proto xfp
    match splitComma header with
    | some pre => Outcome.returned (trimUnits pre)
    | none => Outcome.returned (trimUnits header)

/-! ## Lemmas on the program's pieces -/

theorem isJsSpace_iff (c : Nat) : isJsSpace c = true ↔ c ∈ jsSpace := by
  simp [isJsSpace]

theorem dropWhile_append_all (p : Nat → Bool) (a l : List Nat) (h : ∀ c, c ∈ a → p c = true) :
    (a ++ l).dropWhile p = l.dropWhile p := by
  induction a with
  | nil => rfl
  | cons x r ih =>
    have hx : p x = true := h x (by simp)
    have hr : ∀ c, c ∈ r → p c = true := fun c hc => h c (by simp [hc])
    simp [hx, ih hr]

theorem dropWhile_cons_false (p : Nat → Bool) (x : Nat) (r : List Nat) (h : p x = false) :
    (x :: r).dropWhile p = x :: r := by
  simp [List.dropWhile, h]

theorem dropWhile_head_false (p : Nat → Bool) (l : List Nat) :
    ∀ x r, l.dropWhile p = x :: r → p x = false := by
  induction l with
  | nil => intro x r h; simp at h
  | cons y l ih =>
    intro x r h
    cases hy : p y with
    | true => simp [List.dropWhile, hy] at h; exact ih x r h
    | false =>
      simp [List.dropWhile, hy] at h
      rw [← h.1]; exact hy

theorem mem_dropWhile (p : Nat → Bool) (l : List Nat) (c : Nat) (h : c ∈ l.dropWhile p) : c ∈ l := by
  induction l with
  | nil => simp at h
  | cons y l ih =>
    cases hy : p y with
    | true => simp [List.dropWhile, hy] at h; exact List.mem_cons_of_mem y (ih h)
    | false => simp [List.dropWhile, hy] at h; exact List.mem_cons.mpr h

theorem mem_takeWhile (p : Nat → Bool) (l : List Nat) (c : Nat) (h : c ∈ l.takeWhile p) : p c = true := by
  induction l with
  | nil => simp at h
  | cons y l ih =>
    cases hy : p y with
    | true =>
      simp [List.takeWhile, hy] at h
      rcases h with h | h
      · rw [h]; exact hy
      · exact ih h
    | false => simp [List.takeWhile, hy] at h

theorem take_drop (p : Nat → Bool) (l : List Nat) : l = l.takeWhile p ++ l.dropWhile p :=
  (List.takeWhile_append_dropWhile).symm

theorem mem_trimUnits (s : List Nat) (c : Nat) (h : c ∈ trimUnits s) : c ∈ s := by
  unfold trimUnits at h
  have h1 := mem_dropWhile _ _ _ (List.mem_reverse.mp h)
  exact mem_dropWhile _ _ _ (List.mem_reverse.mp h1)

/-- The program's trim gives exactly the trimmed text of the relation. -/
theorem trimUnits_of_trimmed (s t : List Nat) (h : Trimmed s t) : trimUnits s = t := by
  obtain ⟨a, b, hs, ha, hb, hf, hl⟩ := h
  have ha' : ∀ c, c ∈ a → isJsSpace c = true := fun c hc => (isJsSpace_iff c).mpr (ha c hc)
  have hb' : ∀ c, c ∈ b.reverse → isJsSpace c = true :=
    fun c hc => (isJsSpace_iff c).mpr (hb c (List.mem_reverse.mp hc))
  subst hs
  cases t with
  | nil =>
    have hab : ∀ c, c ∈ a ++ b → isJsSpace c = true := by
      intro c hc
      rcases List.mem_append.mp hc with hc | hc
      · exact ha' c hc
      · exact (isJsSpace_iff c).mpr (hb c hc)
    have e : (a ++ b).dropWhile isJsSpace = [] := by
      have := dropWhile_append_all isJsSpace (a ++ b) [] hab
      simpa using this
    simp [trimUnits, e]
  | cons x r =>
    have hx : isJsSpace x = false := by
      cases e : isJsSpace x with
      | false => rfl
      | true => exact absurd ((isJsSpace_iff x).mp e) (hf x r rfl)
    have e1 : (a ++ x :: r ++ b).dropWhile isJsSpace = x :: r ++ b := by
      rw [List.append_assoc, dropWhile_append_all isJsSpace a _ ha']
      exact dropWhile_cons_false isJsSpace x (r ++ b) hx
    rw [trimUnits, e1, List.reverse_append, dropWhile_append_all isJsSpace _ _ hb']
    cases hrev : (x :: r).reverse with
    | nil => simp at hrev
    | cons y u =>
      have ht : x :: r = u.reverse ++ [y] := by
        rw [← List.reverse_reverse (x :: r), hrev]; simp
      have hy : isJsSpace y = false := by
        cases e : isJsSpace y with
        | false => rfl
        | true => exact absurd ((isJsSpace_iff y).mp e) (hl u.reverse y ht)
      rw [dropWhile_cons_false isJsSpace y u hy, ← hrev, List.reverse_reverse]

/-- The program's trim is a trimmed text of the relation. -/
theorem trimmed_trimUnits (s : List Nat) : Trimmed s (trimUnits s) := by
  let r := s.dropWhile isJsSpace
  let q := r.reverse.dropWhile isJsSpace
  let b' := r.reverse.takeWhile isJsSpace
  have hs : s = s.takeWhile isJsSpace ++ r := take_drop isJsSpace s
  have hr : r.reverse = b' ++ q := take_drop isJsSpace r.reverse
  have hr' : r = q.reverse ++ b'.reverse := by
    rw [← List.reverse_reverse r, hr, List.reverse_append]
  refine ⟨s.takeWhile isJsSpace, b'.reverse, ?_, ?_, ?_, ?_, ?_⟩
  · show s = s.takeWhile isJsSpace ++ q.reverse ++ b'.reverse
    rw [List.append_assoc, ← hr']; exact hs
  · intro c hc; exact (isJsSpace_iff c).mp (mem_takeWhile _ _ _ hc)
  · intro c hc; exact (isJsSpace_iff c).mp (mem_takeWhile _ _ _ (List.mem_reverse.mp hc))
  · intro x r0 ht hx
    have ht' : q.reverse = x :: r0 := ht
    have hrx : r = x :: (r0 ++ b'.reverse) := by rw [hr', ht']; rfl
    have := dropWhile_head_false isJsSpace s x _ hrx
    rw [(isJsSpace_iff x).mpr hx] at this; exact Bool.noConfusion this
  · intro r0 x ht hx
    have ht' : q.reverse = r0 ++ [x] := ht
    have hq : q = x :: r0.reverse := by
      rw [← List.reverse_reverse q, ht']; simp
    have := dropWhile_head_false isJsSpace r.reverse x _ hq
    rw [(isJsSpace_iff x).mpr hx] at this; exact Bool.noConfusion this

theorem splitComma_some (h pre : List Nat) (e : splitComma h = some pre) :
    ∃ post, h = pre ++ comma :: post ∧ comma ∉ pre := by
  induction h generalizing pre with
  | nil => simp [splitComma] at e
  | cons c r ih =>
    by_cases hc : c = comma
    · simp [splitComma, hc] at e
      subst e; subst hc; exact ⟨r, rfl, by simp⟩
    · simp [splitComma, hc] at e
      obtain ⟨p, hp, hpre⟩ := e
      obtain ⟨post, h1, h2⟩ := ih p hp
      refine ⟨post, ?_, ?_⟩
      · rw [← hpre, h1]; rfl
      · rw [← hpre]; intro hm
        rcases List.mem_cons.mp hm with hm | hm
        · exact hc hm.symm
        · exact h2 hm

theorem splitComma_none (h : List Nat) (e : splitComma h = none) : comma ∉ h := by
  induction h with
  | nil => simp
  | cons c r ih =>
    by_cases hc : c = comma
    · simp [splitComma, hc] at e
    · simp [splitComma, hc] at e
      intro hm
      rcases List.mem_cons.mp hm with hm | hm
      · exact hc hm.symm
      · exact ih e hm

/-- The program's comma search finds exactly the first comma. -/
theorem splitComma_of_split (pre post : List Nat) (hF : comma ∉ pre) :
    splitComma (pre ++ comma :: post) = some pre := by
  induction pre with
  | nil => simp [splitComma]
  | cons c r ih =>
    have hc : c ≠ comma := fun e => hF (by simp [e])
    have hr : comma ∉ r := fun e => hF (List.mem_cons_of_mem c e)
    simp [splitComma, hc, ih hr]

theorem splitComma_of_free (h : List Nat) (hN : comma ∉ h) : splitComma h = none := by
  induction h with
  | nil => rfl
  | cons c r ih =>
    have hc : c ≠ comma := fun e => hN (by simp [e])
    have hr : comma ∉ r := fun e => hN (List.mem_cons_of_mem c e)
    simp [splitComma, hc, ih hr]

theorem working_headerOr (proto : List Nat) (xfp : Option (List Nat)) :
    Working proto xfp (headerOr proto xfp) := by
  match xfp with
  | none => exact Or.inr ⟨Or.inl rfl, rfl⟩
  | some [] => exact Or.inr ⟨Or.inr rfl, rfl⟩
  | some (c :: r) => exact Or.inl ⟨c :: r, rfl, by simp, rfl⟩

theorem headerOr_of_working (proto : List Nat) (xfp : Option (List Nat)) (h : List Nat)
    (hW : Working proto xfp h) : headerOr proto xfp = h := by
  rcases hW with ⟨s, hx, hs, hh⟩ | ⟨hx | hx, hh⟩
  · rw [hx, hh]
    cases s with
    | nil => exact absurd rfl hs
    | cons c r => rfl
  · subst hx; subst hh; rfl
  · subst hx; subst hh; rfl

/-! ## The join -/

variable (P : Params) (Q : Asks) (enc : Bool) (addr xfp : Option (List Nat))

theorem protocol_iff (o : Outcome) :
    protocol P enc addr xfp = o ↔ Protocol P enc addr xfp o := by
  constructor
  · intro e
    subst e
    cases hT : P.trust addr 0 with
    | false =>
      have e : protocol P enc addr xfp = Outcome.returned (if enc = true then httpsUnits else httpUnits) := by
        simp only [protocol, hT]
      rw [e]; exact Protocol.untrusted hT
    | true =>
      have hW := working_headerOr (if enc = true then httpsUnits else httpUnits) xfp
      cases hc : splitComma (headerOr (if enc = true then httpsUnits else httpUnits) xfp) with
      | some pre =>
        obtain ⟨post, hS, hF⟩ := splitComma_some _ _ hc
        have e : protocol P enc addr xfp = Outcome.returned (trimUnits pre) := by
          simp only [protocol, hT, hc]
        rw [e]; exact Protocol.beforeComma _ pre post _ hT hW hS hF (trimmed_trimUnits pre)
      | none =>
        have e : protocol P enc addr xfp = Outcome.returned
            (trimUnits (headerOr (if enc = true then httpsUnits else httpUnits) xfp)) := by
          simp only [protocol, hT, hc]
        rw [e]; exact Protocol.whole _ _ hT hW (splitComma_none _ hc) (trimmed_trimUnits _)
  · intro hP
    cases hP with
    | untrusted hT => simp [protocol, hT]
    | beforeComma h pre post t hT hW hS hF hR =>
      have e1 := headerOr_of_working _ _ _ hW
      have e2 : splitComma h = some pre := by rw [hS]; exact splitComma_of_split pre post hF
      simp only [protocol, hT, e1, e2, trimUnits_of_trimmed pre t hR]
    | whole h t hT hW hN hR =>
      have e1 := headerOr_of_working _ _ _ hW
      have e2 : splitComma h = none := splitComma_of_free h hN
      simp only [protocol, hT, e1, e2, trimUnits_of_trimmed h t hR]

/-! ## The program over answers that may be absent, and the entry point -/

/-- The program over a trust answer that may be absent. -/
def protocolAsked (Q : Asks) (enc : Bool) (addr xfp : Option (List Nat)) : Option Outcome :=
  match Q.trust addr 0 with   -- clause 3: the trust function is asked first, before any header is read
  | none => none
  | some b => some (protocol { trust := fun _ _ => b } enc addr xfp)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ a i b, Q.trust a i = some b → P.trust a i = b

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { trust := fun a i => some (P.trust a i) }

/-- The program reads its parameter at the address and the hop index 0 alone. -/
theorem protocol_const (b : Bool) (h : P.trust addr 0 = b) :
    protocol { trust := fun _ _ => b } enc addr xfp = protocol P enc addr xfp := by
  simp only [protocol, h]

theorem protocolAsked_sound (o : Outcome) (h : protocolAsked Q enc addr xfp = some o)
    (hA : Agrees Q P) : protocol P enc addr xfp = o := by
  unfold protocolAsked at h
  split at h
  · cases h
  · rename_i b hb
    rw [← protocol_const P enc addr xfp b (hA addr 0 b hb)]
    exact Option.some.inj h

theorem protocolAsked_total :
    protocolAsked P.asks enc addr xfp = some (protocol P enc addr xfp) := by
  unfold protocolAsked Params.asks
  simp only
  rw [protocol_const P enc addr xfp (P.trust addr 0) rfl]

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for protocolRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    by_cases hk : k' = k
    · simp [ask, hk] at h
      subst hk; subst h; exact List.mem_cons_self
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

/-- The entry point: the trust function's recorded answers as a table keyed by the pair it was called with. -/
def protocolRun (enc : Bool) (addr xfp : Option (List Nat))
    (trust : List ((Option (List Nat) × Nat) × Bool)) : Option Outcome :=
  protocolAsked { trust := fun a i => ask trust (a, i) } enc addr xfp

/-- P gives each row's answer. -/
def Covers (trust : List ((Option (List Nat) × Nat) × Bool)) (P : Params) : Prop :=
  ∀ a i b, ((a, i), b) ∈ trust → P.trust a i = b

theorem protocolRun_sound (trust : List ((Option (List Nat) × Nat) × Bool)) (o : Outcome)
    (h : protocolRun enc addr xfp trust = some o) (hC : Covers trust P) :
    protocol P enc addr xfp = o :=
  protocolAsked_sound P _ enc addr xfp o h (fun a i b hb => hC a i b (ask_mem trust (a, i) b hb))

-- clause 3 on the entry point: with no row for the trust function there is no outcome, on every input
theorem protocolRun_none : protocolRun enc addr xfp [] = none := by
  simp [protocolRun, protocolAsked, ask]

/-! ## The domain -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The remote address, where given, is at most 256 code units; the forwarded value,
    where given, is at most 8192 code units; every code unit of either is below 65536. The socket's flag is not
    bounded. -/
def inDomain (_enc : Bool) (addr xfp : Option (List Nat)) : Bool :=
  (match addr with
   | some s => decide (s.length ≤ 256) && s.all (fun c => decide (c ≤ 65535))
   | none => true) &&
  (match xfp with
   | some s => decide (s.length ≤ 8192) && s.all (fun c => decide (c ≤ 65535))
   | none => true)

/-! ## The named theorems -/

theorem untrusted_ignores_header (h : P.trust addr 0 = false) :
    protocol P enc addr xfp = Outcome.returned (if enc then httpsUnits else httpUnits) := by
  simp only [protocol, h]

theorem empty_header (h : xfp = none ∨ xfp = some []) :
    protocol P enc addr xfp = Outcome.returned (if enc then httpsUnits else httpUnits) := by
  cases hT : P.trust addr 0 with
  | false => simp only [protocol, hT]
  | true =>
    rcases h with h | h <;> subst h <;> cases enc <;>
      simp [protocol, hT, headerOr, splitComma, httpsUnits, httpUnits, comma, trimUnits, isJsSpace, jsSpace]

theorem trusted_header_overrides_socket (h : P.trust addr 0 = true) (s : List Nat) (hs : s ≠ []) :
    protocol P true addr (some s) = protocol P false addr (some s) := by
  cases s with
  | nil => exact absurd rfl hs
  | cons c r => simp only [protocol, h, headerOr]

-- stretch
theorem result_comma_free (r : List Nat) (h : protocol P enc addr xfp = Outcome.returned r) :
    comma ∉ r := by
  have hp : comma ∉ (if enc then httpsUnits else httpUnits) := by
    cases enc <;> simp [httpsUnits, httpUnits, comma]
  unfold protocol at h
  cases hT : P.trust addr 0 with
  | false =>
    simp only [hT] at h
    rw [← Outcome.returned.inj h]; exact hp
  | true =>
    simp only [hT] at h
    cases hc : splitComma (headerOr (if enc = true then httpsUnits else httpUnits) xfp) with
    | some pre =>
      simp only [hc] at h
      obtain ⟨_, _, hF⟩ := splitComma_some _ _ hc
      rw [← Outcome.returned.inj h]
      exact fun hm => hF (mem_trimUnits _ _ hm)
    | none =>
      simp only [hc] at h
      rw [← Outcome.returned.inj h]
      exact fun hm => splitComma_none _ hc (mem_trimUnits _ _ hm)

end Assure.ExpressReqProtocol
