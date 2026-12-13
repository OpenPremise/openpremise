/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/etcd-raft-auth.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
39586527a39f7bc65a4c76a1e6a62bab32808214de17862e1bce9f6b1da14a43.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhEtcdRaftAuthModel

namespace EtcdRaftAuth

abbrev Key := Nat
abbrev Revision := Nat
abbrev Term := Nat
abbrev LogIndex := Nat

structure Permission where
  start : Nat
  stop : Nat

structure Role where
  name : String
  perms : List Permission

structure User where
  name : String
  roles : List String

structure AuthConfig where
  users : List User
  roles : List Role

structure AuthSnapshot where
  revision : Revision
  config : AuthConfig

structure Request where
  token : String
  user : String
  key : Key
  lease : Option Nat

structure AuthState where
  authEnabled : Bool
  revision : Revision
  current : AuthConfig
  history : List AuthSnapshot
  revokedTokens : List String
  revokedLeases : List Nat

def permissionAllows (p : Permission) (k : Key) : Bool :=
  decide (p.start ≤ k) && decide (k < p.stop)

def permsAllow (ps : List Permission) (k : Key) : Bool :=
  match ps with
  | [] => false
  | p :: rest => permissionAllows p k || permsAllow rest k

def stringIn (x : String) (xs : List String) : Bool :=
  match xs with
  | [] => false
  | y :: ys =>
      if (x == y) = true then
        true
      else
        stringIn x ys

def natIn (n : Nat) (ns : List Nat) : Bool :=
  match ns with
  | [] => false
  | m :: rest =>
      if (n == m) = true then
        true
      else
        natIn n rest

def rolesAllow (roles : List Role) (assigned : List String) (k : Key) : Bool :=
  match roles with
  | [] => false
  | r :: rest =>
      (stringIn r.name assigned && permsAllow r.perms k) ||
        rolesAllow rest assigned k

def rolesOf (users : List User) (userName : String) : List String :=
  match users with
  | [] => []
  | u :: rest =>
      if (u.name == userName) = true then
        u.roles
      else
        rolesOf rest userName

def AuthConfig.allows (cfg : AuthConfig) (userName : String) (k : Key) : Bool :=
  rolesAllow cfg.roles (rolesOf cfg.users userName) k

def lookupSnapshot (ss : List AuthSnapshot) (rev : Revision) : Option AuthConfig :=
  match ss with
  | [] => none
  | snap :: rest =>
      if (snap.revision == rev) = true then
        some snap.config
      else
        lookupSnapshot rest rev

def pinnedAllows (ss : List AuthSnapshot) (pin : Revision) (userName : String) (k : Key) : Option Bool :=
  match lookupSnapshot ss pin with
  | none => none
  | some cfg => some (AuthConfig.allows cfg userName k)

def tokenValid (s : AuthState) (req : Request) : Bool :=
  !(stringIn req.token s.revokedTokens)

def leaseValid (s : AuthState) (req : Request) : Bool :=
  match req.lease with
  | none => true
  | some n => !(natIn n s.revokedLeases)

def credentialValid (s : AuthState) (req : Request) : Bool :=
  tokenValid s req && leaseValid s req

def authorized (s : AuthState) (req : Request) : Bool :=
  if s.authEnabled = true then
    credentialValid s req && AuthConfig.allows s.current req.user req.key
  else
    true

def removeString (target : String) (xs : List String) : List String :=
  match xs with
  | [] => []
  | x :: rest =>
      if (x == target) = true then
        removeString target rest
      else
        x :: removeString target rest

def revokeUsers (users : List User) (userName roleName : String) : List User :=
  match users with
  | [] => []
  | u :: rest =>
      let u' : User :=
        if (u.name == userName) = true then
          { name := u.name
            roles := removeString roleName u.roles }
        else
          u
      u' :: revokeUsers rest userName roleName

def revokeUserRole (cfg : AuthConfig) (userName roleName : String) : AuthConfig :=
  { users := revokeUsers cfg.users userName roleName
    roles := cfg.roles }

structure LogEntry where
  term : Term
  revision : Revision
  payload : String

