/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model top50/openssh-portable.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
acaed7c17166f3418c4a18705c1579a890f29e3cd3bbef33f1c73f2233bb1cfd.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhOpensshAllowUsersModel

-- OpenSSH portable 9.9p2: a functional model of five routines a server's
-- safety rests on.
--
-- 1. match_pattern_list (match.c): a comma list of patterns, each maybe
--    negated with !; a matching negated pattern answers -1 at once, a
--    matching positive one remembers a match; an over-long subpattern
--    answers 0 at once.
-- 2. filter_list (match.c): keep the proposal entries a pattern list
--    accepts (allow list) or does not accept (deny list); this is how
--    "-alg" removals and allow lists of algorithm names are applied.
-- 3. match_list (match.c), used by kex_choose_conf (kex.c): the first
--    client proposal entry that the server also lists; the server list is
--    cut at MAX_PROP (40) entries and both lists end at an empty entry.
-- 4. allowed_user (auth.c) with ga_match (groupaccess.c): DenyUsers, then
--    AllowUsers, then DenyGroups, then AllowGroups.
-- 5. auth2_method_allowed, list_starts_with, remove_method and
--    auth2_update_methods_lists (auth2.c): AuthenticationMethods.
-- 6. The outgoing sequence number of ssh_packet_send2_wrapped (packet.c):
--    a 32-bit counter whose wrap during the initial key exchange
--    disconnects. Only sends that are not a NEWKEYS under strict key
--    exchange are modelled: the reset of the number to 0 after sending
--    SSH2_MSG_NEWKEYS when kex_strict was negotiated (packet.c:1315-1318;
--    kex_strict set at kex.c:951-962) is not in the model, so the rows on
--    the sequence number speak of runs of sends with no such NEWKEYS.
--
-- Abstractions: strings (user names, patterns, algorithm and method
-- names) are Nat, with 0 for the empty string; the wildcard matcher
-- match_pattern is a predicate given as a parameter; match_user and its
-- host/address part are one function from pattern to -1/0/1 for the
-- connecting user; a method list entry is one Nat (method and submethod
-- together); the shell, locked-account and PAM checks of allowed_user are
-- not modelled.

-- ===== 1. match_pattern_list =====

/-- One subpattern of a pattern list: negated with !, its pattern, and
whether it overflowed the 1024-byte buffer. -/
structure t50_opensshportable_Pat where
  neg : Bool
  pat : Nat
  long : Bool
  deriving DecidableEq, Repr

-- footing: F1
/-- The loop of match_pattern_list for one string; mp says whether the
string matches a pattern (match_pattern). gp is got_positive. -/
def t50_opensshportable_patList (mp : Nat → Bool) :
    List t50_opensshportable_Pat → Bool → Int
  | [], gp => if gp then 1 else 0
  | e :: es, gp =>
    if e.long then 0
    else if mp e.pat then
      (if e.neg then -1 else t50_opensshportable_patList mp es true)
    else t50_opensshportable_patList mp es gp

-- footing: F1
def t50_opensshportable_matchPatternList (mp : Nat → Bool)
    (es : List t50_opensshportable_Pat) : Int :=
  t50_opensshportable_patList mp es false

-- ===== 2. filter_list =====

-- footing: F2
/-- filter_list: walk the proposal; with denylist keep an entry whose
answer is not 1, otherwise keep an entry whose answer is 1. mp s p: the
string s matches the pattern p. -/
def t50_opensshportable_filterList (mp : Nat → Nat → Bool) (deny : Bool)
    (f : List t50_opensshportable_Pat) : List Nat → List Nat
  | [] => []
  | cp :: rest =>
    let r := t50_opensshportable_matchPatternList (mp cp) f
    if (deny && r != 1) || (!deny && r == 1) then
      cp :: t50_opensshportable_filterList mp deny f rest
    else t50_opensshportable_filterList mp deny f rest

