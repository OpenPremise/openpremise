/-! The Lean side of grammar/G2/SCHEDULE.json and grammar/G2/MODES.json (G2): the old core's envelope builder as one
projection schedule, build's own steps in build's order (serve/envelope.py:1681-1771 (build) at
668d7a3e3b6b06436abfd831dba606ce0061f5c2), and its four modes as recipes over it: fresh build
(serve/envelope.py:1679-1772 (build) at 668d7a3e3b6b06436abfd831dba606ce0061f5c2), attach requirements
(serve/envelope.py:1840-1852 (attach_requirements) at 668d7a3e3b6b06436abfd831dba606ce0061f5c2), stored fail-on replay
(serve/envelope.py:1929-1962 (apply_fail_on) at 668d7a3e3b6b06436abfd831dba606ce0061f5c2) and machine degradation
(serve/envelope.py:1867-1916 (refuse_machines) at 668d7a3e3b6b06436abfd831dba606ce0061f5c2). A step reads the live
profile or the envelope alone; `run` evaluates a recipe so that a step's result depends on the live profile only
through its source, and `replay_independent_of_live_profile` proves that replay, whose every step reads the stored
envelope, yields the same envelope under any two live profiles (P16). -/

namespace Assure.G2

/-- The four modes, in MODES.json's order. -/
inductive Mode where
  | build | attachRequirements | replay | degrade
  deriving DecidableEq, Repr

/-- Where a step reads: the live profile, or the envelope alone (in build the envelope being built). -/
inductive Source where
  | liveProfile | storedEnvelope
  deriving DecidableEq, Repr

/-- A step: its schedule id (or a mode's own step id) and where it reads in its recipe. -/
structure Step where
  name : String
  source : Source
  deriving DecidableEq, Repr

/-- The live profile, minimally: its id and statuses. -/
structure Profile where
  id : String
  statuses : List String

/-- An envelope, minimally: its own profile id string and the fields written into it, latest first. -/
structure Envelope where
  profile : String
  written : List (String × String)

private def lp (n : String) : Step := ⟨n, .liveProfile⟩
private def st (n : String) : Step := ⟨n, .storedEnvelope⟩

/-- SCHEDULE.json's steps in order; a step reads the live profile when its `reads` names `profile`. -/
def schedule : List Step :=
  [lp "bind_readings", lp "fail_on_words", lp "machines", lp "rows", lp "outcome", lp "scope_observed", lp "frame",
   lp "bounds", lp "not_established", lp "bias", lp "strict_unobservable", lp "http_actions", lp "pg_observed_needs",
   lp "without_provider_managed", lp "with_because", st "undecided", lp "warnings", st "decide", st "completion",
   lp "why_consequences", lp "words", st "flags"]

/-- MODES.json's `steps` per mode, each in that mode's source. -/
def recipe : Mode → List Step
  | .build => schedule
  | .attachRequirements =>
    [st "attach_requirements.requirements", st "decide", st "attach_requirements.policy_passes"]
  | .replay =>
    [st "replay.unchanged", st "replay.policy_fail_on", st "not_established", st "strict_unobservable",
     st "http_actions", st "pg_observed_needs", st "without_provider_managed", st "with_because", st "undecided",
     st "decide", st "completion"]
  | .degrade =>
    [st "degrade.rows", st "degrade.counts", st "degrade.readings", st "machines", st "outcome",
     st "degrade.machines_refused", st "degrade.bias", st "degrade.not_established", st "undecided",
     st "degrade.warnings", st "degrade.bounds", st "decide", st "completion", st "degrade.why"]

/-- One step: a live-profile step writes from `live`, a stored-envelope step from the envelope alone. -/
def Step.apply (live : Profile) (s : Step) (e : Envelope) : Envelope :=
  match s.source with
  | .liveProfile => { e with written := (s.name, live.id) :: e.written }
  | .storedEnvelope => { e with written := (s.name, e.profile) :: e.written }

/-- A recipe's steps in run order, from the stored envelope. -/
def run (live : Profile) (stored : Envelope) (steps : List Step) : Envelope :=
  steps.foldl (fun e s => s.apply live e) stored

/-- Steps that all read the envelope alone give the same envelope under any two live profiles. -/
theorem run_stored_only (p q : Profile) :
    ∀ (steps : List Step) (e : Envelope), (∀ s ∈ steps, s.source = .storedEnvelope) → run p e steps = run q e steps
  | [], _, _ => rfl
  | s :: rest, e, h => by
    have hs : s.apply p e = s.apply q e := by simp [Step.apply, h s (List.mem_cons_self ..)]
    simp only [run, List.foldl_cons, hs]
    exact run_stored_only p q rest _ (fun t ht => h t (List.mem_cons_of_mem _ ht))

/-- Every replay step reads the stored envelope (MODES.json `replay`, all `stored_envelope`). -/
theorem replay_reads_stored : ∀ s ∈ recipe .replay, s.source = .storedEnvelope := by decide

/-- Stored fail-on replay never reloads the live profile (P16): serve/envelope.py:1929-1962 (apply_fail_on) at
668d7a3e3b6b06436abfd831dba606ce0061f5c2 reads only the stored envelope. -/
theorem replay_independent_of_live_profile (p q : Profile) (e : Envelope) :
    run p e (recipe .replay) = run q e (recipe .replay) :=
  run_stored_only p q _ e replay_reads_stored

end Assure.G2
