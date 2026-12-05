import profiles.HttpObservedFramingCookieRules
import profiles.HttpObservedNosniffRules

/-! THE REPEATS OF THE `framing-cookie` ENTRY ARE EQUAL: the kinds that observed HTTP's `framing-cookie` term
(profiles/HttpObservedFramingCookieRules.lean) repeats from its `nosniff` term (profiles/HttpObservedNosniffRules.lean)
are the `nosniff` term's, declaration for declaration, and their member lookups are disjoint. The `framing-cookie`
entry's member lookups and kinds' declarations are the two terms' joined
(profiles/ModelWordEntryHttpFramingCookie.lean, `httpFramingCookieEntry`), so the repeated kinds stand twice there; the
lines here say that each repeat is the same value as the declaration it repeats and that no member lookup is shared.

THE LINES, each decided over the two printed terms: the makers' kind `ho.withheld` has one declaration in both terms
(`httpFramingCookie_makers_repeat`); each of the three answer kinds both terms declare, `hoa.admission_part`,
`hoa.doc_part` and `hoa.obligation`, has one declaration in both (`httpFramingCookie_answers_repeat`); and no member
lookup of `framing-cookie` shares an asking kind and lookup name with any member lookup of `nosniff`
(`httpFramingCookie_members_disjoint`).

NOT ESTABLISHED HERE: that the evaluator, which refuses such a repeat across the files it is handed, reads the two
groups' files as the model's entry joins them; and anything of a run. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The first declaration of a kind in a list of kinds' declarations, found by the kind's name. -/
def framingCookieDeclOf (kind : String) (decls : List KindDecl) : Option KindDecl :=
  decls.find? (fun (d : KindDecl) => d.kind == kind)

/-- THE MAKERS' KIND REPEATED: `ho.withheld` is declared in both terms, and its declaration in `framing-cookie` is its
declaration in `nosniff`. -/
theorem httpFramingCookie_makers_repeat :
    (framingCookieDeclOf "ho.withheld" HttpObservedFramingCookieRules.makerKinds).isSome = true ∧
      framingCookieDeclOf "ho.withheld" HttpObservedFramingCookieRules.makerKinds =
        framingCookieDeclOf "ho.withheld" HttpObservedNosniffRules.makerKinds := by
  decide

/-- THE ANSWER KINDS REPEATED: for each of `hoa.admission_part`, `hoa.doc_part` and `hoa.obligation`, both terms
declare the kind, and its declaration in the `framing-cookie` term is its declaration in the `nosniff` term. -/
theorem httpFramingCookie_answers_repeat : ∀ k ∈ ["hoa.admission_part", "hoa.doc_part", "hoa.obligation"],
    (framingCookieDeclOf k HttpObservedFramingCookieRules.answerKinds).isSome = true ∧
      framingCookieDeclOf k HttpObservedFramingCookieRules.answerKinds =
        framingCookieDeclOf k HttpObservedNosniffRules.answerKinds := by
  decide

/-- THE MEMBER LOOKUPS ARE DISJOINT: no member lookup of `framing-cookie` has the same asking kind and lookup name as
any member lookup of `nosniff`. -/
theorem httpFramingCookie_members_disjoint :
    ∀ m ∈ HttpObservedFramingCookieRules.members, ∀ n ∈ HttpObservedNosniffRules.members,
      m.asker ≠ n.asker ∨ m.name ≠ n.name := by
  decide

end Assure.ModelWord