-- ===== 3. match_list =====

-- footing: F3
/-- The first loop of match_list: the server's proposals up to the first
empty entry, at most MAX_PROP = 40 of them. -/
def t50_opensshportable_serverProps : List Nat → Nat → List Nat
  | [], _ => []
  | p :: ps, i =>
    if p == 0 then []
    else if i < 40 then p :: t50_opensshportable_serverProps ps (i + 1)
    else []

-- footing: F3
/-- The inner loop over sproposals (strcmp). -/
def t50_opensshportable_inProps (p : Nat) : List Nat → Bool
  | [] => false
  | s :: ss => if p == s then true else t50_opensshportable_inProps p ss

-- footing: F3
/-- The outer loop over the client's proposals: the first one the server
lists; an empty entry ends the walk. -/
def t50_opensshportable_matchClient (sp : List Nat) : List Nat → Option Nat
  | [] => none
  | p :: ps =>
    if p == 0 then none
    else if t50_opensshportable_inProps p sp then some p
    else t50_opensshportable_matchClient sp ps

-- footing: F3
def t50_opensshportable_matchList (client server : List Nat) : Option Nat :=
  t50_opensshportable_matchClient (t50_opensshportable_serverProps server 0) client

-- ===== 4. allowed_user =====

/-- The answer of allowed_user: let the user try, refuse, or fatal() on an
invalid pattern. -/
inductive t50_opensshportable_Res where
  | allow
  | deny
  | fatal
  deriving DecidableEq, Repr

/-- The four sshd_config lists. -/
structure t50_opensshportable_Cfg where
  denyUsers : List Nat
  allowUsers : List Nat
  denyGroups : List Nat
  allowGroups : List Nat
  deriving DecidableEq, Repr

-- footing: F4
/-- The DenyUsers loop: a pattern answering below 0 is fatal, a nonzero
answer refuses; allow means the loop ran out (go on). -/
def t50_opensshportable_denyLoop (mu : Nat → Int) : List Nat → t50_opensshportable_Res
  | [] => t50_opensshportable_Res.allow
  | p :: ps =>
    if mu p < 0 then t50_opensshportable_Res.fatal
    else if mu p ≠ 0 then t50_opensshportable_Res.deny
    else t50_opensshportable_denyLoop mu ps

-- footing: F4
/-- The AllowUsers loop: break on an answer of 1; running out refuses. -/
def t50_opensshportable_allowLoop (mu : Nat → Int) : List Nat → t50_opensshportable_Res
  | [] => t50_opensshportable_Res.deny
  | p :: ps =>
    if mu p < 0 then t50_opensshportable_Res.fatal
    else if mu p = 1 then t50_opensshportable_Res.allow
    else t50_opensshportable_allowLoop mu ps

-- footing: F5
/-- ga_match: some group of the user matches some pattern. -/
def t50_opensshportable_gaInner (mg : Nat → Nat → Bool) (g : Nat) : List Nat → Bool
  | [] => false
  | q :: qs => if mg g q then true else t50_opensshportable_gaInner mg g qs

-- footing: F5
def t50_opensshportable_gaMatch (mg : Nat → Nat → Bool) (pats : List Nat) : List Nat → Bool
  | [] => false
  | g :: gs => if t50_opensshportable_gaInner mg g pats then true
    else t50_opensshportable_gaMatch mg pats gs

