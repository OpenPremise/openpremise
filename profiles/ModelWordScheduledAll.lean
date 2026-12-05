import profiles.ModelWordScheduled
import profiles.ModelWordEntryPgLogicalReplicationScheduled
import profiles.ModelWordEntryPgPhysicalReplicationScheduled
import profiles.ModelWordEntryPgPrivilegesScheduled
import profiles.ModelWordEntryMysqlConnScheduled
import profiles.ModelWordEntryHttpNosniffScheduled
import profiles.ModelWordEntryHttpCacheStsScheduled
import profiles.ModelWordEntryFastapiScheduled
import profiles.ModelWordEntryDjangoScheduled
import profiles.ModelWordEntryStdlibHttpScheduled
import profiles.ModelWordEntryPgObservedBaselineScheduled
import profiles.ModelWordEntryHttpFramingCookieScheduled
import profiles.ModelWordEntryHttpStsSyntaxScheduled
import profiles.ModelWordEntryPgTlsScheduled
import profiles.ModelWordEntryPgRlsScheduled
import profiles.ModelWordEntryPgHbaScheduled
import profiles.ModelWordEntryFlaskScheduled
import profiles.ModelWordEntryPgSearchPathScheduled
import profiles.ModelWordEntryDjangoTokensScheduled
import profiles.ModelWordEntryExpressScheduled
import profiles.ModelWordEntryNextjsScheduled
import profiles.ModelWordEntryDjangoPackScheduled
import profiles.ModelWordEntryDjangoSecondFactorScheduled
import profiles.ModelWordEntryFlaskPackScheduled

/-! The scheduled proof for every registered entry pairs the production table in order
with the source terms that supply its rules. Both the Flask identity and the joined
PostgreSQL search-path/superuser schedule participate in the same proof. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- THE PRINTED TERMS OF EACH ENTRY OF THE TABLE, place for place with `entries`: for the first entry the printed
rule set of profiles/PgDeclaredSuperuserRules.lean; for the second the two printed rule sets joined in the order of
their groups' names (profiles/PgDeclaredSuperuserJoined.lean, `joined`); for the three later declared-PostgreSQL
entries and the declared-MySQL entry their one printed rule set each; for the `nosniff` entry its printed rule set;
for the `cache-sts` entry the two observed-HTTP rule sets joined (profiles/HttpObservedJoined.lean, `joined`);
for the FastAPI, Django and standard library entries and observed PostgreSQL's baseline entry their one printed
rule set each; for the `framing-cookie` entry its joined rule set (profiles/HttpObservedFramingCookieJoined.lean,
`joined`); for the `sts-syntax` entry its joined rule set (profiles/HttpObservedStsSyntaxJoined.lean, `joined`); for
declared PostgreSQL's TLS entry its printed rule set (profiles/PgDeclaredTlsRules.lean, `rules`); for declared
PostgreSQL's row-security entry its printed rule set (profiles/PgDeclaredRowSecurityRules.lean, `rules`); and for
declared PostgreSQL's host-access entry its printed rule set (profiles/PgDeclaredHostAccessRules.lean, `rules`). -/
def entryTerms : List (List EachRule) :=
  [PgDeclaredSuperuserRules.rules, PgDeclaredSuperuserJoined.joined,
    PgDeclaredLogicalReplicationRules.rules, PgDeclaredPhysicalReplicationRules.rules,
    PgDeclaredPrivilegesRules.rules, MysqlDeclaredConnRules.rules,
    HttpObservedNosniffRules.rules, HttpObservedJoined.joined,
    PythonFastapiIdentityRules.rules, PythonDjangoIdentityRules.rules, PythonStdlibHttpIdentityRules.rules,
    PgObservedBaselineRules.rules,
    HttpObservedFramingCookieJoined.joined, HttpObservedStsSyntaxJoined.joined,
    PgDeclaredTlsRules.rules, PgDeclaredRowSecurityRules.rules, PgDeclaredHostAccessRules.rules,
    PythonFlaskIdentityRules.rules, PgDeclaredSearchPathJoinedLoad.joinedTerms,
    PythonDjangoTokenRulesRules.rules, JavascriptExpressGuardRules.rules,
    JavascriptNextjsGuardRules.rules,
    PythonDjangoRoleGuardRules.rules,
    PythonDjangoSignOutRules.rules,
    PythonDjangoElevationRules.rules,
    PythonDjangoPrincipalReadRules.rules,
    PythonDjangoChainOptRules.rules,
    PythonDjangoChainOptRules.rules,
    PythonDjangoSecondFactorRules.rules,
    PythonFlaskRoleGuardRules.rules,
    PythonFlaskSecondFactorRules.rules,
    PythonFlaskSignOutRules.rules,
    PythonFlaskElevationRules.rules,
    PythonFlaskBearerTokenRules.rules,
    PythonFlaskPrincipalReadRules.rules,
    PythonFlaskSigningKeyRules.rules]

