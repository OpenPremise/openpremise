import profiles.ModelWordTable
import profiles.JavascriptExpressGuardProof
import grammar.Sha256

/-! The general run entry of the model's word: from a profile's word, a requirement's id and the bytes of a run's
facts file, the RECORD of the word the table's function answers for that profile's id over those bytes
(`Assure.ModelWord.modelWord`, profiles/ModelWordTable.lean), with the SHA-256 of those same bytes
(grammar/Sha256.lean). The call has one form for every id:

    ModelWordMain <profile> <requirement> <facts.json> <record.json>

The profile's word is the word kernel/lists/PROFILE-WORDS.json lists for the profile (`pg-declared`,
`mysql-declared`, `http-observed`, ...); the table is keyed by that word and the id together, as one id may stand
in several profiles.

THE RECORD is one JSON object, printed with its keys sorted and one line feed (grammar/K1Json.lean, `canonical`), of
five members, the second form the kernel's claims word reads (kernel/src/claims.rs, `RECORD_SCHEMA_V2` and
`RECORD_KEYS_V2`):
- `schema`: the text `assure-core.model-word/v2`;
- `requirement`: the requirement's id, as the call's second argument hands it in;
- `facts_sha256`: the SHA-256 of the bytes read, as 64 lowercase hexadecimal digits;
- `word`: a decided word of the requirement's entry (its profile's holds words and disproven words), or `neither`,
  the word of those bytes for that requirement; or null where the bytes are not the facts file of a readable
  document (profiles/FactsFile.lean, `WrittenReadable`) that is valid for the kinds of the requirement's entry and
  meets the document's condition. For EXPRESS-AUTH-1 the word is also null when replaying the ordered
  chains disagrees with the summary or the concrete failure locator;
- `profile`: the profile's word, as the call's first argument hands it in, which is the word the table found the
  requirement's entry under.
Nothing about the program that wrote it stands in the record: a file does not vouch for its writer.

THE ENTRY reads the facts file once and takes the word of that one byte string for the profile's requirement. Where the
table holds no term for the requirement under the profile's word, it prints one line to standard error, writes no record
and exits 2. Otherwise it computes the sum from the same byte string, writes the record to the fourth path, and then
prints the same bytes where it can (a print that fails changes nothing). It exits 0 where the word is a text and 1 where
it is null, in both cases with the record written whole; and 2 where the facts file could not be read or the record
could not be written, where the call has other arguments, or where the table holds no term for the requirement under the
profile's word. At exit 2 no record is to be relied on. The facts file is read before the id is looked up, so with a
facts path that cannot be read the line printed is the read's, whatever the id; the exit is 2 in both cases.

Where the word is a text other than `neither`, the conclusion of `modelWord_word_sound` (profiles/ModelWordTable.lean)
holds of the profile's word, the requirement's id, the bytes read and that word. No theorem is
stated about a file's bytes here, and none about this entry: that a program built from it computes the sum and the word,
and writes them, is evidence and no theorem.

THE FIRST PROFILE'S OWN ENTRY (profiles/PgDeclaredSu1WordMain.lean) is not changed and is not imported. The record
here has that record's four members, with `requirement` the id handed in where that record holds the text `SU-1`, the
schema text of the second form where that record holds the first's, and the member `profile` more.
That is said by this text and by no theorem: the first profile's record is defined in the file that holds its run
entry, and a file that holds a run entry of its own cannot import it. -/

namespace Assure.ModelWord

/-- THE RECORD's VALUE, from the profile's word, a requirement's id, a facts file's sum and the word of its bytes for
that requirement, in the second form's five members, keys sorted. -/
def wordRecord (profile req factsSum : String) (word : Option String) : K1Json.Value :=
  .obj [("facts_sha256", .str factsSum),
        ("profile", .str profile),
        ("requirement", .str req),
        ("schema", .str "assure-core.model-word/v2"),
        ("word", match word with
          | some w => .str w
          | none => .null)]

/-- THE RECORD's BYTES: the value of the profile's word, the id, the sum and the word, printed with its keys sorted,
then one line feed. -/
def wordRecordBytes (profile req factsSum : String) (word : Option String) : ByteArray :=
  (K1Json.canonical (wordRecord profile req factsSum word)).push 10

/-- Both stdlib readings interpret the submitted fact bytes. Its two rules have
a single decided word; a malformed document cannot supply a positive. -/
def stdlibIdentityWord (facts : ByteArray) (historical : Option String) : Option String := do
  let legacy ← historical
  let selected ← stdlibSelectedEntry.admittedWord "IDENT-1" facts
  if selected = "holds" then some "holds" else some legacy

theorem stdlibIdentityWord_holds {facts : ByteArray} {historical : Option String}
    (h : stdlibIdentityWord facts historical = some "holds") :
    stdlibSelectedEntry.admittedWord "IDENT-1" facts = some "holds" ∨ historical = some "holds" := by
  cases historical with
  | none => simp [stdlibIdentityWord] at h
  | some prior =>
    cases hs : stdlibSelectedEntry.admittedWord "IDENT-1" facts with
    | none => simp [stdlibIdentityWord, hs] at h
    | some word =>
      by_cases hw : word = "holds"
      · exact Or.inl (by simp [hw])
      · exact Or.inr (by simpa [stdlibIdentityWord, hs, hw] using h)

end Assure.ModelWord

/-- THE PROGRAM: called with a profile's word, a requirement's id, a facts path and a record path, it writes the
record of the table's word for that profile's id over those bytes and exits 0 or 1, and exits 2 otherwise. -/
def main (args : List String) : IO UInt32 := do
  match args with
  | [profile, req, factsPath, recordPath] =>
    try
      let fb ← IO.FS.readBinFile factsPath
      match Assure.ModelWord.modelWord profile req fb with
      | none =>
        IO.eprintln "ModelWordMain: no term for the requirement"
        return 2
      | some tableWord =>
        let word := if profile == "javascript/express" && req == "EXPRESS-AUTH-1" &&
            !(Assure.ExpressGuard.replayBytes fb) then none
          else if profile == "python/stdlib-http" && req == "IDENT-1" then
            Assure.ModelWord.stdlibIdentityWord fb tableWord
          else tableWord
        let record :=
          Assure.ModelWord.wordRecordBytes profile req (Assure.Sha256.hex (Assure.Sha256.digest fb.toList)) word
        IO.FS.writeBinFile recordPath record
        try
          (← IO.getStdout).write record
        catch _ =>
          pure ()
        return (if word.isSome then 0 else 1)
    catch _ =>
      IO.eprintln "ModelWordMain: the facts file could not be read or the record could not be written"
      return 2
  | _ =>
    IO.eprintln "usage: ModelWordMain <profile> <requirement> <facts.json> <record.json>"
    return 2