structure RaftState where
  term : Term
  log : List LogEntry
  commit : LogIndex

inductive RaftEvent where
  | observeTerm (newTerm : Term)
  | append (entries : List LogEntry)
  | commitTo (index : LogIndex)

def raftStep (s : RaftState) (e : RaftEvent) : RaftState :=
  match e with
  | RaftEvent.observeTerm newTerm =>
      { s with term := max s.term newTerm }
  | RaftEvent.append entries =>
      { s with log := s.log ++ entries }
  | RaftEvent.commitTo index =>
      { s with commit := max s.commit (min index s.log.length) }

def runRaft (s : RaftState) (es : List RaftEvent) : RaftState :=
  match es with
  | [] => s
  | e :: rest => runRaft (raftStep s e) rest

inductive Prefix {α : Type} : List α → List α → Prop where
  | nil (ys : List α) : Prefix [] ys
  | cons (x : α) {xs ys : List α} :
      Prefix xs ys → Prefix (x :: xs) (x :: ys)

inductive AuthEvent where
  | installSnapshot (revision : Revision) (config : AuthConfig)
  | revokeToken (token : String)
  | revokeLease (lease : Nat)
  | setEnabled (enabled : Bool)

def AuthEvent.preservesPin (pin : Revision) (e : AuthEvent) : Prop :=
  match e with
  | AuthEvent.installSnapshot rev _ => rev ≠ pin
  | AuthEvent.revokeToken _ => True
  | AuthEvent.revokeLease _ => True
  | AuthEvent.setEnabled _ => True

def historyStep (ss : List AuthSnapshot) (e : AuthEvent) : List AuthSnapshot :=
  match e with
  | AuthEvent.installSnapshot rev cfg =>
      let snap : AuthSnapshot :=
        { revision := rev
          config := cfg }
      ss ++ [snap]
  | AuthEvent.revokeToken _ => ss
  | AuthEvent.revokeLease _ => ss
  | AuthEvent.setEnabled _ => ss

def runAuthHistory (ss : List AuthSnapshot) (es : List AuthEvent) : List AuthSnapshot :=
  match es with
  | [] => ss
  | e :: rest => runAuthHistory (historyStep ss e) rest

def authStep (s : AuthState) (e : AuthEvent) : AuthState :=
  match e with
  | AuthEvent.installSnapshot rev cfg =>
      { s with
        revision := max s.revision rev
        current := cfg
        history := historyStep s.history (AuthEvent.installSnapshot rev cfg) }
  | AuthEvent.revokeToken token =>
      { s with revokedTokens := token :: s.revokedTokens }
  | AuthEvent.revokeLease lease =>
      { s with revokedLeases := lease :: s.revokedLeases }
  | AuthEvent.setEnabled enabled =>
      { s with authEnabled := enabled }

def runAuth (s : AuthState) (es : List AuthEvent) : AuthState :=
  match es with
  | [] => s
  | e :: rest => runAuth (authStep s e) rest

end EtcdRaftAuth

namespace Result1

private theorem permsAllow_sound
    (ps : List EtcdRaftAuth.Permission) (k : EtcdRaftAuth.Key)
    (h : EtcdRaftAuth.permsAllow ps k = true) :
    ∃ p : EtcdRaftAuth.Permission, p ∈ ps ∧ p.start ≤ k ∧ k < p.stop := by
  induction ps with
  | nil => simp [EtcdRaftAuth.permsAllow] at h
  | cons p rest ih =>
      simp only [EtcdRaftAuth.permsAllow, Bool.or_eq_true] at h
      cases h with
      | inl hp =>
          have hbounds : p.start ≤ k ∧ k < p.stop := by
            simpa [EtcdRaftAuth.permissionAllows] using hp
          exact ⟨p, by simp, hbounds.1, hbounds.2⟩
      | inr hrest =>
          have hex := ih hrest
          cases hex with
          | intro q hq =>
              cases hq with
              | intro hqMem hqTail =>
                  cases hqTail with
                  | intro hqStart hqStop =>
                      exact ⟨q, by simp [hqMem], hqStart, hqStop⟩

