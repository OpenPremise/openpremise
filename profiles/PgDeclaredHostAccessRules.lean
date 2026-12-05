import profiles.RuleSetLookups
import profiles.RuleSetGaps
import grammar.OpsFold
import profiles.RuleSetEmpty

/-! A profile group's rule set of the fourteenth operator as a term in the operator model's own types: the
print of tools/profile_rules_lean.py over the group's four files RULES.json, KINDS.maker.json,
KINDS.answers.json and WORDS.json, whose sha256 `source` holds. No line of this file is written by hand, and
it holds no theorem. What the term carries of the four files and what it leaves out is the program's own
text. -/

namespace Assure.PgDeclaredHostAccessRules

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The four files this term is the print of, each with the sha256 of its bytes. -/
def source : List (String × String) :=
  [
    ("RULES.json", "195cf958c5bc13c33998ce477255ea76fd1fe1d907c2412bf43ff030b8789d84"),
    ("KINDS.maker.json", "272c6965747822c79a91d7c2972c23187c7e90816089d09260fda8e5f558645f"),
    ("KINDS.answers.json", "ef7c1cfddc221a5e4a5d1e208439fc9c595202c351eedf6a832a4c8bd742dfe4"),
    ("WORDS.json", "017cb3c737b7ca0f5e30911613dead461509e88de46057a2d0669e916b65b0e8")]

