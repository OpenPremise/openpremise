import profiles.PgDeclaredSu1Word
import grammar.Sha256

/-! The run entry of the first profile's word: from the bytes of a run's facts file, the RECORD of the word the
profile's model answers over them (`Assure.PgDeclaredSu1.su1FactsWord`), with the SHA-256 of those same bytes
(grammar/Sha256.lean).

    PgDeclaredSu1WordMain <facts.json> <record.json>

THE RECORD is one JSON object, printed with its keys sorted and one line feed (grammar/K1Json.lean, `canonical`), of
four members:
- `schema`: the text `assure-core.model-word/v1`;
- `requirement`: the obligation's id this entry is built for, `SU-1`;
- `facts_sha256`: the SHA-256 of the bytes read, as 64 lowercase hexadecimal digits;
- `word`: `holds`, `fails` or `neither`, the word of those bytes; or null where the bytes are not the facts file of
  a readable document (profiles/FactsFile.lean, `WrittenReadable`) that is valid for its kinds and meets the
  document's condition.
Nothing about the program that wrote it stands in the record: a file does not vouch for its writer.

THE ENTRY reads the facts file once, computes the sum and the word from that one byte string, writes the record to
the second path, and then prints the same bytes where it can (a print that fails changes nothing). It exits 0 where
the word is a text and 1 where it is null, in both cases with the record written whole; and 2 where the facts file
could not be read or the record could not be written, or the call has other arguments. At exit 2 no record is to be
relied on.

Where the word is `holds` or `fails`, the conclusion of `su1_stored_where_word_holds` or of
`su1_not_stored_where_word_fails` holds of the bytes read. No theorem is stated about a file's bytes here, and none
about this entry: that a program built from it computes the sum and the word, and writes them, is evidence and no
theorem. -/

namespace Assure.PgDeclaredSu1

/-- THE RECORD's VALUE, from a facts file's sum and the word of its bytes. -/
def wordRecord (factsSum : String) (word : Option String) : K1Json.Value :=
  .obj [("facts_sha256", .str factsSum),
        ("requirement", .str "SU-1"),
        ("schema", .str "assure-core.model-word/v1"),
        ("word", match word with
          | some w => .str w
          | none => .null)]

/-- THE RECORD's BYTES: the value printed with its keys sorted, then one line feed. -/
def wordRecordBytes (factsSum : String) (word : Option String) : ByteArray :=
  (K1Json.canonical (wordRecord factsSum word)).push 10

end Assure.PgDeclaredSu1

def main (args : List String) : IO UInt32 := do
  match args with
  | [factsPath, recordPath] =>
    try
      let fb ← IO.FS.readBinFile factsPath
      let word := Assure.PgDeclaredSu1.su1FactsWord fb
      let record := Assure.PgDeclaredSu1.wordRecordBytes (Assure.Sha256.hex (Assure.Sha256.digest fb.toList)) word
      IO.FS.writeBinFile recordPath record
      try
        (← IO.getStdout).write record
      catch _ =>
        pure ()
      return (if word.isSome then 0 else 1)
    catch _ =>
      IO.eprintln "PgDeclaredSu1WordMain: the facts file could not be read or the record could not be written"
      return 2
  | _ =>
    IO.eprintln "usage: PgDeclaredSu1WordMain <facts.json> <record.json>"
    return 2
