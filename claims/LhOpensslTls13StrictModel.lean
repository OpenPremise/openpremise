/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_d/l2-openssl-tls13.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
8ec89e50f196acf6e7d00c944851b967071b2c18009288fc372af924d7f47b62.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhOpensslTls13StrictModel

def tls13Code : Nat := 0x0304

def accepts (minVer peerVer maxVer : Nat) : Bool :=
  if minVer ≤ peerVer then
    if peerVer ≤ maxVer then
      decide (minVer < tls13Code ∨ tls13Code ≤ peerVer)
    else
      false
  else
    false

theorem accepts_implies_lower (minVer peerVer maxVer : Nat)
    (h : accepts minVer peerVer maxVer = true) : minVer ≤ peerVer := by
  unfold accepts at h
  split at h
  next hLower => exact hLower
  next => simp at h

theorem accepts_implies_upper (minVer peerVer maxVer : Nat)
    (h : accepts minVer peerVer maxVer = true) : peerVer ≤ maxVer := by
  unfold accepts at h
  split at h
  · split at h
    next hUpper => exact hUpper
    next => simp at h
  · simp at h

theorem tls13_rejects_legacy (minVer peerVer maxVer : Nat)
    (hmin : tls13Code ≤ minVer) (hpeer : peerVer < tls13Code) :
    accepts minVer peerVer maxVer = false := by
  have hnot : ¬ minVer ≤ peerVer :=
    fun hle => (Nat.not_le.mpr hpeer) (Nat.le_trans hmin hle)
  unfold accepts
  simp [hnot]

theorem accepts_tls13_self (maxVer : Nat) (hmax : tls13Code ≤ maxVer) :
    accepts tls13Code tls13Code maxVer = true := by
  unfold accepts
  simp [hmax]

inductive TlsVersion where
  | tls10
  | tls11
  | tls12
  | tls13

def TlsVersion.code : TlsVersion → Nat
  | TlsVersion.tls10 => 0x0301
  | TlsVersion.tls11 => 0x0302
  | TlsVersion.tls12 => 0x0303
  | TlsVersion.tls13 => 0x0304

def TlsVersion.atLeastTls13 : TlsVersion → Bool
  | TlsVersion.tls10 => false
  | TlsVersion.tls11 => false
  | TlsVersion.tls12 => false
  | TlsVersion.tls13 => true

theorem atLeastTls13_sound (v : TlsVersion) (h : v.atLeastTls13 = true) :
    tls13Code ≤ v.code := by
  cases v with
  | tls10 => simp [TlsVersion.atLeastTls13] at h
  | tls11 => simp [TlsVersion.atLeastTls13] at h
  | tls12 => simp [TlsVersion.atLeastTls13] at h
  | tls13 =>
      change tls13Code ≤ 0x0304
      exact Nat.le_refl tls13Code

theorem atLeastTls13_complete (v : TlsVersion) (h : tls13Code ≤ v.code) :
    v.atLeastTls13 = true := by
  cases v with
  | tls10 =>
      change tls13Code ≤ 0x0301 at h
      simp [tls13Code] at h
  | tls11 =>
      change tls13Code ≤ 0x0302 at h
      simp [tls13Code] at h
  | tls12 =>
      change tls13Code ≤ 0x0303 at h
      simp [tls13Code] at h
  | tls13 =>
      rfl

def acceptedPeers (minVer maxVer : Nat) : List Nat → List Nat
  | [] => []
  | peer :: peers =>
      if accepts minVer peer maxVer = true then
        peer :: acceptedPeers minVer maxVer peers
      else
        acceptedPeers minVer maxVer peers

theorem acceptedPeers_sound (minVer maxVer : Nat) (peers : List Nat) :
    ∀ peer : Nat, peer ∈ acceptedPeers minVer maxVer peers →
      accepts minVer peer maxVer = true := by
  induction peers with
  | nil =>
      intro peer h
      simp [acceptedPeers] at h
  | cons candidate peers ih =>
      intro peer h
      by_cases hAccept : accepts minVer candidate maxVer = true
      · simp [acceptedPeers, hAccept] at h
        cases h with
        | inl hHead =>
            cases hHead
            exact hAccept
        | inr hTail =>
            exact ih peer hTail
      · simp [acceptedPeers, hAccept] at h
        exact ih peer h