/-- EVERY ENTRY OF THE TABLE HAS ITS LINE: the list of terms is as long as the table, and for each entry, paired
with the terms at its place, the entry's `run` is the scheduler model's schedule of those terms. -/
theorem entries_scheduled : entryTerms.length = entries.length ∧
    ∀ p ∈ entryTerms.zip entries, Scheduled p.1 p.2.2.run := by
  refine ⟨rfl, ?_⟩
  have hzip : entryTerms.zip entries =
      [(PgDeclaredSuperuserRules.rules, (pgDeclaredWord, su1Entry)),
        (PgDeclaredSuperuserJoined.joined, (pgDeclaredWord, su24Entry)),
        (PgDeclaredLogicalReplicationRules.rules, (pgDeclaredWord, pgLogicalReplicationEntry)),
        (PgDeclaredPhysicalReplicationRules.rules, (pgDeclaredWord, pgPhysicalReplicationEntry)),
        (PgDeclaredPrivilegesRules.rules, (pgDeclaredWord, pgPrivilegesEntry)),
        (MysqlDeclaredConnRules.rules, (mysqlDeclaredWord, mysqlConnEntry)),
        (HttpObservedNosniffRules.rules, (httpObservedWord, httpNosniffEntry)),
        (HttpObservedJoined.joined, (httpObservedWord, httpCacheStsEntry)),
        (PythonFastapiIdentityRules.rules, (pythonFastapiWord, fastapiEntry)),
        (PythonDjangoIdentityRules.rules, (pythonDjangoWord, djangoEntry)),
        (PythonStdlibHttpIdentityRules.rules, (pythonStdlibHttpWord, stdlibHttpEntry)),
        (PgObservedBaselineRules.rules, (pgObservedWord, pgObservedBaselineEntry)),
        (HttpObservedFramingCookieJoined.joined, (httpObservedWord, httpFramingCookieEntry)),
        (HttpObservedStsSyntaxJoined.joined, (httpObservedWord, httpStsSyntaxEntry)),
        (PgDeclaredTlsRules.rules, (pgDeclaredWord, pgDeclaredTlsEntry)),
        (PgDeclaredRowSecurityRules.rules, (pgDeclaredWord, pgDeclaredRlsEntry)),
        (PgDeclaredHostAccessRules.rules, (pgDeclaredWord, pgDeclaredHbaEntry)),
        (PythonFlaskIdentityRules.rules, (pythonFlaskWord, flaskEntry)),
        (PgDeclaredSearchPathJoinedLoad.joinedTerms, (pgDeclaredWord, sdEntry)),
        (PythonDjangoTokenRulesRules.rules, (pythonDjangoWord, djangoTokensEntry)),
        (JavascriptExpressGuardRules.rules, (expressWord, expressEntry)),
        (JavascriptNextjsGuardRules.rules, (nextjsWord, nextjsEntry)),
        (PythonDjangoRoleGuardRules.rules, (pythonDjangoWord, djangoRoleGuardEntry)),
        (PythonDjangoSignOutRules.rules, (pythonDjangoWord, djangoSignOutEntry)),
        (PythonDjangoElevationRules.rules, (pythonDjangoWord, djangoElevationEntry)),
        (PythonDjangoPrincipalReadRules.rules, (pythonDjangoWord, djangoPrincipalReadEntry)),
        (PythonDjangoChainOptRules.rules, (pythonDjangoWord, djangoChainEntry)),
        (PythonDjangoChainOptRules.rules, (pythonDjangoWord, djangoOptionalEntry)),
        (PythonDjangoSecondFactorRules.rules, (pythonDjangoWord, djangoSecondFactorEntry)),
        (PythonFlaskRoleGuardRules.rules, (pythonFlaskWord, flaskRoleGuardEntry)),
        (PythonFlaskSecondFactorRules.rules, (pythonFlaskWord, flaskSecondFactorEntry)),
        (PythonFlaskSignOutRules.rules, (pythonFlaskWord, flaskSignOutEntry)),
        (PythonFlaskElevationRules.rules, (pythonFlaskWord, flaskElevationEntry)),
        (PythonFlaskBearerTokenRules.rules, (pythonFlaskWord, flaskBearerTokenEntry)),
        (PythonFlaskPrincipalReadRules.rules, (pythonFlaskWord, flaskPrincipalReadEntry)),
        (PythonFlaskSigningKeyRules.rules, (pythonFlaskWord, flaskSigningKeyEntry))] := rfl
  rw [hzip]
  intro p hp
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h
  · exact su1Entry_scheduled
  · exact su24Entry_scheduled
  · exact pgLogicalReplicationEntry_scheduled
  · exact pgPhysicalReplicationEntry_scheduled
  · exact pgPrivilegesEntry_scheduled
  · exact mysqlConnEntry_scheduled
  · exact httpNosniffEntry_scheduled
  · exact httpCacheStsEntry_scheduled
  · exact fastapiEntry_scheduled
  · exact djangoEntry_scheduled
  · exact stdlibHttpEntry_scheduled
  · exact pgObservedBaselineEntry_scheduled
  · exact httpFramingCookieEntry_scheduled
  · exact httpStsSyntaxEntry_scheduled
  · exact pgDeclaredTlsEntry_scheduled
  · exact pgDeclaredRlsEntry_scheduled
  · exact pgDeclaredHbaEntry_scheduled
  · exact flaskEntry_scheduled
  · exact sdEntry_scheduled
  · exact djangoTokensEntry_scheduled
  · exact expressEntry_scheduled
  · exact nextjsEntry_scheduled
  · exact djangoRoleGuardEntry_scheduled
  · exact djangoSignOutEntry_scheduled
  · exact djangoElevationEntry_scheduled
  · exact djangoPrincipalReadEntry_scheduled
  · exact djangoChainEntry_scheduled
  · exact djangoOptionalEntry_scheduled
  · exact djangoSecondFactorEntry_scheduled
  · exact flaskRoleGuardEntry_scheduled
  · exact flaskSecondFactorEntry_scheduled
  · exact flaskSignOutEntry_scheduled
  · exact flaskElevationEntry_scheduled
  · exact flaskBearerTokenEntry_scheduled
  · exact flaskPrincipalReadEntry_scheduled
  · exact flaskSigningKeyEntry_scheduled

end Assure.ModelWord
