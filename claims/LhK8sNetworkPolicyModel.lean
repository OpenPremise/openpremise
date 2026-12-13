/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/k8s-netpol-deny.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
014c117d9f7eb4caa8946085d3be09acb1b57cd1051c0c8ba6251f0b1adbfa7e.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhK8sNetworkPolicyModel

namespace K8sNetPol

abbrev Label := String × String
abbrev Labels := List Label

structure LabelSelector where
  matchLabels : Labels
deriving BEq, DecidableEq, Repr

inductive PolicyType where
  | ingress
  | egress
deriving BEq, DecidableEq, Repr

inductive Protocol where
  | tcp
  | udp
  | sctp
deriving BEq, DecidableEq, Repr

structure PortRule where
  protocol : Protocol
  port : Option Nat
deriving BEq, DecidableEq, Repr

structure PeerSelector where
  podSelector : LabelSelector
  namespaceSelector : Option LabelSelector
deriving BEq, DecidableEq, Repr

structure Rule where
  peers : List PeerSelector
  ports : List PortRule
deriving BEq, DecidableEq, Repr

structure Endpoint where
  podName : String
  ns : String
  nsLabels : Labels
  podLabels : Labels
deriving BEq, DecidableEq, Repr

structure Traffic where
  source : Endpoint
  destination : Endpoint
  protocol : Protocol
  port : Nat
deriving BEq, DecidableEq, Repr

structure NetworkPolicy where
  name : String
  ns : String
  podSelector : LabelSelector
  policyTypes : List PolicyType
  ingressRules : List Rule
  egressRules : List Rule
deriving BEq, DecidableEq, Repr

def labelMatches (wanted : Label) (labels : Labels) : Bool :=
  labels.any (fun actual => actual == wanted)

def selectorMatches (selector : LabelSelector) (labels : Labels) : Bool :=
  selector.matchLabels.all (fun wanted => labelMatches wanted labels)

def typeSelected (types : List PolicyType) (direction : PolicyType) : Bool :=
  types.any (fun candidate => candidate == direction)

def rulesOf (policy : NetworkPolicy) (direction : PolicyType) : List Rule :=
  match direction with
  | PolicyType.ingress => policy.ingressRules
  | PolicyType.egress => policy.egressRules

def localEndpoint (direction : PolicyType) (traffic : Traffic) : Endpoint :=
  match direction with
  | PolicyType.ingress => traffic.destination
  | PolicyType.egress => traffic.source

def remoteEndpoint (direction : PolicyType) (traffic : Traffic) : Endpoint :=
  match direction with
  | PolicyType.ingress => traffic.source
  | PolicyType.egress => traffic.destination

def policySelects (policy : NetworkPolicy) (direction : PolicyType) (traffic : Traffic) : Bool :=
  let target := localEndpoint direction traffic
  (policy.ns == target.ns) &&
    selectorMatches policy.podSelector target.podLabels &&
    typeSelected policy.policyTypes direction

def peerMatches (policyNs : String) (peer : PeerSelector) (remote : Endpoint) : Bool :=
  let namespaceOK : Bool :=
    match peer.namespaceSelector with
    | none => remote.ns == policyNs
    | some selector => selectorMatches selector remote.nsLabels
  namespaceOK && selectorMatches peer.podSelector remote.podLabels

def peerSetAllows (policyNs : String) (peers : List PeerSelector) (remote : Endpoint) : Bool :=
  peers.isEmpty || peers.any (fun peer => peerMatches policyNs peer remote)

def portRuleAllows (rule : PortRule) (protocol : Protocol) (port : Nat) : Bool :=
  (rule.protocol == protocol) &&
    (match rule.port with
     | none => true
     | some allowedPort => allowedPort == port)

def portsAllow (ports : List PortRule) (protocol : Protocol) (port : Nat) : Bool :=
  ports.isEmpty || ports.any (fun rule => portRuleAllows rule protocol port)

def ruleAllows (policyNs : String) (direction : PolicyType) (rule : Rule) (traffic : Traffic) : Bool :=
  peerSetAllows policyNs rule.peers (remoteEndpoint direction traffic) &&
    portsAllow rule.ports traffic.protocol traffic.port

def rulesAllow (policy : NetworkPolicy) (direction : PolicyType) (traffic : Traffic) : Bool :=
  (rulesOf policy direction).any (fun rule => ruleAllows policy.ns direction rule traffic)

def policyAllows (policy : NetworkPolicy) (direction : PolicyType) (traffic : Traffic) : Bool :=
  policySelects policy direction traffic && rulesAllow policy direction traffic

def selected (policies : List NetworkPolicy) (direction : PolicyType) (traffic : Traffic) : Bool :=
  policies.any (fun policy => policySelects policy direction traffic)

def granted (policies : List NetworkPolicy) (direction : PolicyType) (traffic : Traffic) : Bool :=
  policies.any (fun policy => policyAllows policy direction traffic)

def allowed (policies : List NetworkPolicy) (direction : PolicyType) (traffic : Traffic) : Bool :=
  cond (selected policies direction traffic) (granted policies direction traffic) true

def withIngressRules (policy : NetworkPolicy) (rules : List Rule) : NetworkPolicy :=
  { policy with ingressRules := rules }

def withEgressRules (policy : NetworkPolicy) (rules : List Rule) : NetworkPolicy :=
  { policy with egressRules := rules }

def addIngressRule (rule : Rule) (policy : NetworkPolicy) : NetworkPolicy :=
  withIngressRules policy (rule :: policy.ingressRules)

