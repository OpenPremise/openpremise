/-
M-PYOPENSSL-VERIFY-CERTIFICATE: pyOpenSSL (releases 26.4.0 and 25.3.0), what the expression
`X509StoreContext(store, certificate, chain).verify_certificate()` of `src/OpenSSL/crypto.py` gives: the
constructor's check of the untrusted chain and the stack it builds, the one question put to the path validation,
and the rule by which that answer becomes a return of None or an `X509StoreContextError`.

The path validation, the store context's error code and error depth after it, and the error string for a code are
the fields of `Params`. `VerifiesCertificate` is written from the statement's clauses; `verifyCertificate` is
written from the source's control flow; `verifyCertificate_iff` joins them.
-/

namespace Assure.PyopensslVerifyCertificate

/-- One element of the untrusted chain, by its Python kind. -/
inductive Elem where
  | cert (id : Nat)   -- an instance of X509, a subclass included; id is the number the case gives its certificate
  | other             -- any other object
  deriving Repr, DecidableEq

/-- Each question put to the store context is keyed by what it was initialised with, as plain data
    `Nat × Nat × Option (List Nat)`: the number the case gives the store, the number the case gives the
    certificate to be verified, and the untrusted stack (the certificates pushed, in the order of the pushes;
    none is the NULL stack). -/
structure Params where
  verify : Nat × Nat × Option (List Nat) → Int       -- what X509_verify_cert returns on the context initialised with the key
  code   : Nat × Nat × Option (List Nat) → Int       -- what X509_STORE_CTX_get_error returns on that context after it
  depth  : Nat × Nat × Option (List Nat) → Int       -- what X509_STORE_CTX_get_error_depth returns on that context after it
  text   : Int → List Nat                            -- the error string for a code, decoded, as code points

/-- The same four questions, each answered or not. -/
structure Asks where
  verify : Nat × Nat × Option (List Nat) → Option Int
  code   : Nat × Nat × Option (List Nat) → Option Int
  depth  : Nat × Nat × Option (List Nat) → Option Int
  text   : Int → Option (List Nat)

/-- The three exits of the expression. -/
inductive Outcome where
  | chainRejected                                     -- clause 2: TypeError from the constructor
  | refused (code depth : Int) (message : List Nat)   -- clause 5: X509StoreContextError
  | accepted                                          -- clause 6: verify_certificate returned None
  deriving Repr, DecidableEq

/-- Clauses 1 and 3: the stack the constructor builds from the chain argument, where it builds one. -/
inductive Stack : Option (List Elem) → Option (List Nat) → Prop where
  /-- clause 1: chain None gives the NULL stack -/
  | none : Stack none none
  /-- clause 1: an empty chain gives the NULL stack -/
  | empty : Stack (some []) none
  /-- clause 3: a chain all of whose elements are certificates gives the stack of their numbers, pushed in the chain's order -/
  | certs (l : List Elem) (ids : List Nat) (hl : l = ids.map Elem.cert) (hne : ids ≠ []) : Stack (some l) (some ids)

/-- The statement as a relation on outcomes, one case per exit, in the order of the clauses. -/
inductive VerifiesCertificate (P : Params) (store cert : Nat) (chain : Option (List Elem)) : Outcome → Prop where
  /-- clause 2: a chain holding an element of another class ends the expression in the constructor -/
  | chainRejected (l : List Elem) (hc : chain = some l) (ho : Elem.other ∈ l) :
      VerifiesCertificate P store cert chain Outcome.chainRejected
  /-- clauses 1 and 3 (the stack), 4 (the one question on it) and 5 (an answer of 0 or below): the refusal
      carries the error code, the error depth asked of the same key, and the message for that code -/
  | refused (s : Option (List Nat)) (hs : Stack chain s) (hv : P.verify (store, cert, s) ≤ 0) :
      VerifiesCertificate P store cert chain
        (Outcome.refused (P.code (store, cert, s)) (P.depth (store, cert, s)) (P.text (P.code (store, cert, s))))
  /-- clauses 1 and 3 (the stack), 4 (the one question on it) and 6 (an answer above 0): None is returned -/
  | accepted (s : Option (List Nat)) (hs : Stack chain s) (hv : 0 < P.verify (store, cert, s)) :
      VerifiesCertificate P store cert chain Outcome.accepted

