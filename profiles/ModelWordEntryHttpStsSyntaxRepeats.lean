import profiles.HttpObservedNosniffRules
import profiles.HttpObservedStsSyntaxRules

/-! THE REPEATS OF THE `sts-syntax` ENTRY ARE EQUAL: the kinds that observed HTTP's `sts-syntax` term
(profiles/HttpObservedStsSyntaxRules.lean) repeats from its `nosniff` term (profiles/HttpObservedNosniffRules.lean)
are the `nosniff` term's, declaration for declaration, and their member lookups are disjoint. The `sts-syntax` entry's
member lookups and kinds' declarations are the two terms' joined (profiles/ModelWordEntryHttpStsSyntax.lean,
`httpStsSyntaxEntry`), so the repeated kinds stand twice there; the lines here say that each repeat is the same value
as the declaration it repeats and that no member lookup is shared.

THE LINES, each decided over the two printed terms: the makers' kind `ho.withheld` has one declaration in both terms
(`httpStsSyntax_makers_repeat`); each of the three answer kinds both terms declare, `hoa.admission_part`,
`hoa.doc_part` and `hoa.obligation`, has one declaration in both (`httpStsSyntax_answers_repeat`); and no member lookup
of `sts-syntax` shares an asking kind and lookup name with any member lookup of `nosniff`
(`httpStsSyntax_members_disjoint`).

NOT ESTABLISHED HERE: that the evaluator, which refuses such a repeat across the files it is handed, reads the two
groups' files as the model's entry joins them; and anything of a run. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The first declaration of a kind in a list of kinds' declarations, found by the kind's name. -/
def stsSyntaxDeclOf (kind : String) (decls : List KindDecl) : Option KindDecl :=
  decls.find? (fun (d : KindDecl) => d.kind == kind)

/-- THE MAKERS' KIND REPEATED: `ho.withheld` is declared in both terms, and its declaration in `sts-syntax` is its
declaration in `nosniff`. -/
theorem httpStsSyntax_makers_repeat :
    (stsSyntaxDeclOf "ho.withheld" HttpObservedStsSyntaxRules.makerKinds).isSome = true ∧
      stsSyntaxDeclOf "ho.withheld" HttpObservedStsSyntaxRules.makerKinds =
        stsSyntaxDeclOf "ho.withheld" HttpObservedNosniffRules.makerKinds := by
  decide

/-- THE ANSWER KINDS REPEATED: for each of `hoa.admission_part`, `hoa.doc_part` and `hoa.obligation`, both terms
declare the kind, and its declaration in the `sts-syntax` term is its declaration in the `nosniff` term. -/
theorem httpStsSyntax_answers_repeat : ∀ k ∈ ["hoa.admission_part", "hoa.doc_part", "hoa.obligation"],
    (stsSyntaxDeclOf k HttpObservedStsSyntaxRules.answerKinds).isSome = true ∧
      stsSyntaxDeclOf k HttpObservedStsSyntaxRules.answerKinds =
        stsSyntaxDeclOf k HttpObservedNosniffRules.answerKinds := by
  decide

/-- THE MEMBER LOOKUPS ARE DISJOINT: no member lookup of `sts-syntax` has the same asking kind and lookup name as any
member lookup of `nosniff`. -/
theorem httpStsSyntax_members_disjoint :
    ∀ m ∈ HttpObservedStsSyntaxRules.members, ∀ n ∈ HttpObservedNosniffRules.members,
      m.asker ≠ n.asker ∨ m.name ≠ n.name := by
  decide

end Assure.ModelWord
