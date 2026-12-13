/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model top50/requests.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
4557a261e4ddebf480f02f2c450cb53d927f5e3d7b5544a67e9f5b87d667be8f.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhRequestsRedirectAuthModel

-- Model of psf/requests 2.32.3 (commit 0e322af8): how a Session follows
-- redirects without leaking credentials, and how it decides which proxy
-- applies to a URL.
--
--   * SessionRedirectMixin.resolve_redirects (src/requests/sessions.py):
--     one loop iteration per redirect response: the max_redirects check on
--     the history, rebuild_method, the body purge for codes other than 307
--     and 308, and rebuild_auth, which drops Authorization when
--     should_strip_auth says the new URL is another origin.
--   * should_bypass_proxies (src/requests/utils.py): the no_proxy list,
--     suffix match of hostname or hostname:port, CIDR or exact match for an
--     IPv4 host.
--   * select_proxy: the four proxy keys in priority order.
-- A URL is already parsed: scheme (0 http, 1 https, other numbers other
-- schemes), hostname, port. Relative locations, fragments, cookies, proxies
-- headers and netrc (trust_env) are left out of the redirect model.

structure t50_requests_Url where
  scheme : Nat
  host : Nat
  port : Option Nat
  deriving DecidableEq, Repr

/-- DEFAULT_PORTS.get(scheme). -/
def t50_requests_defaultPort (scheme : Nat) : Option Nat :=
  if scheme = 0 then some 80 else if scheme = 1 then some 443 else none

-- footing: F1
/-- should_strip_auth. -/
def t50_requests_shouldStrip (o n : t50_requests_Url) : Bool :=
  if o.host ≠ n.host then true
  else if o.scheme = 0 && (o.port == some 80 || o.port == none) && n.scheme = 1 && (n.port == some 443 || n.port == none) then false
  else if o.scheme = n.scheme && (o.port == t50_requests_defaultPort o.scheme || o.port == none)
      && (n.port == t50_requests_defaultPort o.scheme || n.port == none) then false
  else o.port != n.port || o.scheme != n.scheme

/-- A prepared request: URL, method (0 GET, 1 POST, 2 HEAD, others), whether
it carries the Authorization header, whether it has a body. -/
structure t50_requests_Req where
  url : t50_requests_Url
  method : Nat
  auth : Bool
  body : Bool
  deriving DecidableEq, Repr

/-- A redirect response: status code and the (resolved) location. -/
structure t50_requests_Hop where
  status : Nat
  loc : t50_requests_Url
  deriving DecidableEq, Repr

-- footing: F4
/-- rebuild_method: 303 and 302 turn anything but HEAD into GET; 301 turns
POST into GET. -/
def t50_requests_rebuildMethod (m status : Nat) : Nat :=
  let m1 := if status = 303 && m ≠ 2 then 0 else m
  let m2 := if status = 302 && m1 ≠ 2 then 0 else m1
  if status = 301 && m2 = 1 then 0 else m2