def addEgressRule (rule : Rule) (policy : NetworkPolicy) : NetworkPolicy :=
  withEgressRules policy (rule :: policy.egressRules)

def removeFirstRule (rule : Rule) : List Rule → List Rule
  | [] => []
  | candidate :: rest =>
      cond (candidate == rule) rest (candidate :: removeFirstRule rule rest)

def removeIngressRule (rule : Rule) (policy : NetworkPolicy) : NetworkPolicy :=
  withIngressRules policy (removeFirstRule rule policy.ingressRules)

def removeEgressRule (rule : Rule) (policy : NetworkPolicy) : NetworkPolicy :=
  withEgressRules policy (removeFirstRule rule policy.egressRules)

end K8sNetPol

namespace Result1

theorem all_empty_selecting_policies_deny (ps : List K8sNetPol.NetworkPolicy) (d : K8sNetPol.PolicyType) (tr : K8sNetPol.Traffic) (hsel : K8sNetPol.selected ps d tr = true) (hempty : ∀ p : K8sNetPol.NetworkPolicy, p ∈ ps → K8sNetPol.policySelects p d tr = true → K8sNetPol.rulesOf p d = []) : K8sNetPol.allowed ps d tr = false := by
  have hgrant : K8sNetPol.granted ps d tr = false := by
    unfold K8sNetPol.granted
    apply List.any_eq_false.mpr
    intro p hp
    by_cases hps : K8sNetPol.policySelects p d tr = true
    · have hr : K8sNetPol.rulesOf p d = [] := hempty p hp hps
      simp [K8sNetPol.policyAllows, K8sNetPol.rulesAllow, hps, hr]
    · have hpf : K8sNetPol.policySelects p d tr = false := by
        cases hval : K8sNetPol.policySelects p d tr with
        | false => rfl
        | true => exact False.elim (hps hval)
      simp [K8sNetPol.policyAllows, hpf]
  simp [K8sNetPol.allowed, hsel, hgrant]

end Result1

namespace Result2

theorem allowed_has_witness (ps : List K8sNetPol.NetworkPolicy) (d : K8sNetPol.PolicyType) (tr : K8sNetPol.Traffic) (hsel : K8sNetPol.selected ps d tr = true) (hallow : K8sNetPol.allowed ps d tr = true) : ∃ p : K8sNetPol.NetworkPolicy, p ∈ ps ∧ K8sNetPol.policySelects p d tr = true ∧ ∃ r : K8sNetPol.Rule, r ∈ K8sNetPol.rulesOf p d ∧ K8sNetPol.ruleAllows p.ns d r tr = true := by
  have hgrant : K8sNetPol.granted ps d tr = true := by
    simpa [K8sNetPol.allowed, hsel] using hallow
  simp only [K8sNetPol.granted, List.any_eq_true] at hgrant
  rcases hgrant with ⟨p, hp, hpa⟩
  simp only [K8sNetPol.policyAllows, Bool.and_eq_true] at hpa
  rcases hpa with ⟨hpsel, hrules⟩
  refine ⟨p, hp, hpsel, ?_⟩
  simp only [K8sNetPol.rulesAllow, List.any_eq_true] at hrules
  rcases hrules with ⟨r, hr, hrAllow⟩
  exact ⟨r, hr, hrAllow⟩

end Result2

namespace Result3

theorem empty_selecting_policy_denies_without_other_selectors (p : K8sNetPol.NetworkPolicy) (ps : List K8sNetPol.NetworkPolicy) (d : K8sNetPol.PolicyType) (tr : K8sNetPol.Traffic) (hp : K8sNetPol.policySelects p d tr = true) (hempty : K8sNetPol.rulesOf p d = []) (hothers : ∀ q : K8sNetPol.NetworkPolicy, q ∈ ps → K8sNetPol.policySelects q d tr = false) : K8sNetPol.allowed (p :: ps) d tr = false := by
  have hselected : K8sNetPol.selected (p :: ps) d tr = true := by
    simp [K8sNetPol.selected, hp]
  have hgranted : K8sNetPol.granted (p :: ps) d tr = false := by
    unfold K8sNetPol.granted
    apply List.any_eq_false.mpr
    intro q hq
    rcases List.mem_cons.mp hq with rfl | hq
    · simp [K8sNetPol.policyAllows, K8sNetPol.rulesAllow, hempty]
    · simp [K8sNetPol.policyAllows, hothers q hq]
  simp [K8sNetPol.allowed, hselected, hgranted]

end Result3

end LhK8sNetworkPolicyModel

namespace LhK8sNetworkPolicyModel.Check

open K8sNetPol

abbrev Input := NetworkPolicy

def compliant (p : Input) : Bool :=
  p.podSelector.matchLabels.isEmpty && typeSelected p.policyTypes .ingress &&
    typeSelected p.policyTypes .egress && p.ingressRules.isEmpty && p.egressRules.isEmpty

theorem selected_traffic_denied (p : Input) (ok : compliant p = true)
    (d : PolicyType) (tr : Traffic) (sel : policySelects p d tr = true) :
    allowed [p] d tr = false := by
  simp only [compliant, Bool.and_eq_true, List.isEmpty_iff] at ok
  apply Result3.empty_selecting_policy_denies_without_other_selectors p [] d tr sel
  · cases d with
    | ingress => exact ok.1.2
    | egress => exact ok.2
  · simp

end LhK8sNetworkPolicyModel.Check