/-- RULES.json, row 0. -/
def rule0 : EachRule where
  row :=
    { rule_id := "hba1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["pd.hba_tuple"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 8192, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_1", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hba_tuple", "pd.hba_tuple"]
  relation := "pd.hba_tuple"
  order := .source
  keys := [
    ⟨⟨"transport"⟩, .string⟩,
    ⟨⟨"database"⟩, .string⟩,
    ⟨⟨"user"⟩, .string⟩,
    ⟨⟨"address"⟩, .string⟩,
    ⟨⟨"auth_ok"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hba_file"⟩, "unparsed", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨3, [⟨.member, ⟨"hba_file"⟩, "", ["unread", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"hba_pin1"⟩, "unpinned", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"hba_loaded"⟩, "unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"hba_loaded"⟩, "different", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"transport"⟩, "local", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"hba_trusted"⟩, "inside", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩], .selection, some "no_case"⟩,
    ⟨9, [⟨.literal, ⟨"by_self"⟩, "true", [], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.member, ⟨"hba_pm_excl"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩, ⟨.member, ⟨"hba_pm_incl"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨12, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["trust", "password"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["trust", "password"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["trust", "password"], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "forbidden", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "forbidden", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["trust", "password"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "forbidden", [], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "forbidden", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["trust", "password"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨17, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["trust", "password"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨18, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "forbidden", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨19, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "forbidden", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨20, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["trust", "password"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨21, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "forbidden", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨22, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["trust", "password"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨23, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "forbidden", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨24, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩], .selection, some "holds"⟩,
    ⟨25, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "holds"⟩,
    ⟨26, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩], .selection, some "holds"⟩,
    ⟨27, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_trusted"⟩, "outside", [], none⟩, ⟨.literal, ⟨"trusted_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin1"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_excl"⟩, "not_forbidden", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "reject", "cert"], none⟩, ⟨.literal, ⟨"hba_forb_incl"⟩, "not_forbidden", [], none⟩, ⟨.literal, ⟨"forbidden_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩], .selection, some "holds"⟩,
    ⟨28, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "HBA-1"⟩]⟩
  expects := []
  cap := 8192

/-- RULES.json, row 1. -/
def rule1 : EachRule where
  row :=
    { rule_id := "hba2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 1, input_kind := ["pd.hba_intended"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 32, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_2", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hba_intended", "pd.hba_intended"]
  relation := "pd.hba_intended"
  order := .source
  keys := [⟨⟨"index"⟩, .int⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hba_file"⟩, "unparsed", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨3, [⟨.member, ⟨"hba_file"⟩, "", ["unread", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"hba_pin2"⟩, "unpinned", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"hba_loaded"⟩, "unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"hba_loaded"⟩, "different", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"flow_form"⟩, "", ["field_outside", "method_outside"], none⟩], .selection, some "representation"⟩,
    ⟨8, [⟨.literal, ⟨"method"⟩, "reject", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hit_excl"⟩, "", ["matched", "no_match"], none⟩, ⟨.member, ⟨"hit_incl"⟩, "", ["matched", "no_match"], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.literal, ⟨"by_self"⟩, "true", [], none⟩], .selection, some "not_observed"⟩,
    ⟨10, [⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.member, ⟨"hba_pm_excl"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩, ⟨.member, ⟨"hba_pm_incl"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨12, [⟨.literal, ⟨"method"⟩, "scram-sha-256", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"method"⟩, "scram-sha-256", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["md5", "password", "trust", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"method"⟩, "scram-sha-256", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["md5", "password", "trust", "reject", "cert"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨15, [⟨.literal, ⟨"method"⟩, "scram-sha-256", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["md5", "password", "trust", "reject", "cert"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["md5", "password", "trust", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨16, [⟨.literal, ⟨"method"⟩, "md5", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨17, [⟨.literal, ⟨"method"⟩, "md5", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "password", "trust", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨18, [⟨.literal, ⟨"method"⟩, "md5", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "password", "trust", "reject", "cert"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨19, [⟨.literal, ⟨"method"⟩, "md5", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "password", "trust", "reject", "cert"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "password", "trust", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨20, [⟨.literal, ⟨"method"⟩, "password", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨21, [⟨.literal, ⟨"method"⟩, "password", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "trust", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨22, [⟨.literal, ⟨"method"⟩, "password", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "trust", "reject", "cert"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨23, [⟨.literal, ⟨"method"⟩, "password", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "trust", "reject", "cert"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "trust", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨24, [⟨.literal, ⟨"method"⟩, "trust", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨25, [⟨.literal, ⟨"method"⟩, "trust", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "password", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨26, [⟨.literal, ⟨"method"⟩, "trust", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "password", "reject", "cert"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨27, [⟨.literal, ⟨"method"⟩, "trust", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "password", "reject", "cert"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "password", "reject", "cert"], none⟩], .selection, some "fails"⟩,
    ⟨28, [⟨.literal, ⟨"method"⟩, "cert", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨29, [⟨.literal, ⟨"method"⟩, "cert", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "no_match", [], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "password", "trust", "reject"], none⟩], .selection, some "fails"⟩,
    ⟨30, [⟨.literal, ⟨"method"⟩, "cert", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "password", "trust", "reject"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "no_match", [], none⟩], .selection, some "fails"⟩,
    ⟨31, [⟨.literal, ⟨"method"⟩, "cert", [], none⟩, ⟨.literal, ⟨"hba_pin2"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_m_excl"⟩, "", ["scram-sha-256", "md5", "password", "trust", "reject"], none⟩, ⟨.member, ⟨"hba_m_incl"⟩, "", ["scram-sha-256", "md5", "password", "trust", "reject"], none⟩], .selection, some "fails"⟩,
    ⟨32, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "HBA-2"⟩]⟩
  expects := []
  cap := 32

/-- RULES.json, row 2. -/
def rule2 : EachRule where
  row :=
    { rule_id := "hba3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 2, input_kind := ["pd.hba_rule"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 16, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_3", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hba_rule", "pd.hba_rule"]
  relation := "pd.hba_rule"
  order := .source
  keys := [⟨⟨"rule"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hba_file"⟩, "unparsed", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨3, [⟨.member, ⟨"hba_file"⟩, "", ["unread", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"hba_pin3"⟩, "unpinned", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"hba_loaded"⟩, "unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"hba_loaded"⟩, "different", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"tuples_read"⟩, "unread", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"self_reach"⟩, "true", [], none⟩], .selection, some "not_observed"⟩,
    ⟨9, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨10, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "never_first", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "never_first", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "not_allowed", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "fails"⟩,
    ⟨11, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "first", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "first", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨12, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "first", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨13, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "first", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨14, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨15, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "never_first", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "not_allowed", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "first", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨16, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "never_first", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "not_allowed", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches_none", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨17, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "first", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "never_first", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "not_allowed", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨18, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "never_first", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "not_allowed", [], none⟩, ⟨.literal, ⟨"shadow_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨19, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_excl"⟩, "first", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨20, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨21, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_first_incl"⟩, "first", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨22, [⟨.literal, ⟨"hba_pin3"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_matched_excl"⟩, "matches_none", [], none⟩, ⟨.literal, ⟨"hba_matched_incl"⟩, "matches", [], none⟩, ⟨.literal, ⟨"hba_shadow"⟩, "allowed", [], none⟩, ⟨.literal, ⟨"tuples_read"⟩, "complete", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨23, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "HBA-3"⟩]⟩
  expects := []
  cap := 16

/-- RULES.json, row 3. -/
def rule3 : EachRule where
  row :=
    { rule_id := "hba4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 3, input_kind := ["pd.hba_tuple"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 8192, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_4", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hba_tuple", "pd.hba_tuple"]
  relation := "pd.hba_tuple"
  order := .source
  keys := [
    ⟨⟨"transport"⟩, .string⟩,
    ⟨⟨"database"⟩, .string⟩,
    ⟨⟨"user"⟩, .string⟩,
    ⟨⟨"address"⟩, .string⟩,
    ⟨⟨"auth_ok"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hba_file"⟩, "unparsed", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨3, [⟨.member, ⟨"hba_file"⟩, "", ["unread", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"hba_pin4"⟩, "unpinned", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"hba_loaded"⟩, "unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"hba_loaded"⟩, "different", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"db_kind"⟩, "named", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_repl_dom"⟩, "named", [], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"db_kind"⟩, "named", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩], .selection, some "our_limit"⟩,
    ⟨9, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_excl"⟩, "matched", [], none⟩, ⟨.member, ⟨"hba_pm_excl"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hit_incl"⟩, "matched", [], none⟩, ⟨.member, ⟨"hba_pm_incl"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨11, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_repl"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "true", [], none⟩, ⟨.literal, ⟨"by_self"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨12, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"transport"⟩, "local", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "true", [], none⟩, ⟨.literal, ⟨"by_self"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_standby"⟩, "outside", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "true", [], none⟩, ⟨.literal, ⟨"by_self"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_repl"⟩, "listed", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_standby"⟩, "inside", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩], .selection, some "no_case"⟩,
    ⟨15, [⟨.literal, ⟨"by_self"⟩, "true", [], none⟩], .selection, some "not_observed"⟩,
    ⟨16, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_repl"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨17, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"transport"⟩, "local", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨18, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_standby"⟩, "outside", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨19, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_repl"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨20, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"transport"⟩, "local", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨21, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_standby"⟩, "outside", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨22, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_repl"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨23, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"transport"⟩, "local", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨24, [⟨.literal, ⟨"db_kind"⟩, "replication", [], none⟩, ⟨.literal, ⟨"hba_pin4"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_standby"⟩, "outside", [], none⟩, ⟨.literal, ⟨"repl_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"standby_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"acc_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"acc_incl"⟩, "false", [], none⟩], .selection, some "holds"⟩,
    ⟨25, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "HBA-4"⟩]⟩
  expects := []
  cap := 8192

/-- RULES.json, row 4. -/
def rule4 : EachRule where
  row :=
    { rule_id := "hba5", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 4, input_kind := ["pd.hba_match"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 65536, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_5", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hba_match", "pd.hba_match"]
  relation := "pd.hba_match"
  order := .source
  keys := [
    ⟨⟨"rule"⟩, .string⟩,
    ⟨⟨"transport"⟩, .string⟩,
    ⟨⟨"database"⟩, .string⟩,
    ⟨⟨"user"⟩, .string⟩,
    ⟨⟨"address"⟩, .string⟩,
    ⟨⟨"auth_ok"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hba_file"⟩, "unparsed", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨3, [⟨.member, ⟨"hba_file"⟩, "", ["unread", "item_over_length"], none⟩], .selection, some "not_observed"⟩,
    ⟨4, [⟨.literal, ⟨"hba_pin5"⟩, "unpinned", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨5, [⟨.literal, ⟨"hba_loaded"⟩, "unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"hba_loaded"⟩, "different", [], none⟩], .selection, some "not_observed"⟩,
    ⟨7, [⟨.literal, ⟨"transport"⟩, "local", [], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩], .selection, some "no_case"⟩,
    ⟨8, [⟨.literal, ⟨"hba_sens"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"sens_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩], .selection, some "no_case"⟩,
    ⟨9, [⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_pm"⟩, "", ["ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], none⟩], .selection, some "missing_method"⟩,
    ⟨10, [⟨.literal, ⟨"hba_r_method"⟩, "reject", [], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩], .selection, some "no_case"⟩,
    ⟨11, [⟨.literal, ⟨"by_self"⟩, "true", [], none⟩], .selection, some "not_observed"⟩,
    ⟨12, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_method"⟩, "", ["scram-sha-256", "md5", "password", "trust", "cert"], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.member, ⟨"hba_r_type"⟩, "", ["local", "host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩, ⟨.literal, ⟨"in_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "true", [], none⟩, ⟨.literal, ⟨"sens_listed"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨13, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_method"⟩, "", ["scram-sha-256", "md5", "password", "trust"], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_r_type"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"hba_cert"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_cc"⟩, "", ["none", "verify-ca"], none⟩, ⟨.literal, ⟨"in_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "true", [], none⟩, ⟨.literal, ⟨"sens_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"cert_listed"⟩, "declared", [], none⟩], .selection, some "fails"⟩,
    ⟨14, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_method"⟩, "", ["scram-sha-256", "md5", "password", "trust", "cert"], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_r_type"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"hba_cert"⟩, "unlisted", [], none⟩, ⟨.literal, ⟨"cert_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"in_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨15, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.literal, ⟨"hba_r_method"⟩, "cert", [], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_r_type"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"cert_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"in_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨16, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_method"⟩, "", ["scram-sha-256", "md5", "password", "trust", "cert"], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"hba_r_type"⟩, "hostssl", [], none⟩, ⟨.literal, ⟨"hba_r_cc"⟩, "verify-full", [], none⟩, ⟨.literal, ⟨"cert_listed"⟩, "declared", [], none⟩, ⟨.literal, ⟨"in_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨17, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_method"⟩, "", ["scram-sha-256", "md5", "password", "trust", "cert"], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"in_excl"⟩, "true", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "false", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨18, [⟨.member, ⟨"transport"⟩, "", ["plain", "tls", "gss"], none⟩, ⟨.literal, ⟨"hba_sens"⟩, "listed", [], none⟩, ⟨.member, ⟨"hba_r_method"⟩, "", ["scram-sha-256", "md5", "password", "trust", "cert"], none⟩, ⟨.literal, ⟨"hba_pin5"⟩, "pinned", [], none⟩, ⟨.member, ⟨"hba_loaded"⟩, "", ["same", "different"], none⟩, ⟨.literal, ⟨"in_excl"⟩, "false", [], none⟩, ⟨.literal, ⟨"in_incl"⟩, "true", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨19, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "HBA-5"⟩]⟩
  expects := []
  cap := 65536

/-- RULES.json, row 5. -/
def rule5 : EachRule where
  row :=
    { rule_id := "hba6", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 5, input_kind := ["pd.hba_document"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_6", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hba_document", "pd.hba_document"]
  relation := "pd.hba_document"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hba_pin6"⟩, "unpinned", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨2, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.member, ⟨"snap_errors_held"⟩, "", ["not_sent", "not_of_type"], none⟩], .selection, some "not_observed"⟩,
    ⟨3, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.literal, ⟨"snap_errors_held"⟩, "held", [], none⟩, ⟨.cmp, ⟨"snap_errors"⟩, "1", [], some .ge⟩], .selection, some "fails"⟩,
    ⟨5, [⟨.literal, ⟨"loaded"⟩, "unknown", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.literal, ⟨"rules_equal_held"⟩, "unit_not_built", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨7, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.literal, ⟨"rules_equal_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"loaded"⟩, "same", [], none⟩, ⟨.literal, ⟨"rules_equal"⟩, "false", [], none⟩], .selection, some "fails"⟩,
    ⟨8, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.literal, ⟨"rules_equal_held"⟩, "held", [], none⟩, ⟨.literal, ⟨"loaded"⟩, "different", [], none⟩, ⟨.literal, ⟨"rules_equal"⟩, "true", [], none⟩], .selection, some "fails"⟩,
    ⟨9, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.literal, ⟨"loaded"⟩, "same", [], none⟩, ⟨.literal, ⟨"rules_equal"⟩, "true", [], none⟩, ⟨.literal, ⟨"snap_errors"⟩, "0", [], none⟩, ⟨.literal, ⟨"parse_errors"⟩, "0", [], none⟩, ⟨.literal, ⟨"hba_file_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"hba_pin6"⟩, "pinned", [], none⟩, ⟨.literal, ⟨"loaded"⟩, "different", [], none⟩, ⟨.literal, ⟨"rules_equal"⟩, "false", [], none⟩, ⟨.literal, ⟨"snap_errors"⟩, "0", [], none⟩, ⟨.literal, ⟨"parse_errors"⟩, "0", [], none⟩, ⟨.literal, ⟨"hba_file_read"⟩, "complete", [], none⟩], .selection, some "holds"⟩,
    ⟨11, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"obligation"⟩, none, some "HBA-6"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 6. -/
def rule6 : EachRule where
  row :=
    { rule_id := "hbap_entry_form", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 6, input_kind := ["pd.hbap_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 8192, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_entry", "pd.hbap_entry"]
  relation := "pd.hbap_entry"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_form"⟩, "file_list", [], none⟩], .selection, some "missing_method"⟩,
    ⟨2, [⟨.member, ⟨"hbap_name"⟩, "", ["sameuser", "samerole", "samegroup"], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [⟨.literal, ⟨"hbap_form"⟩, "empty", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "entry_form"⟩]⟩
  expects := []
  cap := 8192

/-- RULES.json, row 7. -/
def rule7 : EachRule where
  row :=
    { rule_id := "hbap_user_quoted", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 7, input_kind := ["pd.hbap_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 8192, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_entry", "pd.hbap_entry"]
  relation := "pd.hbap_entry"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_field"⟩, "users", [], none⟩, ⟨.literal, ⟨"hbap_quoted"⟩, "true", [], none⟩, ⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩, ⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_field"⟩, "users", [], none⟩, ⟨.literal, ⟨"hbap_quoted"⟩, "true", [], none⟩, ⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"hbap_field"⟩, "users", [], none⟩, ⟨.literal, ⟨"hbap_quoted"⟩, "true", [], none⟩, ⟨.literal, ⟨"hbap_name"⟩, "all", [], none⟩], .selection, some "representation"⟩,
    ⟨4, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "user_quoted"⟩]⟩
  expects := []
  cap := 8192

/-- RULES.json, row 8. -/
def rule8 : EachRule where
  row :=
    { rule_id := "hbap_db_quoted", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 8, input_kind := ["pd.hbap_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 8192, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_entry", "pd.hbap_entry"]
  relation := "pd.hbap_entry"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_field"⟩, "databases", [], none⟩, ⟨.literal, ⟨"hbap_quoted"⟩, "true", [], none⟩, ⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩, ⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_field"⟩, "databases", [], none⟩, ⟨.literal, ⟨"hbap_quoted"⟩, "true", [], none⟩, ⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"hbap_field"⟩, "databases", [], none⟩, ⟨.literal, ⟨"hbap_quoted"⟩, "true", [], none⟩, ⟨.member, ⟨"hbap_name"⟩, "", ["all", "sameuser", "samerole", "samegroup", "replication"], none⟩], .selection, some "representation"⟩,
    ⟨4, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "db_quoted"⟩]⟩
  expects := []
  cap := 8192

/-- RULES.json, row 9. -/
def rule9 : EachRule where
  row :=
    { rule_id := "hbap_flow_addr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 9, input_kind := ["pd.hbap_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_flow", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_flow", "pd.hbap_flow"]
  relation := "pd.hbap_flow"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"hbap_addr_json"⟩, "", ["not_string", "absent"], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_addr_form"⟩, "other_text", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "flow_addr"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 10. -/
def rule10 : EachRule where
  row :=
    { rule_id := "hbap_rule_addr", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 10, input_kind := ["pd.hbap_rule"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_rule", "pd.hbap_rule"]
  relation := "pd.hbap_rule"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_rtype"⟩, "local", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_addr_form"⟩, "other_text", [], none⟩], .selection, some "missing_method"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "rule_addr"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 11. -/
def rule11 : EachRule where
  row :=
    { rule_id := "hbap_user_form", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 11, input_kind := ["pd.hbap_user"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_user", "pd.hbap_user"]
  relation := "pd.hbap_user"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩, ⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "user_form"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 12. -/
def rule12 : EachRule where
  row :=
    { rule_id := "hbap_db_form", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 12, input_kind := ["pd.hbap_db"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_db", "pd.hbap_db"]
  relation := "pd.hbap_db"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩, ⟨.literal, ⟨"hba_file"⟩, "beyond_reader", [], none⟩], .selection, some "our_limit"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_plain"⟩, "false", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "db_form"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 13. -/
def rule13 : EachRule where
  row :=
    { rule_id := "hbap_entry_repeat", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 13, input_kind := ["pd.hbap_entry"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 8192, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_entry", "pd.hbap_entry"]
  relation := "pd.hbap_entry"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.cmp, ⟨"hbap_same_n"⟩, "2", [], some .ge⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "entry_repeat"⟩]⟩
  expects := []
  cap := 8192

/-- RULES.json, row 14. -/
def rule14 : EachRule where
  row :=
    { rule_id := "hbap_rule_method", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 14, input_kind := ["pd.hbap_rule"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pd.hbap_rule", "pd.hbap_rule"]
  relation := "pd.hbap_rule"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_method"⟩, "other_text", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "rule_method"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 15. -/
def rule15 : EachRule where
  row :=
    { rule_id := "hbap_rule_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 15, input_kind := ["pd.hbap_rule"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_cc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_rule", "pd.hbap_rule"]
  relation := "pd.hbap_rule"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_cc"⟩, "other_text", [], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "rule_cc"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 16. -/
def rule16 : EachRule where
  row :=
    { rule_id := "hbap_rule_cc_type", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 16, input_kind := ["pd.hbap_rule"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_cc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_rule", "pd.hbap_rule"]
  relation := "pd.hbap_rule"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"hbap_cc"⟩, "", ["verify-ca", "verify-full", "other_text"], none⟩, ⟨.member, ⟨"hbap_rtype"⟩, "", ["local", "host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "rule_cc_type"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 17. -/
def rule17 : EachRule where
  row :=
    { rule_id := "hbap_rule_cert_type", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 17, input_kind := ["pd.hbap_rule"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_cc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_rule", "pd.hbap_rule"]
  relation := "pd.hbap_rule"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"hbap_method"⟩, "cert", [], none⟩, ⟨.member, ⟨"hbap_rtype"⟩, "", ["local", "host", "hostnossl", "hostgssenc", "hostnogssenc"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "rule_cert_type"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 18. -/
def rule18 : EachRule where
  row :=
    { rule_id := "hbap_flow_fields", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 18, input_kind := ["pd.hbap_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_flow", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_flow", "pd.hbap_flow"]
  relation := "pd.hbap_flow"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"hbap_transport"⟩, "", ["other_text", "not_string", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.member, ⟨"hbap_user_json"⟩, "", ["not_string", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.member, ⟨"hbap_db_json"⟩, "", ["not_string", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨4, [⟨.member, ⟨"hbap_addr_json"⟩, "", ["not_string", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨5, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "flow_fields"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 19. -/
def rule19 : EachRule where
  row :=
    { rule_id := "hbap_flow_method", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 19, input_kind := ["pd.hbap_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_flow", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_flow", "pd.hbap_flow"]
  relation := "pd.hbap_flow"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"hbap_method"⟩, "", ["other_text", "not_string", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "flow_method"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 20. -/
def rule20 : EachRule where
  row :=
    { rule_id := "hbap_flow_rid", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 20, input_kind := ["pd.hbap_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 1024, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_flow", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hbap_flow", "pd.hbap_flow"]
  relation := "pd.hbap_flow"
  order := .source
  keys := [⟨⟨"hbap_thing"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"hbap_rid_json"⟩, "", ["not_string", "absent"], none⟩], .selection, some "representation"⟩,
    ⟨2, [⟨.literal, ⟨"hbap_rid_plain"⟩, "false", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "flow_rid"⟩]⟩
  expects := []
  cap := 1024

/-- RULES.json, row 21. -/
def rule21 : EachRule where
  row :=
    { rule_id := "hbap_doc_domain", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 21, input_kind := ["pd.hba_document"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_doc", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hba_document", "pd.hba_document"]
  relation := "pd.hba_document"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"domain_read"⟩, "unread", [], none⟩, ⟨.literal, ⟨"domain_files"⟩, "complete", [], none⟩], .selection, some "not_observed"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "doc_domain"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 22. -/
def rule22 : EachRule where
  row :=
    { rule_id := "hbap_doc_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 22, input_kind := ["pd.hba_document"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hbap_part_docflow", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.hba_document", "pd.hba_document"]
  relation := "pd.hba_document"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.member, ⟨"flows_listed"⟩, "", ["not_of_type", "entry_not_object"], none⟩], .selection, some "representation"⟩,
    ⟨2, [], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "doc_flow"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 23. -/
def rule23 : EachRule where
  row :=
    { rule_id := "hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 0, source_order := 23, input_kind := ["pd.b67p_m7_decl"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_roles_read", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pd.b67p_m7_decl", "pd.b67p_m7_decl"]
  relation := "pd.b67p_m7_decl"
  order := .source
  keys := [⟨⟨"b67p_at"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"b67p_roles_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩,
    ⟨2, [], .selection, some "not_evaluated"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "m2"⟩, ⟨⟨"check"⟩, none, some "roles_read"⟩]⟩
  expects := []
  cap := 4

/-- RULES.json, row 24. -/
def rule24 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hba_1", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 24, input_kind := ["pda.hba_1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_1", "pda.hba_1"]
  relation := "pda.hba_1"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hba_1"⟩]⟩
  expects := [⟨"hba1", [("area", "m2"), ("obligation", "HBA-1")]⟩]
  cap := 4096

/-- RULES.json, row 25. -/
def rule25 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hbap_part", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 25, input_kind := ["pda.hbap_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part", "pda.hbap_part"]
  relation := "pda.hbap_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hbap_part"⟩]⟩
  expects := [
    ⟨"hbap_entry_form", [("area", "m2"), ("check", "entry_form")]⟩,
    ⟨"hbap_user_quoted", [("area", "m2"), ("check", "user_quoted")]⟩,
    ⟨"hbap_db_quoted", [("area", "m2"), ("check", "db_quoted")]⟩,
    ⟨"hbap_rule_addr", [("area", "m2"), ("check", "rule_addr")]⟩,
    ⟨"hbap_user_form", [("area", "m2"), ("check", "user_form")]⟩,
    ⟨"hbap_db_form", [("area", "m2"), ("check", "db_form")]⟩,
    ⟨"hbap_entry_repeat", [("area", "m2"), ("check", "entry_repeat")]⟩,
    ⟨"hbap_rule_method", [("area", "m2"), ("check", "rule_method")]⟩]
  cap := 4096

/-- RULES.json, row 26. -/
def rule26 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hbap_part_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 26, input_kind := ["pda.hbap_part_cc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_cc", "pda.hbap_part_cc"]
  relation := "pda.hbap_part_cc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hbap_part_cc"⟩]⟩
  expects := [
    ⟨"hbap_rule_cc", [("area", "m2"), ("check", "rule_cc")]⟩,
    ⟨"hbap_rule_cc_type", [("area", "m2"), ("check", "rule_cc_type")]⟩,
    ⟨"hbap_rule_cert_type", [("area", "m2"), ("check", "rule_cert_type")]⟩]
  cap := 4096

/-- RULES.json, row 27. -/
def rule27 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hbap_part_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 27, input_kind := ["pda.hbap_part_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_flow", "pda.hbap_part_flow"]
  relation := "pda.hbap_part_flow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hbap_part_flow"⟩]⟩
  expects := [
    ⟨"hbap_flow_addr", [("area", "m2"), ("check", "flow_addr")]⟩,
    ⟨"hbap_flow_fields", [("area", "m2"), ("check", "flow_fields")]⟩,
    ⟨"hbap_flow_method", [("area", "m2"), ("check", "flow_method")]⟩,
    ⟨"hbap_flow_rid", [("area", "m2"), ("check", "flow_rid")]⟩]
  cap := 4096

/-- RULES.json, row 28. -/
def rule28 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hbap_part_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 28, input_kind := ["pda.hbap_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_doc", "pda.hbap_part_doc"]
  relation := "pda.hbap_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hbap_part_doc"⟩]⟩
  expects := [⟨"hbap_doc_domain", [("area", "m2"), ("check", "doc_domain")]⟩]
  cap := 4096

/-- RULES.json, row 29. -/
def rule29 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hbap_part_docflow", profile := "pg-declared", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 29, input_kind := ["pda.hbap_part_docflow"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_docflow", "pda.hbap_part_docflow"]
  relation := "pda.hbap_part_docflow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hbap_part_docflow"⟩]⟩
  expects := [⟨"hbap_doc_flow", [("area", "m2"), ("check", "doc_flow")]⟩]
  cap := 4096

/-- RULES.json, row 30. -/
def rule30 : EachRule where
  row :=
    { rule_id := "fold.hba-1.hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 30, input_kind := ["pda.hba_roles_read"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba1", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_roles_read", "pda.hba_roles_read"]
  relation := "pda.hba_roles_read"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-1"⟩, ⟨⟨"part"⟩, none, some "hba_roles_read"⟩]⟩
  expects := [⟨"hba_roles_read", [("area", "m2"), ("check", "roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 31. -/
def rule31 : EachRule where
  row :=
    { rule_id := "fold.hba-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 31, input_kind := ["pda.hba_fold_hba1"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.hba_fold_hba1", "pda.hba_fold_hba1"]
  relation := "pda.hba_fold_hba1"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HBA-1"⟩]⟩
  expects := [
    ⟨"fold.hba-1.hba_1", [("for", "HBA-1"), ("part", "hba_1")]⟩,
    ⟨"fold.hba-1.hbap_part", [("for", "HBA-1"), ("part", "hbap_part")]⟩,
    ⟨"fold.hba-1.hbap_part_cc", [("for", "HBA-1"), ("part", "hbap_part_cc")]⟩,
    ⟨"fold.hba-1.hbap_part_flow", [("for", "HBA-1"), ("part", "hbap_part_flow")]⟩,
    ⟨"fold.hba-1.hbap_part_doc", [("for", "HBA-1"), ("part", "hbap_part_doc")]⟩,
    ⟨"fold.hba-1.hbap_part_docflow", [("for", "HBA-1"), ("part", "hbap_part_docflow")]⟩,
    ⟨"fold.hba-1.hba_roles_read", [("for", "HBA-1"), ("part", "hba_roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 32. -/
def rule32 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hba_2", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 32, input_kind := ["pda.hba_2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_2", "pda.hba_2"]
  relation := "pda.hba_2"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hba_2"⟩]⟩
  expects := [⟨"hba2", [("area", "m2"), ("obligation", "HBA-2")]⟩]
  cap := 4096

/-- RULES.json, row 33. -/
def rule33 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hbap_part", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 33, input_kind := ["pda.hbap_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part", "pda.hbap_part"]
  relation := "pda.hbap_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hbap_part"⟩]⟩
  expects := [
    ⟨"hbap_entry_form", [("area", "m2"), ("check", "entry_form")]⟩,
    ⟨"hbap_user_quoted", [("area", "m2"), ("check", "user_quoted")]⟩,
    ⟨"hbap_db_quoted", [("area", "m2"), ("check", "db_quoted")]⟩,
    ⟨"hbap_rule_addr", [("area", "m2"), ("check", "rule_addr")]⟩,
    ⟨"hbap_user_form", [("area", "m2"), ("check", "user_form")]⟩,
    ⟨"hbap_db_form", [("area", "m2"), ("check", "db_form")]⟩,
    ⟨"hbap_entry_repeat", [("area", "m2"), ("check", "entry_repeat")]⟩,
    ⟨"hbap_rule_method", [("area", "m2"), ("check", "rule_method")]⟩]
  cap := 4096

/-- RULES.json, row 34. -/
def rule34 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hbap_part_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 34, input_kind := ["pda.hbap_part_cc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_cc", "pda.hbap_part_cc"]
  relation := "pda.hbap_part_cc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hbap_part_cc"⟩]⟩
  expects := [
    ⟨"hbap_rule_cc", [("area", "m2"), ("check", "rule_cc")]⟩,
    ⟨"hbap_rule_cc_type", [("area", "m2"), ("check", "rule_cc_type")]⟩,
    ⟨"hbap_rule_cert_type", [("area", "m2"), ("check", "rule_cert_type")]⟩]
  cap := 4096

/-- RULES.json, row 35. -/
def rule35 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hbap_part_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 35, input_kind := ["pda.hbap_part_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_flow", "pda.hbap_part_flow"]
  relation := "pda.hbap_part_flow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hbap_part_flow"⟩]⟩
  expects := [
    ⟨"hbap_flow_addr", [("area", "m2"), ("check", "flow_addr")]⟩,
    ⟨"hbap_flow_fields", [("area", "m2"), ("check", "flow_fields")]⟩,
    ⟨"hbap_flow_method", [("area", "m2"), ("check", "flow_method")]⟩,
    ⟨"hbap_flow_rid", [("area", "m2"), ("check", "flow_rid")]⟩]
  cap := 4096

/-- RULES.json, row 36. -/
def rule36 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hbap_part_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 36, input_kind := ["pda.hbap_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_doc", "pda.hbap_part_doc"]
  relation := "pda.hbap_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hbap_part_doc"⟩]⟩
  expects := [⟨"hbap_doc_domain", [("area", "m2"), ("check", "doc_domain")]⟩]
  cap := 4096

/-- RULES.json, row 37. -/
def rule37 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hbap_part_docflow", profile := "pg-declared", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 37, input_kind := ["pda.hbap_part_docflow"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_docflow", "pda.hbap_part_docflow"]
  relation := "pda.hbap_part_docflow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hbap_part_docflow"⟩]⟩
  expects := [⟨"hbap_doc_flow", [("area", "m2"), ("check", "doc_flow")]⟩]
  cap := 4096

/-- RULES.json, row 38. -/
def rule38 : EachRule where
  row :=
    { rule_id := "fold.hba-2.hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 38, input_kind := ["pda.hba_roles_read"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba2", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_roles_read", "pda.hba_roles_read"]
  relation := "pda.hba_roles_read"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-2"⟩, ⟨⟨"part"⟩, none, some "hba_roles_read"⟩]⟩
  expects := [⟨"hba_roles_read", [("area", "m2"), ("check", "roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 39. -/
def rule39 : EachRule where
  row :=
    { rule_id := "fold.hba-2", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 39, input_kind := ["pda.hba_fold_hba2"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.hba_fold_hba2", "pda.hba_fold_hba2"]
  relation := "pda.hba_fold_hba2"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HBA-2"⟩]⟩
  expects := [
    ⟨"fold.hba-2.hba_2", [("for", "HBA-2"), ("part", "hba_2")]⟩,
    ⟨"fold.hba-2.hbap_part", [("for", "HBA-2"), ("part", "hbap_part")]⟩,
    ⟨"fold.hba-2.hbap_part_cc", [("for", "HBA-2"), ("part", "hbap_part_cc")]⟩,
    ⟨"fold.hba-2.hbap_part_flow", [("for", "HBA-2"), ("part", "hbap_part_flow")]⟩,
    ⟨"fold.hba-2.hbap_part_doc", [("for", "HBA-2"), ("part", "hbap_part_doc")]⟩,
    ⟨"fold.hba-2.hbap_part_docflow", [("for", "HBA-2"), ("part", "hbap_part_docflow")]⟩,
    ⟨"fold.hba-2.hba_roles_read", [("for", "HBA-2"), ("part", "hba_roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 40. -/
def rule40 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hba_3", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 40, input_kind := ["pda.hba_3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_3", "pda.hba_3"]
  relation := "pda.hba_3"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hba_3"⟩]⟩
  expects := [⟨"hba3", [("area", "m2"), ("obligation", "HBA-3")]⟩]
  cap := 4096

/-- RULES.json, row 41. -/
def rule41 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hbap_part", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 41, input_kind := ["pda.hbap_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part", "pda.hbap_part"]
  relation := "pda.hbap_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hbap_part"⟩]⟩
  expects := [
    ⟨"hbap_entry_form", [("area", "m2"), ("check", "entry_form")]⟩,
    ⟨"hbap_user_quoted", [("area", "m2"), ("check", "user_quoted")]⟩,
    ⟨"hbap_db_quoted", [("area", "m2"), ("check", "db_quoted")]⟩,
    ⟨"hbap_rule_addr", [("area", "m2"), ("check", "rule_addr")]⟩,
    ⟨"hbap_user_form", [("area", "m2"), ("check", "user_form")]⟩,
    ⟨"hbap_db_form", [("area", "m2"), ("check", "db_form")]⟩,
    ⟨"hbap_entry_repeat", [("area", "m2"), ("check", "entry_repeat")]⟩,
    ⟨"hbap_rule_method", [("area", "m2"), ("check", "rule_method")]⟩]
  cap := 4096

/-- RULES.json, row 42. -/
def rule42 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hbap_part_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 42, input_kind := ["pda.hbap_part_cc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_cc", "pda.hbap_part_cc"]
  relation := "pda.hbap_part_cc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hbap_part_cc"⟩]⟩
  expects := [
    ⟨"hbap_rule_cc", [("area", "m2"), ("check", "rule_cc")]⟩,
    ⟨"hbap_rule_cc_type", [("area", "m2"), ("check", "rule_cc_type")]⟩,
    ⟨"hbap_rule_cert_type", [("area", "m2"), ("check", "rule_cert_type")]⟩]
  cap := 4096

/-- RULES.json, row 43. -/
def rule43 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hbap_part_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 43, input_kind := ["pda.hbap_part_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_flow", "pda.hbap_part_flow"]
  relation := "pda.hbap_part_flow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hbap_part_flow"⟩]⟩
  expects := [
    ⟨"hbap_flow_addr", [("area", "m2"), ("check", "flow_addr")]⟩,
    ⟨"hbap_flow_fields", [("area", "m2"), ("check", "flow_fields")]⟩,
    ⟨"hbap_flow_method", [("area", "m2"), ("check", "flow_method")]⟩,
    ⟨"hbap_flow_rid", [("area", "m2"), ("check", "flow_rid")]⟩]
  cap := 4096

/-- RULES.json, row 44. -/
def rule44 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hbap_part_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 44, input_kind := ["pda.hbap_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_doc", "pda.hbap_part_doc"]
  relation := "pda.hbap_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hbap_part_doc"⟩]⟩
  expects := [⟨"hbap_doc_domain", [("area", "m2"), ("check", "doc_domain")]⟩]
  cap := 4096

/-- RULES.json, row 45. -/
def rule45 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hbap_part_docflow", profile := "pg-declared", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 45, input_kind := ["pda.hbap_part_docflow"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_docflow", "pda.hbap_part_docflow"]
  relation := "pda.hbap_part_docflow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hbap_part_docflow"⟩]⟩
  expects := [⟨"hbap_doc_flow", [("area", "m2"), ("check", "doc_flow")]⟩]
  cap := 4096

/-- RULES.json, row 46. -/
def rule46 : EachRule where
  row :=
    { rule_id := "fold.hba-3.hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 46, input_kind := ["pda.hba_roles_read"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba3", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_roles_read", "pda.hba_roles_read"]
  relation := "pda.hba_roles_read"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-3"⟩, ⟨⟨"part"⟩, none, some "hba_roles_read"⟩]⟩
  expects := [⟨"hba_roles_read", [("area", "m2"), ("check", "roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 47. -/
def rule47 : EachRule where
  row :=
    { rule_id := "fold.hba-3", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 47, input_kind := ["pda.hba_fold_hba3"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.hba_fold_hba3", "pda.hba_fold_hba3"]
  relation := "pda.hba_fold_hba3"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HBA-3"⟩]⟩
  expects := [
    ⟨"fold.hba-3.hba_3", [("for", "HBA-3"), ("part", "hba_3")]⟩,
    ⟨"fold.hba-3.hbap_part", [("for", "HBA-3"), ("part", "hbap_part")]⟩,
    ⟨"fold.hba-3.hbap_part_cc", [("for", "HBA-3"), ("part", "hbap_part_cc")]⟩,
    ⟨"fold.hba-3.hbap_part_flow", [("for", "HBA-3"), ("part", "hbap_part_flow")]⟩,
    ⟨"fold.hba-3.hbap_part_doc", [("for", "HBA-3"), ("part", "hbap_part_doc")]⟩,
    ⟨"fold.hba-3.hbap_part_docflow", [("for", "HBA-3"), ("part", "hbap_part_docflow")]⟩,
    ⟨"fold.hba-3.hba_roles_read", [("for", "HBA-3"), ("part", "hba_roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 48. -/
def rule48 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hba_4", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 48, input_kind := ["pda.hba_4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_4", "pda.hba_4"]
  relation := "pda.hba_4"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hba_4"⟩]⟩
  expects := [⟨"hba4", [("area", "m2"), ("obligation", "HBA-4")]⟩]
  cap := 4096

/-- RULES.json, row 49. -/
def rule49 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hbap_part", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 49, input_kind := ["pda.hbap_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part", "pda.hbap_part"]
  relation := "pda.hbap_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hbap_part"⟩]⟩
  expects := [
    ⟨"hbap_entry_form", [("area", "m2"), ("check", "entry_form")]⟩,
    ⟨"hbap_user_quoted", [("area", "m2"), ("check", "user_quoted")]⟩,
    ⟨"hbap_db_quoted", [("area", "m2"), ("check", "db_quoted")]⟩,
    ⟨"hbap_rule_addr", [("area", "m2"), ("check", "rule_addr")]⟩,
    ⟨"hbap_user_form", [("area", "m2"), ("check", "user_form")]⟩,
    ⟨"hbap_db_form", [("area", "m2"), ("check", "db_form")]⟩,
    ⟨"hbap_entry_repeat", [("area", "m2"), ("check", "entry_repeat")]⟩,
    ⟨"hbap_rule_method", [("area", "m2"), ("check", "rule_method")]⟩]
  cap := 4096

/-- RULES.json, row 50. -/
def rule50 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hbap_part_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 50, input_kind := ["pda.hbap_part_cc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_cc", "pda.hbap_part_cc"]
  relation := "pda.hbap_part_cc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hbap_part_cc"⟩]⟩
  expects := [
    ⟨"hbap_rule_cc", [("area", "m2"), ("check", "rule_cc")]⟩,
    ⟨"hbap_rule_cc_type", [("area", "m2"), ("check", "rule_cc_type")]⟩,
    ⟨"hbap_rule_cert_type", [("area", "m2"), ("check", "rule_cert_type")]⟩]
  cap := 4096

/-- RULES.json, row 51. -/
def rule51 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hbap_part_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 51, input_kind := ["pda.hbap_part_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_flow", "pda.hbap_part_flow"]
  relation := "pda.hbap_part_flow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hbap_part_flow"⟩]⟩
  expects := [
    ⟨"hbap_flow_addr", [("area", "m2"), ("check", "flow_addr")]⟩,
    ⟨"hbap_flow_fields", [("area", "m2"), ("check", "flow_fields")]⟩,
    ⟨"hbap_flow_method", [("area", "m2"), ("check", "flow_method")]⟩,
    ⟨"hbap_flow_rid", [("area", "m2"), ("check", "flow_rid")]⟩]
  cap := 4096

/-- RULES.json, row 52. -/
def rule52 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hbap_part_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 52, input_kind := ["pda.hbap_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_doc", "pda.hbap_part_doc"]
  relation := "pda.hbap_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hbap_part_doc"⟩]⟩
  expects := [⟨"hbap_doc_domain", [("area", "m2"), ("check", "doc_domain")]⟩]
  cap := 4096

/-- RULES.json, row 53. -/
def rule53 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hbap_part_docflow", profile := "pg-declared", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 53, input_kind := ["pda.hbap_part_docflow"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_docflow", "pda.hbap_part_docflow"]
  relation := "pda.hbap_part_docflow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hbap_part_docflow"⟩]⟩
  expects := [⟨"hbap_doc_flow", [("area", "m2"), ("check", "doc_flow")]⟩]
  cap := 4096

/-- RULES.json, row 54. -/
def rule54 : EachRule where
  row :=
    { rule_id := "fold.hba-4.hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 54, input_kind := ["pda.hba_roles_read"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba4", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_roles_read", "pda.hba_roles_read"]
  relation := "pda.hba_roles_read"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-4"⟩, ⟨⟨"part"⟩, none, some "hba_roles_read"⟩]⟩
  expects := [⟨"hba_roles_read", [("area", "m2"), ("check", "roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 55. -/
def rule55 : EachRule where
  row :=
    { rule_id := "fold.hba-4", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 55, input_kind := ["pda.hba_fold_hba4"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.hba_fold_hba4", "pda.hba_fold_hba4"]
  relation := "pda.hba_fold_hba4"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HBA-4"⟩]⟩
  expects := [
    ⟨"fold.hba-4.hba_4", [("for", "HBA-4"), ("part", "hba_4")]⟩,
    ⟨"fold.hba-4.hbap_part", [("for", "HBA-4"), ("part", "hbap_part")]⟩,
    ⟨"fold.hba-4.hbap_part_cc", [("for", "HBA-4"), ("part", "hbap_part_cc")]⟩,
    ⟨"fold.hba-4.hbap_part_flow", [("for", "HBA-4"), ("part", "hbap_part_flow")]⟩,
    ⟨"fold.hba-4.hbap_part_doc", [("for", "HBA-4"), ("part", "hbap_part_doc")]⟩,
    ⟨"fold.hba-4.hbap_part_docflow", [("for", "HBA-4"), ("part", "hbap_part_docflow")]⟩,
    ⟨"fold.hba-4.hba_roles_read", [("for", "HBA-4"), ("part", "hba_roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 56. -/
def rule56 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hba_5", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 56, input_kind := ["pda.hba_5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_5", "pda.hba_5"]
  relation := "pda.hba_5"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hba_5"⟩]⟩
  expects := [⟨"hba5", [("area", "m2"), ("obligation", "HBA-5")]⟩]
  cap := 4096

/-- RULES.json, row 57. -/
def rule57 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hbap_part", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 57, input_kind := ["pda.hbap_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part", "pda.hbap_part"]
  relation := "pda.hbap_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hbap_part"⟩]⟩
  expects := [
    ⟨"hbap_entry_form", [("area", "m2"), ("check", "entry_form")]⟩,
    ⟨"hbap_user_quoted", [("area", "m2"), ("check", "user_quoted")]⟩,
    ⟨"hbap_db_quoted", [("area", "m2"), ("check", "db_quoted")]⟩,
    ⟨"hbap_rule_addr", [("area", "m2"), ("check", "rule_addr")]⟩,
    ⟨"hbap_user_form", [("area", "m2"), ("check", "user_form")]⟩,
    ⟨"hbap_db_form", [("area", "m2"), ("check", "db_form")]⟩,
    ⟨"hbap_entry_repeat", [("area", "m2"), ("check", "entry_repeat")]⟩,
    ⟨"hbap_rule_method", [("area", "m2"), ("check", "rule_method")]⟩]
  cap := 4096

/-- RULES.json, row 58. -/
def rule58 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hbap_part_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 58, input_kind := ["pda.hbap_part_cc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_cc", "pda.hbap_part_cc"]
  relation := "pda.hbap_part_cc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hbap_part_cc"⟩]⟩
  expects := [
    ⟨"hbap_rule_cc", [("area", "m2"), ("check", "rule_cc")]⟩,
    ⟨"hbap_rule_cc_type", [("area", "m2"), ("check", "rule_cc_type")]⟩,
    ⟨"hbap_rule_cert_type", [("area", "m2"), ("check", "rule_cert_type")]⟩]
  cap := 4096

/-- RULES.json, row 59. -/
def rule59 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hbap_part_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 59, input_kind := ["pda.hbap_part_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_flow", "pda.hbap_part_flow"]
  relation := "pda.hbap_part_flow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hbap_part_flow"⟩]⟩
  expects := [
    ⟨"hbap_flow_addr", [("area", "m2"), ("check", "flow_addr")]⟩,
    ⟨"hbap_flow_fields", [("area", "m2"), ("check", "flow_fields")]⟩,
    ⟨"hbap_flow_method", [("area", "m2"), ("check", "flow_method")]⟩,
    ⟨"hbap_flow_rid", [("area", "m2"), ("check", "flow_rid")]⟩]
  cap := 4096

/-- RULES.json, row 60. -/
def rule60 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hbap_part_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 60, input_kind := ["pda.hbap_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_doc", "pda.hbap_part_doc"]
  relation := "pda.hbap_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hbap_part_doc"⟩]⟩
  expects := [⟨"hbap_doc_domain", [("area", "m2"), ("check", "doc_domain")]⟩]
  cap := 4096

/-- RULES.json, row 61. -/
def rule61 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hbap_part_docflow", profile := "pg-declared", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 61, input_kind := ["pda.hbap_part_docflow"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_docflow", "pda.hbap_part_docflow"]
  relation := "pda.hbap_part_docflow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hbap_part_docflow"⟩]⟩
  expects := [⟨"hbap_doc_flow", [("area", "m2"), ("check", "doc_flow")]⟩]
  cap := 4096

/-- RULES.json, row 62. -/
def rule62 : EachRule where
  row :=
    { rule_id := "fold.hba-5.hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 62, input_kind := ["pda.hba_roles_read"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba5", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_roles_read", "pda.hba_roles_read"]
  relation := "pda.hba_roles_read"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-5"⟩, ⟨⟨"part"⟩, none, some "hba_roles_read"⟩]⟩
  expects := [⟨"hba_roles_read", [("area", "m2"), ("check", "roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 63. -/
def rule63 : EachRule where
  row :=
    { rule_id := "fold.hba-5", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 63, input_kind := ["pda.hba_fold_hba5"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.hba_fold_hba5", "pda.hba_fold_hba5"]
  relation := "pda.hba_fold_hba5"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HBA-5"⟩]⟩
  expects := [
    ⟨"fold.hba-5.hba_5", [("for", "HBA-5"), ("part", "hba_5")]⟩,
    ⟨"fold.hba-5.hbap_part", [("for", "HBA-5"), ("part", "hbap_part")]⟩,
    ⟨"fold.hba-5.hbap_part_cc", [("for", "HBA-5"), ("part", "hbap_part_cc")]⟩,
    ⟨"fold.hba-5.hbap_part_flow", [("for", "HBA-5"), ("part", "hbap_part_flow")]⟩,
    ⟨"fold.hba-5.hbap_part_doc", [("for", "HBA-5"), ("part", "hbap_part_doc")]⟩,
    ⟨"fold.hba-5.hbap_part_docflow", [("for", "HBA-5"), ("part", "hbap_part_docflow")]⟩,
    ⟨"fold.hba-5.hba_roles_read", [("for", "HBA-5"), ("part", "hba_roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 64. -/
def rule64 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hba_6", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 64, input_kind := ["pda.hba_6"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_6", "pda.hba_6"]
  relation := "pda.hba_6"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hba_6"⟩]⟩
  expects := [⟨"hba6", [("area", "m2"), ("obligation", "HBA-6")]⟩]
  cap := 4096

/-- RULES.json, row 65. -/
def rule65 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hbap_part", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 65, input_kind := ["pda.hbap_part"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part", "pda.hbap_part"]
  relation := "pda.hbap_part"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hbap_part"⟩]⟩
  expects := [
    ⟨"hbap_entry_form", [("area", "m2"), ("check", "entry_form")]⟩,
    ⟨"hbap_user_quoted", [("area", "m2"), ("check", "user_quoted")]⟩,
    ⟨"hbap_db_quoted", [("area", "m2"), ("check", "db_quoted")]⟩,
    ⟨"hbap_rule_addr", [("area", "m2"), ("check", "rule_addr")]⟩,
    ⟨"hbap_user_form", [("area", "m2"), ("check", "user_form")]⟩,
    ⟨"hbap_db_form", [("area", "m2"), ("check", "db_form")]⟩,
    ⟨"hbap_entry_repeat", [("area", "m2"), ("check", "entry_repeat")]⟩,
    ⟨"hbap_rule_method", [("area", "m2"), ("check", "rule_method")]⟩]
  cap := 4096

/-- RULES.json, row 66. -/
def rule66 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hbap_part_cc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 66, input_kind := ["pda.hbap_part_cc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_cc", "pda.hbap_part_cc"]
  relation := "pda.hbap_part_cc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hbap_part_cc"⟩]⟩
  expects := [
    ⟨"hbap_rule_cc", [("area", "m2"), ("check", "rule_cc")]⟩,
    ⟨"hbap_rule_cc_type", [("area", "m2"), ("check", "rule_cc_type")]⟩,
    ⟨"hbap_rule_cert_type", [("area", "m2"), ("check", "rule_cert_type")]⟩]
  cap := 4096

/-- RULES.json, row 67. -/
def rule67 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hbap_part_flow", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 67, input_kind := ["pda.hbap_part_flow"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_flow", "pda.hbap_part_flow"]
  relation := "pda.hbap_part_flow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hbap_part_flow"⟩]⟩
  expects := [
    ⟨"hbap_flow_addr", [("area", "m2"), ("check", "flow_addr")]⟩,
    ⟨"hbap_flow_fields", [("area", "m2"), ("check", "flow_fields")]⟩,
    ⟨"hbap_flow_method", [("area", "m2"), ("check", "flow_method")]⟩,
    ⟨"hbap_flow_rid", [("area", "m2"), ("check", "flow_rid")]⟩]
  cap := 4096

/-- RULES.json, row 68. -/
def rule68 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hbap_part_doc", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 68, input_kind := ["pda.hbap_part_doc"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_doc", "pda.hbap_part_doc"]
  relation := "pda.hbap_part_doc"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hbap_part_doc"⟩]⟩
  expects := [⟨"hbap_doc_domain", [("area", "m2"), ("check", "doc_domain")]⟩]
  cap := 4096

/-- RULES.json, row 69. -/
def rule69 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hbap_part_docflow", profile := "pg-declared", schema_version := 1,
      phase := .parseBinding, priority := 1, source_order := 69, input_kind := ["pda.hbap_part_docflow"],
      bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hbap_part_docflow", "pda.hbap_part_docflow"]
  relation := "pda.hbap_part_docflow"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hbap_part_docflow"⟩]⟩
  expects := [⟨"hbap_doc_flow", [("area", "m2"), ("check", "doc_flow")]⟩]
  cap := 4096

/-- RULES.json, row 70. -/
def rule70 : EachRule where
  row :=
    { rule_id := "fold.hba-6.hba_roles_read", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 70, input_kind := ["pda.hba_roles_read"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.hba_fold_hba6", evidence := [], order := [], literal_refs := [],
      policy_refs := [] }
  reads := ["pda.hba_roles_read", "pda.hba_roles_read"]
  relation := "pda.hba_roles_read"
  order := .source
  keys := []
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"for"⟩, none, some "HBA-6"⟩, ⟨⟨"part"⟩, none, some "hba_roles_read"⟩]⟩
  expects := [⟨"hba_roles_read", [("area", "m2"), ("check", "roles_read")]⟩]
  cap := 4096

/-- RULES.json, row 71. -/
def rule71 : EachRule where
  row :=
    { rule_id := "fold.hba-6", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 2,
      source_order := 71, input_kind := ["pda.hba_fold_hba6"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 4096, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pda.hba_fold_hba6", "pda.hba_fold_hba6"]
  relation := "pda.hba_fold_hba6"
  order := .source
  keys := [⟨⟨"for"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"word"⟩, "not_evaluated", [], none⟩], .selection, some "not_evaluated"⟩,
    ⟨2, [⟨.literal, ⟨"word"⟩, "representation", [], none⟩], .selection, some "representation"⟩,
    ⟨3, [⟨.literal, ⟨"word"⟩, "missing_method", [], none⟩], .selection, some "missing_method"⟩,
    ⟨4, [⟨.literal, ⟨"word"⟩, "our_limit", [], none⟩], .selection, some "our_limit"⟩,
    ⟨5, [⟨.literal, ⟨"word"⟩, "missing_premise", [], none⟩], .selection, some "missing_premise"⟩,
    ⟨6, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩,
    ⟨7, [⟨.literal, ⟨"word"⟩, "not_observed", [], none⟩], .selection, some "not_observed"⟩,
    ⟨8, [⟨.literal, ⟨"word"⟩, "vacuous", [], none⟩], .selection, some "vacuous"⟩,
    ⟨9, [⟨.literal, ⟨"word"⟩, "holds", [], none⟩], .selection, some "holds"⟩,
    ⟨10, [⟨.literal, ⟨"word"⟩, "no_case", [], none⟩], .selection, some "no_case"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "HBA-6"⟩]⟩
  expects := [
    ⟨"fold.hba-6.hba_6", [("for", "HBA-6"), ("part", "hba_6")]⟩,
    ⟨"fold.hba-6.hbap_part", [("for", "HBA-6"), ("part", "hbap_part")]⟩,
    ⟨"fold.hba-6.hbap_part_cc", [("for", "HBA-6"), ("part", "hbap_part_cc")]⟩,
    ⟨"fold.hba-6.hbap_part_flow", [("for", "HBA-6"), ("part", "hbap_part_flow")]⟩,
    ⟨"fold.hba-6.hbap_part_doc", [("for", "HBA-6"), ("part", "hbap_part_doc")]⟩,
    ⟨"fold.hba-6.hbap_part_docflow", [("for", "HBA-6"), ("part", "hbap_part_docflow")]⟩,
    ⟨"fold.hba-6.hba_roles_read", [("for", "HBA-6"), ("part", "hba_roles_read")]⟩]
  cap := 4096

/-- RULES.json: the rows in the file's order. -/
def rules : List EachRule :=
  [
    rule0,
    rule1,
    rule2,
    rule3,
    rule4,
    rule5,
    rule6,
    rule7,
    rule8,
    rule9,
    rule10,
    rule11,
    rule12,
    rule13,
    rule14,
    rule15,
    rule16,
    rule17,
    rule18,
    rule19,
    rule20,
    rule21,
    rule22,
    rule23,
    rule24,
    rule25,
    rule26,
    rule27,
    rule28,
    rule29,
    rule30,
    rule31,
    rule32,
    rule33,
    rule34,
    rule35,
    rule36,
    rule37,
    rule38,
    rule39,
    rule40,
    rule41,
    rule42,
    rule43,
    rule44,
    rule45,
    rule46,
    rule47,
    rule48,
    rule49,
    rule50,
    rule51,
    rule52,
    rule53,
    rule54,
    rule55,
    rule56,
    rule57,
    rule58,
    rule59,
    rule60,
    rule61,
    rule62,
    rule63,
    rule64,
    rule65,
    rule66,
    rule67,
    rule68,
    rule69,
    rule70,
    rule71]

/-- KINDS.maker.json's kinds. -/
def makerKinds : List KindDecl :=
  [
    ⟨"pd.hba_membership", [⟨"row", .integer, false, none, .identity, none, none⟩, ⟨"member", .string, true, none, .value, none, none⟩, ⟨"role", .string, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.hba_document", [⟨"doc", .string, false, some ["m2"], .identity, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18", "outside"], .value, none, none⟩, ⟨"loaded", .string, false, some ["same", "different", "unknown", "absent", "not_of_type", "other_text"], .value, none, none⟩, ⟨"rules_equal", .boolean, true, none, .value, none, none⟩, ⟨"snap_errors", .integer, true, none, .value, none, none⟩, ⟨"hba_file_read", .string, false, some ["complete", "unread", "item_over_length", "unparsed", "beyond_reader"], .value, none, none⟩, ⟨"snap_errors_held", .string, false, some ["held", "not_sent", "not_of_type"], .value, none, none⟩, ⟨"flows_listed", .string, false, some ["declared", "absent", "not_of_type", "entry_not_object"], .value, none, none⟩, ⟨"domain_read", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"flows_read", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"domain_files", .string, false, some ["complete", "unread"], .value, none, none⟩, ⟨"rules_equal_held", .string, false, some ["held", "unit_not_built"], .value, none, none⟩, ⟨"parse_errors", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.hba_repl_domain", [⟨"doc", .string, false, some ["m2"], .identity, none, none⟩, ⟨"replication", .string, false, some ["named", "empty"], .value, none, none⟩], none⟩,
    ⟨"pd.hba_parse_error", [⟨"file", .string, false, none, .identity, none, none⟩, ⟨"line", .integer, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_pin_major", [⟨"obligation", .string, false, some ["HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6"], .identity, none, none⟩, ⟨"major", .string, false, some ["14", "15", "16", "17", "18"], .identity, none, none⟩], none⟩,
    ⟨"pd.hba_decl_net", [⟨"list", .string, false, some ["trusted", "standby"], .identity, none, none⟩, ⟨"network", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_decl_forbidden", [⟨"method", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_decl_role", [⟨"list", .string, false, some ["replication", "sensitive", "certificate"], .identity, none, none⟩, ⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_decl_shadow", [⟨"rule", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_rule", [⟨"rule", .string, false, none, .identity, none, none⟩, ⟨"rtype", .string, true, some ["local", "host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], .value, none, none⟩, ⟨"method", .string, true, some ["scram-sha-256", "md5", "password", "trust", "reject", "cert"], .value, none, none⟩, ⟨"clientcert", .string, true, some ["none", "verify-ca", "verify-full"], .value, none, none⟩, ⟨"shadow_listed", .string, false, some ["declared", "absent", "not_of_type", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"tuples_read", .string, false, some ["complete", "unread", "capped"], .value, none, none⟩, ⟨"self_reach", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.hba_rule_db", [⟨"rule", .string, false, none, .identity, none, none⟩, ⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_rule_user", [⟨"rule", .string, false, none, .identity, none, none⟩, ⟨"name", .string, false, none, .identity, none, none⟩], none⟩,
    ⟨"pd.hba_tuple", [⟨"transport", .string, false, some ["local", "plain", "tls", "gss"], .identity, none, none⟩, ⟨"database", .string, false, none, .identity, none, none⟩, ⟨"user", .string, false, none, .identity, none, none⟩, ⟨"address", .string, false, none, .identity, none, none⟩, ⟨"auth_ok", .string, false, some ["true", "false"], .identity, none, none⟩, ⟨"db_kind", .string, false, some ["replication", "named"], .value, none, none⟩, ⟨"hit_excl", .string, true, some ["matched", "no_match"], .value, none, none⟩, ⟨"rule_excl", .string, true, none, .value, none, none⟩, ⟨"acc_excl", .boolean, true, none, .value, none, none⟩, ⟨"hit_incl", .string, true, some ["matched", "no_match"], .value, none, none⟩, ⟨"rule_incl", .string, true, none, .value, none, none⟩, ⟨"acc_incl", .boolean, true, none, .value, none, none⟩, ⟨"trusted_listed", .string, false, some ["declared", "absent", "capped", "not_of_type", "item_over_length", "item_not_network", "name_twice"], .value, none, none⟩, ⟨"standby_listed", .string, false, some ["declared", "absent", "capped", "not_of_type", "item_over_length", "item_not_network", "name_twice"], .value, none, none⟩, ⟨"forbidden_listed", .string, false, some ["declared", "absent", "not_of_type", "item_over_length", "item_not_method", "name_twice"], .value, none, none⟩, ⟨"repl_listed", .string, false, some ["declared", "absent", "not_of_type", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"by_self", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.hba_addr_in", [⟨"address", .string, false, none, .identity, none, none⟩, ⟨"list", .string, false, some ["trusted", "standby"], .identity, none, none⟩], none⟩,
    ⟨"pd.hba_match", [⟨"rule", .string, false, none, .identity, none, none⟩, ⟨"transport", .string, false, some ["local", "plain", "tls", "gss"], .identity, none, none⟩, ⟨"database", .string, false, none, .identity, none, none⟩, ⟨"user", .string, false, none, .identity, none, none⟩, ⟨"address", .string, false, none, .identity, none, none⟩, ⟨"auth_ok", .string, false, some ["true", "false"], .identity, none, none⟩, ⟨"in_excl", .boolean, true, none, .value, none, none⟩, ⟨"in_incl", .boolean, true, none, .value, none, none⟩, ⟨"sens_listed", .string, false, some ["declared", "absent", "not_of_type", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"cert_listed", .string, false, some ["declared", "absent", "not_of_type", "item_over_length", "name_twice"], .value, none, none⟩, ⟨"by_self", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.hba_rule_reach", [⟨"rule", .string, false, none, .identity, none, none⟩, ⟨"reading", .string, false, some ["excl", "incl"], .identity, none, none⟩, ⟨"what", .string, false, some ["matched", "first"], .identity, none, none⟩], none⟩,
    ⟨"pd.hba_intended", [⟨"index", .integer, false, none, .identity, none, none⟩, ⟨"method", .string, true, some ["scram-sha-256", "md5", "password", "trust", "reject", "cert"], .value, none, none⟩, ⟨"hit_excl", .string, true, some ["matched", "no_match"], .value, none, none⟩, ⟨"rule_excl", .string, true, none, .value, none, none⟩, ⟨"hit_incl", .string, true, some ["matched", "no_match"], .value, none, none⟩, ⟨"rule_incl", .string, true, none, .value, none, none⟩, ⟨"by_self", .boolean, true, none, .value, none, none⟩, ⟨"flow_form", .string, false, some ["read", "field_outside", "method_outside"], .value, none, none⟩], none⟩,
    ⟨"pd.hbap_user", [⟨"hbap_thing", .string, false, none, .identity, none, none⟩, ⟨"hbap_plain", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.hbap_db", [⟨"hbap_thing", .string, false, none, .identity, none, none⟩, ⟨"hbap_plain", .boolean, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.hbap_rule", [⟨"hbap_thing", .string, false, none, .identity, none, none⟩, ⟨"hbap_rtype", .string, false, some ["local", "host", "hostssl", "hostnossl", "hostgssenc", "hostnogssenc"], .value, none, none⟩, ⟨"hbap_addr_form", .string, false, some ["ip_network", "all", "local", "other_text"], .value, none, none⟩, ⟨"hbap_method", .string, false, some ["scram-sha-256", "md5", "password", "trust", "reject", "cert", "ldap", "radius", "pam", "gss", "sspi", "peer", "ident", "oauth", "other_text"], .value, none, none⟩, ⟨"hbap_cc", .string, false, some ["none", "verify-ca", "verify-full", "other_text"], .value, none, none⟩], none⟩,
    ⟨"pd.hbap_entry", [⟨"hbap_thing", .string, false, none, .identity, none, none⟩, ⟨"hbap_quoted", .boolean, false, none, .value, none, none⟩, ⟨"hbap_plain", .boolean, false, none, .value, none, none⟩, ⟨"hbap_rule", .string, false, none, .value, none, none⟩, ⟨"hbap_field", .string, false, some ["databases", "users"], .value, none, none⟩, ⟨"hbap_name", .string, false, none, .value, none, none⟩, ⟨"hbap_form", .string, false, some ["name", "group", "file_list", "regex", "empty"], .value, none, none⟩, ⟨"hbap_same_n", .integer, false, none, .value, none, none⟩], none⟩,
    ⟨"pd.hbap_flow", [⟨"hbap_thing", .string, false, none, .identity, none, none⟩, ⟨"hbap_transport", .string, false, some ["local", "plain", "tls", "gss", "other_text", "not_string", "absent"], .value, none, none⟩, ⟨"hbap_user_json", .string, false, some ["string", "not_string", "absent"], .value, none, none⟩, ⟨"hbap_db_json", .string, false, some ["string", "not_string", "absent"], .value, none, none⟩, ⟨"hbap_addr_json", .string, false, some ["string", "not_string", "absent"], .value, none, none⟩, ⟨"hbap_addr_form", .string, true, some ["ip_address", "other_text"], .value, none, none⟩, ⟨"hbap_method", .string, false, some ["scram-sha-256", "md5", "password", "trust", "reject", "cert", "other_text", "not_string", "absent"], .value, none, none⟩, ⟨"hbap_rid_json", .string, false, some ["string", "not_string", "absent"], .value, none, none⟩, ⟨"hbap_rid", .string, true, none, .value, none, none⟩, ⟨"hbap_rid_plain", .boolean, true, none, .value, none, none⟩], none⟩,
    ⟨"pd.b67p_m7_decl", [⟨"b67p_at", .string, false, some ["declaration"], .identity, none, none⟩, ⟨"b67p_roles_read", .string, false, some ["complete", "unread", "row_no_name", "name_twice", "no_role"], .value, none, none⟩], none⟩]

/-- KINDS.answers.json's kinds. -/
def answerKinds : List KindDecl :=
  [
    ⟨"pda.hba_1", [⟨"transport", .string, true, some ["local", "plain", "tls", "gss"], .identity, none, none⟩, ⟨"database", .string, true, none, .identity, none, none⟩, ⟨"user", .string, true, none, .identity, none, none⟩, ⟨"address", .string, true, none, .identity, none, none⟩, ⟨"auth_ok", .string, true, some ["true", "false"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HBA-1"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_2", [⟨"index", .integer, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HBA-2"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_3", [⟨"rule", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HBA-3"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_4", [⟨"transport", .string, true, some ["local", "plain", "tls", "gss"], .identity, none, none⟩, ⟨"database", .string, true, none, .identity, none, none⟩, ⟨"user", .string, true, none, .identity, none, none⟩, ⟨"address", .string, true, none, .identity, none, none⟩, ⟨"auth_ok", .string, true, some ["true", "false"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HBA-4"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_5", [⟨"rule", .string, true, none, .identity, none, none⟩, ⟨"transport", .string, true, some ["local", "plain", "tls", "gss"], .identity, none, none⟩, ⟨"database", .string, true, none, .identity, none, none⟩, ⟨"user", .string, true, none, .identity, none, none⟩, ⟨"address", .string, true, none, .identity, none, none⟩, ⟨"auth_ok", .string, true, some ["true", "false"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HBA-5"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_6", [⟨"doc", .string, true, some ["m2"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"obligation", .string, false, some ["HBA-6"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hbap_part", [⟨"hbap_thing", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["entry_form", "user_quoted", "db_quoted", "rule_addr", "rule_ext", "user_form", "db_form", "entry_repeat", "rule_method"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hbap_part_cc", [⟨"hbap_thing", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["rule_cc", "rule_cc_type", "rule_cert_type"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hbap_part_flow", [⟨"hbap_thing", .string, true, none, .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["flow_addr", "flow_fields", "flow_method", "flow_rid"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hbap_part_doc", [⟨"doc", .string, true, some ["m2"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["doc_domain"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hbap_part_docflow", [⟨"doc", .string, true, some ["m2"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["doc_flow"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_fold_hba1", [⟨"for", .string, false, some ["HBA-1"], .identity, none, none⟩, ⟨"part", .string, false, some ["hba_1", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_fold_hba2", [⟨"for", .string, false, some ["HBA-2"], .identity, none, none⟩, ⟨"part", .string, false, some ["hba_2", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_fold_hba3", [⟨"for", .string, false, some ["HBA-3"], .identity, none, none⟩, ⟨"part", .string, false, some ["hba_3", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_fold_hba4", [⟨"for", .string, false, some ["HBA-4"], .identity, none, none⟩, ⟨"part", .string, false, some ["hba_4", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_fold_hba5", [⟨"for", .string, false, some ["HBA-5"], .identity, none, none⟩, ⟨"part", .string, false, some ["hba_5", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_fold_hba6", [⟨"for", .string, false, some ["HBA-6"], .identity, none, none⟩, ⟨"part", .string, false, some ["hba_6", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩,
    ⟨"pda.hba_roles_read", [⟨"b67p_at", .string, true, some ["declaration"], .identity, none, none⟩, ⟨"area", .string, false, some ["m2"], .identity, none, none⟩, ⟨"check", .string, false, some ["roles_read"], .identity, none, none⟩, ⟨"word", .string, true, some ["holds", "fails", "missing_method", "our_limit", "missing_premise", "vacuous", "not_observed", "no_case", "representation", "not_evaluated"], .value, none, none⟩, ⟨"missing", .string, true, none, .note, none, none⟩], none⟩]

/-- The member lookups the two kinds files declare. -/
def members : List Member :=
  [
    ⟨"pd.hba_document", ["doc"], "hba_pin6", "pd.hba_pin_major", [(.literal (.str "HBA-6"), "obligation"), (.operand "major", "major")], "pinned", "unpinned", .always⟩,
    ⟨"pd.hba_rule", ["rule"], "hba_pin3", "pd.hba_pin_major", [(.literal (.str "HBA-3"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    ⟨"pd.hba_rule", ["rule"], "hba_shadow", "pd.hba_decl_shadow", [(.operand "rule", "rule")], "allowed", "not_allowed", .at "shadow_listed" "declared"⟩,
    ⟨"pd.hba_rule", ["rule"], "hba_matched_excl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "excl"), "reading"), (.literal (.str "matched"), "what")], "matches", "matches_none", .at "tuples_read" "complete"⟩,
    ⟨"pd.hba_rule", ["rule"], "hba_matched_incl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "incl"), "reading"), (.literal (.str "matched"), "what")], "matches", "matches_none", .at "tuples_read" "complete"⟩,
    ⟨"pd.hba_rule", ["rule"], "hba_first_excl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "excl"), "reading"), (.literal (.str "first"), "what")], "first", "never_first", .at "tuples_read" "complete"⟩,
    ⟨"pd.hba_rule", ["rule"], "hba_first_incl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "incl"), "reading"), (.literal (.str "first"), "what")], "first", "never_first", .at "tuples_read" "complete"⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_pin1", "pd.hba_pin_major", [(.literal (.str "HBA-1"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_pin4", "pd.hba_pin_major", [(.literal (.str "HBA-4"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_forb_excl", "pd.hba_decl_forbidden", [(.operand "hba_m_excl", "method")], "forbidden", "not_forbidden", .at "forbidden_listed" "declared"⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_forb_incl", "pd.hba_decl_forbidden", [(.operand "hba_m_incl", "method")], "forbidden", "not_forbidden", .at "forbidden_listed" "declared"⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_trusted", "pd.hba_addr_in", [(.operand "address", "address"), (.literal (.str "trusted"), "list")], "inside", "outside", .at "trusted_listed" "declared"⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_standby", "pd.hba_addr_in", [(.operand "address", "address"), (.literal (.str "standby"), "list")], "inside", "outside", .at "standby_listed" "declared"⟩,
    ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_repl", "pd.hba_decl_role", [(.operand "user", "name"), (.literal (.str "replication"), "list")], "listed", "unlisted", .at "repl_listed" "declared"⟩,
    ⟨"pd.hba_match", ["rule", "transport", "database", "user", "address", "auth_ok"], "hba_pin5", "pd.hba_pin_major", [(.literal (.str "HBA-5"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    ⟨"pd.hba_match", ["rule", "transport", "database", "user", "address", "auth_ok"], "hba_sens", "pd.hba_decl_role", [(.operand "user", "name"), (.literal (.str "sensitive"), "list")], "listed", "unlisted", .at "sens_listed" "declared"⟩,
    ⟨"pd.hba_match", ["rule", "transport", "database", "user", "address", "auth_ok"], "hba_cert", "pd.hba_decl_role", [(.operand "user", "name"), (.literal (.str "certificate"), "list")], "listed", "unlisted", .at "cert_listed" "declared"⟩,
    ⟨"pd.hba_intended", ["index"], "hba_pin2", "pd.hba_pin_major", [(.literal (.str "HBA-2"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩]

/-- Every lookup the two kinds files declare: a membership, a copy or a count. -/
def lookups : List Lookup :=
  [
    .member ⟨"pd.hba_document", ["doc"], "hba_pin6", "pd.hba_pin_major", [(.literal (.str "HBA-6"), "obligation"), (.operand "major", "major")], "pinned", "unpinned", .always⟩,
    .copy ⟨"pd.hba_rule", "hba_major", "pd.hba_document", [(.literal (.str "m2"), "doc")], "major", none⟩,
    .copy ⟨"pd.hba_rule", "hba_loaded", "pd.hba_document", [(.literal (.str "m2"), "doc")], "loaded", none⟩,
    .copy ⟨"pd.hba_rule", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩,
    .member ⟨"pd.hba_rule", ["rule"], "hba_pin3", "pd.hba_pin_major", [(.literal (.str "HBA-3"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    .member ⟨"pd.hba_rule", ["rule"], "hba_shadow", "pd.hba_decl_shadow", [(.operand "rule", "rule")], "allowed", "not_allowed", .at "shadow_listed" "declared"⟩,
    .member ⟨"pd.hba_rule", ["rule"], "hba_matched_excl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "excl"), "reading"), (.literal (.str "matched"), "what")], "matches", "matches_none", .at "tuples_read" "complete"⟩,
    .member ⟨"pd.hba_rule", ["rule"], "hba_matched_incl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "incl"), "reading"), (.literal (.str "matched"), "what")], "matches", "matches_none", .at "tuples_read" "complete"⟩,
    .member ⟨"pd.hba_rule", ["rule"], "hba_first_excl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "excl"), "reading"), (.literal (.str "first"), "what")], "first", "never_first", .at "tuples_read" "complete"⟩,
    .member ⟨"pd.hba_rule", ["rule"], "hba_first_incl", "pd.hba_rule_reach", [(.operand "rule", "rule"), (.literal (.str "incl"), "reading"), (.literal (.str "first"), "what")], "first", "never_first", .at "tuples_read" "complete"⟩,
    .copy ⟨"pd.hba_tuple", "hba_major", "pd.hba_document", [(.literal (.str "m2"), "doc")], "major", none⟩,
    .copy ⟨"pd.hba_tuple", "hba_loaded", "pd.hba_document", [(.literal (.str "m2"), "doc")], "loaded", none⟩,
    .copy ⟨"pd.hba_tuple", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩,
    .copy ⟨"pd.hba_tuple", "hba_repl_dom", "pd.hba_repl_domain", [(.literal (.str "m2"), "doc")], "replication", none⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_pin1", "pd.hba_pin_major", [(.literal (.str "HBA-1"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_pin4", "pd.hba_pin_major", [(.literal (.str "HBA-4"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    .copy ⟨"pd.hba_tuple", "hba_m_excl", "pd.hba_rule", [(.operand "rule_excl", "rule")], "method", none⟩,
    .copy ⟨"pd.hba_tuple", "hba_m_incl", "pd.hba_rule", [(.operand "rule_incl", "rule")], "method", none⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_forb_excl", "pd.hba_decl_forbidden", [(.operand "hba_m_excl", "method")], "forbidden", "not_forbidden", .at "forbidden_listed" "declared"⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_forb_incl", "pd.hba_decl_forbidden", [(.operand "hba_m_incl", "method")], "forbidden", "not_forbidden", .at "forbidden_listed" "declared"⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_trusted", "pd.hba_addr_in", [(.operand "address", "address"), (.literal (.str "trusted"), "list")], "inside", "outside", .at "trusted_listed" "declared"⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_standby", "pd.hba_addr_in", [(.operand "address", "address"), (.literal (.str "standby"), "list")], "inside", "outside", .at "standby_listed" "declared"⟩,
    .member ⟨"pd.hba_tuple", ["transport", "database", "user", "address", "auth_ok"], "hba_repl", "pd.hba_decl_role", [(.operand "user", "name"), (.literal (.str "replication"), "list")], "listed", "unlisted", .at "repl_listed" "declared"⟩,
    .copy ⟨"pd.hba_tuple", "hba_pm_excl", "pd.hbap_rule", [(.operand "rule_excl", "hbap_thing")], "hbap_method", none⟩,
    .copy ⟨"pd.hba_tuple", "hba_pm_incl", "pd.hbap_rule", [(.operand "rule_incl", "hbap_thing")], "hbap_method", none⟩,
    .copy ⟨"pd.hba_match", "hba_major", "pd.hba_document", [(.literal (.str "m2"), "doc")], "major", none⟩,
    .copy ⟨"pd.hba_match", "hba_loaded", "pd.hba_document", [(.literal (.str "m2"), "doc")], "loaded", none⟩,
    .copy ⟨"pd.hba_match", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩,
    .member ⟨"pd.hba_match", ["rule", "transport", "database", "user", "address", "auth_ok"], "hba_pin5", "pd.hba_pin_major", [(.literal (.str "HBA-5"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    .copy ⟨"pd.hba_match", "hba_r_type", "pd.hba_rule", [(.operand "rule", "rule")], "rtype", none⟩,
    .copy ⟨"pd.hba_match", "hba_r_method", "pd.hba_rule", [(.operand "rule", "rule")], "method", none⟩,
    .copy ⟨"pd.hba_match", "hba_r_cc", "pd.hba_rule", [(.operand "rule", "rule")], "clientcert", none⟩,
    .copy ⟨"pd.hba_match", "hba_pm", "pd.hbap_rule", [(.operand "rule", "hbap_thing")], "hbap_method", none⟩,
    .member ⟨"pd.hba_match", ["rule", "transport", "database", "user", "address", "auth_ok"], "hba_sens", "pd.hba_decl_role", [(.operand "user", "name"), (.literal (.str "sensitive"), "list")], "listed", "unlisted", .at "sens_listed" "declared"⟩,
    .member ⟨"pd.hba_match", ["rule", "transport", "database", "user", "address", "auth_ok"], "hba_cert", "pd.hba_decl_role", [(.operand "user", "name"), (.literal (.str "certificate"), "list")], "listed", "unlisted", .at "cert_listed" "declared"⟩,
    .copy ⟨"pd.hba_intended", "hba_major", "pd.hba_document", [(.literal (.str "m2"), "doc")], "major", none⟩,
    .copy ⟨"pd.hba_intended", "hba_loaded", "pd.hba_document", [(.literal (.str "m2"), "doc")], "loaded", none⟩,
    .copy ⟨"pd.hba_intended", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩,
    .member ⟨"pd.hba_intended", ["index"], "hba_pin2", "pd.hba_pin_major", [(.literal (.str "HBA-2"), "obligation"), (.operand "hba_major", "major")], "pinned", "unpinned", .always⟩,
    .copy ⟨"pd.hba_intended", "hba_m_excl", "pd.hba_rule", [(.operand "rule_excl", "rule")], "method", none⟩,
    .copy ⟨"pd.hba_intended", "hba_m_incl", "pd.hba_rule", [(.operand "rule_incl", "rule")], "method", none⟩,
    .copy ⟨"pd.hba_intended", "hba_pm_excl", "pd.hbap_rule", [(.operand "rule_excl", "hbap_thing")], "hbap_method", none⟩,
    .copy ⟨"pd.hba_intended", "hba_pm_incl", "pd.hbap_rule", [(.operand "rule_incl", "hbap_thing")], "hbap_method", none⟩,
    .copy ⟨"pd.hbap_user", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩,
    .copy ⟨"pd.hbap_db", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩,
    .copy ⟨"pd.hbap_entry", "hba_file", "pd.hba_document", [(.literal (.str "m2"), "doc")], "hba_file_read", none⟩]

/-- The kinds that declare an `empty`. -/
def emptyKinds : List String :=
  [
    "pd.hba_rule",
    "pd.hba_tuple",
    "pd.hba_match",
    "pd.hba_intended",
    "pd.hbap_user",
    "pd.hbap_db",
    "pd.hbap_rule",
    "pd.hbap_entry",
    "pd.hbap_flow"]

/-- The empty declarations the two kinds files carry, in the files' order. -/
def empties : List EmptyDecl :=
  [
    ⟨"pd.hba_rule", .at "pd.hba_document" "hba_file_read" "complete"⟩,
    ⟨"pd.hba_tuple", .at "pd.hba_document" "domain_files" "complete"⟩,
    ⟨"pd.hba_match", .at "pd.hba_document" "domain_files" "complete"⟩,
    ⟨"pd.hba_intended", .at "pd.hba_document" "flows_read" "complete"⟩,
    ⟨"pd.hbap_user", .at "pd.hba_document" "domain_files" "complete"⟩,
    ⟨"pd.hbap_db", .at "pd.hba_document" "domain_files" "complete"⟩,
    ⟨"pd.hbap_rule", .at "pd.hba_document" "hba_file_read" "complete"⟩,
    ⟨"pd.hbap_entry", .at "pd.hba_document" "hba_file_read" "complete"⟩,
    ⟨"pd.hbap_flow", .at "pd.hba_document" "flows_read" "complete"⟩]

/-- The non-gap maker kinds whose listing is `document` or `declared` (not `source`), in the file's order. -/
def listedKinds : List String :=
  [
    "pd.hba_membership",
    "pd.hba_document",
    "pd.hba_repl_domain",
    "pd.hba_parse_error",
    "pd.hba_pin_major",
    "pd.hba_decl_net",
    "pd.hba_decl_forbidden",
    "pd.hba_decl_role",
    "pd.hba_decl_shadow",
    "pd.hba_rule",
    "pd.hba_rule_db",
    "pd.hba_rule_user",
    "pd.hba_tuple",
    "pd.hba_addr_in",
    "pd.hba_match",
    "pd.hba_rule_reach",
    "pd.hba_intended",
    "pd.hbap_user",
    "pd.hbap_db",
    "pd.hbap_rule",
    "pd.hbap_entry",
    "pd.hbap_flow",
    "pd.b67p_m7_decl"]

/-- The gap constructs the two kinds files declare. -/
def gapConstructs : List GapConstruct :=
  []

/-- The operands that carry one of the four operand keys, each key as some text or none. -/
def operandKeys : List OperandKeys :=
  []

/-- WORDS.json: the no-case word, each word with its reading, and the order. -/
def words : Fold.WordsFile where
  noCase := "no_case"
  words := [
    ⟨"holds", some .holds, none⟩,
    ⟨"fails", some .disproven, none⟩,
    ⟨"missing_method", some .notEstablished, none⟩,
    ⟨"our_limit", some .notEstablished, none⟩,
    ⟨"missing_premise", some .notEstablished, none⟩,
    ⟨"vacuous", some .notEstablished, none⟩,
    ⟨"not_observed", some .notEstablished, none⟩,
    ⟨"no_case", none, none⟩,
    ⟨"representation", some .notEstablished, none⟩,
    ⟨"not_evaluated", some .notEstablished, none⟩]
  order := ["not_evaluated", "representation", "missing_method", "our_limit", "missing_premise", "fails", "not_observed", "vacuous", "holds", "no_case"]

/-- WORDS.json's answer kinds, each with its stamp fields and their literals. -/
def answerStamps : List (String × List (String × List String)) :=
  [
    ("pda.su1", [("area", ["m7"]), ("obligation", ["SU-1"])]),
    ("pda.premr_part", [("area", ["premises"]), ("check", ["release_conflict"])]),
    ("pda.b67p_m7", [("area", ["m7"]), ("check", ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"])]),
    ("pda.b67p_m7_k2", [("area", ["m7"]), ("check", ["m7_prefix", "m7_name_empty", "m7_name_long", "m7_name_public", "m7_declname", "m7_roles_twice"])]),
    ("pda.fold_part", [("for", ["SU-1"]), ("part", ["su1", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.obligation", [("obligation", ["PRIV-1", "PRIV-2", "PRIV-3", "PRIV-4", "PRIV-5", "PRIV-6", "GRANT-OPTION-POLICY", "HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6", "TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5", "REP-1", "REP-2", "REP-3", "REP-3-CONFIG", "RLS-1", "RLS-2", "RLS-3", "RLS-4", "SD-1", "SD-2", "SD-3", "SD-4", "SU-1", "SU-2", "SU-3", "SU-4", "LR-1", "LR-1-SCOPE", "LR-2", "LR-2-APPLY", "LR-3", "LR-4"])]),
    ("pda.su2", [("area", ["m7"]), ("obligation", ["SU-2"])]),
    ("pda.su3", [("area", ["m7"]), ("obligation", ["SU-3"])]),
    ("pda.su4", [("area", ["m7"]), ("obligation", ["SU-4"])]),
    ("pda.su4_owner", [("area", ["m7"]), ("obligation", ["SU-4"])]),
    ("pda.fold_part_su2", [("for", ["SU-2"]), ("part", ["su2", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.fold_part_su3", [("for", ["SU-3"]), ("part", ["su3", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.fold_part_su4", [("for", ["SU-4"]), ("part", ["su4", "su4_owner", "premr", "b67p_m7", "b67p_m7_k2"])]),
    ("pda.tls_1", [("area", ["m3"]), ("obligation", ["TLS-1"])]),
    ("pda.tls_1_doc", [("area", ["m3"]), ("obligation", ["TLS-1"])]),
    ("pda.tls_2", [("area", ["m3"]), ("obligation", ["TLS-2"])]),
    ("pda.tls_2_doc", [("area", ["m3"]), ("obligation", ["TLS-2"])]),
    ("pda.tls_3", [("area", ["m3"]), ("obligation", ["TLS-3"])]),
    ("pda.tls_3_doc", [("area", ["m3"]), ("obligation", ["TLS-3"])]),
    ("pda.tls_4", [("area", ["m3"]), ("obligation", ["TLS-4"])]),
    ("pda.tls_5", [("area", ["m3"]), ("obligation", ["TLS-5"])]),
    ("pda.tlsp_m3_23", [("area", ["m3"]), ("check", ["tlsp_uentry", "tlsp_uentry_len", "tlsp_ext", "tlsp_method"])]),
    ("pda.tlsp_m3_23r", [("area", ["m3"]), ("check", ["tlsp_uentry", "tlsp_uentry_len", "tlsp_ext", "tlsp_method"])]),
    ("pda.tlsp_m3_2", [("area", ["m3"]), ("check", ["tlsp_sslfiles"])]),
    ("pda.tlsp_m3_3", [("area", ["m3"]), ("check", ["tlsp_ccert", "tlsp_ccert_nossl", "tlsp_cert_nossl"])]),
    ("pda.tlsp_m3_4", [("area", ["m3"]), ("check", ["tlsp_minp", "tlsp_floor"])]),
    ("pda.tlsp_m3_4d", [("area", ["m3"]), ("check", ["tlsp_minp", "tlsp_floor"])]),
    ("pda.tlsp_m3_5", [("area", ["m3"]), ("check", ["tlsp_kmode", "tlsp_kowner"])]),
    ("pda.tlsp_m3_g03", [("area", ["m3"]), ("check", ["tlsp_applying"])]),
    ("pda.tlsp_m3_ch", [("area", ["m3"]), ("check", ["tlsp_channel"])]),
    ("pda.tls_fold_1", [("for", ["TLS-1"]), ("part", ["tls_1", "tls_1_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_2", [("for", ["TLS-2"]), ("part", ["tls_2", "tls_2_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_3", [("for", ["TLS-3"]), ("part", ["tls_3", "tls_3_doc", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_4", [("for", ["TLS-4"]), ("part", ["tls_4", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.tls_fold_5", [("for", ["TLS-5"]), ("part", ["tls_5", "tlsp_m3_g03", "tlsp_m3_ch", "tlsp_m3_23", "tlsp_m3_23r", "tlsp_m3_2", "tlsp_m3_3", "tlsp_m3_4", "tlsp_m3_4d", "tlsp_m3_5"])]),
    ("pda.rls_premr_part", [("area", ["premises"]), ("check", ["release_conflict"])]),
    ("pda.rls_rls1", [("area", ["m5"]), ("obligation", ["RLS-1"])]),
    ("pda.rls_rls2", [("area", ["m5"]), ("obligation", ["RLS-2"])]),
    ("pda.rls_rls2_req", [("area", ["m5"]), ("obligation", ["RLS-2"])]),
    ("pda.rls_rls3", [("area", ["m5"]), ("obligation", ["RLS-3"])]),
    ("pda.rls_rls4", [("area", ["m5"]), ("obligation", ["RLS-4"])]),
    ("pda.rlsp_part", [("area", ["m5"]), ("check", ["c01", "c03", "c04", "c20"])]),
    ("pda.rlsp_part_234", [("area", ["m5"]), ("check", ["c02"])]),
    ("pda.rlsp_part_2", [("area", ["m5"]), ("check", ["c10"])]),
    ("pda.rlsp_part_3", [("area", ["m5"]), ("check", ["c11"])]),
    ("pda.rlsp_part_k2", [("area", ["m5"]), ("check", ["c01", "c03", "c04", "c20"])]),
    ("pda.rls_fold_1", [("for", ["RLS-1"]), ("part", ["rls1", "rlsp", "rlsp_k2", "premr"])]),
    ("pda.rls_fold_2", [("for", ["RLS-2"]), ("part", ["rls2", "rls2req", "rlsp", "rlsp_k2", "rlsp_234", "rlsp_2", "premr"])]),
    ("pda.rls_fold_3", [("for", ["RLS-3"]), ("part", ["rls3", "rlsp", "rlsp_k2", "rlsp_234", "rlsp_3", "premr"])]),
    ("pda.rls_fold_4", [("for", ["RLS-4"]), ("part", ["rls4", "rlsp", "rlsp_k2", "rlsp_234", "premr"])]),
    ("pda.hba_1", [("area", ["m2"]), ("obligation", ["HBA-1"])]),
    ("pda.hba_2", [("area", ["m2"]), ("obligation", ["HBA-2"])]),
    ("pda.hba_3", [("area", ["m2"]), ("obligation", ["HBA-3"])]),
    ("pda.hba_4", [("area", ["m2"]), ("obligation", ["HBA-4"])]),
    ("pda.hba_5", [("area", ["m2"]), ("obligation", ["HBA-5"])]),
    ("pda.hba_6", [("area", ["m2"]), ("obligation", ["HBA-6"])]),
    ("pda.hbap_part", [("area", ["m2"]), ("check", ["entry_form", "user_quoted", "db_quoted", "rule_addr", "rule_ext", "user_form", "db_form", "entry_repeat", "rule_method"])]),
    ("pda.hbap_part_cc", [("area", ["m2"]), ("check", ["rule_cc", "rule_cc_type", "rule_cert_type"])]),
    ("pda.hbap_part_flow", [("area", ["m2"]), ("check", ["flow_addr", "flow_fields", "flow_method", "flow_rid"])]),
    ("pda.hbap_part_doc", [("area", ["m2"]), ("check", ["doc_domain"])]),
    ("pda.hbap_part_docflow", [("area", ["m2"]), ("check", ["doc_flow"])]),
    ("pda.hba_fold_hba1", [("for", ["HBA-1"]), ("part", ["hba_1", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba2", [("for", ["HBA-2"]), ("part", ["hba_2", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba3", [("for", ["HBA-3"]), ("part", ["hba_3", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba4", [("for", ["HBA-4"]), ("part", ["hba_4", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba5", [("for", ["HBA-5"]), ("part", ["hba_5", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_fold_hba6", [("for", ["HBA-6"]), ("part", ["hba_6", "hbap_part", "hbap_part_cc", "hbap_part_flow", "hbap_part_doc", "hbap_part_docflow", "hba_roles_read"])]),
    ("pda.hba_roles_read", [("area", ["m2"]), ("check", ["roles_read"])]),
    ("pda.sd1", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_auth", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_schema", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_acl", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd1_db", [("area", ["m6"]), ("obligation", ["SD-1"])]),
    ("pda.sd3", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_auth", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_schema", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_acl", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd3_db", [("area", ["m6"]), ("obligation", ["SD-3"])]),
    ("pda.sd2", [("area", ["m6"]), ("obligation", ["SD-2"])]),
    ("pda.sd4", [("area", ["m6"]), ("obligation", ["SD-4"])]),
    ("pda.sd2_auth", [("area", ["m6"]), ("obligation", ["SD-2"])]),
    ("pda.sd4_auth", [("area", ["m6"]), ("obligation", ["SD-4"])]),
    ("pda.sd1_fold_part", [("for", ["SD-1"]), ("part", ["sd1", "sd1auth", "sd1schema", "sd1acl", "sd1db", "premr"])]),
    ("pda.sd3_fold_part", [("for", ["SD-3"]), ("part", ["sd3", "sd3auth", "sd3schema", "sd3acl", "sd3db", "premr"])]),
    ("pda.sd2_fold_part", [("for", ["SD-2"]), ("part", ["sd2", "sd2auth", "premr"])]),
    ("pda.sd4_fold_part", [("for", ["SD-4"]), ("part", ["sd4", "sd4auth", "premr"])])]

end Assure.PgDeclaredHostAccessRules
