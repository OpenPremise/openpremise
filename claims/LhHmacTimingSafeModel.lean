/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_d/py-hmac-expiry-token.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
54390e57c1b4061f5f7cd6e5933d09e76f14e3058be67ee8407196277ccbbbe1.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhHmacTimingSafeModel

/-!
Bearer-token authorization model.

The Python reference computes an HMAC-SHA256 tag and obtains the runtime
signature-match flag with `hmac.compare_digest`.  This model receives the
provided and expected fixed-width hexadecimal tags, computes an aggregate
difference over the complete zipped inputs, and combines that signature flag
with the validity interval, token-ID revocation status, and scope membership.
-/

structure Request where
  now : Nat
  notBefore : Nat
  expiry : Nat
  tokenId : List Char
  revokedIds : List (List Char)
  required : List Char
  scopes : List (List Char)
  provided : List Char
  expected : List Char

def parseNatFrom : List Char → Nat → Nat
  | [], acc => acc
  | c :: cs, acc => parseNatFrom cs (acc * 10 + (c.toNat - 48))

def parseNat (s : List Char) : Nat :=
  parseNatFrom s 0

def splitOnCharAux (sep : Char) (current : List Char) :
    List Char → List (List Char)
  | [] => [current.reverse]
  | c :: cs =>
      if c = sep then
        current.reverse :: splitOnCharAux sep [] cs
      else
        splitOnCharAux sep (c :: current) cs

def splitOnChar (sep : Char) (s : List Char) : List (List Char) :=
  splitOnCharAux sep [] s

def parseCsv (s : List Char) : List (List Char) :=
  if s = ['-'] then [] else splitOnChar ',' s

def xorDiff (xs ys : List Char) : Nat :=
  (xs.zip ys).foldl
    (fun acc pair => acc ||| (pair.1.toNat ^^^ pair.2.toNat))
    0

def constantTimeEq (xs ys : List Char) : Bool :=
  let diff := xorDiff xs ys
  decide (xs.length = ys.length) && (diff == 0)

def member {α : Type} [DecidableEq α] (x : α) : List α → Bool
  | [] => false
  | y :: ys => if x = y then true else member x ys

def timeValid (now notBefore expiry : Nat) : Bool :=
  decide (notBefore ≤ now ∧ now < expiry)

def signatureValid (r : Request) : Bool :=
  constantTimeEq r.provided r.expected

def scopeValid (r : Request) : Bool :=
  member r.required r.scopes

def revoked (r : Request) : Bool :=
  member r.tokenId r.revokedIds

def authorized (r : Request) : Bool :=
  signatureValid r && timeValid r.now r.notBefore r.expiry &&
    !revoked r && scopeValid r

theorem member_sound {α : Type} [DecidableEq α] {x : α} {xs : List α}
    (h : member x xs = true) : x ∈ xs := by
  induction xs with
  | nil =>
      simp [member] at h
  | cons y ys ih =>
      by_cases hxy : x = y
      · simp [hxy]
      · have h' : member x ys = true := by
          simpa [member, hxy] using h
        have hmem : x ∈ ys := ih h'
        simp [hxy, hmem]

theorem member_complete {α : Type} [DecidableEq α] {x : α} {xs : List α}
    (h : x ∈ xs) : member x xs = true := by
  induction xs with
  | nil =>
      simp at h
  | cons y ys ih =>
      by_cases hxy : x = y
      · simp [member, hxy]
      · have h' : x ∈ ys := by
          simpa [hxy] using h
        have hm : member x ys = true := ih h'
        simp [member, hxy, hm]

theorem authorized_denies_bad_signature (r : Request)
    (h : constantTimeEq r.provided r.expected = false) :
    authorized r = false := by
  simp [authorized, signatureValid, h]

theorem authorized_denies_expired (r : Request)
    (h : r.expiry ≤ r.now) : authorized r = false := by
  have hnot : ¬ r.now < r.expiry := by
    omega
  have ht : timeValid r.now r.notBefore r.expiry = false := by
    simp [timeValid, hnot]
  simp [authorized, ht]

theorem authorized_denies_revoked (r : Request)
    (h : r.tokenId ∈ r.revokedIds) : authorized r = false := by
  have hr : member r.tokenId r.revokedIds = true := member_complete h
  simp [authorized, revoked, hr]

def parseRequest (line : List Char) : Option Request :=
  match splitOnChar ' ' line with
  | [now, notBefore, expiry, tokenId, revokedIds, required, scopes, provided, expected] =>
      some {
        now := parseNat now
        notBefore := parseNat notBefore
        expiry := parseNat expiry
        tokenId := tokenId
        revokedIds := parseCsv revokedIds
        required := required
        scopes := parseCsv scopes
        provided := provided
        expected := expected
      }
  | _ => none

def dropTrailingCR (line : List Char) : List Char :=
  match line.reverse with
  | '\r' :: rest => rest.reverse
  | _ => line

def resultForLine (line : List Char) : String :=
  match parseRequest line with
  | some r => if authorized r then "1" else "0"
  | none => "0"

end LhHmacTimingSafeModel

namespace LhHmacTimingSafeModel.Check

inductive Comparison where
  | digest | ordinary | self | prefixOnly
  deriving DecidableEq

abbrev Input := Comparison × Nat

def compliant (input : Input) : Bool :=
  decide (input.1 = Comparison.digest) && timeValid 0 0 input.2 && !timeValid 300 0 input.2

def checked (input : Input) (r : Request) : Bool :=
  compliant input && timeValid r.now r.notBefore (r.notBefore + input.2) &&
    constantTimeEq r.provided r.expected

theorem rejects_mismatch (input : Input) (r : Request)
    (bad : constantTimeEq r.provided r.expected = false) :
    checked input r = false ∧ authorized r = false :=
  ⟨by simp [checked, bad], authorized_denies_bad_signature r bad⟩

theorem window_bound (input : Input) (ok : compliant input = true) :
    input.1 = Comparison.digest ∧ 0 < input.2 ∧ input.2 ≤ 300 := by
  simp [compliant, timeValid] at ok
  exact ⟨ok.1.1, ok.1.2, ok.2⟩

end LhHmacTimingSafeModel.Check