-- footing: F2, F3
/-- One redirect: the new URL, rebuild_method, the body purge unless 307 or
308, and rebuild_auth (the previous request's URL against the new one). -/
def t50_requests_step (r : t50_requests_Req) (h : t50_requests_Hop) : t50_requests_Req :=
  { url := h.loc,
    method := t50_requests_rebuildMethod r.method h.status,
    body := if h.status = 307 || h.status = 308 then r.body else false,
    auth := r.auth && !(t50_requests_shouldStrip r.url h.loc) }

-- footing: F2
/-- resolve_redirects: k is len(resp.history) at the check; none is
TooManyRedirects; otherwise the requests sent, in order. -/
def t50_requests_resolve (maxR k : Nat) (r : t50_requests_Req) : List t50_requests_Hop → Option (List t50_requests_Req)
  | [] => some []
  | h :: hs =>
      if maxR ≤ k then none
      else
        match t50_requests_resolve maxR (k + 1) (t50_requests_step r h) hs with
        | some rs => some (t50_requests_step r h :: rs)
        | none => none

-- ------------------------------------------------------------ no_proxy

/-- a is a prefix of b. -/
def t50_requests_prefixOf : List Nat → List Nat → Bool
  | [], _ => true
  | _ :: _, [] => false
  | x :: xs, y :: ys => x == y && t50_requests_prefixOf xs ys

/-- str.endswith. -/
def t50_requests_endsWith (s e : List Nat) : Bool :=
  t50_requests_prefixOf e.reverse s.reverse

/-- hostname, plus ":" and the port when there is one. -/
def t50_requests_hostWithPort (host : List Nat) : Option (List Nat) → List Nat
  | none => host
  | some p => host ++ 58 :: p

-- footing: F5
/-- The hostname branch of should_bypass_proxies over the no_proxy entries
(empty entries skipped): bypass on the first entry that ends the hostname
or hostname:port. -/
def t50_requests_bypassName (host : List Nat) (port : Option (List Nat)) : List (List Nat) → Bool
  | [] => false
  | e :: es =>
      if e.isEmpty then t50_requests_bypassName host port es
      else if t50_requests_endsWith host e || t50_requests_endsWith (t50_requests_hostWithPort host port) e then true
      else t50_requests_bypassName host port es

/-- A no_proxy entry as the IPv4 branch reads it: a CIDR network (address
bits and prefix length) or a plain address. -/
inductive t50_requests_IpEntry where
  | cidr (net : List Bool) (bits : Nat)
  | exact (ip : List Bool)
  deriving DecidableEq, Repr

-- footing: F6
/-- address_in_network: the address and the network agree on the first
bits bits. -/
def t50_requests_inNet (ip net : List Bool) (bits : Nat) : Bool :=
  ip.take bits == net.take bits

-- footing: F5
/-- The IPv4 branch of should_bypass_proxies. -/
def t50_requests_bypassIp (ip : List Bool) : List t50_requests_IpEntry → Bool
  | [] => false
  | t50_requests_IpEntry.cidr net bits :: es =>
      if t50_requests_inNet ip net bits then true else t50_requests_bypassIp ip es
  | t50_requests_IpEntry.exact a :: es =>
      if ip == a then true else t50_requests_bypassIp ip es

-- ------------------------------------------------------------ proxies

/-- A key of the proxies dictionary: scheme://host, scheme, all://host,
all. -/
inductive t50_requests_PKey where
  | schemeHost (s h : Nat)
  | scheme (s : Nat)
  | allHost (h : Nat)
  | all
  deriving DecidableEq, Repr

def t50_requests_lookupP (k : t50_requests_PKey) : List (t50_requests_PKey × Nat) → Option Nat
  | [] => none
  | (a, v) :: rest => if a = k then some v else t50_requests_lookupP k rest

/-- The proxy_keys loop: the first key present wins (break). -/
def t50_requests_firstKey (ps : List (t50_requests_PKey × Nat)) : List t50_requests_PKey → Option Nat
  | [] => none
  | k :: ks =>
      match t50_requests_lookupP k ps with
      | some p => some p
      | none => t50_requests_firstKey ps ks

-- footing: F7
/-- select_proxy: without a hostname, the scheme then all; with one, the
four keys in priority order. -/
def t50_requests_selectProxy (s : Nat) (host : Option Nat) (ps : List (t50_requests_PKey × Nat)) : Option Nat :=
  match host with
  | none =>
      match t50_requests_lookupP (t50_requests_PKey.scheme s) ps with
      | some p => some p
      | none => t50_requests_lookupP t50_requests_PKey.all ps
  | some h =>
      t50_requests_firstKey ps [t50_requests_PKey.schemeHost s h, t50_requests_PKey.scheme s,
        t50_requests_PKey.allHost h, t50_requests_PKey.all]

namespace Result1

theorem t50_requests_auth_stays_on_host : ∀ (m : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop) (rs : List t50_requests_Req) (x : t50_requests_Req), t50_requests_resolve m 0 r hs = some rs → x ∈ rs → x.auth = true → x.url.host = r.url.host := by
  intro m r hs rs x hres hmem hauth
  have strip_host : ∀ (o n : t50_requests_Url), t50_requests_shouldStrip o n = false → n.host = o.host := by
    intro o n hstrip
    by_cases h : o.host = n.host
    · exact h.symm
    · simp [t50_requests_shouldStrip, h] at hstrip
  have step_auth : ∀ (r : t50_requests_Req) (h : t50_requests_Hop),
      (t50_requests_step r h).auth = true →
        r.auth = true ∧ t50_requests_shouldStrip r.url h.loc = false := by
    intro r h ha
    change r.auth && !(t50_requests_shouldStrip r.url h.loc) = true at ha
    cases hr : r.auth <;> cases hs : t50_requests_shouldStrip r.url h.loc <;>
      simp_all
  have main : ∀ (m k : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop)
      (rs : List t50_requests_Req) (x : t50_requests_Req),
      t50_requests_resolve m k r hs = some rs → x ∈ rs → x.auth = true →
        x.url.host = r.url.host ∧ r.auth = true := by
    intro m k r hs
    induction hs generalizing k r with
    | nil =>
        intro rs x hres hmem _hauth
        simp [t50_requests_resolve] at hres
        subst rs
        simp at hmem
    | cons h hs ih =>
        intro rs x hres hmem hauth
        by_cases hmax : m ≤ k
        · simp [t50_requests_resolve, hmax] at hres
        · cases htail : t50_requests_resolve m (k + 1) (t50_requests_step r h) hs with
          | none =>
              simp [t50_requests_resolve, hmax, htail] at hres
          | some rs' =>
              have hEq : rs = t50_requests_step r h :: rs' := by
                simpa [t50_requests_resolve, hmax, htail] using hres.symm
              subst rs
              simp only [List.mem_cons] at hmem
              rcases hmem with rfl | hmem
              · obtain ⟨hra, hstrip⟩ := step_auth r h hauth
                have hh := strip_host r.url h.loc hstrip
                constructor
                · change h.loc.host = r.url.host
                  exact hh
                · exact hra
              · have hrec := ih (k + 1) (t50_requests_step r h) rs' x htail hmem hauth
                obtain ⟨hxh, hsa⟩ := hrec
                obtain ⟨hra, hstrip⟩ := step_auth r h hsa
                have hh := strip_host r.url h.loc hstrip
                change x.url.host = h.loc.host at hxh
                exact ⟨hxh.trans hh, hra⟩
  exact (main m 0 r hs rs x hres hmem hauth).1

end Result1

namespace Result2

theorem t50_requests_no_auth_on_downgrade : ∀ (m : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop) (rs : List t50_requests_Req) (x : t50_requests_Req), t50_requests_resolve m 0 r hs = some rs → x ∈ rs → x.auth = true → x.url.scheme = r.url.scheme ∨ (r.url.scheme = 0 ∧ x.url.scheme = 1) := by
  have strip_ok : ∀ (o n : t50_requests_Url),
      t50_requests_shouldStrip o n = false →
      n.scheme = o.scheme ∨ (o.scheme = 0 ∧ n.scheme = 1) := by
    intro o n h
    unfold t50_requests_shouldStrip at h
    split at h
    · simp at h
    · split at h
      · simp_all <;> omega
      · split at h
        · simp_all <;> omega
        · simp_all <;> omega

  have step_auth_strip : ∀ (r : t50_requests_Req) (h : t50_requests_Hop),
      (t50_requests_step r h).auth = true →
      r.auth = true ∧ t50_requests_shouldStrip r.url h.loc = false := by
    intro r h ha
    simpa [t50_requests_step] using ha

  have step_auth : ∀ (r : t50_requests_Req) (h : t50_requests_Hop),
      (t50_requests_step r h).auth = true → r.auth = true := by
    intro r h ha
    exact (step_auth_strip r h ha).1

  have step_rel : ∀ (r : t50_requests_Req) (h : t50_requests_Hop),
      (t50_requests_step r h).auth = true →
      (t50_requests_step r h).url.scheme = r.url.scheme ∨
        (r.url.scheme = 0 ∧ (t50_requests_step r h).url.scheme = 1) := by
    intro r h ha
    have hs := strip_ok r.url h.loc (step_auth_strip r h ha).2
    simpa [t50_requests_step] using hs

  have auth_back : ∀ (m k : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop)
      (rs : List t50_requests_Req) (x : t50_requests_Req),
      t50_requests_resolve m k r hs = some rs → x ∈ rs → x.auth = true → r.auth = true := by
    intro m k r hs
    induction hs generalizing k r with
    | nil =>
        intro rs x hres hmem hxa
        simp [t50_requests_resolve] at hres
        subst rs
        simp at hmem
    | cons h hs ih =>
        intro rs x hres hmem hxa
        unfold t50_requests_resolve at hres
        split at hres
        · simp at hres
        · cases hr : t50_requests_resolve m (k + 1) (t50_requests_step r h) hs with
          | none => simp [hr] at hres
          | some rs' =>
              simp [hr] at hres
              subst rs
              simp only [List.mem_cons] at hmem
              rcases hmem with rfl | hmem
              · exact step_auth r h hxa
              · have hsa : (t50_requests_step r h).auth = true :=
                  ih (k + 1) (t50_requests_step r h) rs' x hr hmem hxa
                exact step_auth r h hsa

  have rel_trans : ∀ (a b c : t50_requests_Url),
      (b.scheme = a.scheme ∨ (a.scheme = 0 ∧ b.scheme = 1)) →
      (c.scheme = b.scheme ∨ (b.scheme = 0 ∧ c.scheme = 1)) →
      c.scheme = a.scheme ∨ (a.scheme = 0 ∧ c.scheme = 1) := by
    intro a b c hab hbc
    rcases hab with h | ⟨ha, hb⟩
    · rcases hbc with h' | ⟨hb', hc⟩
      · exact Or.inl (h'.trans h)
      · exact Or.inr ⟨by omega, hc⟩
    · rcases hbc with h' | ⟨hb', hc⟩
      · exact Or.inr ⟨ha, by omega⟩
      · omega

  have main : ∀ (m k : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop)
      (rs : List t50_requests_Req) (x : t50_requests_Req),
      t50_requests_resolve m k r hs = some rs → x ∈ rs → x.auth = true →
      x.url.scheme = r.url.scheme ∨ (r.url.scheme = 0 ∧ x.url.scheme = 1) := by
    intro m k r hs
    induction hs generalizing k r with
    | nil =>
        intro rs x hres hmem hxa
        simp [t50_requests_resolve] at hres
        subst rs
        simp at hmem
    | cons h hs ih =>
        intro rs x hres hmem hxa
        unfold t50_requests_resolve at hres
        split at hres
        · simp at hres
        · cases hr : t50_requests_resolve m (k + 1) (t50_requests_step r h) hs with
          | none => simp [hr] at hres
          | some rs' =>
              simp [hr] at hres
              subst rs
              simp only [List.mem_cons] at hmem
              rcases hmem with rfl | hmem
              · exact step_rel r h hxa
              · have hsa : (t50_requests_step r h).auth = true :=
                  auth_back m (k + 1) (t50_requests_step r h) hs rs' x hr hmem hxa
                have h1 := step_rel r h hsa
                have h2 := ih (k + 1) (t50_requests_step r h) rs' x hr hmem hxa
                exact rel_trans r.url (t50_requests_step r h).url x.url h1 h2

  intro m r hs rs x hres hmem hxa
  exact main m 0 r hs rs x hres hmem hxa

end Result2

namespace Result3

theorem t50_requests_same_url_keeps_auth : ∀ (m : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop) (rs : List t50_requests_Req) (x : t50_requests_Req), hs.all (fun h => h.loc == r.url) = true → t50_requests_resolve m 0 r hs = some rs → x ∈ rs → x.auth = r.auth := by
  intro m r hs
  have strip_self : ∀ u : t50_requests_Url, t50_requests_shouldStrip u u = false := by
    intro u
    unfold t50_requests_shouldStrip
    split
    · rename_i h
      exact (h rfl).elim
    · split
      · rfl
      · split <;> simp
  have step_auth : ∀ (r : t50_requests_Req) (h : t50_requests_Hop),
      h.loc = r.url → (t50_requests_step r h).auth = r.auth := by
    intro r h hloc
    change (r.auth && !(t50_requests_shouldStrip r.url h.loc)) = r.auth
    rw [hloc, strip_self r.url]
    simp
  have key : ∀ (k : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop)
      (rs : List t50_requests_Req) (x : t50_requests_Req),
      hs.all (fun h => h.loc == r.url) = true →
      t50_requests_resolve m k r hs = some rs →
      x ∈ rs → x.auth = r.auth := by
    intro k r hs
    induction hs generalizing k r with
    | nil =>
        intro rs x hall hres hmem
        simp [t50_requests_resolve] at hres
        subst rs
        simp at hmem
    | cons h hs ih =>
        intro rs x hall hres hmem
        simp only [List.all_cons, Bool.and_eq_true, beq_iff_eq] at hall
        rcases hall with ⟨hloc, htail⟩
        have hstepauth : (t50_requests_step r h).auth = r.auth :=
          step_auth r h hloc
        have hstepurl : (t50_requests_step r h).url = r.url := hloc
        have htail' : hs.all (fun h' => h'.loc == (t50_requests_step r h).url) = true := by
          rw [hstepurl]
          exact htail
        simp only [t50_requests_resolve] at hres
        split at hres
        · simp at hres
        · cases hrec : t50_requests_resolve m (k + 1) (t50_requests_step r h) hs with
          | none =>
              simp [hrec] at hres
          | some rs' =>
              simp [hrec] at hres
              subst rs
              simp only [List.mem_cons] at hmem
              rcases hmem with hEq | hmem
              · subst x
                exact hstepauth
              · have hrecauth := ih (k + 1) (t50_requests_step r h) rs' x htail' hrec hmem
                exact hrecauth.trans hstepauth
  intro rs x hall hres hmem
  exact key 0 r hs rs x hall hres hmem

end Result3

namespace Result4

theorem t50_requests_stripped_stays_stripped : ∀ (m k : Nat) (r : t50_requests_Req) (hs : List t50_requests_Hop) (rs : List t50_requests_Req) (x : t50_requests_Req), r.auth = false → t50_requests_resolve m k r hs = some rs → x ∈ rs → x.auth = false := by
  intro m k r hops rs x
  induction hops generalizing k r rs with
  | nil =>
    intro hr hh hx
    simp only [t50_requests_resolve, Option.some.injEq] at hh
    subst hh
    cases hx
  | cons h hs ih =>
    intro hr hh hx
    simp only [t50_requests_resolve] at hh
    by_cases hk : m ≤ k
    · simp [hk] at hh
    · simp only [hk, ↓reduceIte] at hh
      rcases hq : t50_requests_resolve m (k + 1) (t50_requests_step r h) hs with _ | rs1
      · simp only [hq] at hh; cases hh
      · simp only [hq, Option.some.injEq] at hh
        subst hh
        have hs1 : (t50_requests_step r h).auth = false := by
          simp [t50_requests_step, hr]
        rcases List.mem_cons.mp hx with he | hx
        · subst he
          exact hs1
        · exact ih (k + 1) (t50_requests_step r h) rs1 hs1 hq hx

end Result4

end LhRequestsRedirectAuthModel

namespace LhRequestsRedirectAuthModel.Check

abbrev Input := t50_requests_Req × List t50_requests_Hop × List Bool

def compliant (i : Input) : Bool :=
  match t50_requests_resolve 12 0 i.1 i.2.1 with
  | none => false
  | some rs => decide (rs.map t50_requests_Req.auth = i.2.2)

theorem initial_absence_persists (i : Input) (ok : compliant i = true)
    (noHeader : i.1.auth = false) : true ∉ i.2.2 := by
  unfold compliant at ok
  cases h : t50_requests_resolve 12 0 i.1 i.2.1 with
  | none => simp [h] at ok
  | some rs =>
    simp only [h, decide_eq_true_eq] at ok
    rw [← ok]
    intro hm
    obtain ⟨x, member, has⟩ := List.mem_map.mp hm
    have absent := Result4.t50_requests_stripped_stays_stripped 12 0 i.1 i.2.1 rs x noHeader h member
    simp [absent] at has

end LhRequestsRedirectAuthModel.Check