private theorem stringIn_true_mem {x : String} {xs : List String}
    (h : EtcdRaftAuth.stringIn x xs = true) : x ∈ xs := by
  induction xs with
  | nil => simp [EtcdRaftAuth.stringIn] at h
  | cons y ys ih =>
      by_cases hxy : (x == y) = true
      · have heq : x = y := eq_of_beq hxy
        subst y
        simp
      · have h' : EtcdRaftAuth.stringIn x ys = true := by
          simpa [EtcdRaftAuth.stringIn, hxy] using h
        have hmem : x ∈ ys := ih h'
        simp [hmem]

private theorem exists_user_of_stringIn_rolesOf
    (users : List EtcdRaftAuth.User) (userName x : String)
    (h : EtcdRaftAuth.stringIn x (EtcdRaftAuth.rolesOf users userName) = true) :
    ∃ u : EtcdRaftAuth.User, u ∈ users ∧ u.name = userName ∧ x ∈ u.roles := by
  induction users with
  | nil =>
      simp [EtcdRaftAuth.rolesOf, EtcdRaftAuth.stringIn] at h
  | cons u rest ih =>
      by_cases hu : (u.name == userName) = true
      · have h' : EtcdRaftAuth.stringIn x u.roles = true := by
          simpa [EtcdRaftAuth.rolesOf, hu] using h
        have hname : u.name = userName := eq_of_beq hu
        have hmem : x ∈ u.roles := stringIn_true_mem h'
        exact ⟨u, by simp, hname, hmem⟩
      · have h' :
            EtcdRaftAuth.stringIn x (EtcdRaftAuth.rolesOf rest userName) = true := by
          simpa [EtcdRaftAuth.rolesOf, hu] using h
        have hexu := ih h'
        cases hexu with
        | intro v hv =>
            cases hv with
            | intro hvMem hvTail =>
                cases hvTail with
                | intro hvName hvRoles =>
                    exact ⟨v, by simp [hvMem], hvName, hvRoles⟩

private theorem rolesAllow_sound
    (roles : List EtcdRaftAuth.Role) (assigned : List String) (k : EtcdRaftAuth.Key)
    (h : EtcdRaftAuth.rolesAllow roles assigned k = true) :
    ∃ r : EtcdRaftAuth.Role, r ∈ roles ∧ EtcdRaftAuth.stringIn r.name assigned = true ∧
      ∃ p : EtcdRaftAuth.Permission, p ∈ r.perms ∧ p.start ≤ k ∧ k < p.stop := by
  induction roles with
  | nil => simp [EtcdRaftAuth.rolesAllow] at h
  | cons r rest ih =>
      simp only [EtcdRaftAuth.rolesAllow, Bool.or_eq_true, Bool.and_eq_true] at h
      cases h with
      | inl hhead =>
          have hexp := permsAllow_sound r.perms k hhead.2
          cases hexp with
          | intro p hp =>
              cases hp with
              | intro hpMem hpTail =>
                  cases hpTail with
                  | intro hpStart hpStop =>
                      exact ⟨r, by simp, hhead.1, p, hpMem, hpStart, hpStop⟩
      | inr hrest =>
          have hexr := ih hrest
          cases hexr with
          | intro r' hr' =>
              cases hr' with
              | intro hr'Mem hr'Tail =>
                  cases hr'Tail with
                  | intro hr'Name hr'Perms =>
                      cases hr'Perms with
                      | intro p hp =>
                          cases hp with
                          | intro hpMem hpTail =>
                              cases hpTail with
                              | intro hpStart hpStop =>
                                  exact ⟨r', by simp [hr'Mem], hr'Name, p, hpMem, hpStart, hpStop⟩