-- footing: F4
/-- allowed_user after the account and shell checks: mu answers
match_user for each pattern, groups is the user's group list, mg answers
match_pattern for a group name and a pattern. -/
def t50_opensshportable_allowedUser (c : t50_opensshportable_Cfg) (mu : Nat → Int)
    (groups : List Nat) (mg : Nat → Nat → Bool) : t50_opensshportable_Res :=
  match (if c.denyUsers.length > 0 then t50_opensshportable_denyLoop mu c.denyUsers
         else t50_opensshportable_Res.allow) with
  | t50_opensshportable_Res.allow =>
    match (if c.allowUsers.length > 0 then t50_opensshportable_allowLoop mu c.allowUsers
           else t50_opensshportable_Res.allow) with
    | t50_opensshportable_Res.allow =>
      if c.denyGroups.length > 0 || c.allowGroups.length > 0 then
        if groups.length == 0 then t50_opensshportable_Res.deny
        else if c.denyGroups.length > 0 &&
            t50_opensshportable_gaMatch mg c.denyGroups groups then
          t50_opensshportable_Res.deny
        else if c.allowGroups.length > 0 &&
            !(t50_opensshportable_gaMatch mg c.allowGroups groups) then
          t50_opensshportable_Res.deny
        else t50_opensshportable_Res.allow
      else t50_opensshportable_Res.allow
    | r => r
  | r => r

-- ===== 5. AuthenticationMethods =====

-- footing: F8
/-- auth2_method_allowed with AuthenticationMethods configured: some
remaining list starts with the method (list_starts_with). -/
def t50_opensshportable_methodAllowed (m : Nat) : List (List Nat) → Bool
  | [] => false
  | l :: ls => if l.head? == some m then true else t50_opensshportable_methodAllowed m ls

-- footing: F9
/-- remove_method: drop the method from the front of one list. -/
def t50_opensshportable_removeMethod (m : Nat) : List Nat → Option (List Nat)
  | [] => none
  | x :: xs => if x == m then some xs else none

/-- The answer of auth2_update_methods_lists. -/
inductive t50_opensshportable_Upd where
  | complete
  | part
  | fatal
  deriving DecidableEq, Repr