/-- The constructor's loop over a chain of length one or more: at an element that is no certificate the value
    is `none` (the TypeError; in the source a stack exists by then and the raise leaves the constructor); otherwise
    each certificate is pushed in turn, the first one first. -/
def pushAll : List Elem → Option (List Nat)
  | [] => some []
  | Elem.other :: _ => none
  | Elem.cert i :: rest =>
    match pushAll rest with
    | none => none
    | some pushed => some (i :: pushed)

/-- `_build_certificate_stack`: the outer none is the TypeError; `some none` is the NULL stack (chain None or of
    length zero); `some (some ids)` is the new stack holding `ids`. -/
def buildStack : Option (List Elem) → Option (Option (List Nat))
  | none => some none
  | some [] => some none
  | some (e :: rest) =>
    match pushAll (e :: rest) with
    | none => none
    | some ids => some (some ids)

/-- The program, from the source's control flow: build the stack, ask the validation once on the context
    initialised with the store, the certificate and that stack, test the answer against 0; on a refusal read the
    error code, the error string for it and the error depth, in the source's order. -/
def verifyCertificate (P : Params) (store cert : Nat) (chain : Option (List Elem)) : Outcome :=
  match buildStack chain with
  | none => Outcome.chainRejected
  | some s =>
    let ret := P.verify (store, cert, s)
    if ret ≤ 0 then
      let c := P.code (store, cert, s)
      let m := P.text c
      let d := P.depth (store, cert, s)
      Outcome.refused c d m
    else
      Outcome.accepted

/-- The program over answers that may be absent: the same control flow, the same reads in the same order; an
    absent answer at a read ends it with no outcome. -/