private theorem allows_sound
    (cfg : EtcdRaftAuth.AuthConfig) (userName : String) (k : EtcdRaftAuth.Key)
    (h : EtcdRaftAuth.AuthConfig.allows cfg userName k = true) :
    ∃ u : EtcdRaftAuth.User, u ∈ cfg.users ∧ u.name = userName ∧
      ∃ r : EtcdRaftAuth.Role, r ∈ cfg.roles ∧ r.name ∈ u.roles ∧
        ∃ p : EtcdRaftAuth.Permission, p ∈ r.perms ∧ p.start ≤ k ∧ k < p.stop := by
  unfold EtcdRaftAuth.AuthConfig.allows at h
  have hexr := rolesAllow_sound cfg.roles (EtcdRaftAuth.rolesOf cfg.users userName) k h
  cases hexr with
  | intro r hr =>
      cases hr with
      | intro hrMem hrTail =>
          cases hrTail with
          | intro hrName hrPerms =>
              have hexu :=
                exists_user_of_stringIn_rolesOf cfg.users userName r.name hrName
              cases hexu with
              | intro u hu =>
                  cases hu with
                  | intro huMem huTail =>
                      cases huTail with
                      | intro huName huRoleMem =>
                          cases hrPerms with
                          | intro p hp =>
                              cases hp with
                              | intro hpMem hpTail =>
                                  cases hpTail with
                                  | intro hpStart hpStop =>
                                      exact
                                        ⟨u, huMem, huName, r, hrMem, huRoleMem,
                                          p, hpMem, hpStart, hpStop⟩

theorem authorized_enabled_sound (s : EtcdRaftAuth.AuthState) (req : EtcdRaftAuth.Request) (henabled : s.authEnabled = true) (hauth : EtcdRaftAuth.authorized s req = true) : EtcdRaftAuth.credentialValid s req = true ∧ ∃ u : EtcdRaftAuth.User, u ∈ s.current.users ∧ u.name = req.user ∧ ∃ r : EtcdRaftAuth.Role, r ∈ s.current.roles ∧ r.name ∈ u.roles ∧ ∃ p : EtcdRaftAuth.Permission, p ∈ r.perms ∧ p.start ≤ req.key ∧ req.key < p.stop := by
  have hparts :
      EtcdRaftAuth.credentialValid s req = true ∧
        EtcdRaftAuth.AuthConfig.allows s.current req.user req.key = true := by
    simpa [EtcdRaftAuth.authorized, henabled, Bool.and_eq_true] using hauth
  exact ⟨hparts.1, allows_sound s.current req.user req.key hparts.2⟩

end Result1

namespace Result2

private theorem stringIn_eq_true_of_mem {x : String} {xs : List String}
    (h : x ∈ xs) : EtcdRaftAuth.stringIn x xs = true := by
  induction xs with
  | nil => simp at h
  | cons y ys ih =>
      by_cases hxy : x = y
      · subst y
        simp [EtcdRaftAuth.stringIn]
      · have hmem : x ∈ ys := (List.mem_cons.mp h).resolve_left hxy
        have hbeq : (x == y) = false := by simp [hxy]
        simp [EtcdRaftAuth.stringIn, hbeq, ih hmem]

private theorem natIn_eq_true_of_mem {n : Nat} {ns : List Nat}
    (h : n ∈ ns) : EtcdRaftAuth.natIn n ns = true := by
  induction ns with
  | nil => simp at h
  | cons m ms ih =>
      by_cases hnm : n = m
      · subst m
        simp [EtcdRaftAuth.natIn]
      · have hmem : n ∈ ms := (List.mem_cons.mp h).resolve_left hnm
        have hbeq : (n == m) = false := by simp [hnm]
        simp [EtcdRaftAuth.natIn, hbeq, ih hmem]

theorem authorized_revoked_credential_denied (s : EtcdRaftAuth.AuthState) (req : EtcdRaftAuth.Request) (henabled : s.authEnabled = true) (hrevoked : req.token ∈ s.revokedTokens ∨ ∃ n : Nat, req.lease = some n ∧ n ∈ s.revokedLeases) : EtcdRaftAuth.authorized s req = false := by
  have hcred : EtcdRaftAuth.credentialValid s req = false := by
    rcases hrevoked with htok | ⟨n, hlease, hn⟩
    · have h := stringIn_eq_true_of_mem htok
      simp [EtcdRaftAuth.credentialValid, EtcdRaftAuth.tokenValid, h]
    · have h := natIn_eq_true_of_mem hn
      simp [EtcdRaftAuth.credentialValid, EtcdRaftAuth.leaseValid, hlease, h]
  simp [EtcdRaftAuth.authorized, henabled, hcred]