-- footing: F6
/-- auth2_update_methods_lists: remove the method from the front of every
list that starts with it; the first list that becomes empty completes
authentication at once (later lists are left as they were). found: some
list was updated. -/
def t50_opensshportable_update (m : Nat) (found : Bool) :
    List (List Nat) → List (List Nat) × t50_opensshportable_Upd
  | [] => ([], if found then t50_opensshportable_Upd.part else t50_opensshportable_Upd.fatal)
  | l :: ls =>
    match t50_opensshportable_removeMethod m l with
    | none =>
      match t50_opensshportable_update m found ls with
      | (ls', u) => (l :: ls', u)
    | some l' =>
      if l'.length == 0 then (l' :: ls, t50_opensshportable_Upd.complete)
      else
        match t50_opensshportable_update m true ls with
        | (ls', u) => (l' :: ls', u)

-- footing: F6
/-- A run of successful authentication methods with AuthenticationMethods
configured: a method no list allows is refused and changes nothing; an
allowed one updates the lists. true: authentication completed. -/
def t50_opensshportable_authRun : List (List Nat) → List Nat → Bool
  | _, [] => false
  | ls, m :: ms =>
    if !(t50_opensshportable_methodAllowed m ls) then t50_opensshportable_authRun ls ms
    else
      match t50_opensshportable_update m false ls with
      | (_, t50_opensshportable_Upd.complete) => true
      | (ls', t50_opensshportable_Upd.part) => t50_opensshportable_authRun ls' ms
      | (_, t50_opensshportable_Upd.fatal) => false

-- ===== 6. The outgoing sequence number =====

/-- 2^32: the sequence number is a u_int32_t. -/
def t50_opensshportable_seqMod : Nat := 4294967296

-- footing: F7
/-- One send: ++seqnr; a wrap to 0 during the initial key exchange
disconnects (none). -/
def t50_opensshportable_seqStep (initial : Bool) (s : Nat) : Option Nat :=
  if (s + 1) % t50_opensshportable_seqMod == 0 then
    (if initial then none else some 0)
  else some ((s + 1) % t50_opensshportable_seqMod)

-- footing: F7
/-- n sends in a row. -/
def t50_opensshportable_sendN (initial : Bool) : Nat → Nat → Option Nat
  | s, 0 => some s
  | s, n + 1 =>
    match t50_opensshportable_seqStep initial s with
    | some s' => t50_opensshportable_sendN initial s' n
    | none => none

/-- Several runs of sends, each under its own KEX_INITIAL flag (true for
the runs before the first key exchange completes). No send is a NEWKEYS
under strict key exchange: that reset to 0 is not modelled. -/
def t50_opensshportable_sendPhases : Nat → List (Bool × Nat) → Option Nat
  | s, [] => some s
  | s, (ini, n) :: rest =>
    match t50_opensshportable_sendN ini s n with
    | some s' => t50_opensshportable_sendPhases s' rest
    | none => none

namespace Result1

theorem t50_opensshportable_allow_users_required : ∀ (c : t50_opensshportable_Cfg) (mu : Nat → Int) (groups : List Nat) (mg : Nat → Nat → Bool), c.allowUsers ≠ [] → (∀ p ∈ c.allowUsers, mu p ≠ 1) → t50_opensshportable_allowedUser c mu groups mg ≠ t50_opensshportable_Res.allow := by
  intro c mu groups mg hne hall
  have key : ∀ ps : List Nat, t50_opensshportable_allowLoop mu ps =
      t50_opensshportable_Res.allow → ∃ p ∈ ps, mu p = 1 := by
    intro ps
    induction ps with
    | nil =>
        intro h
        simp [t50_opensshportable_allowLoop] at h
    | cons p ps ih =>
        intro h
        by_cases hneg : mu p < 0
        · simp [t50_opensshportable_allowLoop, hneg] at h
        · by_cases hone : mu p = 1
          · exact ⟨p, by simp, hone⟩
          · have hrec : t50_opensshportable_allowLoop mu ps =
                t50_opensshportable_Res.allow := by
              simpa [t50_opensshportable_allowLoop, hneg, hone] using h
            obtain ⟨q, hq, hmu⟩ := ih hrec
            exact ⟨q, by simp [hq], hmu⟩
  have hloop : t50_opensshportable_allowLoop mu c.allowUsers ≠
      t50_opensshportable_Res.allow := by
    intro h
    obtain ⟨p, hp, hmu⟩ := key c.allowUsers h
    exact hall p hp hmu
  have hlen : c.allowUsers.length > 0 := by
    cases hc : c.allowUsers with
    | nil => exact (hne hc).elim
    | cons => simp
  intro h
  unfold t50_opensshportable_allowedUser at h
  simp only [hlen, ↓reduceIte] at h
  cases hd : (if c.denyUsers.length > 0 then
      t50_opensshportable_denyLoop mu c.denyUsers
      else t50_opensshportable_Res.allow) with
  | allow =>
      cases ha : t50_opensshportable_allowLoop mu c.allowUsers with
      | allow => exact hloop ha
      | deny =>
          rw [hd, ha] at h
          cases h
      | fatal =>
          rw [hd, ha] at h
          cases h
  | deny =>
      rw [hd] at h
      cases h
  | fatal =>
      rw [hd] at h
      cases h

end Result1

namespace Result2

theorem t50_opensshportable_deny_users_append : ∀ (c : t50_opensshportable_Cfg) (mu : Nat → Int) (groups : List Nat) (mg : Nat → Nat → Bool) (p : Nat), t50_opensshportable_allowedUser ⟨c.denyUsers ++ [p], c.allowUsers, c.denyGroups, c.allowGroups⟩ mu groups mg = t50_opensshportable_Res.allow → t50_opensshportable_allowedUser c mu groups mg = t50_opensshportable_Res.allow := by
  intro c mu groups mg p h
  have key : ∀ (l : List Nat) (q : Nat),
      t50_opensshportable_denyLoop mu (l ++ [q]) = t50_opensshportable_Res.allow →
      t50_opensshportable_denyLoop mu l = t50_opensshportable_Res.allow := by
    intro l
    induction l with
    | nil =>
        intro q h
        rfl
    | cons a l ih =>
        intro q h
        change t50_opensshportable_denyLoop mu (a :: (l ++ [q])) =
          t50_opensshportable_Res.allow at h
        change t50_opensshportable_denyLoop mu (a :: l) =
          t50_opensshportable_Res.allow
        simp only [t50_opensshportable_denyLoop] at h ⊢
        by_cases ha : mu a < 0
        · simp [ha] at h
        · by_cases ha0 : mu a ≠ 0
          · simp [ha, ha0] at h
          · simp [ha, ha0] at h
            simpa only [ha, ha0, ↓reduceIte] using ih q h
  have hlen : (c.denyUsers ++ [p]).length > 0 := by
    simp
  simp only [t50_opensshportable_allowedUser, hlen, ↓reduceIte] at h
  cases hd : t50_opensshportable_denyLoop mu (c.denyUsers ++ [p]) with
  | allow =>
      rw [hd] at h
      have hd0 : t50_opensshportable_denyLoop mu c.denyUsers =
          t50_opensshportable_Res.allow := key c.denyUsers p hd
      by_cases hdn : c.denyUsers.length > 0
      · simpa only [t50_opensshportable_allowedUser, hdn, hd0, ↓reduceIte] using h
      · simpa only [t50_opensshportable_allowedUser, hdn, ↓reduceIte] using h
  | deny =>
      rw [hd] at h
      contradiction
  | fatal =>
      rw [hd] at h
      contradiction

end Result2

namespace Result3

theorem t50_opensshportable_deny_users_wins : ∀ (c : t50_opensshportable_Cfg) (mu : Nat → Int) (groups : List Nat) (mg : Nat → Nat → Bool) (p : Nat), p ∈ c.denyUsers → mu p ≠ 0 → t50_opensshportable_allowedUser c mu groups mg ≠ t50_opensshportable_Res.allow := by
  intro c mu groups mg p hp hmu
  have dl : ∀ (l : List Nat), p ∈ l → t50_opensshportable_denyLoop mu l ≠ t50_opensshportable_Res.allow := by
    intro l
    induction l with
    | nil =>
      intro h
      simp at h
    | cons q qs ih =>
      intro h
      unfold t50_opensshportable_denyLoop
      by_cases h1 : mu q < 0
      · simp [h1]
      · by_cases h2 : mu q = 0
        · have hpq : p ≠ q := by
            intro e
            apply hmu
            rw [e]
            exact h2
          have hq : p ∈ qs := by
            rcases List.mem_cons.mp h with e | e
            · exact absurd e hpq
            · exact e
          simpa [h1, h2] using ih hq
        · simp [h1, h2]
  have hl : c.denyUsers.length > 0 := List.length_pos_of_mem hp
  have key := dl c.denyUsers hp
  unfold t50_opensshportable_allowedUser
  generalize t50_opensshportable_denyLoop mu c.denyUsers = r at key ⊢
  cases r <;> simp_all

end Result3

end LhOpensshAllowUsersModel

namespace LhOpensshAllowUsersModel.Check

abbrev Input := t50_opensshportable_Cfg

def admitted (c : Input) (user : Nat) : Bool :=
  decide (t50_opensshportable_allowedUser c (fun p => if p = user then 1 else 0)
           [] (fun _ _ => false) = t50_opensshportable_Res.allow)

def compliant (c : Input) : Bool :=
  !admitted c 0 && c.allowUsers.any (admitted c)

theorem denied_never_admitted (c : Input) (user : Nat) (denied : user ∈ c.denyUsers) :
    admitted c user = false := by
  have h := Result3.t50_opensshportable_deny_users_wins c
    (fun p => if p = user then 1 else 0) [] (fun _ _ => false) user denied (by simp)
  exact decide_eq_false h

end LhOpensshAllowUsersModel.Check