def isQuerySeparator (c : Char) : Bool :=
  c == ' ' || c == '\t' || c == '\r'

def queryDigit? (c : Char) : Option Nat :=
  match c with
  | '0' => some 0
  | '1' => some 1
  | '2' => some 2
  | '3' => some 3
  | '4' => some 4
  | '5' => some 5
  | '6' => some 6
  | '7' => some 7
  | '8' => some 8
  | '9' => some 9
  | _ => none

structure QueryLexState where
  current : Option Nat
  valuesRev : List Nat
  valid : Bool

def pushQueryValue (s : QueryLexState) : QueryLexState :=
  match s.current with
  | none => s
  | some value =>
      { current := none
        valuesRev := value :: s.valuesRev
        valid := s.valid }

def queryLexStep (s : QueryLexState) (c : Char) : QueryLexState :=
  if isQuerySeparator c = true then
    pushQueryValue s
  else
    match queryDigit? c with
    | none =>
        { current := none
          valuesRev := s.valuesRev
          valid := false }
    | some digit =>
        if s.valid = true then
          let base := s.current.getD 0
          { s with current := some (base * 10 + digit) }
        else
          s

def parseQuery (line : List Char) : Option (Nat × Nat × Nat) :=
  let initialState : QueryLexState :=
    { current := none
      valuesRev := []
      valid := true }
  let state := pushQueryValue (line.foldl queryLexStep initialState)
  if state.valid = true then
    match state.valuesRev.reverse with
    | [minVer, peerVer, maxVer] => some (minVer, peerVer, maxVer)
    | _ => none
  else
    none

def splitRawLinesAux (currentRev : List Char) (linesRev : List (List Char)) :
    List Char → List (List Char)
  | [] => (currentRev.reverse :: linesRev).reverse
  | c :: cs =>
      if (c == '\n') = true then
        splitRawLinesAux [] (currentRev.reverse :: linesRev) cs
      else
        splitRawLinesAux (c :: currentRev) linesRev cs

def endsWithNewlineChar : List Char → Bool
  | [] => false
  | [c] => c == '\n'
  | _ :: cs => endsWithNewlineChar cs

def dropFinalLine {α : Type} : List α → List α
  | [] => []
  | [_] => []
  | x :: xs => x :: dropFinalLine xs

def splitInputLines (input : List Char) : List (List Char) :=
  match input with
  | [] => []
  | _ =>
      let raw := splitRawLinesAux [] [] input
      if endsWithNewlineChar input = true then
        dropFinalLine raw
      else
        raw

def renderQueryLine (line : List Char) : String :=
  match parseQuery line with
  | some (minVer, peerVer, maxVer) =>
      if accepts minVer peerVer maxVer = true then
        "accept\n"
      else
        "reject\n"
  | none => "reject\n"

def joinOutputLines (parts : List String) : String :=
  parts.foldl (fun acc part => acc ++ part) ""

end LhOpensslTls13StrictModel

namespace LhOpensslTls13StrictModel.Check

abbrev Input := Nat × Nat

def compliant (i : Input) : Bool :=
  decide (i.1 = tls13Code ∧ i.2 = tls13Code) && accepts i.1 tls13Code i.2

theorem peer_exactly_tls13 (i : Input) (peer : Nat) (ok : compliant i = true)
    (negotiated : accepts i.1 peer i.2 = true) : peer = tls13Code := by
  have lo := accepts_implies_lower _ _ _ negotiated
  have hi := accepts_implies_upper _ _ _ negotiated
  simp only [compliant, Bool.and_eq_true, decide_eq_true_eq] at ok
  rw [ok.1.1] at lo
  rw [ok.1.2] at hi
  exact Nat.le_antisymm hi lo

end LhOpensslTls13StrictModel.Check