end Result2

namespace Result3

theorem permsAllow_range_containment (inner outer : List EtcdRaftAuth.Permission) (k : EtcdRaftAuth.Key) (hsub : ∀ p : EtcdRaftAuth.Permission, p ∈ inner → ∃ q : EtcdRaftAuth.Permission, q ∈ outer ∧ q.start ≤ p.start ∧ p.stop ≤ q.stop) (hallow : EtcdRaftAuth.permsAllow inner k = true) : EtcdRaftAuth.permsAllow outer k = true := by
  have exists_allowed_of_permsAllow :
      ∀ ps : List EtcdRaftAuth.Permission,
        EtcdRaftAuth.permsAllow ps k = true →
          ∃ p : EtcdRaftAuth.Permission,
            p ∈ ps ∧ EtcdRaftAuth.permissionAllows p k = true := by
    intro ps
    induction ps with
    | nil =>
        intro h
        simp [EtcdRaftAuth.permsAllow] at h
    | cons p ps ih =>
        intro h
        cases hp : EtcdRaftAuth.permissionAllows p k with
        | false =>
            have hrest : EtcdRaftAuth.permsAllow ps k = true := by
              simpa [EtcdRaftAuth.permsAllow, hp] using h
            obtain ⟨q, hq_mem, hq_allow⟩ := ih hrest
            exact ⟨q, by simp [hq_mem], hq_allow⟩
        | true =>
            exact ⟨p, by simp, hp⟩
  have permsAllow_of_mem :
      ∀ (ps : List EtcdRaftAuth.Permission) (q : EtcdRaftAuth.Permission),
        q ∈ ps → EtcdRaftAuth.permissionAllows q k = true →
          EtcdRaftAuth.permsAllow ps k = true := by
    intro ps
    induction ps with
    | nil =>
        intro q hq
        simp at hq
    | cons p ps ih =>
        intro q hq hq_allow
        simp only [List.mem_cons] at hq
        rcases hq with rfl | hq
        · simp [EtcdRaftAuth.permsAllow, hq_allow]
        · have hrest : EtcdRaftAuth.permsAllow ps k = true :=
            ih q hq hq_allow
          simp [EtcdRaftAuth.permsAllow, hrest]
  obtain ⟨p, hp_mem, hp_allow⟩ :=
    exists_allowed_of_permsAllow inner hallow
  obtain ⟨q, hq_mem, hq_start, hq_stop⟩ := hsub p hp_mem
  apply permsAllow_of_mem outer q hq_mem
  have hp_range : p.start ≤ k ∧ k < p.stop := by
    by_cases h₁ : p.start ≤ k
    · by_cases h₂ : k < p.stop
      · exact ⟨h₁, h₂⟩
      · simp [EtcdRaftAuth.permissionAllows, h₁, h₂] at hp_allow
    · simp [EtcdRaftAuth.permissionAllows, h₁] at hp_allow
  have hq_start' : q.start ≤ k := Nat.le_trans hq_start hp_range.1
  have hq_stop' : k < q.stop := Nat.lt_of_lt_of_le hp_range.2 hq_stop
  simp [EtcdRaftAuth.permissionAllows, hq_start', hq_stop']

end Result3

namespace Result4

