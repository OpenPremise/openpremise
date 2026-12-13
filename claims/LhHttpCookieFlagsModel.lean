/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_d/py-http-cookie-flags.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
da570cd61d28a8147d45176b96eb53c6fd1b6ad487535ca930684655491945ce.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhHttpCookieFlagsModel

structure PolicyState where
  secure : Bool
  httpOnly : Bool
  sameSite : Option String

def PolicyState.initial : PolicyState :=
  { secure := false, httpOnly := false, sameSite := none }

def isSpaceChar (c : Char) : Bool :=
  c == ' ' || c == '\t' || c == '\r' || c == '\n'

def trimLeftChars : List Char → List Char
  | [] => []
  | c :: cs =>
      if isSpaceChar c then trimLeftChars cs else c :: cs

def trimRightChars (cs : List Char) : List Char :=
  (trimLeftChars cs.reverse).reverse

def trimChars (cs : List Char) : List Char :=
  trimRightChars (trimLeftChars cs)

def trimString (s : String) : String :=
  String.ofList (trimChars s.toList)

def normalizeToken (s : String) : String :=
  (trimString s).toLower

def splitOnCharAux (sep : Char) :
    List Char → List Char → List String → List String
  | [], cur, acc => String.ofList cur.reverse :: acc
  | c :: cs, cur, acc =>
      if c == sep then
        splitOnCharAux sep cs [] (String.ofList cur.reverse :: acc)
      else
        splitOnCharAux sep cs (c :: cur) acc

def splitOnChar (sep : Char) (s : String) : List String :=
  (splitOnCharAux sep s.toList [] []).reverse

def splitFirstChar (sep : Char) :
    List Char → List Char → Option (List Char × List Char)
  | [], _ => none
  | c :: cs, acc =>
      if c == sep then
        some (acc.reverse, cs)
      else
        splitFirstChar sep cs (c :: acc)

def attrNameValue (attr : String) : String × Option String :=
  match splitFirstChar '=' attr.toList [] with
  | none => (normalizeToken attr, none)
  | some (name, value) =>
      (normalizeToken (String.ofList name), some (String.ofList value))

def attrName (attr : String) : String :=
  (attrNameValue attr).1

def attrValue (attr : String) : Option String :=
  (attrNameValue attr).2

def sameSiteAllowed : Option String → Bool
  | none => false
  | some value =>
      let normalized := normalizeToken value
      normalized == "strict" || normalized == "lax"

def PolicyState.allows (s : PolicyState) : Bool :=
  s.secure && s.httpOnly && sameSiteAllowed s.sameSite

def applyAttribute (s : PolicyState) (attr : String) : PolicyState :=
  if attrName attr == "secure" then
    { s with secure := true }
  else if attrName attr == "httponly" then
    { s with httpOnly := true }
  else if attrName attr == "samesite" then
    { s with sameSite := attrValue attr }
  else
    s

def applyAttributes : List String → PolicyState → PolicyState
  | [], s => s
  | attr :: rest, s => applyAttributes rest (applyAttribute s attr)

def headerState? (header : String) : Option PolicyState :=
  match splitOnChar ';' header with
  | [] => none
  | first :: attrs =>
      match splitFirstChar '=' first.toList [] with
      | none => none
      | some (name, _) =>
          if trimString (String.ofList name) == "session" then
            some (applyAttributes attrs PolicyState.initial)
          else
            none

def headerAccepted (header : String) : Bool :=
  match headerState? header with
  | none => false
  | some s => s.allows

def endsWithChar (c : Char) (s : String) : Bool :=
  match s.toList.reverse with
  | [] => false
  | last :: _ => last == c

def dropLast {α : Type} : List α → List α
  | [] => []
  | _ :: [] => []
  | x :: xs => x :: dropLast xs

def inputLines (input : String) : List String :=
  if input.isEmpty then
    []
  else
    let parts := splitOnChar '\n' input
    if endsWithChar '\n' input then dropLast parts else parts

theorem applyAttribute_preserves_secure (s : PolicyState) (attr : String)
    (h : s.secure = true) : (applyAttribute s attr).secure = true := by
  unfold applyAttribute
  split
  · rfl
  · split
    · exact h
    · split
      · exact h
      · exact h

theorem applyAttribute_preserves_httpOnly (s : PolicyState) (attr : String)
    (h : s.httpOnly = true) : (applyAttribute s attr).httpOnly = true := by
  unfold applyAttribute
  split
  · exact h
  · split
    · rfl
    · split
      · exact h
      · exact h

theorem applyAttributes_preserves_secure (attrs : List String) (s : PolicyState) :
    s.secure = true → (applyAttributes attrs s).secure = true := by
  induction attrs generalizing s with
  | nil =>
      intro h
      exact h
  | cons attr rest ih =>
      intro h
      exact ih (applyAttribute s attr)
        (applyAttribute_preserves_secure s attr h)

theorem applyAttributes_preserves_httpOnly (attrs : List String) (s : PolicyState) :
    s.httpOnly = true → (applyAttributes attrs s).httpOnly = true := by
  induction attrs generalizing s with
  | nil =>
      intro h
      exact h
  | cons attr rest ih =>
      intro h
      exact ih (applyAttribute s attr)
        (applyAttribute_preserves_httpOnly s attr h)

theorem sameSiteAllowed_lax (value : String)
    (h : normalizeToken value = "lax") :
    sameSiteAllowed (some value) = true := by
  simp [sameSiteAllowed, h]

theorem sameSiteAllowed_missing : sameSiteAllowed none = false := by
  rfl

theorem initial_not_allows : PolicyState.initial.allows = false := by
  rfl

end LhHttpCookieFlagsModel

namespace LhHttpCookieFlagsModel.Check

abbrev Input := String

def compliant (input : Input) : Bool := headerAccepted input

theorem requires_both_flags (input : Input) (ok : compliant input = true) :
    ∃ s, headerState? input = some s ∧ s.secure = true ∧ s.httpOnly = true := by
  unfold compliant headerAccepted at ok
  cases h : headerState? input with
  | none => simp [h] at ok
  | some s =>
    simp only [h, PolicyState.allows, Bool.and_eq_true] at ok
    exact ⟨s, rfl, ok.1⟩

end LhHttpCookieFlagsModel.Check