def verifyCertificateAsked (Q : Asks) (store cert : Nat) (chain : Option (List Elem)) : Option Outcome :=
  match buildStack chain with
  | none => some Outcome.chainRejected
  | some s =>
    match Q.verify (store, cert, s) with
    | none => none
    | some ret =>
      if ret ≤ 0 then
        match Q.code (store, cert, s) with
        | none => none
        | some c =>
          match Q.text c with
          | none => none
          | some m =>
            match Q.depth (store, cert, s) with
            | none => none
            | some d => some (Outcome.refused c d m)
      else
        some Outcome.accepted

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ k a, Q.verify k = some a → P.verify k = a) ∧ (∀ k a, Q.code k = some a → P.code k = a) ∧
  (∀ k a, Q.depth k = some a → P.depth k = a) ∧ (∀ c a, Q.text c = some a → P.text c = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { verify := fun k => some (P.verify k), code := fun k => some (P.code k),
    depth := fun k => some (P.depth k), text := fun c => some (P.text c) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the four parameters as recorded tables. -/
def verifyCertificateRun (store cert : Nat) (chain : Option (List Elem))
    (verify : List ((Nat × Nat × Option (List Nat)) × Int)) (code : List ((Nat × Nat × Option (List Nat)) × Int))
    (depth : List ((Nat × Nat × Option (List Nat)) × Int))
    (text : List (Int × List Nat)) : Option Outcome :=
  verifyCertificateAsked { verify := ask verify, code := ask code, depth := ask depth, text := ask text }
    store cert chain

/-- P gives each row's answer. -/
def Covers (verify : List ((Nat × Nat × Option (List Nat)) × Int)) (code : List ((Nat × Nat × Option (List Nat)) × Int))
    (depth : List ((Nat × Nat × Option (List Nat)) × Int))
    (text : List (Int × List Nat)) (P : Params) : Prop :=
  (∀ k a, (k, a) ∈ verify → P.verify k = a) ∧ (∀ k a, (k, a) ∈ code → P.code k = a) ∧
  (∀ k a, (k, a) ∈ depth → P.depth k = a) ∧ (∀ c a, (c, a) ∈ text → P.text c = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A chain, where given, has at most 8 elements. The store's and the certificate's
    numbers, and the numbers inside the chain, are not bounded. -/
def inDomain (_store _cert : Nat) (chain : Option (List Elem)) : Bool :=
  match chain with
  | none => true
  | some l => decide (l.length ≤ 8)

/-! The two facts about the stack function the join rests on. -/

theorem pushAll_eq_none_iff (l : List Elem) : pushAll l = none ↔ Elem.other ∈ l := by
  induction l with
  | nil => simp [pushAll]
  | cons e rest ih =>
    cases e with
    | other => simp [pushAll]
    | cert i =>
      cases h : pushAll rest with
      | none => simp [pushAll, h, ih.mp h]
      | some p =>
        have : Elem.other ∉ rest := fun hm => by rw [ih.mpr hm] at h; cases h
        simp [pushAll, h, this]

theorem pushAll_eq_some_iff (l : List Elem) (ids : List Nat) :
    pushAll l = some ids ↔ l = ids.map Elem.cert := by
  induction l generalizing ids with
  | nil =>
    cases ids with
    | nil => simp [pushAll]
    | cons j js => simp [pushAll]
  | cons e rest ih =>
    cases e with
    | other =>
      cases ids with
      | nil => simp [pushAll]
      | cons j js => simp [pushAll]
    | cert i =>
      cases h : pushAll rest with
      | none =>
        simp only [pushAll, h, reduceCtorEq, false_iff]
        intro he
        cases ids with
        | nil => cases he
        | cons j js =>
          simp only [List.map_cons, List.cons.injEq] at he
          rw [(ih js).mpr he.2] at h
          cases h
      | some p =>
        simp only [pushAll, h, Option.some.injEq]
        have hp := (ih p).mp h
        constructor
        · intro hi
          subst hi
          simp [hp]
        · intro he
          cases ids with
          | nil => cases he
          | cons j js =>
            simp only [List.map_cons, List.cons.injEq, Elem.cert.injEq] at he
            have hjs : pushAll rest = some js := (ih js).mpr he.2
            rw [h] at hjs
            cases hjs
            rw [he.1]

/-- The stack function fails exactly when the chain holds an element of another class. -/
theorem buildStack_eq_none_iff (chain : Option (List Elem)) :
    buildStack chain = none ↔ ∃ l, chain = some l ∧ Elem.other ∈ l := by
  cases chain with
  | none => simp [buildStack]
  | some l =>
    cases l with
    | nil => simp [buildStack]
    | cons e rest =>
      simp only [buildStack, Option.some.injEq, exists_eq_left']
      cases h : pushAll (e :: rest) with
      | none => simp [(pushAll_eq_none_iff _).mp h]
      | some p =>
        have : Elem.other ∉ e :: rest := fun hm => by
          rw [(pushAll_eq_none_iff _).mpr hm] at h; cases h
        simp [this]

/-- The stack function gives `some s` exactly where `Stack chain s`. -/
theorem buildStack_eq_some_iff (chain : Option (List Elem)) (s : Option (List Nat)) :
    buildStack chain = some s ↔ Stack chain s := by
  cases chain with
  | none =>
    simp only [buildStack, Option.some.injEq]
    constructor
    · intro h; subst h; exact Stack.none
    · intro h; cases h; rfl
  | some l =>
    cases l with
    | nil =>
      simp only [buildStack, Option.some.injEq]
      constructor
      · intro h; subst h; exact Stack.empty
      · intro h
        cases h with
        | empty => rfl
        | certs _ ids hl hne =>
          cases ids with
          | nil => exact absurd rfl hne
          | cons j js => cases hl
    | cons e rest =>
      simp only [buildStack]
      constructor
      · intro h
        cases hp : pushAll (e :: rest) with
        | none => rw [hp] at h; cases h
        | some ids =>
          rw [hp] at h
          cases h
          have hl := (pushAll_eq_some_iff _ _).mp hp
          refine Stack.certs _ ids hl ?_
          intro hn
          subst hn
          cases hl
      · intro h
        cases h with
        | certs _ ids hl hne =>
          rw [(pushAll_eq_some_iff _ _).mpr hl]

variable (P : Params) (Q : Asks) (store cert : Nat) (chain : Option (List Elem))

/-- The join: the program computes the Prop, for every parameter, store, certificate, chain and outcome. -/
theorem verifyCertificate_iff (o : Outcome) :
    verifyCertificate P store cert chain = o ↔ VerifiesCertificate P store cert chain o := by
  constructor
  · intro h
    subst h
    cases hb : buildStack chain with
    | none =>
      obtain ⟨l, hc, ho⟩ := (buildStack_eq_none_iff chain).mp hb
      simp only [verifyCertificate, hb]
      exact VerifiesCertificate.chainRejected l hc ho
    | some s =>
      have hs := (buildStack_eq_some_iff chain s).mp hb
      by_cases hv : P.verify (store, cert, s) ≤ 0
      · simp only [verifyCertificate, hb, hv, ite_true]
        exact VerifiesCertificate.refused s hs hv
      · have hv' : 0 < P.verify (store, cert, s) := by omega
        simp only [verifyCertificate, hb, hv, ite_false]
        exact VerifiesCertificate.accepted s hs hv'
  · intro h
    cases h with
    | chainRejected l hc ho =>
      have hb := (buildStack_eq_none_iff chain).mpr ⟨l, hc, ho⟩
      simp only [verifyCertificate, hb]
    | refused s hs hv =>
      have hb := (buildStack_eq_some_iff chain s).mpr hs
      simp only [verifyCertificate, hb, hv, ite_true]
    | accepted s hs hv =>
      have hb := (buildStack_eq_some_iff chain s).mpr hs
      have hv' : ¬ P.verify (store, cert, s) ≤ 0 := by omega
      simp only [verifyCertificate, hb, hv', ite_false]

/-- Where the program over answers that may be absent gives an outcome, the program gives it on every total
    parameters that agree with those answers. -/
theorem verifyCertificateAsked_sound (o : Outcome) (h : verifyCertificateAsked Q store cert chain = some o)
    (hA : Agrees Q P) : verifyCertificate P store cert chain = o := by
  obtain ⟨hV, hCd, hD, hT⟩ := hA
  unfold verifyCertificateAsked at h
  unfold verifyCertificate
  cases hb : buildStack chain with
  | none =>
    simp only [hb, Option.some.injEq] at h
    exact h
  | some s =>
    simp only [hb] at h
    cases hq : Q.verify (store, cert, s) with
    | none => simp [hq] at h
    | some ret =>
      simp only [hq] at h
      have hr : P.verify (store, cert, s) = ret := hV _ _ hq
      by_cases hv : ret ≤ 0
      · simp only [hv, ite_true] at h
        cases hc : Q.code (store, cert, s) with
        | none => simp [hc] at h
        | some c =>
          simp only [hc] at h
          cases ht : Q.text c with
          | none => simp [ht] at h
          | some m =>
            simp only [ht] at h
            cases hd : Q.depth (store, cert, s) with
            | none => simp [hd] at h
            | some d =>
              simp only [hd, Option.some.injEq] at h
              subst h
              simp only [hr, hv, ite_true, hCd _ _ hc, hT _ _ ht, hD _ _ hd]
      · simp only [hv, ite_false, Option.some.injEq] at h
        subst h
        simp only [hr, hv, ite_false]

/-- On the parameters that answer every question as P does, the program over answers that may be absent gives
    `some` of the program. -/
theorem verifyCertificateAsked_total :
    verifyCertificateAsked P.asks store cert chain = some (verifyCertificate P store cert chain) := by
  unfold verifyCertificateAsked verifyCertificate
  cases hb : buildStack chain with
  | none => rfl
  | some s =>
    by_cases hv : P.verify (store, cert, s) ≤ 0
    · simp [Params.asks, hv]
    · simp [Params.asks, hv]

-- a helper for verifyCertificateRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    by_cases hk : k' = k
    · subst hk
      simp only [ask, ite_true, Option.some.injEq] at h
      subst h
      exact List.mem_cons_self
    · simp only [ask, hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

/-- The entry point's soundness: where it gives an outcome on the tables, the program gives it on every total
    parameters that give each row's answer. -/
theorem verifyCertificateRun_sound (verify : List ((Nat × Nat × Option (List Nat)) × Int))
    (code : List ((Nat × Nat × Option (List Nat)) × Int))
    (depth : List ((Nat × Nat × Option (List Nat)) × Int)) (text : List (Int × List Nat)) (o : Outcome)
    (h : verifyCertificateRun store cert chain verify code depth text = some o)
    (hC : Covers verify code depth text P) : verifyCertificate P store cert chain = o := by
  obtain ⟨hV, hCd, hD, hT⟩ := hC
  refine verifyCertificateAsked_sound P _ store cert chain o h ?_
  exact ⟨fun k a hk => hV k a (ask_mem _ _ _ hk), fun k a hk => hCd k a (ask_mem _ _ _ hk),
    fun k a hk => hD k a (ask_mem _ _ _ hk), fun c a hk => hT c a (ask_mem _ _ _ hk)⟩

/-- The expression returns None exactly when the constructor builds a stack and the validation's answer for it is
    above 0. -/
theorem accepted_iff :
    verifyCertificate P store cert chain = Outcome.accepted ↔
    ∃ s, Stack chain s ∧ 0 < P.verify ⟨store, cert, s⟩ := by
  rw [verifyCertificate_iff]
  constructor
  · intro h
    cases h with
    | accepted s hs hv => exact ⟨s, hs, hv⟩
  · intro ⟨s, hs, hv⟩
    exact VerifiesCertificate.accepted s hs hv

/-- The constructor refuses the chain exactly when it holds an element of another class. -/
theorem chainRejected_iff :
    verifyCertificate P store cert chain = Outcome.chainRejected ↔
    ∃ l, chain = some l ∧ Elem.other ∈ l := by
  rw [← buildStack_eq_none_iff]
  unfold verifyCertificate
  cases hb : buildStack chain with
  | none => simp
  | some s =>
    by_cases hv : P.verify (store, cert, s) ≤ 0
    · simp [hv]
    · simp [hv]

-- clause 5: one code, the depth asked of the same key, the message for that code
theorem refused_iff (c d : Int) (m : List Nat) :
    verifyCertificate P store cert chain = Outcome.refused c d m ↔
    ∃ s, Stack chain s ∧ P.verify ⟨store, cert, s⟩ ≤ 0 ∧ c = P.code ⟨store, cert, s⟩ ∧
      d = P.depth ⟨store, cert, s⟩ ∧ m = P.text (P.code ⟨store, cert, s⟩) := by
  unfold verifyCertificate
  cases hb : buildStack chain with
  | none =>
    simp only [reduceCtorEq, false_iff]
    intro ⟨s, hs, _⟩
    rw [(buildStack_eq_some_iff chain s).mpr hs] at hb
    cases hb
  | some s =>
    have hs := (buildStack_eq_some_iff chain s).mp hb
    constructor
    · intro h
      by_cases hv : P.verify (store, cert, s) ≤ 0
      · simp only [hv, ite_true, Outcome.refused.injEq] at h
        obtain ⟨h1, h2, h3⟩ := h
        exact ⟨s, hs, hv, h1.symm, h2.symm, by rw [h3]⟩
      · simp only [hv, ite_false, reduceCtorEq] at h
    · intro ⟨s', hs', hv, h1, h2, h3⟩
      have hss : s' = s := by
        have := (buildStack_eq_some_iff chain s').mpr hs'
        rw [hb] at this
        cases this
        rfl
      subst hss
      simp only [hv, ite_true, h1, h2, h3]

-- clause 2 on the program over answers that may be absent: a rejected chain asks no question
theorem construction_verifies_nothing (l : List Elem) (ho : Elem.other ∈ l) :
    verifyCertificateAsked Q store cert (some l) = some Outcome.chainRejected := by
  have hb := (buildStack_eq_none_iff (some l)).mpr ⟨l, rfl, ho⟩
  unfold verifyCertificateAsked
  rw [hb]

-- clause 4 on the program over answers that may be absent: where the constructor returned, the validation is asked
theorem validation_asked (s : Option (List Nat)) (hs : Stack chain s) (hq : Q.verify ⟨store, cert, s⟩ = none) :
    verifyCertificateAsked Q store cert chain = none := by
  have hb := (buildStack_eq_some_iff chain s).mpr hs
  unfold verifyCertificateAsked
  simp only [hb, hq]

/-- Clause 1: an empty chain is the same as None. -/
theorem empty_chain_eq_none :
    verifyCertificate P store cert (some []) = verifyCertificate P store cert none := by
  simp only [verifyCertificate, buildStack]

-- stretch: whether the expression returns depends on the validation's answer alone
theorem accepted_by_verify_alone (P' : Params) (h : P'.verify = P.verify) :
    (verifyCertificate P' store cert chain = Outcome.accepted ↔
     verifyCertificate P store cert chain = Outcome.accepted) := by
  rw [accepted_iff, accepted_iff, h]

end Assure.PyopensslVerifyCertificate