private theorem stringIn_removeString_aux {target x : String} (xs : List String) :
    EtcdRaftAuth.stringIn x (EtcdRaftAuth.removeString target xs) = true →
      EtcdRaftAuth.stringIn x xs = true := by
  induction xs with
  | nil =>
      intro h
      simp [EtcdRaftAuth.removeString, EtcdRaftAuth.stringIn] at h
  | cons y ys ih =>
      intro h
      by_cases hy : (y == target) = true
      · have h' : EtcdRaftAuth.stringIn x (EtcdRaftAuth.removeString target ys) = true := by
          simpa [EtcdRaftAuth.removeString, hy] using h
        have hys : EtcdRaftAuth.stringIn x ys = true := ih h'
        by_cases hxy : (x == y) = true
        · simp [EtcdRaftAuth.stringIn, hxy]
        · simp [EtcdRaftAuth.stringIn, hxy, hys]
      · by_cases hxy : (x == y) = true
        · simp [EtcdRaftAuth.stringIn, hxy]
        · have h' : EtcdRaftAuth.stringIn x (EtcdRaftAuth.removeString target ys) = true := by
            simpa [EtcdRaftAuth.removeString, hy, EtcdRaftAuth.stringIn, hxy] using h
          have hys : EtcdRaftAuth.stringIn x ys = true := ih h'
          simp [EtcdRaftAuth.stringIn, hxy, hys]

private theorem rolesAllow_removeString_aux
    (roles : List EtcdRaftAuth.Role) (assigned : List String)
    (k : EtcdRaftAuth.Key) (roleName : String) :
    EtcdRaftAuth.rolesAllow roles (EtcdRaftAuth.removeString roleName assigned) k = true →
      EtcdRaftAuth.rolesAllow roles assigned k = true := by
  induction roles with
  | nil =>
      intro h
      simp [EtcdRaftAuth.rolesAllow] at h
  | cons r rest ih =>
      intro h
      simp only [EtcdRaftAuth.rolesAllow, Bool.or_eq_true, Bool.and_eq_true] at h ⊢
      cases h with
      | inl hr =>
          exact Or.inl ⟨stringIn_removeString_aux assigned hr.1, hr.2⟩
      | inr hrest =>
          exact Or.inr (ih hrest)

private theorem rolesOf_revokeUsers_aux (users : List EtcdRaftAuth.User)
    (userName roleName : String) :
    EtcdRaftAuth.rolesOf (EtcdRaftAuth.revokeUsers users userName roleName) userName =
      EtcdRaftAuth.removeString roleName (EtcdRaftAuth.rolesOf users userName) := by
  induction users with
  | nil => rfl
  | cons u rest ih =>
      by_cases hu : (u.name == userName) = true
      · simp [EtcdRaftAuth.revokeUsers, EtcdRaftAuth.rolesOf, hu]
      · simp [EtcdRaftAuth.revokeUsers, EtcdRaftAuth.rolesOf, hu, ih]

theorem rbac_allows_revoke_role_antitone (cfg : EtcdRaftAuth.AuthConfig) (userName roleName : String) (k : EtcdRaftAuth.Key) (h : EtcdRaftAuth.AuthConfig.allows (EtcdRaftAuth.revokeUserRole cfg userName roleName) userName k = true) : EtcdRaftAuth.AuthConfig.allows cfg userName k = true := by
  change EtcdRaftAuth.rolesAllow cfg.roles
    (EtcdRaftAuth.rolesOf (EtcdRaftAuth.revokeUsers cfg.users userName roleName) userName) k = true at h
  change EtcdRaftAuth.rolesAllow cfg.roles (EtcdRaftAuth.rolesOf cfg.users userName) k = true
  rw [rolesOf_revokeUsers_aux] at h
  exact rolesAllow_removeString_aux cfg.roles
    (EtcdRaftAuth.rolesOf cfg.users userName) k roleName h

end Result4

end LhEtcdRaftAuthModel

namespace LhEtcdRaftAuthModel.Check

open EtcdRaftAuth

abbrev Input := AuthState × Request × Revision

def compliant (i : Input) : Bool :=
  i.1.authEnabled && decide (i.1.revision = i.2.2) && authorized i.1 i.2.1

theorem revocation_blocks (s : AuthState) (r : Request) (rev : Revision)
    (bad : r.token ∈ s.revokedTokens ∨ ∃ n, r.lease = some n ∧ n ∈ s.revokedLeases) :
    compliant (s, r, rev) = false := by
  by_cases ha : s.authEnabled = true
  · simp [compliant, Result2.authorized_revoked_credential_denied s r ha bad]
  · simp [compliant, ha]

end LhEtcdRaftAuthModel.Check
