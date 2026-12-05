//! The claims word's document: `assure-kernel claims --answer A --table T --footings P --out C` reads an answer
//! document A (the evaluating word's: an answer is one fact of its `facts`), the writer's own table T (for each
//! obligation of the profile's closed list, in the list's order, the kind of the answer that answers it or null, the
//! rule that writes that answer or null, the ids of the premises a holds rests on and those a disproven rests on (or
//! the stated reason a disproven rests on none); with them, the reading of each word a known answer may carry; its
//! `no_case`, null or the one word a known answer may carry that reads no case, with the work for it; and its
//! `stated`, the items whose texts a decided claim shows; the answer is the one fact of that kind whose values name
//! the obligation, and where there is no such fact, the one uncertain reading of that rule whose gaps withheld it
//! reads not established) and a print P of each premise's footing against the floor, and writes one claims
//! document: one claim for every obligation of T, at the place of its first line in T's order. T is refused where
//! two lines of one obligation differ in any member but their two premise lists and their release, and where its
//! `word_readings` lists the word of its `no_case`; it is refused too where its `word_readings` lists the
//! evaluating word's own no-case word (kernel/src/eval/words.rs `NO_CASE`) while its `no_case` is null or names
//! another word, so that no table reads that word through `word_readings`: it is read by the member `no_case` or
//! by nothing. A table whose `no_case` names another word and that does not list the evaluating word's loads. The
//! refusal is the table's one refusal, by the word run by hand and through the check word alike, made as the
//! table is loaded and before the answer is read. A line's answer is read before its slot, its items and its
//! premises are tried. Where T's `no_case` is not null and the answer read at an obligation's first line is a fact
//! known at that word, the obligation's claim is that answer's alone: not established, of reason `no_case`, the word
//! as its `answer_word`, the member's work as its `work`, no premise, no basis, no theorem and nothing unproved; no
//! slot, item or premise is tried for it, the footing rule is not run for it and its other lines are not tried, so a
//! claim of reason `no_case` is never holds and never disproven. Otherwise the lines of one
//! obligation are tried in T's order, and the claim is the first of them that reads holds or disproven, else the
//! first of them as it was read. It looks up and copies. The one thing it decides is the footing rule: a claim the
//! answer would read holds (or disproven) reads so only where, where T names a release for the line (the line's own,
//! else T's), A holds its text; every item of T's list `under` that has a text is held in A at the item's own text;
//! every item of `under` that names premises, one or more of them in the line's list for that reading, is held in A,
//! and each of its premises in that list has a footing in P whose `under` lists, under the item's subject, the text
//! A holds for the item, letter for letter (a footing that is null, has no `under`, or whose `under` is null lists no
//! subject); every premise of the line's list for that reading meets the floor in P; and, where T names a release
//! for the line, its text is, for each premise whose footing is not null and whose `releases` is a list, one of its
//! footing's releases or the `release` of an item of its footing's `carried` (the releases a read carries a run to,
//! each with the run release it is carried `from`; a carried release adds no text of its own and the word reads no hand
//! that carried it); a premise whose footing's `releases` is null is asked no release. A value's text is a text as it
//! stands or an integer in decimal; a value of any other type, or none, has no text. A release, an item of `under` or
//! an item of `stated` is held where exactly one fact of A, whatever its status, is of its kind and, where it names a
//! `where`, has at that where's operand a value whose text is that where's text, and that fact's status is `known` and
//! its value at its operand has a text: the text A holds for it. A fact that is not known gives no text, whatever its
//! values hold. Every claim carries `stated`, filled once its word is decided: where the word is holds or disproven,
//! the subject and the text A holds for each item of T's `stated` that A holds, in T's order; on every other claim, an
//! empty list. It turns no claim. Every claim carries `held_at`, beside `premise_ids`: where the word is holds or
//! disproven, for each premise of `premise_ids` in its order, the premise's id, the text A holds for the line's slot
//! (null where it is read under none), `by` (`run` where that text is one of the footing's releases, `carried` where it
//! is the `release` of an item of its `carried`, null where there is no text, the footing is null or its `releases` is
//! null), that item's `from` (else null), and the subject and held text of each item of `under` that names the premise,
//! in `under`'s order: those five members, and, for a premise whose entry's word is `meets-genesis`, two more, `grade`
//! (the text `genesis`) and `label` (the label, below); on every other claim, an empty list. The document's
//! `releases_in_use` lists, each once, the text
//! A holds for T's release, for each line's own release and for each item of `under` (for an item that has a text, only
//! where A holds that text), whether or not a claim was held to it. A line of T may carry `limits`, the limits of
//! what its requirement covers (a neighbouring thing its sentence does not assert): where the line has them and its
//! claim's word is holds or disproven, the claim carries them, copied whole; on any other claim, a claim the footing
//! rule turned among them, the member is absent. They are read by nothing that decides: not by the basis, the word,
//! the reason or any count. It reads no other file but the files of a vocabulary list where one is handed in
//! (`--kinds`, below), the model-word records where any are handed in (`--model-word`, below) and the reading grades
//! document where one is handed in (`--reading-grades`, below), and it evaluates no row. Each refusal is one line
//! beginning `refused: `, and the entry writes nothing on any of them.
//!
//! THE ANSWER ITEM. The table may carry `answer_items` (`ANSWER_ITEMS_KEY`): its `items`, each a what/work item held
//! once under its name, and its `rows`, each the key of one rule row, the rule a line names as its `answer_rule` and
//! the row's `rank`, with the `word` that row writes and the name of its `item`. A row of the rule data carries no id
//! of its own, only its rank, and the answer fact carries the deciding row's word and no rank: so the word tells the
//! row, and a table whose member names a rule's word on two rows, a key twice, a key naming no item or an item no key
//! names is the table's one refusal; that the key names exactly one row of its rule, the row that writes its word and
//! the only one, is held where the table meets its rules (`hold_answer_items_to_rules`, run by the check word before
//! the claims). Where a line's answer is a known fact of a keyed rule at the key's word, the line's claim, whatever
//! its word (holds, disproven or not established, a claim the footing rule or the reading turned among them), carries
//! `answer_item`, the item's object copied whole; on every other claim the member is absent, never null. It is beside
//! the line's `work`, `unproved`, `limits` and every other member, which are as they are without it, and it is read
//! by nothing that decides. A table without the member loads and reads as it did, byte for byte.
//!
//! THE READING GRADES DOCUMENT. `claims` takes one optional `--reading-grades G` and one optional `--reading-floor
//! GRADE`; the check word hands neither, and with no G every document is as it was, whatever the floor. G is one
//! JSON object of exactly `schema` (`READING_GRADES_SCHEMA`, `assure-core.reading-grades/v2`; a document of the
//! first word, `/v1`, is `reading_grades_malformed`), `declaration_sha256` (64 lower-case hex), `grades` and
//! `lines_unread`, held by `load_grades` after the records and before the answer is read; the grades are the build's copy of kernel/lists/READING-GRADES.json,
//! strongest first, and a grade not in it, a form missed, an item of an obligation the table has no line for, or a
//! second item of one obligation is `reading_grades_malformed`, as is an item of grade `held`, `read_back`, `agreed` or `read`
//! that names no tool (an `against` item may name none), or that carries an eighth key, the read-back's mark `lift` (`GRADE_ITEM_LIFT`), with a value other than the text `unchecked` or beside a grade other than `agreed` or `read`; a `not_carried` or `grounds` text over
//! `COPIED_TEXT_MAX_BYTES` is the same refusal, never cut, and `printed` is held to no figure. The table may carry
//! `reading_tool_premise_ids` (`TABLE_OPTIONAL_KEY`); every tool id of every item stands in it, else the whole document
//! is `reading_tool_unlisted` and the id, after the form and before any footing is asked. THE BINDING: the answer
//! may carry `declaration_sha256` (the check word writes it: the sha256 of the declaration's bytes it was handed);
//! where G is handed, its `declaration_sha256` must equal the answer's, compared as the two members stand and nothing
//! a caller says, else the word stops `grades_declaration_differs` (`GRADES_DECLARATION_DIFFERS`) as the answer is
//! loaded, writing nothing; an answer that carries no sum is that stop too, since nothing binds G to it. With no G
//! the answer's sum is read by nothing. An answer of a line of the facts word's flag loop (http-observed, pg-observed, mysql-declared) takes no reading grades document until a later unit binds it. A claim whose obligation an
//! item names carries `reading` (the item's `grade`, `lines`, `printed`, `not_carried` and `grounds`, copied), and
//! the document carries `lines_unread`, copied, only where G is handed. Where the item's grade is not `parsed`, its
//! tools join each of the obligation's lines' two premise lists, after the line's own ids and none twice, so each is
//! asked as a line's premise is: in the print (`footing_absent`, the whole document), by the footing rule (the floor;
//! the release only where its entry lists releases) and in `held_at`, and copied into `premises`. THE READING's TURN
//! (`reading_turn`) comes after the footing rule and before the basis and the records: a claim still holds or
//! disproven whose reading's grade is `against`, or below the floor asked (absent, `read`; `against` is never one), is
//! not established, its premises kept, by one of two reasons. Where the item carries the mark and the floor is one
//! `read_back` meets (`read_back`, `agreed` or `read`), the reason is `read_back_unchecked` and its work the one text `WORK_READ_BACK_UNCHECKED` with the item's
//! `printed` put in; else the reason is `reading_below_asked` and its work a list of the document's texts (the grounds; where `agreed` was asked, the one text
//! `WORK_SECOND_READING`; else the item's `not_carried`), never an empty list (where those texts are none, the arm's one fixed text: `WORK_AGAINST_UNGROUNDED`, `WORK_FLOOR_PARSED` or `WORK_FLOOR_HELD`); and it keeps
//! the answer fact's `values.word` and `reason` as `answer_word` and `answer_reason`, written on such a claim alone
//! (but for the word that THE AUTHORITY OF A WORD and THE ANSWER WORDS CARRIED, below, write on other claims). It
//! carries no basis, no theorem, nothing unproved, and no record is read for it. The document is read by the
//! premises, the reading, the turn and `lines_unread` alone, never by the word of any claim it does not turn. Of an
//! obligation's lines, a line the reading turned is chosen before a line the footing rule turned (`run_with_readings`).
//!
//! THE AUTHORITY OF A WORD. The table may carry `authority_words` (`AUTHORITY_WORDS_KEY`), a list of answer words, each a
//! key of its `word_readings`, none twice, and a line may carry `authority` (`AUTHORITY_KEY`), null or an object of
//! exactly `source`, `vendor` or `assure`: the authority of the baseline the line's answer is read against. A table
//! with neither member is read as it was, byte for byte. A table that carries either member was refused
//! `table_malformed` before them; it is now read, and where no line's answer is a known fact of a listed word (an
//! empty `authority_words` among them) its claims are the claims the same table without the members writes, and its
//! document differs from that table's only in `closed_list_sha256`, the sha256 of the table's bytes, which differs
//! whenever those bytes do. Where a line's answer is a known fact whose `values.word` is listed, the line must carry
//! an authority, else the table's refusal, made as each line is read and before its slot, items and premises are
//! tried, `authority_missing: ` and the obligation; no claim is written. The fact read is the one fact `read_answer`
//! found for the line, by its kind and obligation: never another fact found again by the same id. Else the line's
//! claim, whatever its word (holds, disproven or not established, for whatever reason), carries `answer_word`, the
//! listed word, and `authority`, the line's object copied whole; a claim whose answer is not a known fact of a listed
//! word carries neither (its `answer_word` is as it was, and `authority` is absent). Neither member is read by
//! anything that decides: not by the word, the reason, the basis or any count. Of the reasons, a claim of
//! `premise_unfooted`, `answer_word` or `reading_below_asked` may so carry them (kernel/lists/ANSWER-WORDS.json).
//!
//! THE ANSWER WORDS CARRIED. The table may carry `answer_words_carried` (`ANSWER_WORDS_CARRIED_KEY`), exactly `true`;
//! any other value is the table's one refusal, `table_malformed`, and a table without the member is read as it was,
//! byte for byte. Where it stands, every claim whose answer is a known fact carries `answer_word`, that fact's
//! `values.word`, on every reading: judged (holds or disproven) or turned (by the slot, an item, the footing rule or
//! the reading), and not established of reason `answer_word` or `no_case` as before. The fact is the one fact
//! `read_answer` found for the line, read as `authority_word` reads it (`known_word`): never a fact found again by its
//! id. The word alone: `answer_reason` is written where it was written before, and nowhere else. A claim with no known
//! answer (a line whose unit is not built, a gap, an uncertain answer, a withheld list) carries no word, as before.
//! The member is read by nothing that decides: not by the word, the reason, the basis, any count or the fold; so a
//! table with it and the same table without it write documents that differ only in the members `answer_word` and in
//! `closed_list_sha256`. The authority of a word is read as it was: where both stand they name the one fact's word.
//! Of the claims, the judged claim (whose reason is null) now carries `answer_word` at some lines
//! (kernel/lists/ANSWER-WORDS.json).
//!
//! THE MODEL-WORD RECORD. `claims` takes zero or more `--model-word F`; the check word hands none, so every document it
//! writes is as it was. Each file is read whole, at most `RECORD_MAX_BYTES` (4,096) bytes, and is one JSON object of
//! one of two forms. The first is of exactly four keys: `schema`, the text `RECORD_SCHEMA` exactly; `requirement`, a
//! sentence; `facts_sha256`, 64 lower-case hex; `word`, null, or one of `holds`, `fails` and `neither`, or any word
//! the loaded table's `word_readings` reads as holds or as disproven (no other word of the table: one it reads as not
//! established is none of these). The second is of exactly five keys: `schema`, the text `RECORD_SCHEMA_V2` exactly;
//! the same three others, each held as the first form holds it; and `profile`, a sentence. A file over the bound, not
//! JSON, with a key twice, or of any other shape (another schema text, a schema text with the other form's keys, a
//! key more or less) is the word's refusal `record_malformed`, its tail the record's place among the `--model-word`
//! flags, from 1. A record of the second form whose `profile` is not the table's `profile_id`, letter for letter, is
//! `record_other_profile`, its tail the record's place; a record whose `requirement` names an obligation the table has
//! no line for is `record_without_line`, and a second record naming one requirement `record_twice`, each its tail the
//! requirement. Every record's form is held, in the flags' order, after the table's load and before the answer is
//! read; then the three others, record by record in the same order, each record's in that order. A record of either
//! form that passes is read the same from here on. THE BRANCH, on a
//! claim whose word is holds or disproven and on no other: a record MATCHES where it names the claim's obligation,
//! its `facts_sha256` equals the answer document's `stamp.facts_sha256` (an answer whose stamp is null, or holds no
//! such text, has none and no record matches it) and its `word`, a word other than `neither`, equals letter for letter
//! the answer word, the `word` of the answer fact found for the claim's line (the fact `answer_ref` names). The basis
//! is `theorem` only
//! where the line names a theorem, its `unproved` is empty and a record matches; on every other decided claim it is
//! `judgement`, with the line's theorem kept; and where the line names a theorem and no record matches, the claim's
//! `unproved` is the line's items and after them one fixed item (`FIXED_WHAT`, its theorem's name and file filled in,
//! and `FIXED_WORK`), whatever the line lists of its own. A line whose filled `FIXED_WHAT` would pass
//! `SENTENCE_MAX_BYTES` refuses the table at its load (`table_malformed`), never cut. A decided claim's record of
//! these facts (its `facts_sha256` the answer's stamp) whose word is not `neither` (so `holds`, `fails` or another
//! word the table reads as holds or as disproven) and differs from the answer word is a finding, one item of the
//! document's member `record_findings` (`obligation_id`, `record_word`,
//! `answer_word`, `facts_sha256` the record's), in the claims' order; the member is absent where there is none.
//! The records are read by the basis, the fixed item and that member alone: never by the word, the reason or any
//! count, and nothing of them is written on a claim that is not decided.
//!
//! THE LENGTH OF A TEXT. Every text a claims document carries is held to a length, but the five texts and the one
//! count of a print entry named at this paragraph's end; each is held where it is read or written, by one of three
//! figures. FROM THE TABLE, at its load, each is a sentence: one line of printable ASCII (bytes 0x20 to 0x7E), not all
//! spaces, of at most `SENTENCE_MAX_BYTES` (1,024) bytes. So are a stated item's subject, an under item's subject and
//! its text where it has one, an unproved item's what and its work, a limits item's what and its work, a line's work
//! and the no-case work; and so are
//! `profile_id`, `stack`, a line's `obligation_id`, a theorem's `file` (a tree path too) and `name`, the `kind` and
//! `operand` of each slot (the table's release, a line's), of each item of `under` and of each item of `stated`, the
//! `operand` and `text` of every `where`, the no-case `word` and every key of `word_readings`. A table with one that
//! is not is the table's one refusal, `table_malformed`. So a refusal's tail that carries an obligation is one line,
//! and `answer_word`, always one of those keys or the no-case word, is a sentence. A theorem's `statement_sha256` and
//! every premise id are 64 hex. FROM THE PRINT, at its read, by the footing form's figures: an entry's `work`
//! is null or a sentence; a footing's `releases` holds at most `PRINT_RELEASES_MAX` (256) texts, its `carried` at most
//! as many items, and its `under` at most `PRINT_UNDER_MAX` (16) subjects, each listing at most
//! `PRINT_UNDER_TEXTS_MAX` (64) texts; each release, each `release` and `from` of `carried`, each subject of `under`
//! and each text listed under one is at most `PRINT_RELEASE_MAX_BYTES` (64) bytes; an entry's `id` is 64 hex and its
//! `why` one of eleven words. A print over a figure is the print's refusal, `footings_not_held`. So a claim's `work`
//! that comes from an entry, each entry copied into `premises` (whole, and a `meets-genesis` entry with the label
//! beside; but for what is named at the end) and the
//! `release` and `from` of `held_at` are held. FROM THE ANSWER, where the word writes it, every text it copies is held
//! to at most `COPIED_TEXT_MAX_BYTES` (4,096) bytes, the evaluating word's own bound on a string value, read from it by
//! name (kernel/src/eval/values.rs `STRING_MAX_BYTES`): a stated text; the `held` of a claim's `turned_by`; each entry
//! of `releases_in_use`; `answer_ref`; each id of `gaps`; of each gap cause the `construct`, `withholds_kind` and
//! `cap`, and of a withheld list's cause the `withheld_kind`, `by`, `operand`, `stands` and `fact` (of a value, each
//! text, key and integer's digits in it); `answer_reason`; `answer_word`; and each text a disproven claim's
//! `counterexample` writes (an id, a kind, an operand's name and every text in its value); and each text of a print
//! entry's `limit_items` and of an item of the print's `shared_limits` is held to it as well. A text over it is the word's refusal `copied_text_over_bound`, whose
//! tail names the place (`stated: `, `turned_by.held: `, `answer_ref: `, `gaps: `, `gap_causes.` and the member's
//! name and `: `, `answer_word: ` or `answer_reason: `, each and the obligation; `releases_in_use`; `counterexample: `
//! and the fact's id; `premises.limit_items: ` and the entry's id; `premises.not_established: ` and the entry's
//! id; or `shared_limits: ` and the shared item's id), and no text is cut short. A text of a fact the
//! word writes nowhere is not held to it: a stated item's on a claim that is not decided, and the text an item of
//! `under` with a text of its own is held at, other than that text, where that item turned no claim. What else a
//! document carries is the word's own: closed words, counts, sums, the claim ids it makes of an obligation and the
//! three texts of work it writes itself; and a withheld cause's `work`, an id the vocabulary list handed in declares,
//! held by the evaluating word's check of that list and by no figure of this word. OF EACH PRINT ENTRY copied into
//! `premises`, each member the word copies and does not read is held to its type and its figure, as the print's
//! writer writes it: its `status` a sentence, or null (the print writes null for an id the ledger does not hold); and
//! of its footing, where it has one, `kind` a sentence, `second_read` a sentence where the footing is of today's form
//! (a footing of the genesis grade has none, and its `grade` is the text `genesis`), `record_sha256` 64 hex and
//! `not_established` a list of texts, else the print's refusal `footings_not_held`; each of those texts is held to
//! `COPIED_TEXT_MAX_BYTES`, the tail `premises.not_established: ` and the entry's id. HELD TO NO FIGURE: how many
//! texts a footing's `not_established` lists (the writer never writes the list empty, which this word does not hold).
//! An integer of a deciding fact's values is not held by this figure: by hand, the JSON reader
//! bounds its digits; in the check word, the evaluating word its magnitude. Each holds alike in the word run by hand
//! and in the check word.
//!
//! THE WORDS OF THE PRINT AND THE GENESIS GRADE. An entry's `why` is one of eleven words: the nine of today's form,
//! `proved`, `meets`, `not-in-ledger`, `no-floor`, `no-record`, `record-refused`, `below-floor-kind`,
//! `cases-below-floor` and `second-read-below-floor`, then the two of the genesis grade, `genesis-refused` and
//! `meets-genesis`; any other word is the print's refusal `footings_not_held`. A footing is null or of one of five
//! forms: today's, of exactly `kind`, `releases`, `second_read`, `record_sha256` and `not_established`, or those and
//! `under`, or those and `carried`, or those and both; and the fifth, of the genesis grade, the same with `grade` in
//! the place of `second_read` (a footing with both is no form), its `grade` the text `genesis` and no other value, and
//! each other member held as in today's form. The word, the floor and the footing agree, else `footings_not_held`:
//! `meets-genesis` stands on a graded footing with `meets_floor` true, and `genesis-refused` on a graded footing with
//! `meets_floor` false, neither on a null footing or one of today's form; a graded footing stands under six words and
//! no other, `proved` and `meets-genesis` (`meets_floor` true) and `no-floor`, `genesis-refused`, `below-floor-kind`
//! and `cases-below-floor` (`meets_floor` false); an entry of the nine words with no `grade` is read as it always
//! was, and `why` is held to nothing else of it. These tests are made where the footing's form is held: after the
//! entry's own members, and before any text of the footing is held to the bound of a copied text, so a print that
//! fails one of them and whose footing holds a text over that bound is `footings_not_held`. The footing rule does not read the
//! grade: a graded premise that does not meet the floor turns the claim as any premise does. THE LABEL: on a claim
//! whose word is holds or disproven, the `held_at` item for a premise whose entry's word is `meets-genesis` carries
//! `grade` and `label`, and that entry, copied into `premises`, carries `label` beside the print's members; no other
//! item or entry gains anything (a `proved` entry with a graded footing is proved and labelled nothing). The label is
//! one constant of this word (`GENESIS_LABEL`), written in both places by this word in the one run. ITS SENTENCE IS
//! ITS OWNER's, word for word: a change of one character of it is its owner's to make and no other hand's.
//! Nothing at the document's top says a genesis entry is present, and its schema word is the same: a print with
//! neither word of the genesis grade and no `grade` gives the document it gave before the grade was read.
//!
//! THE PRINT's TWO SCHEMA TEXTS, AN ENTRY's STATEMENT AND A FOOTED FOOTING. The word knows two schema texts of the
//! print exactly (`PRINT_SCHEMA_EARLIER` and `PRINT_SCHEMA`) and refuses any other, `footings_not_held`. Under the
//! earlier text no entry carries `statement` and no footing carries `footed`: such a print gives the document it
//! gave before the later text was known, byte for byte. Under the later text, the one the footing tool prints, every
//! entry carries `statement`, its ledger row's statement whole, a text on every entry and null on an entry whose word
//! is `not-in-ledger` and on no other; and a footing of the genesis grade whose `kind` is `run` may carry `footed`,
//! exactly `premise` and `record_sha256` (each 64 hex) and `release` (a text of at most `PRINT_RELEASE_MAX_BYTES`
//! bytes), held where the footing's form is held, before any text's bound. `footed` on a footing of today's form,
//! on a genesis read's, or under the earlier text, and a print of either text off its own form, is
//! `footings_not_held`. The word reads neither member for anything: no word, no floor, no footing rule and no work
//! turns on them. An entry copied into `premises` carries its `statement` with it, once a document however many lines
//! name it, held to this word's own bound for it, `STATEMENT_MAX_BYTES`, the refusal `copied_text_over_bound` with
//! the tail `premises.statement: ` and the entry's id, and never cut; an entry no line names is not held to it. A
//! decided claim's `held_at` item for a premise whose footing carries `footed` carries `footed` too, the footing's
//! three members as the print gives them; every other item is as before, and the grade and the label stand as they
//! stood. Under either text the print may carry one top member more, `shared_limits` (below); a print without it is
//! read as before.
//!
//! A DISPROVEN CLAIM NAMES THE FACTS THAT DECIDED IT. Once a claim's word, reason, premises and `held_at` are
//! decided, and by nothing of what follows, a disproven claim is given its deciding facts; it turns no claim. The walk
//! starts at the claim's answer and goes depth first: an answer (a fact of the `facts` of the output of a reading of
//! the fourteenth operator) that is known and not at the no-case word (the evaluating word's own constant,
//! kernel/src/eval/words.rs `NO_CASE`) has as its deciders those the readings' member `deciders` names for it, in
//! order, and is replaced by them in place, expanded once. A DECIDING FACT is a known fact of the ANSWER document
//! (the one fact of its id) that is no such answer, listed once at its first place: in a rule set of the fourteenth
//! operator alone these are the facts document's own facts; a fact another operator's row wrote would be one too; and
//! a disproven claim whose own answer is no such answer lists that answer as its one deciding fact. No line of this
//! word or of the check word keeps either out; what does is the bytes of the profiles built at this head, whose rule
//! sets hold rows of the fourteenth operator alone and whose tables' answer kinds are its kinds. A member that is
//! not known is never a decider and an answer that is not known has none. `fact_ids` is the ids of the deciding
//! facts written, in that order; and
//! `counterexample` is an object of exactly `facts` (at most `COUNTEREXAMPLE_MAX_FACTS` (16) of them, each its `id`,
//! `kind` and `values` as the document holds them, a null where it holds null, and a null where the fact has no
//! `values` member: a deciding fact written so shows nothing of the fact, and it is written so by hand only, the
//! evaluating word writing every fact of its document with the member (kernel/src/eval/types.rs `Fact::to_json`)),
//! `count` (how many there are) and `cut` (true where `facts` holds fewer than `count`). Each text written there (an
//! id, a kind, an
//! operand's name, an operand's text and every text nested in a list or an object of its value) is held to
//! `COPIED_TEXT_MAX_BYTES`, the refusal's tail `counterexample: ` and the fact's id, whole even where the text
//! over the bound is that id. Where they cannot be
//! named, `fact_ids` is empty, `counterexample` null and `counterexample_absent` one of three closed words, and no
//! fourth: `no_deciders_written`, where the readings name no deciders for an answer on the walk (a document of the
//! earlier form, or one of this form in which a known answer has no entry); `walk_bound`, where the walk would pass
//! `WALK_MAX_STEPS` (65,536) steps, a step being an answer expanded or a fact of the document reached, each once;
//! and `no_fact_reached`, where the walk finishes having reached no deciding fact (every member on it was passed,
//! being not known, naming no fact of the document, or an answer at the no-case word, the claim's own answer among
//! them; or was an answer expanded whose entry names no decider, or one met again after it was expanded). No empty
//! witness is ever written, and no count is written
//! from a walk that did not finish. The bound is tested before an answer's entry is looked for, so an answer that
//! would be the step past the bound reads `walk_bound` whether or not it has an entry. A disproven claim with no
//! answer id would be given `no_deciders_written`; it is not reached: a disproven word is read only from a fact found
//! for the line, with its id. On every other claim `fact_ids` is empty, `counterexample` null and
//! `counterexample_absent` null. The member `deciders` is held to its form (a list of objects of exactly `answer`, a
//! text, and `deciders`, a list of texts), else `answer_malformed`, on readings of the fourteenth operator alone; on
//! a reading of any other operator it is not looked at. A second entry for one answer replaces the first. The
//! readings are read only where some line reads disproven, and there a document whose `readings` is no list is
//! refused `answer_malformed` (by hand only: the check word's answer always holds a list).
//!
//! A PRINT ENTRY's ROW LIMITS. An entry of the print may carry `limit_items`, its ledger row's own list, beside its
//! six members (never null): a list, not empty, each item an object of exactly `not_established` and `work`, each a
//! text; any other shape is the print's refusal `footings_not_held`. Each text is held to `COPIED_TEXT_MAX_BYTES`,
//! the refusal `copied_text_over_bound` with the tail `premises.limit_items: ` and the entry's id. These tests are made
//! after the entry's key set and its `id` are held and before its other members are looked at, and within the
//! member every item's form is held before any text's bound: so a print with a text over the bound and a fault in
//! the entry's other members or in a later entry is refused `copied_text_over_bound`, and one whose `id`, or an
//! item of the same member, is off form is refused `footings_not_held`; a limit text is held to no line form. An
//! entry some line names is copied
//! whole into the document's `premises` (a `meets-genesis` entry with the label beside), so the member is carried
//! item for item, in order; an entry that carries the
//! member and that no line names is held to the form and the bound alike and is written nowhere.
//!
//! A LIMIT ITEM WRITTEN ONCE, THE SHARED ITEMS. An item of an entry's `limit_items` is of one of two forms: the
//! two-part item above, or THE POINTER, an object of exactly `shared`, whose value is the id of an item of the
//! print's `shared_limits`. That member, at the print's top beside its three keys and under either schema text, is
//! written by the footing tool only where an entry it writes carries a pointer: a list, not empty, of at most
//! `PRINT_SHARED_MAX` (64) items, each an object of exactly `id`, `not_established` and `work`, the two texts texts and
//! the id 64 hex and equal to the sha256 of the canonical JSON of the item's two texts (`json::canonical` of an object
//! of exactly `not_established` and `work`: the ledger's own content key for the item), the list in strictly rising
//! order of id, so no id stands twice and no two items are equal; then each text is held to `COPIED_TEXT_MAX_BYTES`,
//! the refusal `copied_text_over_bound` with the tail `shared_limits: ` and the item's id. These tests are made after
//! the print's schema and before its first entry, so a shared text over the bound and a fault in an entry is refused
//! `copied_text_over_bound`. In an entry, a pointer's value is 64 hex and an id of the list, and no entry points at
//! one id twice; after the last entry, every item of the list is named by some entry's pointer. Any of these failing
//! is the print's refusal `footings_not_held`; a print with no `shared_limits` and a pointer is refused so too, the
//! pointer naming no item. The word reads no shared item for anything: no word, floor, footing rule or work turns on
//! one. THE DOCUMENT carries a member `shared_limits`, written only where an entry copied into `premises` carries a
//! pointer: exactly the shared items the copied entries' pointers name, each once and whole as the print gives it, in
//! the print's order; an item no copied entry names is not written, and a document no copied entry of which carries a
//! pointer is the document written before the member was known, byte for byte, under `assure-core.claims/v3`.
//! A reader of the document finds a pointer's texts in that member by its id.
//!
//! A RULE FOR A TABLE'S AUTHOR. The day a table states an item whose fact a maker copies from a customer's
//! declaration, that maker holds the member to a pattern or a length of its own, and the first stage refuses the
//! declaration with the field named: the refusal `copied_text_over_bound` is never the first thing a customer's long
//! value meets. The table's form has no place for this rule; this text is its place.
//!
//! AN ID TWICE. The answer document holds no fact id twice: one in which two facts share an id is refused
//! `answer_malformed: fact id twice: ` with that id, once every fact's form is held and before any claim is made. The
//! fourteenth operator's rows write no id twice, nor do the profiles' rule sets at this head; a row of another
//! operator may keep a source fact's id, and such an answer is refused here. A fact found by its id is the one fact.
//!
//! WHAT IT DOES NOT HOLD. The word holds no member of the answer document it is handed against the facts: a reading,
//! its entries and an entry's `stands` are taken as that document writes them. In the check word the answer is the
//! evaluating word's own, made in the same process. Handed an answer by any other caller, what it is handed is the
//! caller's.
//!
//! A LIST WITHHELD. Where the one reading of a line's answer rule names what withheld a list (`withheld`), the claim
//! reads not established with that cause: each entry a cause (the list's kind, the named kind, the operand, the word
//! or null, the fact or null) with its work, an id of the form's work_kinds read through the vocabulary list handed
//! in (`--kinds SHA256=PATH`, held by the evaluating word's own check of the list) and through nothing else. The work
//! of every entry is an id: where the entry names no word of a known fact (no fact, a fact that is not known, or a
//! known fact whose operand is null), the id the list kind's `empty` member holds for that case (`none`); otherwise
//! the id the named operand's `work` holds beside the word the entry stands at. Where the list declares no such id
//! for an entry, the word refuses (`withheld_work_not_declared`). Where a gap also covers, the reason is the gap's;
//! where none does, `list_withheld`. The claim's own `work` is as for any other uncertain answer. A withheld reading
//! with no list handed refuses.
//!
//! THE ASSUMED CODE. The table may carry `assumed_shapes` (`ASSUMED_SHAPES_KEY`), the profile's closed list of the
//! shapes of a customer's code its reader meets and does not read: an object of exactly `kind`, the fact kind the
//! reader writes at such a shape, and `classes`, a list, not empty, each class an object of exactly `class` (its
//! word), `kind` (`surroundings`: something that could change an answer otherwise read; `subject`: the thing the
//! claim asserts stands in a form not read), `shapes` (the shape words the reader may write, not empty), `sentence`
//! (what is assumed of the repository) and `closer` (the act on Enterprise that would establish it), each text
//! a sentence; no class word, sentence or closer twice and no shape in two classes, else `table_malformed` with its
//! display sentence. A table without the member loads and reads as it did, byte for byte. Where it stands, every fact
//! of the answer of that kind is held, after the print and before any line is read: it is known, its values hold
//! `shape` and `path` texts, `line` a non-negative integer and `on` the id of a fact of the document (the fact it
//! bears on), else `assumed_shape_malformed` with the fact's id; and its shape is one a class lists, else
//! `assumed_shape_not_listed` with the shape (a reader may write only a listed shape). Such a fact is read by no
//! rule and by no footing: it is no premise, lowers no debt and is never in `premise_ids`, `held_at` or `premises`.
//! WHICH FACTS BEAR: on a claim whose word, after the footing rule, the interpreter item and the reading, is holds,
//! disproven, an interpreter assumed word, or not established of reason `interpreter_not_stated`, the walk of A
//! DISPROVEN CLAIM above runs from the claim's answer (over holds as over disproven: the evaluating word writes the
//! deciders of every known answer); a fact of the kind bears where its `on` names a deciding fact the walk reached,
//! an answer it expanded, or a release or interpreter-file fact controlling the line's footing (`footing_facts`);
//! where the walk ends without facts (one of its three closed words) every fact of the kind bears. Each class with a
//! bearing fact gives the claim one item, the subject classes first and then the surroundings, each in the table's
//! order: `class`, `kind`, `sentence`, `places` (the `path` and `line` of each bearing fact of the class, by path
//! then line, each once), `closer`, `grade` (`assumed`) and `bearing` (`decider`, or the walk's closed word); the
//! claim carries the list as `assumed_code` (`ASSUMED_CODE_MEMBER`), each file path held to `COPIED_TEXT_MAX_BYTES`
//! (`copied_text_over_bound`, naming the file path and obligation). THE WORD: a holds or a disproven claim with items
//! reads, at the default general floor, its own word `holds_on_assumed_code` or `disproven_on_assumed_code`
//! (`ASSUMED_CODE_WORDS`), never the plain word; under `strict`, not established, reason
//! `assumed_code_not_read`, its work the items' closers in their order, its premises kept, `held_at` empty and no
//! premise named. Where the interpreter's assumption stands too (its assumed word, or under strict
//! `interpreter_not_stated`) its word stands and the items ride beside it. Where an obligation has several lines and
//! none stands or is turned by its reading, a footed line turned with `assumed_code_not_read` (or
//! `interpreter_not_stated` carrying `assumed_code`) is selected over an unfooted line so its closer is not dropped.
//! Any other claim (one the footing rule, the reading or a gap turned, a withheld or uncertain answer) carries no
//! item, whatever facts of the kind its document holds: no refusal becomes an assumption. The document's `counts`
//! carry `assumed_code`, the claims that carry the member whatever their word, wherever the table carries
//! `assumed_shapes`, and under a floor the two words apart, never inside holds or disproven, and never among
//! `judged_claims`.

use std::borrow::Cow;
use std::collections::{HashMap, HashSet};

use crate::eval::document::BoundAnswer;
use crate::eval::kinds::KindList;
use crate::eval::lookup::Empty;
// the evaluating word's own no-case word: an answer at it has no deciders, and the walk passes it; the table's
// load refuses a table that lists it among its readings while it is not the word of the table's own `no_case`
use crate::eval::words::NO_CASE as EVAL_NO_CASE;
use crate::json::{self, Value};
use crate::sha256;

/// The table's schema word.
const TABLE_SCHEMA: &str = "assure-core.claims.answer-table/v1";
/// The most bytes a sentence may hold (`sentence`): every text of a table, held at its load (a stated item's
/// `subject`, an under item's `subject` and its `text` where it has one, an unproved item's `what` and `work`, a line's
/// `work`, the no-case `work`; `profile_id`, `stack`, a line's `obligation_id`, a theorem's `file` and `name`, each
/// `kind`, `operand` and `where`, the no-case `word` and each key of `word_readings`), and a print entry's `work`,
/// held at the print's read.
pub const SENTENCE_MAX_BYTES: usize = 1024;
/// The most bytes a text the word copies from the answer may hold, held where the word writes it (`copied`): a stated
/// item's `text`, the `held` member of a claim's `turned_by`, an entry of `releases_in_use`, `answer_ref`, an id of
/// `gaps`, a text of a gap cause's members copied from the answer (`CAUSE_COPIED`), `answer_reason`, `answer_word`, a
/// text a disproven claim's `counterexample` writes; a text of a print entry's `limit_items`; and a text of an item of
/// the print's `shared_limits`. The figure is the
/// evaluating word's own bound on a string value, read from it by name and said nowhere else; a text over it is
/// refused, never cut short.
pub const COPIED_TEXT_MAX_BYTES: usize = crate::eval::values::STRING_MAX_BYTES;
/// The figures of the footings print, held at the print's read (`load_print`), the footing form's: the most
/// bytes of a release text of a footing (each of its `releases`, each `release` and `from` of its `carried`, and each
/// subject of its `under` and each text listed under one); the most releases of a footing, the most items of its
/// `carried`; the most subjects of its `under`; the most texts listed under one subject. A print entry's `work` is held
/// to `SENTENCE_MAX_BYTES`.
const PRINT_RELEASE_MAX_BYTES: usize = 64;
const PRINT_RELEASES_MAX: usize = 256;
const PRINT_UNDER_MAX: usize = 16;
const PRINT_UNDER_TEXTS_MAX: usize = 64;
/// The most items of the print's `shared_limits`: the figure the footing tool's ledger reader holds the shared limit
/// file to (ci/tools/tree_check.py `SHARED_MAX`), held equal to it by a reader.
const PRINT_SHARED_MAX: usize = 64;
/// The most bytes of a print entry's `statement`, the ledger row's text the print copies whole: this word's own bound,
/// held only where the entry is copied into the document's `premises`, the refusal `copied_text_over_bound` with the
/// tail `premises.statement: ` and the entry's id; no text is cut. An entry no line names is not held to it.
pub const STATEMENT_MAX_BYTES: usize = 1 << 16;
/// The most deciding facts a disproven claim's `counterexample` writes (`facts`); its `count` says how many there are
/// and its `cut` whether `facts` holds fewer. A bound of this word's own, on the facts it writes; the run's readings
/// name every decider, uncapped.
pub const COUNTEREXAMPLE_MAX_FACTS: usize = 16;
/// The most steps the walk to a disproven claim's deciding facts takes for one claim: one step for each answer it
/// expands and one for each fact of the document it reaches, each once. A constant of this word, read from no file;
/// a walk that would pass it ends, and the claim carries `counterexample_absent` `walk_bound`.
pub const WALK_MAX_STEPS: usize = 65536;
/// The three closed words of `counterexample_absent`, and no fourth: the readings on the walk carry no deciders for
/// an answer on it (an answer document of the earlier form, or one of this form in which a known answer has no
/// entry), the walk passed `WALK_MAX_STEPS`, and the walk finished having reached no deciding fact.
pub const NO_DECIDERS_WRITTEN: &str = "no_deciders_written";
pub const WALK_BOUND: &str = "walk_bound";
pub const NO_FACT_REACHED: &str = "no_fact_reached";
pub const COUNTEREXAMPLE_ABSENT_WORDS: [&str; 3] = [NO_DECIDERS_WRITTEN, WALK_BOUND, NO_FACT_REACHED];
/// The operator whose readings name the deciders of their answers.
const DECIDING_OPERATOR: &str = "O14";
/// The table's keys, every one required, and beside them the optional keys `TABLE_OPTIONAL_KEYS`, any of them, and no
/// other taken.
const TABLE_KEYS: [&str; 9] =
    ["schema", "profile_id", "stack", "release", "under", "lines", "word_readings", "no_case", "stated"];
/// The table's first optional key: `reading_tool_premise_ids`, the ledger rows of the reading tools a claim of the
/// profile may rest on, each 64 lower-case hex, sorted, none twice (absent or empty: the profile takes no tool's
/// reading). Read only where a reading grades document is handed; a table without it loads as it did.
const TABLE_OPTIONAL_KEY: &str = "reading_tool_premise_ids";
/// The table's other optional key: `authority_words`, a list of answer words (each a sentence, each a key of
/// `word_readings`, none twice; absent or empty: no word is bound to an authority, and the table loads and reads as it
/// did). A claim whose answer's word is listed carries `answer_word` and `authority` (`AUTHORITY_KEY`).
const AUTHORITY_WORDS_KEY: &str = "authority_words";
/// The table's third optional key: `answer_words_carried`, exactly `true` where it stands (any other value is the
/// table's refusal; absent: the table loads and reads as it did). Where it stands, every claim whose answer is a known
/// fact carries that fact's word as `answer_word`.
const ANSWER_WORDS_CARRIED_KEY: &str = "answer_words_carried";
/// The table's fourth optional key: `answer_items` (absent: the table loads and reads as it did, and no claim carries
/// `answer_item`). Where it stands it is an object of exactly `items` and `rows`. `items` is an object, not empty, that
/// holds each item once under its name (a sentence): an object of exactly `what` and `work`, each a sentence, as an
/// item of `unproved`; no two items are equal, so one text stands once in the table however many rows reach it.
/// `rows` is a list, not empty, each an object of exactly `rule_id`, `rank`, `word` and `item`: THE KEY of a rule row,
/// (`rule_id`, `rank`), the rule a line of the table names as its `answer_rule` and the rank of one row of that rule's
/// table; `word`, that row's word (its reason_ref), a key of `word_readings`; and `item`, the name of an item of
/// `items`. No key stands twice, no rule's word stands on two rows, and every item is named by a row: a key naming no
/// item, or an item no key names, is the table's one refusal. The rule data are not read here: that the key names
/// exactly one row of its rule, and that the row writes `word`, is held where a table meets its rules
/// (`hold_answer_items_to_rules`). A claim whose line's answer is a known fact of that rule at that word was decided
/// by that row: it carries `answer_item`, the item's object copied whole, whatever the claim's word.
const ANSWER_ITEMS_KEY: &str = "answer_items";
/// The table's fifth optional key: `assumed_shapes`, the profile's closed list of the shapes of a customer's code its
/// reader meets and does not read, each in one class (THE ASSUMED CODE, above; absent: the table loads and reads as it
/// did, and no claim carries `assumed_code`).
const ASSUMED_SHAPES_KEY: &str = "assumed_shapes";
/// Additional answer sources for existing obligations, in preference order before their primary source.
const ALTERNATIVE_LINES_KEY: &str = "alternative_lines";
/// The table's optional keys.
const TABLE_OPTIONAL_KEYS: [&str; 6] = [
    TABLE_OPTIONAL_KEY, AUTHORITY_WORDS_KEY, ANSWER_WORDS_CARRIED_KEY, ANSWER_ITEMS_KEY, ASSUMED_SHAPES_KEY,
    ALTERNATIVE_LINES_KEY,
];
/// The members of `assumed_shapes` and of one of its classes, and the two kinds a class may be of.
const ASSUMED_SHAPES_KEYS: [&str; 2] = ["kind", "classes"];
const ASSUMED_CLASS_KEYS: [&str; 5] = ["class", "kind", "shapes", "sentence", "closer"];
const CLASS_SUBJECT: &str = "subject";
const CLASS_SURROUNDINGS: &str = "surroundings";
const CLASS_KINDS: [&str; 2] = [CLASS_SURROUNDINGS, CLASS_SUBJECT];
/// The operands of a fact of the member's kind the word reads: the shape word, the place (path and line) and the id
/// of the fact it bears on; any other operand of the fact is not read.
const SHAPE_OPERAND: &str = "shape";
const PATH_OPERAND: &str = "path";
const LINE_OPERAND: &str = "line";
const ON_OPERAND: &str = "on";
/// The members of `answer_items`, of one of its rows, and of an item.
const ANSWER_ITEMS_KEYS: [&str; 2] = ["items", "rows"];
const ANSWER_ITEM_ROW_KEYS: [&str; 4] = ["rule_id", "rank", "word", "item"];
const ANSWER_ITEM_KEYS: [&str; 2] = ["what", "work"];
/// A line's keys, every one required, and beside them the optional keys `LINE_OPTIONAL_KEYS`, any of them, and no other
/// taken. The last three are what `claim` copies onto the line's claims: `theorem` is null or an object of exactly
/// `file` (a tree
/// path and a sentence), `name` (a sentence) and `statement_sha256` (64 lower-case hex), copied whole; `unproved` is a
/// list, each item an object of exactly `what` and `work`, each a sentence; `work` is a sentence. A sentence is one
/// line of at most `SENTENCE_MAX_BYTES` bytes, and one line is a text of bytes 0x20 to 0x7E with at least one that is
/// not a space. A line with an answer kind names a theorem, or lists something unproved, or both; a line whose answer
/// kind is null names no theorem, lists nothing unproved and has a null `release`.
const LINE_KEYS: [&str; 10] = [
    "obligation_id",
    "answer_kind",
    "answer_rule",
    "premise_ids",
    "disproven_premise_ids",
    "disproven_rests_on_nothing",
    "release",
    "theorem",
    "unproved",
    "work",
];
/// A line's first optional key: `limits`, the limits of what the line's requirement covers, a thing a reader might
/// assume and the requirement's sentence does not assert. Where it stands it is a list, NOT EMPTY (absent is the one
/// form for none), each item an object of exactly `what` and `work`, each a sentence, as an item of `unproved`; it
/// stands only on a line with an answer kind, since a line whose answer kind is null never reads holds or disproven.
/// It is optional so that every table written before it loads as it did; two lines of one obligation carry the same
/// limits or none (it is not among the members that may differ: a requirement's scope is one). `claim` copies it onto
/// a decided claim, and nothing that decides reads it.
const LINE_OPTIONAL_KEY: &str = "limits";
/// A line's other optional key: `authority`, the authority of the baseline the line's answer is read against: null
/// (as absent) or an object of exactly `source`, `vendor` or `assure`. Where the line's answer's word is listed in the
/// table's `authority_words`, the line must carry one (else the table's stop `authority_missing`, naming the
/// obligation), and the line's claim, whatever its word, carries it as `authority` beside `answer_word`. It is among
/// the members two lines of one obligation must agree on, and nothing that decides reads it.
const AUTHORITY_KEY: &str = "authority";
/// The authority sources a line may name.
const AUTHORITY_SOURCES: [&str; 2] = ["vendor", "assure"];
/// A line's optional `pack` provenance object, stamped on private-pack lines only: absent on every native line, or an
/// object of exactly `origin` (`"private_pack"`), `pack_id`, and `pack_sha256` (64 lower-case hex). Copied verbatim
/// onto both decided and `not_established` claims of that line; nothing that decides reads it.
const PACK_KEY: &str = "pack";
const PACK_KEYS: [&str; 3] = ["origin", "pack_id", "pack_sha256"];
const PACK_ORIGIN_PRIVATE: &str = "private_pack";
const PACK_OBLIGATION_PREFIX: &str = "PACK.";
/// A line's optional keys.
const LINE_OPTIONAL_KEYS: [&str; 5] = [LINE_OPTIONAL_KEY, AUTHORITY_KEY, "gap_work", "explain_unfooted", PACK_KEY];
/// A slot's keys (the table's release, a line's release), every one required and no other taken.
const RELEASE_KEYS: [&str; 3] = ["kind", "operand", "where"];
/// The keys of a slot's or an item's `where`, every one required and no other taken.
const WHERE_KEYS: [&str; 2] = ["operand", "text"];
/// The keys of an item of `under`, every one required and no other taken.
const ITEM_KEYS: [&str; 6] = ["subject", "kind", "operand", "text", "where", "premises"];
/// The keys of the table's `no_case` where it is not null, every one required and no other taken.
const NO_CASE_KEYS: [&str; 2] = ["word", "work"];
/// The keys of an item of the table's `stated`, every one required and no other taken.
const STATED_KEYS: [&str; 4] = ["subject", "kind", "operand", "where"];

/// The answer document's keys, a closed set: the evaluating word's four, or the check word's five, the four and
/// `declaration_sha256` (`ANSWER_KEYS_SUMMED`), the sha256 of the declaration's bytes the check word was handed.
const ANSWER_KEYS: [&str; 4] = ["certificates", "facts", "readings", "stamp"];
const ANSWER_KEYS_SUMMED: [&str; 5] = ["certificates", "declaration_sha256", "facts", "readings", "stamp"];
/// The stop where the reading grades document and the answer are not of one declaration's bytes: the two
/// documents' `declaration_sha256` differ, or the answer carries none.
const GRADES_DECLARATION_DIFFERS: &str = "grades_declaration_differs";

/// The print's schema words, its keys, an entry's keys, a footing's keys in each of its five forms and the eleven words
/// of `why`. The word knows two schema texts exactly and refuses any other: the EARLIER, under which no entry carries
/// `statement` and no footing carries `footed`; and the LATER, the one the footing tool prints, under which every
/// entry carries `statement` and `footed` stands only on a footing of the genesis grade whose kind is `run`. A print of
/// either text off its own form is the print's refusal.
const PRINT_SCHEMA_EARLIER: &str = "assure-core.premise-footings-print/v1";
const PRINT_SCHEMA: &str = "assure-core.premise-footings-print/v2";
const PRINT_KEYS: [&str; 3] = ["schema", "floor", "premises"];
/// The print's keys where an entry it writes carries a pointer: the three and `shared_limits`.
const PRINT_KEYS_SHARED: [&str; 4] = ["schema", "floor", "premises", "shared_limits"];
const ENTRY_KEYS: [&str; 6] = ["id", "status", "footing", "meets_floor", "why", "work"];
/// An entry's keys where its ledger row carries the row's limit items: the six and `limit_items`.
const ENTRY_KEYS_LIMITS: [&str; 7] = ["id", "status", "footing", "meets_floor", "why", "work", "limit_items"];
/// An entry's keys under the later schema text: each of the two sets above and `statement`.
const ENTRY_KEYS_STATEMENT: [&str; 7] = ["id", "status", "footing", "meets_floor", "why", "work", "statement"];
const ENTRY_KEYS_STATEMENT_LIMITS: [&str; 8] =
    ["id", "status", "footing", "meets_floor", "why", "work", "limit_items", "statement"];
/// The word under which an entry's `statement` is null, and the only one: its id is no row of the ledger.
const NOT_IN_LEDGER: &str = "not-in-ledger";
/// The keys of an item of an entry's `limit_items`, every one required and no other taken.
const LIMIT_ITEM_KEYS: [&str; 2] = ["not_established", "work"];
/// The key of a limit item of the second form, the pointer: exactly this one, its value a shared item's id.
const POINTER_KEYS: [&str; 1] = ["shared"];
/// The keys of an item of the print's `shared_limits`, every one required and no other taken.
const SHARED_ITEM_KEYS: [&str; 3] = ["id", "not_established", "work"];
/// A footing's keys in today's form: the five, `second_read` among them.
const FOOTING_KEYS: [&str; 5] = ["kind", "releases", "second_read", "record_sha256", "not_established"];
/// A footing's keys where it also lists subjects' texts: the five and `under`.
const FOOTING_KEYS_UNDER: [&str; 6] = ["kind", "releases", "second_read", "record_sha256", "not_established", "under"];
/// A footing's keys where it also lists the releases a read carries a run to: the five and `carried`.
const FOOTING_KEYS_CARRIED: [&str; 6] =
    ["kind", "releases", "second_read", "record_sha256", "not_established", "carried"];
/// A footing's keys where it lists both: the five, `under` and `carried`.
const FOOTING_KEYS_BOTH: [&str; 7] =
    ["kind", "releases", "second_read", "record_sha256", "not_established", "under", "carried"];
/// A footing of the fifth form, of the genesis grade: `grade` in the place of `second_read`, and no `second_read`;
/// with `under`, with `carried`, or with both, as today's form takes them.
const GRADED_KEYS: [&str; 5] = ["kind", "releases", "grade", "record_sha256", "not_established"];
const GRADED_KEYS_UNDER: [&str; 6] = ["kind", "releases", "grade", "record_sha256", "not_established", "under"];
const GRADED_KEYS_CARRIED: [&str; 6] = ["kind", "releases", "grade", "record_sha256", "not_established", "carried"];
const GRADED_KEYS_BOTH: [&str; 7] =
    ["kind", "releases", "grade", "record_sha256", "not_established", "under", "carried"];
/// A footing of the genesis grade under the later schema text may carry `footed` beside each of its four sets: the row
/// its record is premised the same as, that row's release and the sum of that row's record, as the print gives them.
const GRADED_KEYS_FOOTED: [&str; 6] = ["kind", "releases", "grade", "record_sha256", "not_established", "footed"];
const GRADED_KEYS_UNDER_FOOTED: [&str; 7] =
    ["kind", "releases", "grade", "record_sha256", "not_established", "under", "footed"];
const GRADED_KEYS_CARRIED_FOOTED: [&str; 7] =
    ["kind", "releases", "grade", "record_sha256", "not_established", "carried", "footed"];
const GRADED_KEYS_BOTH_FOOTED: [&str; 8] =
    ["kind", "releases", "grade", "record_sha256", "not_established", "under", "carried", "footed"];
/// The keys of a footing's `footed`, every one required and no other taken.
const FOOTED_KEYS: [&str; 3] = ["premise", "release", "record_sha256"];
/// The one kind of a footing that may carry `footed`: a genesis run's.
const FOOTED_KIND: &str = "run";
/// The keys of an item of a footing's `carried`, every one required and no other taken.
const CARRIED_KEYS: [&str; 2] = ["release", "from"];
/// The eleven words of `why`: the nine of today's form, in their order, then the two of the genesis grade.
const WHY_WORDS: [&str; 11] = [
    "proved",
    "meets",
    "not-in-ledger",
    "no-floor",
    "no-record",
    "record-refused",
    "below-floor-kind",
    "cases-below-floor",
    "second-read-below-floor",
    GENESIS_REFUSED,
    MEETS_GENESIS,
];
/// The two words of the genesis grade: each stands only on a footing that carries `grade`.
const GENESIS_REFUSED: &str = "genesis-refused";
const MEETS_GENESIS: &str = "meets-genesis";
/// The one word, beside `meets-genesis`, under which a footing that carries `grade` meets the floor.
const PROVED: &str = "proved";
/// The six words a footing that carries `grade` stands under, and no other: the print writes a footing wherever the
/// row is in the ledger and a record stands for it that is not refused, whatever the word.
const GRADED_WORDS: [&str; 6] =
    [PROVED, "no-floor", GENESIS_REFUSED, "below-floor-kind", "cases-below-floor", MEETS_GENESIS];
/// A graded footing's `grade`, letter for letter.
const GRADE_GENESIS: &str = "genesis";
/// THE LABEL a premise of the genesis grade carries, where its entry's word is `meets-genesis`: on the claim's
/// `held_at` item for it, where the claim is decided, and on its entry copied into `premises`. Its sentence is
/// its owner's, word for word: a change of one character of it is its owner's to make, and the commit that makes it
/// is seen in every document made after it. One line of printable ASCII, within `SENTENCE_MAX_BYTES`.
const GENESIS_LABEL: &str =
    "Genesis premise: its footing rests on the engine's authors alone; what would raise it is listed in the open ledger.";

/// The document's schema word (`assure-core.claims/v3`): every claims document carries `premise_floor`
/// (`general` when no `--premise-floor` is given, or the floor asked) once at its top, and in its counts the
/// assumed words (`holds_on_assumed_interpreter`, `disproven_on_assumed_interpreter`, and on tables with
/// `assumed_shapes`, `holds_on_assumed_code` and `disproven_on_assumed_code`), each apart.
const SCHEMA_FLOORED: &str = "assure-core.claims/v3";
/// The two premise floors a request may ask (`--premise-floor`), and no other.
const PREMISE_GENERAL: &str = "general";
const PREMISE_STRICT: &str = "strict";
/// The two words a claim read on an assumed interpreter release writes; each is counted apart in a v3 document.
const HOLDS_ASSUMED: &str = "holds_on_assumed_interpreter";
const DISPROVEN_ASSUMED: &str = "disproven_on_assumed_interpreter";
/// The two assumed words, each beside the reading it is written over (holds; disproven): words of the claim, written
/// by this word alone, never readings of the evaluating word (kernel/src/eval/words.rs keeps its four, and no table's
/// `word_readings` may name either); typed here, in one place, and rendered into the answer words' list
/// (kernel/src/lists.rs) under a member of their own.
pub const ASSUMED_WORDS: [(&str, crate::eval::words::Reading); 2] = [
    (HOLDS_ASSUMED, crate::eval::words::Reading::Holds),
    (DISPROVEN_ASSUMED, crate::eval::words::Reading::Disproven),
];
/// The two words a claim read on the assumed code writes under `general` (THE ASSUMED CODE, above), each one
/// constant, each counted apart in a v3 document whose table carries `assumed_shapes`.
const HOLDS_ASSUMED_CODE: &str = "holds_on_assumed_code";
const DISPROVEN_ASSUMED_CODE: &str = "disproven_on_assumed_code";
/// The two assumed-code words, each beside the reading it is written over, as `ASSUMED_WORDS` are: words of the
/// claim, written by this word alone, never readings of the evaluating word; rendered into the answer words' list
/// (kernel/src/lists.rs) beside the interpreter's two.
pub const ASSUMED_CODE_WORDS: [(&str, crate::eval::words::Reading); 2] = [
    (HOLDS_ASSUMED_CODE, crate::eval::words::Reading::Holds),
    (DISPROVEN_ASSUMED_CODE, crate::eval::words::Reading::Disproven),
];
/// The claim's member that carries the assumed code's items, and the document's count of the claims carrying it.
pub const ASSUMED_CODE_MEMBER: &str = "assumed_code";
/// An item's `bearing` where its facts bear by the walk or a controlling footing fact.
const BEARING_DECIDER: &str = "decider";
/// The work the footing tool writes for `genesis-refused` (ci/tools/premise_footings.py WORK["genesis-refused"]),
/// its bytes whole: under `strict` a `meets-genesis` entry is read as that word, with this sentence.
const WORK_GENESIS_REFUSED: &str = "the floor's file admits no genesis footing: a record of the two-hand form in this one's place, with a second hand's read or a second reading of the case";
/// A model-word record's schema words, the keys of each form, its words and the most bytes a record file may hold
/// (read whole, at most this and one byte more; one more is the refusal `record_malformed`).
pub const RECORD_SCHEMA: &str = "assure-core.model-word/v1";
/// The second form's schema word: the first form's four keys and `profile`, the table's `profile_id`.
pub const RECORD_SCHEMA_V2: &str = "assure-core.model-word/v2";
const RECORD_KEYS: [&str; 4] = ["schema", "requirement", "facts_sha256", "word"];
const RECORD_KEYS_V2: [&str; 5] = ["schema", "requirement", "facts_sha256", "word", "profile"];
/// The three words every record may carry under any table; a record's word is one of these, null, or a word the
/// loaded table's `word_readings` reads as holds or as disproven (held by `load_records`), and no other.
const RECORD_WORDS: [&str; 3] = ["holds", "fails", "neither"];
pub const RECORD_MAX_BYTES: usize = 4096;
/// The fixed unproved item the word writes on a decided claim whose line names a theorem where no record matches:
/// its `what`, `{name}` and `{file}` filled with the theorem's name and file, and its `work`, written as they stand.
const FIXED_WHAT: &str = "This answer names the theorem {name} in {file}. No check of this run shows that the theorem's model gives this same answer from these same facts, so the answer does not rest on the theorem.";
const FIXED_WORK: &str = "Run the theorem's model on this run's facts (the model-word checker) and hand its result in with the answer. Where it gives this same answer from these same facts, this item is not written, and the answer rests on its theorem where nothing else is listed as not proved.";

/// The reading grades document's schema word, its keys and an item's keys, each required and no other taken.
pub const READING_GRADES_SCHEMA: &str = "assure-core.reading-grades/v2";
const READING_GRADES_KEYS: [&str; 4] = ["schema", "declaration_sha256", "grades", "lines_unread"];
/// An item's one optional key, the read-back's mark, and its one value.
const GRADE_ITEM_LIFT: &str = "lift";
const LIFT_UNCHECKED: &str = "unchecked";
const GRADE_ITEM_KEYS: [&str; 7] =
    ["obligation_id", "grade", "lines", "printed", "not_carried", "grounds", "tool_premise_ids"];
/// The build's copy of kernel/lists/READING-GRADES.json: the grades, strongest first, of exactly `schema` (the text
/// `READING_GRADES_LIST_SCHEMA`), `grades`, a list of texts, and `text`, the list's own text. The word reads its
/// order and its words from here.
const READING_GRADES_FILE: &[u8] = include_bytes!(concat!(env!("CARGO_MANIFEST_DIR"), "/lists/READING-GRADES.json"));
const READING_GRADES_LIST_SCHEMA: &str = "assure-core.reading-grades.list/v1";
/// The grades the rule names: `parsed` (no tool, no reading premise), `agreed` (a second reading made apart),
/// `against` (grounds; never a floor), and `read`, the floor where none is asked.
const PARSED: &str = "parsed";
const AGREED: &str = "agreed";
const AGAINST: &str = "against";
/// The two grades beside which an item may carry the read-back's mark, and the grade the mark's reason needs a floor at
/// or below.
const READ: &str = "read";
const READ_BACK: &str = "read_back";
pub const DEFAULT_READING_FLOOR: &str = "read";
/// The one text of work the word writes on a claim its reading turned where `agreed` was asked and missed; every
/// other work of such a claim is the grades document's own texts, or, where the texts its arm takes are none, that
/// arm's one fixed text below, so that a turned claim's work is never an empty list.
const WORK_SECOND_READING: &str = "a second reading made apart";
/// The work of a claim turned under `--reading-floor parsed` whose item carries no `not_carried` text.
const WORK_FLOOR_PARSED: &str = "Write this requirement as one line that is a sentence of its kind and names every value, so that the line parses to the same values.";
/// The work of a claim turned under `--reading-floor held` whose item carries no `not_carried` text.
const WORK_FLOOR_HELD: &str = "Write each line of this requirement as its own sentence of the kind, with every value in it and no word that sentence does not have.";
/// The work of a claim turned on an `against` item that carries no `grounds` text.
const WORK_AGAINST_UNGROUNDED: &str = "This requirement's reading was set aside and no ground was given for it; write its line again as a sentence of its kind.";

/// The trunk's construct: a gap of it is the driver's, for a kind no built maker makes.
const DRIVER_CONSTRUCT: &str = "trunk.no_built_maker";

/// The reasons the writer writes.
const UNIT_NOT_BUILT: &str = "unit_not_built";
const GAP: &str = "gap";
const PREMISE_UNFOOTED: &str = "premise_unfooted";
/// A known answer whose word the table reads not established.
const ANSWER_WORD: &str = "answer_word";
/// An uncertain answer whose evidence names no gap.
const ANSWER_UNCERTAIN: &str = "answer_uncertain";
/// A line whose rule's reading names what withheld a list and no gap: the evaluating word's reason for such a row.
const LIST_WITHHELD: &str = "list_withheld";
/// A known answer at the word of the table's `no_case`.
const NO_CASE: &str = "no_case";
/// A decided claim whose reading's grade is below the grade a request asked, or is `against`.
const READING_BELOW_ASKED: &str = "reading_below_asked";
/// A decided claim below the grade a request asked whose every line that keeps it there the proved reader could not
/// check (its item carries `lift` `unchecked`).
const READ_BACK_UNCHECKED: &str = "read_back_unchecked";
/// The work of a claim of reason `read_back_unchecked`, `{sentence}` the obligation's printed sentence.
const WORK_READ_BACK_UNCHECKED: &str = "Assure read this line as the requirement below but could not complete its own check of that reading. Your line needs no change. To be certain of the reading, you may write it as: {sentence}";
/// THE INTERPRETER ITEM WHERE THE DECLARATION'S MEMBER IS ABSENT (`interpreter_reading`), at both premise floors
/// (the default `general` floor, or `strict`): a file of the list stated in a form not read (a gap of the files' reader,
/// or a set text off its form); a kind of file at a place not looked for (every kind at every place where no `--looked`
/// record is handed); the files' sets meeting in no release; no release of their meet with a record for the item.
const INTERPRETER_FORM_NOT_READ: &str = "interpreter_form_not_read";
const INTERPRETER_FILES_NOT_LOOKED_AT: &str = "interpreter_files_not_looked_at";
const INTERPRETER_FILES_DISAGREE: &str = "interpreter_files_disagree";
const INTERPRETER_SET_EXCLUDES_READ_RELEASES: &str = "interpreter_set_excludes_read_releases";
/// Under `strict`, a claim that would hold or read disproven on an assumed release: the strict floor's reason only.
const INTERPRETER_NOT_STATED: &str = "interpreter_not_stated";
/// Under `strict`, a claim that would hold or read disproven where a shape of the code its reader did not read bears
/// on it (THE ASSUMED CODE, above).
const ASSUMED_CODE_NOT_READ: &str = "assumed_code_not_read";
/// The reasons above, each by its own constant, in their order: the answer words' list renders them from here
/// (kernel/src/lists.rs), and the writer goes on naming each by its constant.
pub const REASONS: [&str; 15] = [
    UNIT_NOT_BUILT,
    GAP,
    PREMISE_UNFOOTED,
    ANSWER_WORD,
    ANSWER_UNCERTAIN,
    LIST_WITHHELD,
    NO_CASE,
    READING_BELOW_ASKED,
    READ_BACK_UNCHECKED,
    INTERPRETER_FORM_NOT_READ,
    INTERPRETER_FILES_NOT_LOOKED_AT,
    INTERPRETER_FILES_DISAGREE,
    INTERPRETER_SET_EXCLUDES_READ_RELEASES,
    INTERPRETER_NOT_STATED,
    ASSUMED_CODE_NOT_READ,
];

/// The interpreter item's kind, its gap's construct, the files' kind and their gap's construct, and its subject.
const DECLARED_KIND: &str = "pysyn.declared_interpreter_release";
const DECLARED_GAP: &str = "pysyn.declared_release_not_read";
const FILE_KIND: &str = "pysyn.interpreter_file_release";
const FILE_GAP: &str = "pysyn.interpreter_file_not_read";
const INTERPRETER_SUBJECT: &str = "interpreter.release";
/// The release our cases ran on: the read release of an item that has no text of its own.
const READ_RELEASE: &str = "3.14.8";
/// The `--looked` record: its schema word, the three words a kind takes at a place, and the top's place text. The
/// ten kinds (one per file name of the files' list) are the seven read at a place (`PLACE_KINDS`) and the three
/// container kinds (`CONTAINER_KINDS`), below.
pub const LOOKED_SCHEMA: &str = "assure-core.looked/v1";
const LOOKED_WORDS: [&str; 3] = ["sent", "absent", "not_looked_for"];
const NOT_LOOKED_FOR: &str = "not_looked_for";
const TOP: &str = ".";
/// THE PLACES A KIND IS NAMED AT, in the `--looked` record and in the member's `not_looked_at` alike:
/// - `.` is the top of the repository: the seven kinds that are read at a place (`PLACE_KINDS`) directly inside it;
/// - an app root's place is the root's text as the declaration's `app_roots` holds it, trimmed of its leading and
///   trailing slashes (as the files' maker reads it): the seven kinds directly inside that folder, nothing deeper;
/// - `**` is every depth of the repository at once, the place of the three container kinds (`CONTAINER_KINDS`),
///   which the files' maker reads at every depth: they are named there once, and never at `.` or an app root;
/// - `app roots, not handed` is the app roots where none is handed: the claims word is handed no declaration, so
///   with no record it names the seven kinds there, once, for every app root it cannot name; the check word, handed
///   the declaration, names each app root by its own name and never writes this place.
/// THE RESERVED PLACES are ONE CLOSED LIST (`RESERVED_PLACES`), typed here and nowhere else: no app root is named by
/// one of them (`not_looked_with_no_record`), and no handed record names one as a place but where the list says the
/// record names it itself (`looked_read`), each refusal with the list's own reason; a word added to the list is
/// refused everywhere at once. Beside it the record's two refusals of the kinds at `**`: one of the seven named there
/// (`RESERVED_HOLDS_PLACE_KIND`), a container kind named at any other place (`CONTAINER_ELSEWHERE`), each ending with
/// the offending kind and place as the record writes them.
pub struct Reserved {
    /// The place's text.
    pub place: &'static str,
    /// The refusal of an app root whose text is the place.
    pub as_root: &'static str,
    /// The refusal of a handed record that names the place; none where the record names it itself (`**`).
    pub in_record: Option<&'static str>,
}
pub const RESERVED_PLACES: [Reserved; 2] = [
    Reserved {
        place: "**",
        as_root: "the app root \"**\" is refused: \"**\" is reserved for every depth of the repository and cannot name an app root",
        in_record: None,
    },
    Reserved {
        place: "app roots, not handed",
        as_root: "the app root \"app roots, not handed\" is refused: it is reserved for the app roots where none is handed and cannot name an app root",
        in_record: Some("the place \"app roots, not handed\" is refused: it is reserved for the app roots where none is handed, and a record names each root by its own name"),
    },
];
/// The place of the three container kinds, every depth of the repository (the list's first).
pub const RESERVED_PLACE: &str = RESERVED_PLACES[0].place;
/// The place of the app roots where none is handed (the list's second).
pub const ROOTS_NOT_HANDED: &str = RESERVED_PLACES[1].place;
pub const PLACE_KINDS: [&str; 7] = [".python-version", "runtime.txt", ".tool-versions", "Pipfile", "pyproject.toml", "setup.cfg", "setup.py"];
pub const CONTAINER_KINDS: [&str; 3] = ["Dockerfile", "Dockerfile.*", "Containerfile"];
/// The record's two refusals of the kinds at `**`, each a usage refusal's reason after the flag's own words, its
/// ending `{kind} at {place}` filled with the offending kind and place as the record writes them.
pub const RESERVED_HOLDS_PLACE_KIND: &str = "at the place \"**\" a record may name only the three container kinds, and this record names another kind there: {kind} at {place}";
pub const CONTAINER_ELSEWHERE: &str = "a container kind may be named only at the place \"**\", and this record names one at the top or at an app root: {kind} at {place}";
/// The works of the interpreter reasons; `{file}`, `{a}` and `{b}` filled with the paths named.
const WORK_FORM_NOT_READ: &str = "the Python release in {file} written in a form this answer reads";
const WORK_NOT_LOOKED_AT: &str = "State the release in your declaration, or send the files it did not look in.";
const WORK_DISAGREE: &str = "one Python release that both {a} and {b} admit";
const WORK_EXCLUDES: &str = "a footing at a Python release that the interpreter files admit";
const WORK_NOT_STATED: &str = "the Python release stated in the declaration's member interpreter_release";

/// The word's refusal of a text copied from the answer, or of a print entry's limit text or not-established text,
/// that is over
/// `COPIED_TEXT_MAX_BYTES`; its tail names the place: `stated: `, `turned_by.held: `, `answer_ref: `, `gaps: `,
/// `gap_causes.` and the member and `: `, `answer_word: ` or `answer_reason: `, each and the obligation;
/// `releases_in_use`; `counterexample: ` and the fact's id; `premises.limit_items: ` and the entry's id;
/// `premises.not_established: ` and the entry's id; or `shared_limits: ` and the shared item's id.
const TEXT_OVER_BOUND: &str = "copied_text_over_bound";

/// The three fixed texts of `work` the writer writes itself.
const WORK_AT_RELEASE: &str = "a footing at this release";
const WORK_RELEASE_NOT_HELD: &str = "the release of this check is not held";
const WORK_LISTS_SUBJECT: &str = "a footing that lists this subject";
/// The gap construct emitted when a declared library version disagrees with its lock file line.
const PINNED_PACKAGE_DISAGREES: &str = "pysyn.pinned_package_version_disagrees";
/// Maximum byte length for a pinned-package disagreement `work` sentence.
const WORK_DISAGREES_MAX_BYTES: usize = 256;

/// The three words of a claim.
const HOLDS: &str = crate::eval::words::READING_WORDS[0].0;
const DISPROVEN: &str = crate::eval::words::READING_WORDS[1].0;
const NOT_ESTABLISHED: &str = crate::eval::words::READING_WORDS[2].0;

fn refused(code: &str) -> String {
    format!("refused: {code}")
}

fn text(s: &str) -> Value {
    Value::Str(s.to_string())
}

fn int(n: usize) -> Value {
    Value::Int(n.to_string())
}

fn obj(entries: Vec<(&str, Value)>) -> Value {
    Value::Obj(entries.into_iter().map(|(k, v)| (k.to_string(), v)).collect())
}

/// The entries of an object whose keys are exactly `keys`, each once; none otherwise.
fn exactly<'a>(v: &'a Value, keys: &[&str]) -> Option<&'a [(String, Value)]> {
    match v {
        Value::Obj(m) if m.len() == keys.len() && keys.iter().all(|k| m.iter().any(|(x, _)| x == k)) => Some(m),
        _ => None,
    }
}

fn is_hex64(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

/// The fact a slot or an item looks at, by its `where`: the operand of the fact's values that must read the text.
struct Where {
    operand: String,
    text: String,
}

/// A release as the table names it, in a slot or an item: the kind of the one fact that holds it, its operand, and
/// where the table gives one, the operand and text that pick the fact among those of its kind.
struct Release {
    kind: String,
    operand: String,
    at: Option<Where>,
}

/// One item of the table's `under`: its subject, the release it names, and either the text that release must read or
/// the premises whose footings must list the text it reads under the subject (exactly one of the two).
struct Item {
    subject: String,
    release: Release,
    /// The item's text; none on an item that names its premises.
    text: Option<String>,
    /// The premises the item names, not empty, in the item's order; empty on an item with a text.
    premises: Vec<String>,
}

/// The table's `no_case` where it is not null: the word a known answer may carry that reads no case, and its work.
struct NoCase {
    word: String,
    work: String,
}

/// One item of the table's `stated`: its subject and the slot its text is read at.
struct Stated {
    subject: String,
    release: Release,
}

/// A profile's closing act for a particular producer, withheld relation and construct.
struct GapWork {
    producer: String,
    relation: String,
    construct: String,
    work: String,
}

fn load_gap_work(v: Option<&Value>) -> Result<Vec<GapWork>, String> {
    let Some(v) = v else { return Ok(Vec::new()) };
    let bad = || refused("table_malformed");
    let Value::Arr(items) = v else {
        return Err(bad());
    };
    let mut result: Vec<GapWork> = Vec::new();
    for item in items {
        let fields =
            exactly(item, &["producer", "relation", "construct", "work"]).ok_or_else(bad)?;
        let read = |key| text_of(fields, key).filter(|v| sentence(v)).ok_or_else(bad);
        let entry = GapWork {
            producer: read("producer")?,
            relation: read("relation")?,
            construct: read("construct")?,
            work: read("work")?,
        };
        if result.iter().any(|old| {
            old.producer == entry.producer
                && old.relation == entry.relation
                && old.construct == entry.construct
        }) {
            return Err(bad());
        }
        result.push(entry);
    }
    Ok(result)
}

/// One line of the table.
struct Line {
    obligation_id: String,
    /// The kind of the line's answer; none on a null line.
    answer_kind: Option<String>,
    /// The rule whose reading answers where a gap withheld the answer's fact; none where the table names none.
    answer_rule: Option<String>,
    /// The premises a holds rests on.
    premise_ids: Vec<String>,
    /// The premises a disproven rests on; empty only where the line states that a disproven rests on none.
    disproven_premise_ids: Vec<String>,
    /// The line's own slot; none where the line's release is null.
    release: Option<Release>,
    /// The line's `theorem` as the table writes it: null, or the object copied whole.
    theorem: Value,
    /// The items of the line's `unproved`, each copied whole, in the list's order.
    unproved: Vec<Value>,
    /// The items of the line's `limits`, each copied whole, in the list's order; none where the line has no `limits`.
    limits: Option<Vec<Value>>,
    /// The fixed item filled with the line's theorem's name and file, held to a sentence at the load; none where the
    /// line names no theorem.
    fixed: Option<Value>,
    /// The line's `authority` as the table writes it: the object `{"source": ...}` copied whole; none where it is
    /// absent or null.
    authority: Option<Value>,
    /// A profile can name the next action at a gap the line references.
    gap_work: Vec<GapWork>,
    explain_unfooted: bool,
    /// Optional private-pack provenance object; none on every native line.
    pack: Option<Value>,
    /// The line's `work`.
    work: String,
}

/// The reading a table gives a known answer's word: one of the claim's three words.
#[derive(Clone, Copy)]
enum WordReading {
    Holds,
    Disproven,
    NotEstablished,
}

/// The table, as its load passed it.
struct Table {
    profile_id: String,
    stack: String,
    release: Option<Release>,
    /// The items of `under`, in the list's order.
    under: Vec<Item>,
    lines: Vec<Line>,
    /// Each word a known answer may carry, with its reading; no word is built in.
    word_readings: Vec<(String, WordReading)>,
    /// The table's `no_case`; none where it is null.
    no_case: Option<NoCase>,
    /// The items of `stated`, in the list's order.
    stated: Vec<Stated>,
    /// The table's `reading_tool_premise_ids`; none where the member is absent.
    reading_tools: Option<Vec<String>>,
    /// The table's `authority_words`; empty where the member is absent or empty.
    authority_words: Vec<String>,
    /// The table's `answer_words_carried`: true where the member stands (it is `true` or absent), else false.
    answer_words_carried: bool,
    /// The rows of the table's `answer_items`, each with its item; empty where the member is absent.
    answer_items: Vec<AnswerItemRow>,
    /// The table's `assumed_shapes`; none where the member is absent.
    assumed_shapes: Option<AssumedShapes>,
}

/// The table's `assumed_shapes`, as its load passed it: the fact kind the reader writes at a shape it does not read,
/// and the classes in the table's order.
struct AssumedShapes {
    kinds: Vec<String>,
    classes: Vec<ShapeClass>,
}

/// One class of `assumed_shapes`: its word, its kind (`surroundings` or `subject`), its shape words, its sentence
/// and its closer, each written once in the table.
struct ShapeClass {
    fact_kinds: Vec<String>,
    class: String,
    kind: String,
    shapes: Vec<String>,
    sentence: String,
    closer: String,
}

/// One fact of the member's kind, its form held: its shape word, its place and the id of the fact it bears on.
struct ShapeFact<'a> {
    shape: &'a str,
    path: &'a str,
    /// The line, as the fact holds it (an integer's digits), and as a number to sort by.
    line: &'a str,
    line_n: u64,
    on: &'a str,
}

/// A row of the table's `answer_items`: the key of one rule row, the word that row writes, and the item it names.
struct AnswerItemRow {
    rule_id: String,
    rank: u64,
    word: String,
    /// The item's object, exactly `what` and `work`, copied whole.
    item: Value,
}

/// A member of `m` that is a text, as a text; none for a member that is absent or of any other type.
fn text_of(m: &[(String, Value)], key: &str) -> Option<String> {
    json::get(m, key).and_then(Value::as_str).map(str::to_string)
}

/// A `where` as the table writes it: null, or an object of exactly `operand` and `text`, both sentences. Any other
/// shape is the table's one refusal.
fn load_where(v: Option<&Value>) -> Result<Option<Where>, String> {
    let bad = || refused("table_malformed");
    match v {
        Some(Value::Null) => Ok(None),
        Some(w) => {
            let w = exactly(w, &WHERE_KEYS).ok_or_else(bad)?;
            let operand = text_of(w, "operand").filter(|s| sentence(s)).ok_or_else(bad)?;
            let text = text_of(w, "text").filter(|s| sentence(s)).ok_or_else(bad)?;
            Ok(Some(Where { operand, text }))
        }
        None => Err(bad()),
    }
}

/// A slot as the table writes it (the table's release, a line's release): null, or an object of exactly `kind` and
/// `operand`, both sentences, and `where`. Any other shape is the table's one refusal.
fn load_slot(v: Option<&Value>) -> Result<Option<Release>, String> {
    let bad = || refused("table_malformed");
    match v {
        Some(Value::Null) => Ok(None),
        Some(r) => {
            let r = exactly(r, &RELEASE_KEYS).ok_or_else(bad)?;
            let kind = text_of(r, "kind").filter(|s| sentence(s)).ok_or_else(bad)?;
            let operand = text_of(r, "operand").filter(|s| sentence(s)).ok_or_else(bad)?;
            Ok(Some(Release { kind, operand, at: load_where(json::get(r, "where"))? }))
        }
        None => Err(bad()),
    }
}

/// `under` as the table writes it: a list, which may be empty, each item an object of exactly `subject`, a sentence,
/// `kind` and `operand`, sentences, `where`, `text` and `premises`: either `text` a sentence and `premises` null, or
/// `text` null and `premises` a list, not empty, of premise ids (64 lower-case hex), no id twice. Any other shape is
/// the table's one refusal. That each named id stands in a line's list is held by `load_table`, over the lines.
fn load_under(v: Option<&Value>) -> Result<Vec<Item>, String> {
    let bad = || refused("table_malformed");
    let Some(Value::Arr(a)) = v else {
        return Err(bad());
    };
    a.iter()
        .map(|i| {
            let i = exactly(i, &ITEM_KEYS).ok_or_else(bad)?;
            let subject = text_of(i, "subject").filter(|s| sentence(s)).ok_or_else(bad)?;
            let kind = text_of(i, "kind").filter(|s| sentence(s)).ok_or_else(bad)?;
            let operand = text_of(i, "operand").filter(|s| sentence(s)).ok_or_else(bad)?;
            let (text, premises) = match (json::get(i, "text"), json::get(i, "premises")) {
                (Some(Value::Str(t)), Some(Value::Null)) if sentence(t) => (Some(t.clone()), Vec::new()),
                (Some(Value::Null), Some(Value::Arr(a))) if !a.is_empty() => {
                    let mut ids: Vec<String> = Vec::new();
                    for p in a {
                        let p = p.as_str().filter(|s| is_hex64(s)).ok_or_else(bad)?;
                        if ids.iter().any(|x| x == p) {
                            return Err(bad());
                        }
                        ids.push(p.to_string());
                    }
                    (None, ids)
                }
                _ => return Err(bad()),
            };
            let at = load_where(json::get(i, "where"))?;
            Ok(Item { subject, release: Release { kind, operand, at }, text, premises })
        })
        .collect()
}

/// The table's `no_case` as it writes it: null, or an object of exactly `word` and `work`, each a sentence.
/// Any other shape is the table's one refusal. That `word_readings` does not list the word is held by `load_table`.
fn load_no_case(v: Option<&Value>) -> Result<Option<NoCase>, String> {
    let bad = || refused("table_malformed");
    match v {
        Some(Value::Null) => Ok(None),
        Some(n) => {
            let n = exactly(n, &NO_CASE_KEYS).ok_or_else(bad)?;
            let word = text_of(n, "word").filter(|w| sentence(w)).ok_or_else(bad)?;
            let work = text_of(n, "work").filter(|w| sentence(w)).ok_or_else(bad)?;
            Ok(Some(NoCase { word, work }))
        }
        None => Err(bad()),
    }
}

/// `stated` as the table writes it: a list, which may be empty, each item an object of exactly `subject`, a sentence,
/// `kind` and `operand`, sentences, and `where`, read as an item of `under` reads it; no subject twice. Any other
/// shape is the table's one refusal.
fn load_stated(v: Option<&Value>) -> Result<Vec<Stated>, String> {
    let bad = || refused("table_malformed");
    let Some(Value::Arr(a)) = v else {
        return Err(bad());
    };
    let mut stated: Vec<Stated> = Vec::new();
    for i in a {
        let i = exactly(i, &STATED_KEYS).ok_or_else(bad)?;
        let subject = text_of(i, "subject").filter(|s| sentence(s)).ok_or_else(bad)?;
        let kind = text_of(i, "kind").filter(|s| sentence(s)).ok_or_else(bad)?;
        let operand = text_of(i, "operand").filter(|s| sentence(s)).ok_or_else(bad)?;
        let at = load_where(json::get(i, "where"))?;
        if stated.iter().any(|s| s.subject == subject) {
            return Err(bad());
        }
        stated.push(Stated { subject, release: Release { kind, operand, at } });
    }
    Ok(stated)
}

/// The table's load: its form, then each line, then its two checks over lines, then that the lines of one obligation
/// agree (`one_obligation`) and that every premise an item names stands in a line's list; with them `no_case`, whose
/// word `word_readings` does not list; the evaluating word's own no-case word (`EVAL_NO_CASE`), which
/// `word_readings` does not list where `no_case` is null or names another word; and `stated`. `profile_id`, `stack`,
/// each line's `obligation_id` and each key of `word_readings` are sentences. Every miss is the one refusal.
fn load_table(bytes: &[u8]) -> Result<Table, String> {
    let bad = || refused("table_malformed");
    let doc = json::parse_unique(bytes).map_err(|_| bad())?;
    let m = members_with(&doc, &TABLE_KEYS, &TABLE_OPTIONAL_KEYS).ok_or_else(bad)?;
    if json::get(m, "schema").and_then(Value::as_str) != Some(TABLE_SCHEMA) {
        return Err(bad());
    }
    let profile_id = text_of(m, "profile_id").filter(|s| sentence(s)).ok_or_else(bad)?;
    let stack = text_of(m, "stack").filter(|s| sentence(s)).ok_or_else(bad)?;
    let release = load_slot(json::get(m, "release"))?;
    let under = load_under(json::get(m, "under"))?;
    let rows = match json::get(m, "lines") {
        Some(Value::Arr(a)) if !a.is_empty() => a,
        _ => return Err(bad()),
    };
    let alternatives: &[Value] = match json::get(m, ALTERNATIVE_LINES_KEY) {
        None => &[],
        Some(Value::Arr(a)) => a,
        _ => return Err(bad()),
    };
    let word_readings = match json::get(m, "word_readings") {
        Some(Value::Obj(w)) => w
            .iter()
            .map(|(k, v)| match v.as_str().filter(|_| sentence(k)) {
                Some(HOLDS) => Ok((k.clone(), WordReading::Holds)),
                Some(DISPROVEN) => Ok((k.clone(), WordReading::Disproven)),
                Some(NOT_ESTABLISHED) => Ok((k.clone(), WordReading::NotEstablished)),
                _ => Err(bad()),
            })
            .collect::<Result<Vec<(String, WordReading)>, String>>()?,
        _ => return Err(bad()),
    };
    let no_case = load_no_case(json::get(m, "no_case"))?;
    // the word of `no_case` is read by that member alone: a table that lists it among its readings is refused
    if let Some(n) = &no_case
        && word_readings.iter().any(|(w, _)| *w == n.word)
    {
        return Err(bad());
    }
    // the evaluating word's no-case word is read by `no_case` alone too: where that member is null or names another
    // word, a table that lists the evaluating word's word among its readings is refused
    if no_case.as_ref().map(|n| n.word.as_str()) != Some(EVAL_NO_CASE)
        && word_readings.iter().any(|(w, _)| w == EVAL_NO_CASE)
    {
        return Err(bad());
    }
    let stated = load_stated(json::get(m, "stated"))?;
    let hex_list = |v: Option<&Value>| match v {
        Some(Value::Arr(a)) => a
            .iter()
            .map(|p| p.as_str().filter(|s| is_hex64(s)).map(str::to_string).ok_or_else(bad))
            .collect::<Result<Vec<String>, String>>(),
        _ => Err(bad()),
    };
    let mut lines: Vec<Line> = Vec::new();
    for (n, row) in rows.iter().chain(alternatives).enumerate() {
        let l = members_with(row, &LINE_KEYS, &LINE_OPTIONAL_KEYS).ok_or_else(bad)?;
        let obligation_id = text_of(l, "obligation_id").filter(|s| sentence(s)).ok_or_else(bad)?;
        let answer_kind = match json::get(l, "answer_kind") {
            Some(Value::Null) => None,
            Some(Value::Str(s)) => Some(s.clone()),
            _ => return Err(bad()),
        };
        let answer_rule = match json::get(l, "answer_rule") {
            Some(Value::Null) => None,
            Some(Value::Str(s)) => Some(s.clone()),
            _ => return Err(bad()),
        };
        if n >= rows.len()
            && (!answer_kind.as_deref().is_some_and(sentence)
                || !answer_rule.as_deref().is_some_and(sentence)
                || !lines[..rows.len()].iter().any(|primary| primary.obligation_id == obligation_id))
        {
            return Err(bad());
        }
        let premise_ids = hex_list(json::get(l, "premise_ids"))?;
        let disproven_premise_ids = hex_list(json::get(l, "disproven_premise_ids"))?;
        let rests_on_nothing = match json::get(l, "disproven_rests_on_nothing") {
            Some(Value::Null) => None,
            Some(Value::Str(s)) => Some(s.as_str()),
            _ => return Err(bad()),
        };
        let line_release = load_slot(json::get(l, "release"))?;
        let theorem = load_theorem(json::get(l, "theorem"))?;
        let unproved = load_unproved(json::get(l, "unproved"))?;
        let limits = load_limits(json::get(l, LINE_OPTIONAL_KEY))?;
        let authority = load_authority(json::get(l, AUTHORITY_KEY))?;
        let fixed = fixed_item(&theorem)?;
        let work = json::get(l, "work").and_then(Value::as_str).filter(|s| sentence(s)).ok_or_else(bad)?.to_string();
        let pack = match load_pack(json::get(l, PACK_KEY))? {
            Some((pack_id, pack_val)) => {
                let prefix = format!("{PACK_OBLIGATION_PREFIX}{pack_id}.");
                if !obligation_id.starts_with(&prefix)
                    || obligation_id.len() == prefix.len()
                    || answer_kind.is_none()
                    || !matches!(theorem, Value::Null)
                    || unproved.is_empty()
                    || authority.is_some()
                {
                    return Err(bad());
                }
                Some(pack_val)
            }
            None => {
                if obligation_id.starts_with(PACK_OBLIGATION_PREFIX) {
                    return Err(bad());
                }
                None
            }
        };
        // a line with an answer kind names a theorem, or lists something unproved, or both; a line whose answer kind
        // is null names no theorem, nothing unproved and no slot
        let rests = match &answer_kind {
            Some(_) => !(matches!(theorem, Value::Null) && unproved.is_empty()),
            None => matches!(theorem, Value::Null) && unproved.is_empty() && line_release.is_none(),
        };
        if !rests {
            return Err(bad());
        }
        // limits stand only on a line with an answer kind: a line whose answer kind is null never reads holds or
        // disproven, so its limits would reach no claim
        if answer_kind.is_none() && limits.is_some() {
            return Err(bad());
        }
        // a line whose answer kind is null holds no premise, no rule and no reason
        if answer_kind.is_none()
            && (!premise_ids.is_empty()
                || answer_rule.is_some()
                || !disproven_premise_ids.is_empty()
                || rests_on_nothing.is_some())
        {
            return Err(bad());
        }
        // any other line: a disproven rests on premises, or the line states the reason it rests on none
        if answer_kind.is_some() {
            match (disproven_premise_ids.is_empty(), rests_on_nothing) {
                (false, None) => {}
                (true, Some(r)) if !r.is_empty() => {}
                _ => return Err(bad()),
            }
        }
        // two lines may name one answer kind and one answer rule: a profile's fold writes one kind for every
        // obligation
        lines.push(Line {
            obligation_id,
            answer_kind,
            answer_rule,
            premise_ids,
            disproven_premise_ids,
            explain_unfooted: match json::get(l, "explain_unfooted") {
                None => false,
                Some(Value::Bool(true)) if json::get(l, "answer_kind").and_then(Value::as_str).is_some() => true,
                _ => return Err(bad()),
            },
            gap_work: load_gap_work(json::get(l, "gap_work"))?,
            release: line_release,
            theorem,
            unproved,
            limits,
            fixed,
            authority,
            pack,
            work,
        });
    }
    if !one_obligation(rows, alternatives) {
        return Err(bad());
    }
    if !alternatives.is_empty() {
        let mut before = std::collections::BTreeMap::<String, Vec<Line>>::new();
        for alternative in lines.split_off(rows.len()) {
            before.entry(alternative.obligation_id.clone()).or_default().push(alternative);
        }
        let mut ordered = Vec::with_capacity(rows.len() + alternatives.len());
        for primary in lines {
            if let Some(mut group) = before.remove(&primary.obligation_id) {
                ordered.append(&mut group);
            }
            ordered.push(primary);
        }
        lines = ordered;
    }
    // every premise an item names stands in the holds or the disproven list of some line
    let named = |p: &String| lines.iter().any(|l| l.premise_ids.contains(p) || l.disproven_premise_ids.contains(p));
    if !under.iter().all(|i| i.premises.iter().all(named)) {
        return Err(bad());
    }
    // the reading tools: absent, none; else a list of ids, each 64 lower-case hex, sorted, none twice
    let reading_tools = match json::get(m, TABLE_OPTIONAL_KEY) {
        None => None,
        Some(v) => {
            let ids = hex_list(Some(v))?;
            if !ids.windows(2).all(|w| w[0] < w[1]) {
                return Err(bad());
            }
            Some(ids)
        }
    };
    // the authority words: absent or empty, none; else sentences, each a key of `word_readings`, none twice
    let authority_words = match json::get(m, AUTHORITY_WORDS_KEY) {
        None => Vec::new(),
        Some(Value::Arr(a)) => {
            let words = a
                .iter()
                .map(|w| w.as_str().filter(|s| sentence(s)).map(str::to_string).ok_or_else(bad))
                .collect::<Result<Vec<String>, String>>()?;
            let listed = |w: &String| word_readings.iter().any(|(k, _)| k == w);
            let once = words.iter().enumerate().all(|(n, w)| !words[..n].contains(w));
            if !words.iter().all(listed) || !once {
                return Err(bad());
            }
            words
        }
        Some(_) => return Err(bad()),
    };
    // the answer words carried: absent, not asked; `true`, asked; any other value is the table's refusal
    let answer_words_carried = match json::get(m, ANSWER_WORDS_CARRIED_KEY) {
        None => false,
        Some(Value::Bool(true)) => true,
        Some(_) => return Err(bad()),
    };
    let answer_items = load_answer_items(json::get(m, ANSWER_ITEMS_KEY), &lines, &word_readings)?;
    let assumed_shapes = load_assumed_shapes(json::get(m, ASSUMED_SHAPES_KEY))?;
    Ok(Table {
        profile_id,
        stack,
        release,
        under,
        lines,
        word_readings,
        no_case,
        stated,
        reading_tools,
        authority_words,
        answer_words_carried,
        answer_items,
        assumed_shapes,
    })
}

/// The table accepts one shape group or a nonempty ordered array of groups. Each group has a distinct fact kind.
/// The table's original single group as it writes it (`ASSUMED_SHAPES_KEY`): absent, none; else an object of exactly `kind`,
/// a sentence, and `classes`, a list, not empty, each class an object of exactly `class`, `kind` (one of
/// `CLASS_KINDS`), `shapes` (a list, not empty, of sentences), `sentence` and `closer`, each text a sentence; no class
/// word, sentence or closer twice, and no shape word twice in the table (so each shape is in one class). Any miss is
/// `table_malformed` with its display sentence.
fn load_assumed_shapes(v: Option<&Value>) -> Result<Option<AssumedShapes>, String> {
    let bad = || refused("table_malformed: The answer table has an invalid format.");
    let Some(v) = v else {
        return Ok(None);
    };
    let groups: &[Value] = match v {
        Value::Arr(groups) if !groups.is_empty() => groups,
        Value::Obj(_) => std::slice::from_ref(v),
        _ => return Err(bad()),
    };
    let mut kinds = Vec::new();
    let mut classes: Vec<ShapeClass> = Vec::new();
    for group in groups {
        let m = members_with(group, &ASSUMED_SHAPES_KEYS, &["additional_kinds"]).ok_or_else(bad)?;
        let kind = text_of(m, "kind").filter(|s| sentence(s)).ok_or_else(bad)?;
        let mut group_kinds = vec![kind];
        if let Some(extra) = json::get(m, "additional_kinds") {
            let Value::Arr(extra) = extra else { return Err(bad()) };
            for value in extra {
                let name = value.as_str().filter(|s| sentence(s)).ok_or_else(bad)?.to_string();
                if group_kinds.contains(&name) { return Err(bad()); }
                group_kinds.push(name);
            }
        }
        if group_kinds.iter().any(|k| kinds.contains(k)) {
            return Err(bad());
        }
        let rows = match json::get(m, "classes") {
            Some(Value::Arr(a)) if !a.is_empty() => a,
            _ => return Err(bad()),
        };
        for c in rows {
            let c = exactly(c, &ASSUMED_CLASS_KEYS).ok_or_else(bad)?;
            let held = |k: &str| text_of(c, k).filter(|s| sentence(s)).ok_or_else(bad);
            let (class, class_kind, said, closer) = (held("class")?, held("kind")?, held("sentence")?, held("closer")?);
            if !CLASS_KINDS.contains(&class_kind.as_str()) {
                return Err(bad());
            }
            let shapes = match json::get(c, "shapes") {
                Some(Value::Arr(a)) if !a.is_empty() => a
                    .iter()
                    .map(|s| s.as_str().filter(|s| sentence(s)).map(str::to_string).ok_or_else(bad))
                    .collect::<Result<Vec<String>, String>>()?,
                _ => return Err(bad()),
            };
            let twice = classes.iter().any(|o| o.class == class || o.sentence == said || o.closer == closer)
                || shapes.iter().enumerate().any(|(n, s)| shapes[..n].contains(s))
                || shapes.iter().any(|s| classes.iter().any(|o| o.shapes.contains(s)));
            if twice {
                return Err(bad());
            }
            classes.push(ShapeClass { fact_kinds: group_kinds.clone(), class, kind: class_kind, shapes, sentence: said, closer });
        }
        kinds.extend(group_kinds);
    }
    Ok(Some(AssumedShapes { kinds, classes }))
}

/// THE TERM CHECK of a table's `assumed_shapes` against the vocabulary list it is served with: the member's `kind` is
/// a kind of the list whose operands hold `shape` and `path` (texts), `line` (an integer) and `on` (a reference), so
/// the facts the word reads are facts the reader may write. A table without the member passes and the list is not
/// read; a table the claims word refuses is that refusal; a member whose kind the list does not hold so, or no list
/// handed, is `assumed_shape_kind_not_held` with its display sentence. Run by the check word before the claims.
pub fn hold_assumed_shapes_to_kinds(table: &[u8], kinds: Option<&KindList>) -> Result<(), String> {
    use crate::eval::kinds::OperandType;
    let t = load_table(table)?;
    let Some(s) = &t.assumed_shapes else {
        return Ok(());
    };
    for kind in &s.kinds {
        let miss = || {
            refused(&format!(
                "assumed_shape_kind_not_held: Supply a vocabulary that defines {} with text fields for the pattern and path, an integer line number and a reference to the affected fact.",
                kind
            ))
        };
        let decl = kinds
            .ok_or_else(miss)?
            .files
            .iter()
            .flat_map(|f| f.kinds.iter())
            .find(|k| k.id == *kind)
            .ok_or_else(miss)?;
        let typed = |name: &str, ty: OperandType| decl.operands.iter().any(|o| o.name == name && o.ty == ty);
        if !(typed(SHAPE_OPERAND, OperandType::String)
            && typed(PATH_OPERAND, OperandType::String)
            && typed(LINE_OPERAND, OperandType::Integer)
            && typed(ON_OPERAND, OperandType::Reference))
        {
            return Err(miss());
        }
    }
    Ok(())
}

/// The facts of the answer of the member's kind, each held (THE ASSUMED CODE, above): known; `shape` and `path`
/// texts; `line` a non-negative integer; `on` the id of a fact of the document; else `assumed_shape_malformed` with
/// the fact's id. Each shape one a class lists, else `assumed_shape_not_listed` with the shape. In the document's
/// order.
fn shape_facts<'a>(facts: &AnswerFacts<'a>, s: &AssumedShapes) -> Result<Vec<ShapeFact<'a>>, String> {
    let mut out: Vec<ShapeFact<'a>> = Vec::new();
    for f in facts.all {
        let Some(kind) = f.get("kind").and_then(Value::as_str) else { continue };
        if !s.kinds.iter().any(|k| k == kind) {
            continue;
        }
        let id = f.get("id").and_then(Value::as_str).unwrap_or_default();
        let malformed = || {
            refused(&format!(
                "assumed_shape_malformed: Code-pattern record {id} is invalid. It must have known status, a pattern name, a file path, a nonnegative line number and a reference to an existing fact."
            ))
        };
        if f.get("status").and_then(Value::as_str) != Some("known") {
            return Err(malformed());
        }
        let v = f.get("values").ok_or_else(malformed)?;
        let t = |k: &str| v.get(k).and_then(Value::as_str).ok_or_else(malformed);
        let (shape, path, on) = (t(SHAPE_OPERAND)?, t(PATH_OPERAND)?, t(ON_OPERAND)?);
        let line = match v.get(LINE_OPERAND) {
            Some(Value::Int(n)) => n.as_str(),
            _ => return Err(malformed()),
        };
        let line_n = line.parse::<u64>().ok().filter(|n| n.to_string() == line).ok_or_else(malformed)?;
        let target = facts.fact(on).ok_or_else(malformed)?;
        // A typed source link must describe the very fact it qualifies.
        if let Some(on_kind) = v.get("on_kind")
            && (on_kind.as_str().is_none() || on_kind.as_str() != target.get("kind").and_then(Value::as_str))
        {
            return Err(malformed());
        }
        if !s.classes.iter().any(|c| c.fact_kinds.iter().any(|k| k == kind) && c.shapes.iter().any(|x| x == shape)) {
            return Err(refused(&format!(
                "assumed_shape_not_listed: The answer table has no assumption class for the code pattern {shape}."
            )));
        }
        out.push(ShapeFact { shape, path, line, line_n, on });
    }
    Ok(out)
}

/// The id of the one known fact a release slot or `under` item reads from the document (matching `release_text`: one
/// fact of the kind, matching `where` if named, status `known`, and a readable value at the operand); none where
/// `release_text` holds none.
fn release_fact_id<'a>(facts: &AnswerFacts<'a>, release: &Release) -> Option<&'a str> {
    let of_kind = facts.of_kind(&release.kind);
    let picked: Vec<&'a Value> = match &release.at {
        None => of_kind.to_vec(),
        Some(w) => {
            of_kind.iter().copied().filter(|f| value_text(f, &w.operand).as_deref() == Some(w.text.as_str())).collect()
        }
    };
    match picked.as_slice() {
        [one]
            if one.get("status").and_then(Value::as_str) == Some("known")
                && value_text(one, &release.operand).is_some() =>
        {
            one.get("id").and_then(Value::as_str)
        }
        _ => None,
    }
}

/// The ids of the release and interpreter-file facts that control a line's footing for `rested_on`: the line's active
/// release slot (`line.release` or else `t.release`), each applicable item of `under` (an item with a fixed text, or
/// one naming a premise in `rested_on`), and any known interpreter-file facts read where an applicable `under` item
/// assumed the interpreter release.
fn footing_facts<'a>(
    facts: &AnswerFacts<'a>,
    t: &Table,
    line: &Line,
    under: &[(&Item, Option<String>)],
    interps: &[Option<Interp>],
    rested_on: &[String],
) -> Vec<&'a str> {
    let mut out: Vec<&'a str> = Vec::new();
    if let Some(r) = line.release.as_ref().or(t.release.as_ref())
        && let Some(id) = release_fact_id(facts, r)
    {
        out.push(id);
    }
    for ((item, _), interp) in under.iter().zip(interps) {
        let applies = item.text.is_some() || item.premises.iter().any(|p| rested_on.contains(p));
        if !applies {
            continue;
        }
        if let Some(id) = release_fact_id(facts, &item.release) {
            out.push(id);
        }
        if matches!(interp, Some(Interp::Named { .. })) {
            for f in facts.of_kind(FILE_KIND) {
                if construct_of(f).is_none()
                    && f.get("status").and_then(Value::as_str) == Some("known")
                    && value_text(f, "file").is_some()
                    && value_text(f, "set").is_some()
                    && let Some(id) = f.get("id").and_then(Value::as_str)
                {
                    out.push(id);
                }
            }
        }
    }
    out
}

/// The items of a claim (THE ASSUMED CODE, above): the walk from its answer `start` (none: as a walk that ends
/// `no_deciders_written`) names what bears: each fact whose `on` is a deciding fact reached, an answer expanded, or a
/// controlling footing fact in `extra_bearing`; or, where the walk ends without facts, every fact. One item for each
/// class with a bearing fact, the subject classes first and then the surroundings, each in the table's order; none
/// where no fact bears.
fn shape_items<'a>(
    s: &AssumedShapes,
    shapes: &[ShapeFact],
    ix: Option<&Deciders<'a>>,
    start: Option<&'a str>,
    extra_bearing: &[&str],
) -> Option<Value> {
    let mut expanded: std::collections::HashSet<&'a str> = std::collections::HashSet::new();
    let walked = match (ix, start) {
        (Some(ix), Some(start)) => walk_seen(ix, start, &mut expanded),
        _ => Walked::Absent(NO_DECIDERS_WRITTEN),
    };
    let (bearing, bears): (&str, Vec<&ShapeFact>) = match &walked {
        Walked::Facts(fs) => {
            let ids = fs.iter().copied().filter_map(|f| f.get("id").and_then(Value::as_str));
            let mut reached: std::collections::HashSet<&str> = ids.chain(expanded.iter().copied()).collect();
            reached.extend(extra_bearing.iter().copied());
            (BEARING_DECIDER, shapes.iter().filter(|x| reached.contains(x.on)).collect())
        }
        Walked::Absent(why) => (*why, shapes.iter().collect()),
    };
    let ordered = s
        .classes
        .iter()
        .filter(|c| c.kind == CLASS_SUBJECT)
        .chain(s.classes.iter().filter(|c| c.kind != CLASS_SUBJECT));
    let mut items: Vec<Value> = Vec::new();
    for c in ordered {
        let mut places: Vec<(&str, u64, &str)> = bears
            .iter()
            .filter(|x| c.shapes.iter().any(|y| y == x.shape))
            .map(|x| (x.path, x.line_n, x.line))
            .collect();
        places.sort();
        places.dedup();
        if places.is_empty() {
            continue;
        }
        items.push(obj(vec![
            ("class", text(&c.class)),
            ("kind", text(&c.kind)),
            ("sentence", text(&c.sentence)),
            (
                "places",
                Value::Arr(
                    places
                        .iter()
                        .map(|(p, _, l)| obj(vec![("path", text(p)), ("line", Value::Int(l.to_string()))]))
                        .collect(),
                ),
            ),
            ("closer", text(&c.closer)),
            ("grade", text("assumed")),
            ("bearing", text(bearing)),
        ]));
    }
    if items.is_empty() { None } else { Some(Value::Arr(items)) }
}

/// A rank as a table or a rule writes it: a non-negative integer in decimal, no sign and no leading zero.
fn rank_of(v: Option<&Value>) -> Option<u64> {
    match v {
        Some(Value::Int(s)) => s.parse::<u64>().ok().filter(|n| n.to_string() == *s),
        _ => None,
    }
}

/// The table's `answer_items` as it writes it (`ANSWER_ITEMS_KEY`): absent, none; else its rows, each with the item it
/// names. Any miss is the table's one refusal.
fn load_answer_items(
    v: Option<&Value>,
    lines: &[Line],
    word_readings: &[(String, WordReading)],
) -> Result<Vec<AnswerItemRow>, String> {
    let bad = || refused("table_malformed");
    let Some(v) = v else {
        return Ok(Vec::new());
    };
    let m = exactly(v, &ANSWER_ITEMS_KEYS).ok_or_else(bad)?;
    let items = match json::get(m, "items") {
        Some(Value::Obj(i)) if !i.is_empty() => i,
        _ => return Err(bad()),
    };
    for (n, (name, item)) in items.iter().enumerate() {
        let i = exactly(item, &ANSWER_ITEM_KEYS).ok_or_else(bad)?;
        let held = |k: &str| json::get(i, k).and_then(Value::as_str).is_some_and(sentence);
        // each name a sentence, each text a sentence, and no item twice: one text stands once in the table
        if !sentence(name) || !held("what") || !held("work") {
            return Err(bad());
        }
        if items[..n].iter().any(|(_, other)| json::canonical(other) == json::canonical(item)) {
            return Err(bad());
        }
    }
    let rows = match json::get(m, "rows") {
        Some(Value::Arr(a)) if !a.is_empty() => a,
        _ => return Err(bad()),
    };
    let mut held: Vec<AnswerItemRow> = Vec::new();
    for r in rows {
        let r = exactly(r, &ANSWER_ITEM_ROW_KEYS).ok_or_else(bad)?;
        let rule_id = text_of(r, "rule_id").filter(|s| sentence(s)).ok_or_else(bad)?;
        let rank = rank_of(json::get(r, "rank")).ok_or_else(bad)?;
        let word = text_of(r, "word").filter(|s| sentence(s)).ok_or_else(bad)?;
        let name = text_of(r, "item").ok_or_else(bad)?;
        // the rule is the answer rule of a line of this table; the word one this table reads; the item one it holds
        if !lines.iter().any(|l| l.answer_rule.as_deref() == Some(rule_id.as_str())) {
            return Err(bad());
        }
        if !word_readings.iter().any(|(w, _)| *w == word) {
            return Err(bad());
        }
        let item = json::get(items, &name).ok_or_else(bad)?.clone();
        // one row a key, and one row a rule's word: the claim tells its row by the word its answer carries
        if held.iter().any(|h| h.rule_id == rule_id && (h.rank == rank || h.word == word)) {
            return Err(bad());
        }
        held.push(AnswerItemRow { rule_id, rank, word, item });
    }
    // every item named by a row
    if !items.iter().all(|(_, item)| held.iter().any(|h| json::canonical(&h.item) == json::canonical(item))) {
        return Err(bad());
    }
    Ok(held)
}

/// THE TERM CHECK of a table's `answer_items` against the rules it is served with (`rules`, a RULES.json: a list of
/// rule objects): for each row of the member, the rule `rule_id` stands once, its `parameters.table.rows` hold exactly
/// one row at `rank`, that row writes `word` (its `reason_ref`), and no other row of that rule writes it; so the key
/// names exactly one row, and a claim whose answer that rule wrote at that word was decided by that row. A move of the
/// rule's ranks must move the key with it, or the table is refused here. A table without the member passes whatever
/// the rules hold, and its rules are not read. Each miss is one refusal, `answer_item_row_not_held: RULE RANK`; a table
/// the claims word refuses is that refusal; rules that are not a list of objects are `answer_item_rules_malformed`.
pub fn hold_answer_items_to_rules(table: &[u8], rules: &[u8]) -> Result<(), String> {
    let t = load_table(table)?;
    if t.answer_items.is_empty() {
        return Ok(());
    }
    let rules = match json::parse(rules) {
        Ok(Value::Arr(a)) => a,
        _ => return Err(refused("answer_item_rules_malformed")),
    };
    for r in &t.answer_items {
        let miss = || refused(&format!("answer_item_row_not_held: {} {}", r.rule_id, r.rank));
        let of_rule: Vec<&Value> =
            rules.iter().filter(|x| x.get("rule_id").and_then(Value::as_str) == Some(r.rule_id.as_str())).collect();
        let [rule] = of_rule.as_slice() else {
            return Err(miss());
        };
        let rows = match rule.get("parameters").and_then(|p| p.get("table")).and_then(|t| t.get("rows")) {
            Some(Value::Arr(a)) => a,
            _ => return Err(miss()),
        };
        let at: Vec<&Value> = rows.iter().filter(|x| rank_of(x.get("rank")) == Some(r.rank)).collect();
        let writes = |x: &Value| x.get("reason_ref").and_then(Value::as_str) == Some(r.word.as_str());
        match at.as_slice() {
            [row] if writes(row) && rows.iter().filter(|x| writes(x)).count() == 1 => {}
            _ => return Err(miss()),
        }
    }
    Ok(())
}

/// One line: a text whose every byte is from 0x20 to 0x7E and of which at least one is not a space.
fn one_line(s: &str) -> bool {
    s.bytes().all(|b| (0x20..=0x7e).contains(&b)) && s.bytes().any(|b| b != b' ')
}

/// A sentence of a table: one line of at most `SENTENCE_MAX_BYTES` bytes.
fn sentence(s: &str) -> bool {
    one_line(s) && s.len() <= SENTENCE_MAX_BYTES
}

/// A text the word copies from a fact, held where the word writes it: the text itself where it holds at most
/// `COPIED_TEXT_MAX_BYTES` bytes, else the word's refusal naming the place (`at`), with nothing cut short.
fn copied<'t>(t: &'t str, at: &str) -> Result<&'t str, String> {
    if t.len() <= COPIED_TEXT_MAX_BYTES { Ok(t) } else { Err(refused(&format!("{TEXT_OVER_BOUND}: {at}"))) }
}

/// A tree path: a text, not empty, that does not begin with a slash, whose parts between slashes are none of them
/// empty, `.` or `..`, and hold no zero byte.
fn tree_path(s: &str) -> bool {
    !s.is_empty() && !s.starts_with('/') && s.split('/').all(|p| !matches!(p, "" | "." | "..") && !p.contains('\0'))
}

/// A line's `theorem` as the table writes it: null, or an object of exactly `file`, a tree path and a sentence, `name`,
/// a sentence, and `statement_sha256`, 64 lower-case hex, copied whole. Any other shape is the table's one refusal.
fn load_theorem(v: Option<&Value>) -> Result<Value, String> {
    let bad = || refused("table_malformed");
    match v {
        Some(Value::Null) => Ok(Value::Null),
        Some(t) => {
            let m = exactly(t, &["file", "name", "statement_sha256"]).ok_or_else(bad)?;
            let file = json::get(m, "file").and_then(Value::as_str).filter(|s| tree_path(s) && sentence(s));
            let name = json::get(m, "name").and_then(Value::as_str).filter(|s| sentence(s));
            let sum = json::get(m, "statement_sha256").and_then(Value::as_str).filter(|s| is_hex64(s));
            match (file, name, sum) {
                (Some(_), Some(_), Some(_)) => Ok(t.clone()),
                _ => Err(bad()),
            }
        }
        None => Err(bad()),
    }
}

/// A line's `unproved` as the table writes it: a list, which may be empty, each item an object of exactly `what` and
/// `work`, each a sentence, copied whole in the list's order. Any other shape is the table's one refusal.
fn load_unproved(v: Option<&Value>) -> Result<Vec<Value>, String> {
    let bad = || refused("table_malformed");
    let Some(Value::Arr(a)) = v else {
        return Err(bad());
    };
    a.iter()
        .map(|i| {
            let m = exactly(i, &["what", "work"]).ok_or_else(bad)?;
            let held = |k: &str| json::get(m, k).and_then(Value::as_str).is_some_and(sentence);
            if held("what") && held("work") { Ok(i.clone()) } else { Err(bad()) }
        })
        .collect()
}

/// The entries of an object whose keys are every one of `required` and, besides, any of `optional`, each once; none
/// otherwise.
fn members_with<'a>(v: &'a Value, required: &[&str], optional: &[&str]) -> Option<&'a [(String, Value)]> {
    match v {
        Value::Obj(m)
            if required.iter().all(|k| m.iter().any(|(x, _)| x == k))
                && m.iter().all(|(x, _)| required.contains(&x.as_str()) || optional.contains(&x.as_str()))
                && m.iter().enumerate().all(|(n, (x, _))| m[..n].iter().all(|(y, _)| y != x)) =>
        {
            Some(m)
        }
        _ => None,
    }
}

/// A line's `authority` as the table writes it: absent or null, none; else an object of exactly `source`, one of
/// `AUTHORITY_SOURCES`, copied whole. Any other shape is the table's one refusal.
fn load_authority(v: Option<&Value>) -> Result<Option<Value>, String> {
    match v {
        None | Some(Value::Null) => Ok(None),
        Some(o) => match exactly(o, &["source"]).and_then(|m| json::get(m, "source")).and_then(Value::as_str) {
            Some(s) if AUTHORITY_SOURCES.contains(&s) => Ok(Some(o.clone())),
            _ => Err(refused("table_malformed")),
        },
    }
}

/// A private pack identifier: 1 to 64 ASCII bytes, starting with lowercase letter or digit, then lowercase letters,
/// digits, hyphens, or underscores.
fn is_pack_id(s: &str) -> bool {
    let bytes = s.as_bytes();
    !bytes.is_empty()
        && bytes.len() <= 64
        && (bytes[0].is_ascii_lowercase() || bytes[0].is_ascii_digit())
        && bytes[1..]
            .iter()
            .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || *b == b'-' || *b == b'_')
}

/// A line's `pack` provenance as the table writes it: absent, none; else an object of exactly `origin`
/// (`"private_pack"`), `pack_id` (`is_pack_id`), and `pack_sha256` (64 lower-case hex). Null, arrays, extra keys,
/// uppercase digests, or any other shape are the table's one refusal.
fn load_pack(v: Option<&Value>) -> Result<Option<(String, Value)>, String> {
    let bad = || refused("table_malformed");
    let Some(o) = v else {
        return Ok(None);
    };
    let m = exactly(o, &PACK_KEYS).ok_or_else(bad)?;
    let origin = text_of(m, "origin").ok_or_else(bad)?;
    if origin != PACK_ORIGIN_PRIVATE {
        return Err(bad());
    }
    let pack_id = text_of(m, "pack_id").filter(|s| is_pack_id(s)).ok_or_else(bad)?;
    let pack_sha256 = text_of(m, "pack_sha256").filter(|s| is_hex64(s)).ok_or_else(bad)?;
    let canonical = obj(vec![
        ("origin", text(&origin)),
        ("pack_id", text(&pack_id)),
        ("pack_sha256", text(&pack_sha256)),
    ]);
    Ok(Some((pack_id, canonical)))
}

/// A line's `limits` as the table writes it: absent, none; else a list that is NOT EMPTY, each item an object of
/// exactly `what` and `work`, each a sentence, copied whole in the list's order, as an item of `unproved`. Null, an
/// empty list and any other shape are the table's one refusal.
fn load_limits(v: Option<&Value>) -> Result<Option<Vec<Value>>, String> {
    match v {
        None => Ok(None),
        Some(Value::Arr(a)) if !a.is_empty() => load_unproved(v).map(Some),
        Some(_) => Err(refused("table_malformed")),
    }
}

/// The fixed item of a line that names a theorem: `FIXED_WHAT` with its theorem's name and file in the places of
/// `{name}` and `{file}`, and `FIXED_WORK`; none for a line that names none. A filled text that is not a sentence
/// (over `SENTENCE_MAX_BYTES`) is the table's one refusal, never cut.
fn fixed_item(theorem: &Value) -> Result<Option<Value>, String> {
    let Value::Obj(m) = theorem else {
        return Ok(None);
    };
    let at = |k: &str| json::get(m, k).and_then(Value::as_str).unwrap_or_default();
    let (head, rest) = FIXED_WHAT.split_once("{name}").unwrap_or((FIXED_WHAT, ""));
    let (mid, tail) = rest.split_once("{file}").unwrap_or((rest, ""));
    let what = format!("{head}{}{mid}{}{tail}", at("name"), at("file"));
    if !sentence(&what) {
        return Err(refused("table_malformed"));
    }
    Ok(Some(obj(vec![("what", text(&what)), ("work", text(FIXED_WORK))])))
}

/// One model-word record as its file holds it, its form held: the requirement it names, its facts sum, its word
/// (none for null) and, for the second form, its profile (none for the first).
struct Record {
    requirement: String,
    facts_sha256: String,
    word: Option<String>,
    profile: Option<String>,
}

/// The records handed in, in the flags' order: every one's form first (`record_malformed`, the tail its place from
/// 1), its word one of `RECORD_WORDS` or a word the table reads as holds or as disproven; then, record by record,
/// a second form's profile against the table's `profile_id` (`record_other_profile`, the tail its place), its
/// requirement against the table's lines (`record_without_line`) and against the records before it
/// (`record_twice`), each of those two tails the requirement.
fn load_records(records: &[Vec<u8>], t: &Table) -> Result<Vec<Record>, String> {
    let decided = |w: &str| {
        t.word_readings
            .iter()
            .any(|(k, r)| k == w && matches!(r, WordReading::Holds | WordReading::Disproven))
    };
    let mut held: Vec<Record> = Vec::new();
    for (n, bytes) in records.iter().enumerate() {
        let bad = || refused(&format!("record_malformed: {}", n + 1));
        if bytes.len() > RECORD_MAX_BYTES {
            return Err(bad());
        }
        let doc = json::parse_unique(bytes).map_err(|_| bad())?;
        let second = match doc.get("schema").and_then(Value::as_str) {
            Some(RECORD_SCHEMA) => false,
            Some(RECORD_SCHEMA_V2) => true,
            _ => return Err(bad()),
        };
        let m = if second { exactly(&doc, &RECORD_KEYS_V2) } else { exactly(&doc, &RECORD_KEYS) }.ok_or_else(bad)?;
        let requirement = text_of(m, "requirement").filter(|s| sentence(s)).ok_or_else(bad)?;
        let facts_sha256 = text_of(m, "facts_sha256").filter(|s| is_hex64(s)).ok_or_else(bad)?;
        let word = match json::get(m, "word") {
            Some(Value::Null) => None,
            Some(Value::Str(w)) if RECORD_WORDS.contains(&w.as_str()) || decided(w) => Some(w.clone()),
            _ => return Err(bad()),
        };
        let profile = if second { Some(text_of(m, "profile").filter(|s| sentence(s)).ok_or_else(bad)?) } else { None };
        held.push(Record { requirement, facts_sha256, word, profile });
    }
    for (n, r) in held.iter().enumerate() {
        if r.profile.as_ref().is_some_and(|p| *p != t.profile_id) {
            return Err(refused(&format!("record_other_profile: {}", n + 1)));
        }
        if !t.lines.iter().any(|l| l.obligation_id == r.requirement) {
            return Err(refused(&format!("record_without_line: {}", r.requirement)));
        }
        if held[..n].iter().any(|x| x.requirement == r.requirement) {
            return Err(refused(&format!("record_twice: {}", r.requirement)));
        }
    }
    Ok(held)
}

/// The answer document's `stamp.facts_sha256`, where its stamp is an object holding it as a text; none otherwise.
/// Its form is not held: a stamp of another shape is no sum, and no record matches it.
fn stamp_sum(answer: &Value) -> Option<&str> {
    answer.get("stamp")?.get("facts_sha256")?.as_str()
}

/// The grades of the build's copy of kernel/lists/READING-GRADES.json, strongest first; empty where the copy is off
/// its form, so that every grade is then no grade of the list.
pub(crate) fn grade_list() -> Vec<String> {
    let Ok(doc) = json::parse_unique(READING_GRADES_FILE) else {
        return Vec::new();
    };
    let Some(m) = exactly(&doc, &["schema", "grades", "text"]) else {
        return Vec::new();
    };
    if !matches!(json::get(m, "text"), Some(Value::Str(_))) {
        return Vec::new();
    }
    if json::get(m, "schema").and_then(Value::as_str) != Some(READING_GRADES_LIST_SCHEMA) {
        return Vec::new();
    }
    match json::get(m, "grades") {
        Some(Value::Arr(a)) => a.iter().map(|g| g.as_str().map(str::to_string)).collect::<Option<Vec<String>>>().unwrap_or_default(),
        _ => Vec::new(),
    }
}

/// Whether a grade may be asked as the least grade (`--reading-floor`): one of the list's, but `against`.
pub fn reading_floor_ok(floor: &str) -> bool {
    floor != AGAINST && grade_list().iter().any(|g| g == floor)
}

/// One item of the reading grades document, its form held: its obligation, its grade, the claim's `reading` as
/// it is copied (the item's `grade`, `lines`, `printed`, `not_carried` and `grounds`), its two lists of texts and
/// its tools.
struct Grade {
    obligation_id: String,
    grade: String,
    /// the item carries the read-back's mark, `lift` `unchecked`
    unchecked: bool,
    reading: Value,
    not_carried: Vec<Value>,
    grounds: Vec<Value>,
    tools: Vec<String>,
}

/// The reading grades document, its form held: its items in its order, its `lines_unread` as it stands, and the
/// sha256 of the declaration's bytes the grade word was handed.
struct Grades {
    items: Vec<Grade>,
    lines_unread: Value,
    declaration_sha256: String,
}

/// The reading grades document's load (`--reading-grades`): exactly its three keys, its schema word; `grades` a
/// list, each item exactly its seven keys, `obligation_id` a text, `grade` one of the list's grades, `lines` a list of
/// 64 lower-case hex none twice, `printed` a text of any length (held to no figure), `not_carried` and `grounds`
/// lists of texts each of at most `COPIED_TEXT_MAX_BYTES` bytes (over it the document is refused, never cut),
/// `grounds` empty unless the grade is `against`, `tool_premise_ids` a list of 64 lower-case hex none twice, empty
/// where the grade is `parsed` and not empty where it is `held`, `agreed` or `read` (an `against` item may name
/// none); `lines_unread` a list of 64 lower-case hex. Then each item's obligation is one the
/// table has a line for, and no obligation has two items. Every miss so far is `reading_grades_malformed`. Then
/// every tool id of every item, in the items' order and each item's, stands in the table's
/// `reading_tool_premise_ids` (absent, none does), else `reading_tool_unlisted` and the id.
fn load_grades(bytes: &[u8], lines: &[Line], listed: Option<&[String]>) -> Result<Grades, String> {
    let bad = || refused("reading_grades_malformed");
    let list = grade_list();
    let doc = json::parse_unique(bytes).map_err(|_| bad())?;
    let m = exactly(&doc, &READING_GRADES_KEYS).ok_or_else(bad)?;
    if json::get(m, "schema").and_then(Value::as_str) != Some(READING_GRADES_SCHEMA) {
        return Err(bad());
    }
    let declaration_sha256 = text_of(m, "declaration_sha256").filter(|s| is_hex64(s)).ok_or_else(bad)?;
    let hexes = |v: Option<&Value>, twice_ok: bool| -> Result<Vec<String>, String> {
        let Some(Value::Arr(a)) = v else {
            return Err(bad());
        };
        let mut ids: Vec<String> = Vec::new();
        for x in a {
            let x = x.as_str().filter(|s| is_hex64(s)).ok_or_else(bad)?;
            if !twice_ok && ids.iter().any(|y| y == x) {
                return Err(bad());
            }
            ids.push(x.to_string());
        }
        Ok(ids)
    };
    let texts = |v: Option<&Value>| -> Result<Vec<Value>, String> {
        let Some(Value::Arr(a)) = v else {
            return Err(bad());
        };
        a.iter()
            .map(|x| match x {
                Value::Str(t) if t.len() <= COPIED_TEXT_MAX_BYTES => Ok(x.clone()),
                _ => Err(bad()),
            })
            .collect()
    };
    let Some(Value::Arr(rows)) = json::get(m, "grades") else {
        return Err(bad());
    };
    let mut items: Vec<Grade> = Vec::new();
    for row in rows {
        // exactly the seven keys, or the seven and the read-back's mark held to its one value
        let unchecked = matches!(row, Value::Obj(m) if json::get(m, GRADE_ITEM_LIFT).is_some());
        let i = if unchecked {
            let Value::Obj(m) = row else { return Err(bad()) };
            if json::get(m, GRADE_ITEM_LIFT).and_then(Value::as_str) != Some(LIFT_UNCHECKED) {
                return Err(bad());
            }
            let mut keys: Vec<&str> = GRADE_ITEM_KEYS.to_vec();
            keys.push(GRADE_ITEM_LIFT);
            exactly(row, &keys).ok_or_else(bad)?
        } else {
            exactly(row, &GRADE_ITEM_KEYS).ok_or_else(bad)?
        };
        let obligation_id = text_of(i, "obligation_id").ok_or_else(bad)?;
        let grade = text_of(i, "grade").filter(|g| list.contains(g)).ok_or_else(bad)?;
        // the mark only beside agreed or read
        if unchecked && grade != AGREED && grade != READ {
            return Err(bad());
        }
        let read_lines = hexes(json::get(i, "lines"), false)?;
        let printed = text_of(i, "printed").ok_or_else(bad)?;
        let not_carried = texts(json::get(i, "not_carried"))?;
        let grounds = texts(json::get(i, "grounds"))?;
        let tools = hexes(json::get(i, "tool_premise_ids"), false)?;
        if (grade == PARSED && !tools.is_empty())
            || (grade != PARSED && grade != AGAINST && tools.is_empty())
            || (grade != AGAINST && !grounds.is_empty())
        {
            return Err(bad());
        }
        let reading = obj(vec![
            ("grade", text(&grade)),
            ("lines", Value::Arr(read_lines.iter().map(|l| text(l)).collect())),
            ("printed", text(&printed)),
            ("not_carried", Value::Arr(not_carried.clone())),
            ("grounds", Value::Arr(grounds.clone())),
        ]);
        items.push(Grade { obligation_id, grade, unchecked, reading, not_carried, grounds, tools });
    }
    let lines_unread = Value::Arr(hexes(json::get(m, "lines_unread"), true)?.iter().map(|l| text(l)).collect());
    for (n, g) in items.iter().enumerate() {
        if !lines.iter().any(|l| l.obligation_id == g.obligation_id)
            || items[..n].iter().any(|x| x.obligation_id == g.obligation_id)
        {
            return Err(bad());
        }
    }
    for g in &items {
        for id in &g.tools {
            if !listed.is_some_and(|l| l.contains(id)) {
                return Err(refused(&format!("reading_tool_unlisted: {id}")));
            }
        }
    }
    Ok(Grades { items, lines_unread, declaration_sha256 })
}

/// The ids a line's claim rests on for one reading: the line's list, then, where the claim's reading's grade is not
/// `parsed`, each of its tools that is not already there, in the item's order.
fn with_tools(ids: &[String], item: Option<&Grade>) -> Vec<String> {
    let mut all = ids.to_vec();
    for t in item.filter(|g| g.grade != PARSED).map(|g| g.tools.as_slice()).unwrap_or_default() {
        if !all.contains(t) {
            all.push(t.clone());
        }
    }
    all
}

/// THE READING's TURN, on a claim the footing rule left holds or disproven and on no other: where the claim's
/// reading's grade is `against`, or below the floor asked in the list's order, the claim is not established, reason
/// `reading_below_asked`, its premises kept, its work the document's texts (the grounds where the grade is
/// `against`; the fixed text where `agreed` was asked; else the item's `not_carried`), never an empty list (where
/// the arm's texts are none, its one fixed text: `WORK_AGAINST_UNGROUNDED`, `WORK_FLOOR_PARSED` where `parsed` was
/// asked, else `WORK_FLOOR_HELD`), and the answer fact's word
/// (`values.word`) and reason (null where absent; a text or null, else `answer_not_held`) as `answer_word` and
/// `answer_reason`. Any other claim is returned as it came.
fn reading_turn<'a>(
    word: &'a str,
    said: Said<'a>,
    item: Option<&Grade>,
    floor: &str,
    fact: Option<&Value>,
    obligation: &str,
) -> Result<(&'a str, Said<'a>), String> {
    let Some(g) = item.filter(|_| word == HOLDS || word == DISPROVEN) else {
        return Ok((word, said));
    };
    let list = grade_list();
    let rank = |x: &str| list.iter().position(|y| y == x);
    if g.grade != AGAINST && rank(&g.grade) <= rank(floor) {
        return Ok((word, said));
    }
    let or_fixed = |texts: &[Value], fixed: &str| if texts.is_empty() { vec![text(fixed)] } else { texts.to_vec() };
    // below the floor and every line that keeps it there carries the read-back's mark (the grade word writes the
    // member on an item only so): the reason of its own, its work R10's one text with the printed sentence
    // and only under a floor that read_back meets (read_back, agreed, read): under held or parsed the completed check
    // would not bring the claim to the floor, so it reads reading_below_asked
    let unchecked = g.unchecked && g.grade != AGAINST && rank(floor) >= rank(READ_BACK);
    let printed = g.reading.get("printed").and_then(Value::as_str).unwrap_or_default();
    let work = if unchecked {
        vec![text(&WORK_READ_BACK_UNCHECKED.replace("{sentence}", printed))]
    } else if g.grade == AGAINST {
        or_fixed(&g.grounds, WORK_AGAINST_UNGROUNDED)
    } else if floor == AGREED {
        vec![text(WORK_SECOND_READING)]
    } else if floor == PARSED {
        or_fixed(&g.not_carried, WORK_FLOOR_PARSED)
    } else {
        or_fixed(&g.not_carried, WORK_FLOOR_HELD)
    };
    let not_held = || refused(&format!("answer_not_held: {obligation}"));
    let answer_word = fact.and_then(|f| f.get("values")).and_then(|v| v.get("word")).cloned().unwrap_or(Value::Null);
    let answer_reason = match fact.and_then(|f| f.get("reason")) {
        None => Value::Null,
        Some(r @ (Value::Null | Value::Str(_))) => r.clone(),
        Some(_) => return Err(not_held()),
    };
    let turned = Said {
        rested_on: said.rested_on,
        work: Value::Arr(work),
        answer_word,
        answer_reason,
        ..Said::reason(Some(if unchecked { READ_BACK_UNCHECKED } else { READING_BELOW_ASKED }))
    };
    Ok((NOT_ESTABLISHED, turned))
}

/// Primary lines for one obligation and release variants of one alternative source agree except for premise lists
/// and release. An independent alternative uses a distinct kind, and its (kind, rule) belongs to that obligation.
fn one_obligation(primary: &[Value], alternatives: &[Value]) -> bool {
    const MAY_DIFFER: [&str; 3] = ["premise_ids", "disproven_premise_ids", "release"];
    let members = |r: &Value| match r {
        Value::Obj(m) => m.clone(),
        _ => Vec::new(),
    };
    let same = |a: &[(String, Value)], b: &[(String, Value)]| {
        a.iter().chain(b).filter(|(k, _)| !MAY_DIFFER.contains(&k.as_str())).all(|(k, _)| {
            match (json::get(a, k), json::get(b, k)) {
                (Some(x), Some(y)) => json::canonical(x) == json::canonical(y),
                _ => false,
            }
        })
    };
    let rows: Vec<_> = primary.iter().chain(alternatives).map(members).collect();
    rows.iter().enumerate().all(|(n, a)| rows[..n].iter().all(|b| {
        let equal = |key| json::get(a, key).and_then(Value::as_str) == json::get(b, key).and_then(Value::as_str);
        if n < primary.len() {
            return !equal("obligation_id") || same(a, b);
        }
        if !equal("obligation_id") {
            // An alternative's (kind, rule) cannot be a source of another obligation.
            return !equal("answer_kind") || !equal("answer_rule");
        }
        // read_answer selects by obligation and kind. Every independent source must have its own kind.
        // Release variants of the same source retain the original line-agreement check.
        !equal("answer_kind") || same(a, b)
    }))
}

/// The answer document's facts, its form held: an object of its closed keys whose `facts` is a list of objects, each
/// with a text `id` and a text `kind`, no id twice; with them its `readings` as they stand, whose form is held only
/// where a line reads them (`readings_of`). Every fact's form is held first; then a document in which two facts share
/// an id is refused `answer_malformed: fact id twice: ` with that id, the first in the document's order met a second
/// time, before any claim is made, so that every fact found by its id is the one fact of that id. The fourteenth
/// operator's rows write no id twice (kernel/src/eval/run.rs); a row of another operator may, and is refused here.
fn load_answer(doc: &Value) -> Result<(AnswerFacts<'_>, &Value, Option<&str>), String> {
    let bad = || refused("answer_malformed");
    let m = exactly(doc, &ANSWER_KEYS).or_else(|| exactly(doc, &ANSWER_KEYS_SUMMED)).ok_or_else(bad)?;
    let declaration_sha256 = match json::get(m, "declaration_sha256") {
        None => None,
        Some(Value::Str(s)) if is_hex64(s) => Some(s.as_str()),
        Some(_) => return Err(bad()),
    };
    let facts = match json::get(m, "facts") {
        Some(Value::Arr(a)) => a.as_slice(),
        _ => return Err(bad()),
    };
    let mut by_id = HashMap::with_capacity(facts.len());
    let mut by_kind: HashMap<&str, Vec<&Value>> = HashMap::new();
    let mut duplicate = None;
    for fact in facts {
        let id = fact.get("id").and_then(Value::as_str).ok_or_else(bad)?;
        let kind = fact.get("kind").and_then(Value::as_str).ok_or_else(bad)?;
        if by_id.insert(id, fact).is_some() && duplicate.is_none() {
            duplicate = Some(id);
        }
        by_kind.entry(kind).or_default().push(fact);
    }
    // A malformed fact anywhere takes precedence over the first duplicate.
    if let Some(id) = duplicate {
        return Err(refused(&format!("answer_malformed: fact id twice: {id}")));
    }
    let readings = json::get(m, "readings").unwrap_or(&Value::Null);
    Ok((AnswerFacts { all: facts, by_id, by_kind }, readings, declaration_sha256))
}

#[cfg(test)]
mod answer_index_tests {
    use super::*;

    #[test]
    fn malformed_shape_takes_precedence_over_the_first_duplicate() {
        let duplicate = r#"{"id":"b","kind":"k"},{"id":"a","kind":"k"},{"id":"b","kind":"k"},{"id":"a","kind":"k"}"#;
        let answer = |facts| {
            json::parse_unique(
                format!(r#"{{"facts":[{facts}],"readings":[],"certificates":[],"stamp":null}}"#).as_bytes(),
            ).unwrap()
        };
        let error = |doc: Value| load_answer(&doc).err().expect("answer should be refused");
        assert_eq!(error(answer(duplicate)), refused("answer_malformed: fact id twice: b"));
        assert_eq!(error(answer(&format!("{duplicate},null"))), refused("answer_malformed"));
    }
}

/// One reading of the answer document, held as far as a line reads it: its rule, its status, its gaps and what
/// withheld it (`withheld`, empty where the reading has no such member).
struct Reading<'a> {
    rule_id: &'a str,
    status: &'a str,
    gaps: Vec<&'a str>,
    withheld: Vec<Withheld<'a>>,
}

/// One entry of a reading's `withheld`, its form held: exactly its five members, `kind`, `by` and `operand` texts,
/// `stands` and `fact` each a text or null.
struct Withheld<'a> {
    kind: &'a str,
    by: &'a str,
    operand: &'a str,
    stands: Option<&'a str>,
    fact: Option<&'a str>,
}

const WITHHELD_KEYS: [&str; 5] = ["kind", "by", "operand", "stands", "fact"];

/// The document's readings whose `rule_id` is `rule`, the form of every reading held first: `readings` a list, each
/// member an object whose `rule_id` and `status` are texts and whose `gaps` is a list of texts.
fn readings_of<'a>(readings: &'a Value, rule: &str) -> Result<Vec<Reading<'a>>, String> {
    let bad = || refused("answer_malformed");
    let Value::Arr(all) = readings else {
        return Err(bad());
    };
    let mut held: Vec<Reading<'a>> = Vec::new();
    for r in all {
        if !matches!(r, Value::Obj(_)) {
            return Err(bad());
        }
        let rule_id = r.get("rule_id").and_then(Value::as_str).ok_or_else(bad)?;
        let status = r.get("status").and_then(Value::as_str).ok_or_else(bad)?;
        let gaps = match r.get("gaps") {
            Some(Value::Arr(a)) => a.iter().map(|g| g.as_str().ok_or_else(bad)).collect::<Result<Vec<&str>, String>>()?,
            _ => return Err(bad()),
        };
        let withheld = match r.get("withheld") {
            None => Vec::new(),
            Some(Value::Arr(a)) => {
                let mut out: Vec<Withheld<'a>> = Vec::new();
                for e in a {
                    let m = exactly(e, &WITHHELD_KEYS).ok_or_else(bad)?;
                    let t = |k: &str| json::get(m, k).and_then(Value::as_str).ok_or_else(bad);
                    let tn = |k: &str| match json::get(m, k) {
                        Some(Value::Null) => Ok(None),
                        Some(Value::Str(s)) => Ok(Some(s.as_str())),
                        _ => Err(bad()),
                    };
                    out.push(Withheld {
                        kind: t("kind")?,
                        by: t("by")?,
                        operand: t("operand")?,
                        stands: tn("stands")?,
                        fact: tn("fact")?,
                    });
                }
                out
            }
            Some(_) => return Err(bad()),
        };
        held.push(Reading { rule_id, status, gaps, withheld });
    }
    Ok(held.into_iter().filter(|r| r.rule_id == rule).collect())
}

/// References into the checked answer, with kind buckets in document order.
struct AnswerFacts<'a> {
    all: &'a [Value],
    by_id: HashMap<&'a str, &'a Value>,
    by_kind: HashMap<&'a str, Vec<&'a Value>>,
}

impl<'a> AnswerFacts<'a> {
    fn fact(&self, id: &str) -> Option<&'a Value> {
        self.by_id.get(id).copied()
    }

    fn of_kind(&self, kind: &str) -> &[&'a Value] {
        self.by_kind.get(kind).map_or(&[], Vec::as_slice)
    }
}

/// One entry of the print, as read. It keeps no word: `why` is read again from `whole` where it is needed.
struct Entry {
    id: String,
    meets_floor: bool,
    /// The footing's releases; none where the footing is null or its `releases` is null.
    releases: Option<Vec<String>>,
    /// The footing's `under`: each subject's name with its list of texts, in the print's order; none where the
    /// footing is null, has no `under`, or its `under` is null.
    under: Option<Vec<(String, Vec<String>)>>,
    /// The footing's `carried`: each release a read carries a run to, with the run release it is carried from, in the
    /// print's order; empty where the footing is null, has no `carried`, or its `carried` is null.
    carried: Vec<(String, String)>,
    work: Value,
    whole: Value,
}

/// One item of the print's `shared_limits`, as read: its id, and the item whole as the print gives it.
struct Shared {
    id: String,
    whole: Value,
}

/// The ids an entry's limit items point at, in the entry's order: the `shared` of each item of the pointer form. None
/// where the entry carries no `limit_items` or no pointer.
fn pointers_of(entry: &Value) -> Vec<&str> {
    match entry.get("limit_items") {
        Some(Value::Arr(items)) => items
            .iter()
            .filter_map(|i| exactly(i, &POINTER_KEYS))
            .filter_map(|m| json::get(m, "shared").and_then(Value::as_str))
            .collect(),
        _ => Vec::new(),
    }
}

/// The print's `shared_limits`, its form held: a list, not empty, of at most `PRINT_SHARED_MAX` items, each of
/// exactly `id`, `not_established` and `work`, the two texts texts and the id 64 hex and equal to the sha256 of the
/// canonical JSON of the two texts, in strictly rising order of id; any other shape `footings_not_held`. Then each
/// text held to `COPIED_TEXT_MAX_BYTES`, else `copied_text_over_bound` with the tail `shared_limits: ` and the id.
fn shared_items(v: &Value) -> Result<Vec<Shared>, String> {
    let bad = || refused("footings_not_held");
    let items = match v {
        Value::Arr(a) if !a.is_empty() && a.len() <= PRINT_SHARED_MAX => a,
        _ => return Err(bad()),
    };
    let mut out: Vec<Shared> = Vec::new();
    for item in items {
        let m = exactly(item, &SHARED_ITEM_KEYS).ok_or_else(bad)?;
        let id = json::get(m, "id").and_then(Value::as_str).filter(|s| is_hex64(s)).ok_or_else(bad)?;
        let not_established = json::get(m, "not_established").and_then(Value::as_str).ok_or_else(bad)?;
        let work = json::get(m, "work").and_then(Value::as_str).ok_or_else(bad)?;
        // the id is the item's content key: the sha256 of the canonical JSON of its two texts
        let key = sha256::hex(&json::canonical(&obj(vec![
            ("not_established", text(not_established)),
            ("work", text(work)),
        ])));
        if key != id {
            return Err(bad());
        }
        // strictly rising ids: none twice, so no two items equal in both texts
        if out.last().is_some_and(|s| s.id.as_str() >= id) {
            return Err(bad());
        }
        out.push(Shared { id: id.to_string(), whole: item.clone() });
    }
    for s in &out {
        for k in ["not_established", "work"] {
            let t = s.whole.get(k).and_then(Value::as_str).ok_or_else(bad)?;
            copied(t, &format!("shared_limits: {}", s.id))?;
        }
    }
    Ok(out)
}

/// The print, its form held: exactly its three keys (or those and `shared_limits`, below), its schema word, and every
/// entry of exactly its six keys, or of the six and `limit_items` (a list, not empty, each item an object of exactly
/// `not_established` and `work`, each a text of at most `COPIED_TEXT_MAX_BYTES` bytes, else `copied_text_over_bound`
/// with the entry's id in the tail; the member is never null), `why` one of the eleven words, `id` 64 hex and no id
/// twice, `meets_floor` a Boolean, `work` null or a sentence, and `footing` null or an object of one of five forms and
/// no other shape: today's, exactly its five keys, or the five and `under`, or the five and `carried`, or the five and
/// both; or the fifth, of the genesis grade, the same four sets with `grade` in the place of `second_read` (no footing
/// holds both), `grade` the text `genesis`. Where the footing carries `grade`, `why` is one of `GRADED_WORDS` and
/// `meets_floor` is true under `meets-genesis` and `proved` and false under the other four; `meets-genesis` and
/// `genesis-refused` stand on such a footing alone, never on a null one or one of today's form; an entry of the nine
/// words with no `grade` is held as it always was. Each of these tests is made where the footing's form is held, after
/// the entry's own members and before any text of the footing is held to the bound of a copied text; any of them
/// failing is `footings_not_held`. The entry as read keeps no word: where the word is needed again it is read from the
/// entry's own copy (`meets_genesis`). A footing's `releases` is null or a list of at most
/// `PRINT_RELEASES_MAX` texts; whose `under`, where it is there, is null or an object of at most `PRINT_UNDER_MAX`
/// members, each a list of at most `PRINT_UNDER_TEXTS_MAX` texts; and whose `carried`, where it is there, is null or a
/// list, not empty, of at most `PRINT_RELEASES_MAX` objects of exactly `release` and `from`, each a text; each release,
/// each subject of `under`, each text listed under one and each `release` and `from` of `carried` at most
/// `PRINT_RELEASE_MAX_BYTES` bytes; no `release` of `carried` twice, none one of the footing's `releases`, and every
/// `from` one of them (so that beside a null `releases` a `carried` that is a list is refused). A footing whose
/// `releases` is null is a premise with no release, such as one about the tree's own files: what holds it to its file
/// is not this word but the row's pin and the manifest's pin of the same file. An entry's `status` is a sentence or
/// null; its footing's `kind` is a sentence, and `second_read` where the footing is of today's form, its
/// `record_sha256` is 64 hex and its
/// `not_established` is a list of texts, any other type being `footings_not_held`; each of those texts is at most
/// `COPIED_TEXT_MAX_BYTES` bytes, else `copied_text_over_bound` with the entry's id in the tail, every item's type
/// being held before any text's bound. How many texts the list holds is not looked at. Under the later schema text
/// each entry's key sets are those with `statement`, a text, or null where `why` is `not-in-ledger` and only there,
/// and a genesis run's footing may carry `footed`, its form held with the footing's; under the earlier text neither.
/// Under either text the print may carry `shared_limits` beside its three keys (`PRINT_KEYS_SHARED`), held by
/// `shared_items` after the schema and before the first entry; an item of an entry's `limit_items` is then the
/// two-part item or a pointer, exactly `shared`, 64 hex, an id of that list and not twice in one entry; and after the
/// last entry every id of the list is named by some entry's pointer, else `footings_not_held`. The shared items are
/// returned beside the entries, in the print's order.
fn load_print(bytes: &[u8]) -> Result<(Vec<Entry>, Vec<Shared>), String> {
    let bad = || refused("footings_not_held");
    let doc = json::parse_unique(bytes).map_err(|_| bad())?;
    let m = exactly(&doc, &PRINT_KEYS).or_else(|| exactly(&doc, &PRINT_KEYS_SHARED)).ok_or_else(bad)?;
    // the two schema texts this word knows, and no other: the later one, whose entries carry `statement`
    let later = match json::get(m, "schema").and_then(Value::as_str) {
        Some(PRINT_SCHEMA) => true,
        Some(PRINT_SCHEMA_EARLIER) => false,
        _ => return Err(bad()),
    };
    // the shared limit items, where the print carries the member: held whole before any entry is read
    let shared = match json::get(m, "shared_limits") {
        Some(v) => shared_items(v)?,
        None => Vec::new(),
    };
    let premises = match json::get(m, "premises") {
        Some(Value::Arr(a)) => a,
        _ => return Err(bad()),
    };
    let mut entries: Vec<Entry> = Vec::new();
    for p in premises {
        let e = if later {
            exactly(p, &ENTRY_KEYS_STATEMENT).or_else(|| exactly(p, &ENTRY_KEYS_STATEMENT_LIMITS))
        } else {
            exactly(p, &ENTRY_KEYS).or_else(|| exactly(p, &ENTRY_KEYS_LIMITS))
        }
        .ok_or_else(bad)?;
        let id = json::get(e, "id").and_then(Value::as_str).filter(|s| is_hex64(s)).ok_or_else(bad)?.to_string();
        // the row's limit items, where the entry carries them: a list, not empty, each item of exactly its two
        // members, each a text, or a pointer to a shared item; then each text held to the bound of a copied text, the
        // entry's id in the tail
        if let Some(l) = json::get(e, "limit_items") {
            let items = match l {
                Value::Arr(a) if !a.is_empty() => a,
                _ => return Err(bad()),
            };
            let mut texts: Vec<&str> = Vec::new();
            let mut pointed: Vec<&str> = Vec::new();
            for item in items {
                // the pointer: 64 hex, an id of the print's `shared_limits`, and not twice in one entry
                if let Some(m) = exactly(item, &POINTER_KEYS) {
                    let s = json::get(m, "shared").and_then(Value::as_str).filter(|s| is_hex64(s)).ok_or_else(bad)?;
                    if !shared.iter().any(|x| x.id == s) || pointed.contains(&s) {
                        return Err(bad());
                    }
                    pointed.push(s);
                    continue;
                }
                let m = exactly(item, &LIMIT_ITEM_KEYS).ok_or_else(bad)?;
                for k in LIMIT_ITEM_KEYS {
                    texts.push(json::get(m, k).and_then(Value::as_str).ok_or_else(bad)?);
                }
            }
            for t in texts {
                copied(t, &format!("premises.limit_items: {id}"))?;
            }
        }
        let why = json::get(e, "why").and_then(Value::as_str).ok_or_else(bad)?;
        if !WHY_WORDS.contains(&why) {
            return Err(bad());
        }
        // under the later text, `statement` is a text on every entry but one of an id of no row, where it is null;
        // it is read for nothing, and held to its bound only where the entry is copied into `premises`
        if later {
            match (json::get(e, "statement"), why == NOT_IN_LEDGER) {
                (Some(Value::Null), true) | (Some(Value::Str(_)), false) => {}
                _ => return Err(bad()),
            }
        }
        // an entry's `status` is a sentence, or null: the print writes null for an id the ledger does not hold
        match json::get(e, "status") {
            Some(Value::Null) => {}
            Some(Value::Str(s)) if sentence(s) => {}
            _ => return Err(bad()),
        }
        let meets_floor = match json::get(e, "meets_floor") {
            Some(Value::Bool(b)) => *b,
            _ => return Err(bad()),
        };
        // a work is null or a sentence, one line of at most `SENTENCE_MAX_BYTES`, as every text of work a claim
        // carries is
        let work = match json::get(e, "work") {
            Some(Value::Null) => Value::Null,
            Some(Value::Str(s)) if sentence(s) => Value::Str(s.clone()),
            _ => return Err(bad()),
        };
        // a list of at most `most` texts, each a release text of at most `PRINT_RELEASE_MAX_BYTES` bytes
        let texts = |v: Option<&Value>, most: usize| match v {
            Some(Value::Arr(a)) if a.len() <= most => a
                .iter()
                .map(|r| r.as_str().filter(|s| s.len() <= PRINT_RELEASE_MAX_BYTES).map(str::to_string).ok_or_else(bad))
                .collect(),
            _ => Err(bad()),
        };
        // the two words of the genesis grade: each needs a footing that carries `grade`
        let genesis_word = why == MEETS_GENESIS || why == GENESIS_REFUSED;
        let (releases, under, carried) = match json::get(e, "footing") {
            // a null footing lists no subject and carries no release; `meets-genesis` and `genesis-refused` never
            // stand on one
            Some(Value::Null) if genesis_word => return Err(bad()),
            Some(Value::Null) => (None, None, Vec::new()),
            Some(f) => {
                // a footing that carries `grade` is of the fifth form, else of today's four; these tests, and those
                // of the word, the floor and the grade below, run here, after the entry's own members are held and
                // before any text of the footing is held to the bound of a copied text
                let graded = matches!(f, Value::Obj(m) if m.iter().any(|(k, _)| k == "grade"));
                let f = if graded {
                    // the fifth form: the five keys with `grade` and no `second_read`; with `under`; with
                    // `carried`; with both. `grade` and `second_read` together is no shape
                    let f = exactly(f, &GRADED_KEYS)
                        .or_else(|| exactly(f, &GRADED_KEYS_UNDER))
                        .or_else(|| exactly(f, &GRADED_KEYS_CARRIED))
                        .or_else(|| exactly(f, &GRADED_KEYS_BOTH))
                        .or_else(|| if later { exactly(f, &GRADED_KEYS_FOOTED) } else { None })
                        .or_else(|| if later { exactly(f, &GRADED_KEYS_UNDER_FOOTED) } else { None })
                        .or_else(|| if later { exactly(f, &GRADED_KEYS_CARRIED_FOOTED) } else { None })
                        .or_else(|| if later { exactly(f, &GRADED_KEYS_BOTH_FOOTED) } else { None })
                        .ok_or_else(bad)?;
                    // `footed`, where it stands: on a genesis run's footing alone, exactly its three members,
                    // `premise` and `record_sha256` 64 hex, `release` a text within the footing's release bound;
                    // read for nothing but the claim's held_at item
                    if let Some(fo) = json::get(f, "footed") {
                        let fo = exactly(fo, &FOOTED_KEYS).ok_or_else(bad)?;
                        let hex = |k: &str| json::get(fo, k).and_then(Value::as_str).is_some_and(is_hex64);
                        let release = json::get(fo, "release").and_then(Value::as_str);
                        if json::get(f, "kind").and_then(Value::as_str) != Some(FOOTED_KIND)
                            || !hex("premise")
                            || !hex("record_sha256")
                            || !release.is_some_and(|r| r.len() <= PRINT_RELEASE_MAX_BYTES)
                        {
                            return Err(bad());
                        }
                    }
                    // `grade` is the text `genesis`, letter for letter
                    if json::get(f, "grade").and_then(Value::as_str) != Some(GRADE_GENESIS) {
                        return Err(bad());
                    }
                    // the six words a graded footing stands under, and no other
                    if !GRADED_WORDS.contains(&why) {
                        return Err(bad());
                    }
                    // the floor's answer under each of the six: met under `meets-genesis` and `proved` alone, and
                    // not met under the other four
                    if meets_floor != (why == MEETS_GENESIS || why == PROVED) {
                        return Err(bad());
                    }
                    f
                } else {
                    // today's four shapes: the five keys; the five and `under`; the five and `carried`; both; and
                    // neither word of the genesis grade stands on one
                    let f = exactly(f, &FOOTING_KEYS)
                        .or_else(|| exactly(f, &FOOTING_KEYS_UNDER))
                        .or_else(|| exactly(f, &FOOTING_KEYS_CARRIED))
                        .or_else(|| exactly(f, &FOOTING_KEYS_BOTH))
                        .ok_or_else(bad)?;
                    if genesis_word {
                        return Err(bad());
                    }
                    f
                };
                // the footing's members this word copies and does not read, each held to its type and its figure
                // as the print's writer writes it: `kind` a sentence, and `second_read` a sentence where the footing
                // is of today's form; `record_sha256` 64 hex, `not_established` a list of texts, every item's type
                // held before any text's bound, then each text held to the bound of a copied text, the entry's id
                // in the tail
                let sentences: &[&str] = if graded { &["kind"] } else { &["kind", "second_read"] };
                for k in sentences {
                    match json::get(f, k) {
                        Some(Value::Str(s)) if sentence(s) => {}
                        _ => return Err(bad()),
                    }
                }
                match json::get(f, "record_sha256") {
                    Some(Value::Str(s)) if is_hex64(s) => {}
                    _ => return Err(bad()),
                }
                let not_established: Vec<&str> = match json::get(f, "not_established") {
                    Some(Value::Arr(a)) => {
                        a.iter().map(|t| t.as_str().ok_or_else(bad)).collect::<Result<Vec<&str>, String>>()?
                    }
                    _ => return Err(bad()),
                };
                for t in not_established {
                    copied(t, &format!("premises.not_established: {id}"))?;
                }
                let under = match json::get(f, "under") {
                    // no `under`, or `under` null, lists no subject
                    None | Some(Value::Null) => None,
                    Some(Value::Obj(u)) if u.len() <= PRINT_UNDER_MAX => Some(
                        u.iter()
                            .map(|(s, l)| {
                                if s.len() > PRINT_RELEASE_MAX_BYTES {
                                    return Err(bad());
                                }
                                Ok((s.clone(), texts(Some(l), PRINT_UNDER_TEXTS_MAX)?))
                            })
                            .collect::<Result<Vec<(String, Vec<String>)>, String>>()?,
                    ),
                    _ => return Err(bad()),
                };
                // `releases` null: the premise has no release, and is asked none
                let releases: Option<Vec<String>> = match json::get(f, "releases") {
                    Some(Value::Null) => None,
                    r => Some(texts(r, PRINT_RELEASES_MAX)?),
                };
                let run: &[String] = releases.as_deref().unwrap_or(&[]);
                let carried = match json::get(f, "carried") {
                    // no `carried`, or `carried` null, carries no release
                    None | Some(Value::Null) => Vec::new(),
                    Some(Value::Arr(a)) if !a.is_empty() && a.len() <= PRINT_RELEASES_MAX => {
                        let mut carried: Vec<(String, String)> = Vec::new();
                        for item in a {
                            let c = exactly(item, &CARRIED_KEYS).ok_or_else(bad)?;
                            let held = |s: &String| s.len() <= PRINT_RELEASE_MAX_BYTES;
                            let release = text_of(c, "release").filter(held).ok_or_else(bad)?;
                            let from = text_of(c, "from").filter(held).ok_or_else(bad)?;
                            // no release twice, none also a run release, and every one carried from a run release
                            if carried.iter().any(|(r, _)| *r == release)
                                || run.contains(&release)
                                || !run.contains(&from)
                            {
                                return Err(bad());
                            }
                            carried.push((release, from));
                        }
                        carried
                    }
                    _ => return Err(bad()),
                };
                (releases, under, carried)
            }
            None => return Err(bad()),
        };
        if entries.iter().any(|x| x.id == id) {
            return Err(bad());
        }
        entries.push(Entry { id, meets_floor, releases, under, carried, work, whole: p.clone() });
    }
    // every shared item is named by some entry's pointer
    if shared.iter().any(|s| !entries.iter().any(|e| pointers_of(&e.whole).contains(&s.id.as_str()))) {
        return Err(bad());
    }
    Ok((entries, shared))
}

/// What the answer of a line reads, before the footing rule.
enum Read {
    /// The answer is known and its word reads holds: the footing rule over the line's premise_ids decides.
    Holds,
    /// The answer is known and its word reads disproven: the footing rule over the line's disproven_premise_ids
    /// decides.
    Disproven,
    /// The answer is known and its word reads not established: the word itself.
    Word(String),
    /// The answer is known at the word of the table's `no_case`: that word and that member's work.
    NoCase { word: String, work: String },
    /// The answer is uncertain: its gaps and their causes, its reason, and where no gap is named the fact's own
    /// reason as it stands.
    Uncertain { gaps: Vec<String>, causes: Vec<Value>, reason: &'static str, answer_reason: Value },
}

/// What the work of one entry of what withheld a list reads.
enum Work {
    /// The id the list declares for the entry.
    Id(String),
    /// The list does not declare the entry so: the entry's kind is no kind of the list, or its `empty` is not of the
    /// third shape naming the entry's named kind and operand, or the id the case asks for is not there.
    NotDeclared,
    /// The entry names a fact that is not one fact of the document.
    NotHeld,
}

/// The work of one entry of what withheld a list, read through the vocabulary list. The entry's kind's `empty` names
/// the entry's named kind and operand. Where the entry names a word of a known fact (its fact one fact of the
/// document, known, and its word a text), the id the named operand's `work` holds beside that word; where it names
/// none (no fact, a fact that is not known, or a known fact whose operand is null), the `none` id of the member.
fn withheld_work(kinds: &KindList, facts: &AnswerFacts<'_>, w: &Withheld) -> Work {
    let decl = |id: &str| kinds.files.iter().flat_map(|f| f.kinds.iter()).find(|k| k.id == id);
    let none = match decl(w.kind).and_then(|k| k.empty.as_ref()) {
        Some(Empty::At { kind, operand, none, .. }) if kind == w.by && operand == w.operand => none.as_ref(),
        _ => return Work::NotDeclared,
    };
    let known = match w.fact {
        None => false,
        Some(id) => match facts.fact(id) {
            Some(one) => one.get("status").and_then(Value::as_str) == Some("known"),
            _ => return Work::NotHeld,
        },
    };
    let id = match (known, w.stands) {
        (true, Some(s)) => decl(w.by)
            .and_then(|k| k.operands.iter().find(|o| o.name == w.operand))
            .and_then(|o| o.work.iter().find(|(x, _)| x == s))
            .map(|(_, id)| id),
        _ => none,
    };
    match id {
        Some(id) => Work::Id(id.clone()),
        None => Work::NotDeclared,
    }
}

/// The gap a fact of the document carries, told by data: its values hold `construct`, `withholds_kind` and `extent`.
/// A bound, known source gap may also carry a profile-declared closing act. This cannot change the claim word.
fn gap_cause(f: &Value, work: &[GapWork]) -> Option<(Value, bool)> {
    let v = f.get("values")?;
    let construct = v.get("construct")?;
    let withholds = v.get("withholds_kind")?;
    v.get("extent")?;
    let driver = construct.as_str() == Some(DRIVER_CONSTRUCT);
    let mut cause = vec![
        ("construct", construct.clone()),
        ("withholds_kind", withholds.clone()),
        ("reason", text(if driver { UNIT_NOT_BUILT } else { GAP })),
        ("cap", v.get("cap").cloned().unwrap_or(Value::Null)),
        ("ground_outcome", Value::Null),
    ];
    if f.get("kind").and_then(Value::as_str) == Some("syn.gap")
        && f.get("status").and_then(Value::as_str) == Some("known")
        && let Some(id) = f.get("id").and_then(Value::as_str)
        && let Some(path) = v
            .get("path")
            .and_then(Value::as_str)
            .filter(|p| tree_path(p) && one_line(p) && p.len() <= COPIED_TEXT_MAX_BYTES)
        && let Some(line @ Value::Int(n)) = v.get("line")
        && n.parse::<u32>().is_ok_and(|n| n > 0)
        && let Some(entry) = work.iter().find(|e| {
            f.get("producer").and_then(Value::as_str) == Some(e.producer.as_str())
                && construct.as_str() == Some(e.construct.as_str())
                && withholds.as_str() == Some(e.relation.as_str())
        })
    {
        cause.extend([
            ("fact", text(id)),
            ("path", text(path)),
            ("line", line.clone()),
            ("work", text(&entry.work)),
        ]);
    }
    Some((obj(cause), driver))
}

/// The facts of the document of the kind `kind` whose values hold a member `obligation` that is the text `obligation`;
/// a fact of that kind whose values hold no such text member, or another obligation's, is passed over.
fn answers_of<'a>(facts: &AnswerFacts<'a>, kind: &str, obligation: &str) -> Vec<&'a Value> {
    facts.of_kind(kind)
        .iter()
        .copied()
        .filter(|f| f.get("values").and_then(|v| v.get("obligation")).and_then(Value::as_str) == Some(obligation))
        .collect()
}

/// The answer of a line with an answer kind: the one fact of that kind for the line's obligation, held to the words
/// it may read; with it, the fact's id. Where there is no such fact, the one uncertain reading of the line's answer
/// rule whose gaps are not empty: the gaps withheld the answer, and it reads not established with no fact's id. Where
/// the table's `no_case` is not null and the one fact is known at its word, the answer reads no case, before the
/// table's readings are looked at. With both, the fact itself (none where the gaps withheld the answer): the one
/// `authority_word` and the reading's turn read, so that the word bound to an authority, and the word and reason a
/// turned claim carries, are those of the fact read here (no other fact shares its id: `load_answer`).
fn read_answer<'a>(
    facts: &AnswerFacts<'a>,
    readings: &Value,
    line: &Line,
    answer_kind: &str,
    word_readings: &[(String, WordReading)],
    kinds: Option<&KindList>,
    no_case: Option<&NoCase>,
) -> Result<(Read, Option<&'a str>, Option<&'a Value>), String> {
    let absent = || refused(&format!("answer_absent: {}", line.obligation_id));
    let found = answers_of(facts, answer_kind, &line.obligation_id);
    let fact = match (found.as_slice(), &line.answer_rule) {
        ([one], _) => *one,
        ([], Some(rule)) => return Ok((read_withheld(facts, readings, line, rule, kinds)?, None, None)),
        _ => return Err(absent()),
    };
    // every fact has a text id: the answer document's form was held before any line
    let id = fact.get("id").and_then(Value::as_str).unwrap_or_default();
    // the no-case word, tested before any reading of the table and before any slot, item or premise is tried
    if let Some(n) = no_case
        && fact.get("status").and_then(Value::as_str) == Some("known")
        && fact.get("values").and_then(|v| v.get("word")).and_then(Value::as_str) == Some(n.word.as_str())
    {
        return Ok((Read::NoCase { word: n.word.clone(), work: n.work.clone() }, Some(id), Some(fact)));
    }
    Ok((read_fact(facts, line, fact, word_readings)?, Some(id), Some(fact)))
}

/// What the one reading of a line's answer rule reads where no fact answers the line: not established, its gaps
/// the reading's, each once in its order, each the cause of the one gap fact of the document of that id. A reading
/// of another status, none, more than one, or one with no gap: the answer is absent. A gap id that names no fact,
/// more than one, or a fact that is not a gap: the answer is not held. A reading that names what withheld a list,
/// with gaps or none, reads not established with each entry as a cause after the gaps' causes, each with its work
/// (`withheld_work`); with no vocabulary list handed it refuses, and where the list declares no work for an entry it
/// refuses, each naming the line.
fn read_withheld(
    facts: &AnswerFacts<'_>,
    readings: &Value,
    line: &Line,
    rule: &str,
    kinds: Option<&KindList>,
) -> Result<Read, String> {
    let absent = || refused(&format!("answer_absent: {}", line.obligation_id));
    let not_held = || refused(&format!("answer_not_held: {}", line.obligation_id));
    let of_rule = readings_of(readings, rule)?;
    let reading = match of_rule.as_slice() {
        [one] if one.status == "uncertain" && (!one.gaps.is_empty() || !one.withheld.is_empty()) => one,
        _ => return Err(absent()),
    };
    let mut gaps: Vec<String> = Vec::new();
    let mut causes: Vec<Value> = Vec::new();
    let mut every_driver = true;
    let mut seen = HashSet::with_capacity(reading.gaps.len());
    for id in reading.gaps.iter().copied() {
        if !seen.insert(id) {
            continue;
        }
        let (cause, driver) = facts.fact(id).and_then(|one| gap_cause(one, &line.gap_work)).ok_or_else(not_held)?;
        gaps.push(id.to_string());
        causes.push(cause);
        every_driver &= driver;
    }
    if !reading.withheld.is_empty() {
        let kinds = kinds.ok_or_else(|| refused(&format!("withheld_table_not_handed: {}", line.obligation_id)))?;
        for w in &reading.withheld {
            let work = match withheld_work(kinds, facts, w) {
                Work::Id(id) => text(&id),
                Work::NotDeclared => {
                    return Err(refused(&format!("withheld_work_not_declared: {}", line.obligation_id)));
                }
                Work::NotHeld => return Err(not_held()),
            };
            let t = |s: Option<&str>| s.map(text).unwrap_or(Value::Null);
            causes.push(obj(vec![
                ("withheld_kind", text(w.kind)),
                ("by", text(w.by)),
                ("operand", text(w.operand)),
                ("stands", t(w.stands)),
                ("fact", t(w.fact)),
                ("work", work),
            ]));
        }
    }
    if gaps.is_empty() {
        return Ok(Read::Uncertain { gaps, causes, reason: LIST_WITHHELD, answer_reason: Value::Null });
    }
    let reason = if every_driver { UNIT_NOT_BUILT } else { GAP };
    Ok(Read::Uncertain { gaps, causes, reason, answer_reason: Value::Null })
}

/// The id an entry of a fact's `evidence` names: the entry is an object of exactly one member, `id`, a text, as the
/// evaluating word writes it; none for an entry of any other form.
fn evidence_id(e: &Value) -> Option<&str> {
    exactly(e, &["id"]).and_then(|m| json::get(m, "id")).and_then(Value::as_str)
}

/// What the one fact found for a line reads: its status, its `word` through the table's readings, its evidence.
fn read_fact(
    facts: &AnswerFacts<'_>,
    line: &Line,
    fact: &Value,
    word_readings: &[(String, WordReading)],
) -> Result<Read, String> {
    let not_held = || refused(&format!("answer_not_held: {}", line.obligation_id));
    let word = fact.get("values").and_then(|v| v.get("word")).and_then(Value::as_str);
    match fact.get("status").and_then(Value::as_str) {
        Some("known") => {
            let word = word.ok_or_else(not_held)?;
            match word_readings.iter().find(|(w, _)| w == word).map(|(_, r)| *r) {
                Some(WordReading::Holds) => Ok(Read::Holds),
                Some(WordReading::Disproven) => Ok(Read::Disproven),
                Some(WordReading::NotEstablished) => Ok(Read::Word(word.to_string())),
                None => Err(not_held()),
            }
        }
        Some("uncertain") => {
            let evidence = match fact.get("evidence") {
                Some(Value::Arr(a)) => {
                    a.iter().map(|e| evidence_id(e).ok_or_else(not_held)).collect::<Result<Vec<&str>, String>>()?
                }
                _ => return Err(not_held()),
            };
            // the fact's own reason, copied as it stands where no gap is named
            let own_reason = match fact.get("reason") {
                Some(r @ (Value::Null | Value::Str(_))) => r.clone(),
                _ => return Err(not_held()),
            };
            let mut gaps: Vec<String> = Vec::new();
            let mut causes: Vec<Value> = Vec::new();
            let mut every_driver = true;
            let mut seen = HashSet::with_capacity(evidence.len());
            for id in evidence {
                if !seen.insert(id) {
                    continue;
                }
                if let Some((cause, driver)) = facts.fact(id).and_then(|one| gap_cause(one, &line.gap_work)) {
                    gaps.push(id.to_string());
                    causes.push(cause);
                    every_driver &= driver;
                }
            }
            if gaps.is_empty() {
                return Ok(Read::Uncertain { gaps, causes, reason: ANSWER_UNCERTAIN, answer_reason: own_reason });
            }
            let reason = if every_driver { UNIT_NOT_BUILT } else { GAP };
            Ok(Read::Uncertain { gaps, causes, reason, answer_reason: Value::Null })
        }
        _ => Err(not_held()),
    }
}

/// The text of a fact's value at `operand`: a text as it stands and an integer in decimal; none where the value is
/// absent, null or of another type.
fn value_text(fact: &Value, operand: &str) -> Option<String> {
    match fact.get("values").and_then(|v| v.get(operand)) {
        Some(Value::Str(s)) => Some(s.clone()),
        Some(Value::Int(n)) => Some(n.clone()),
        _ => None,
    }
}

/// The release text a slot or an item names: of the facts of its kind, whatever their status (and where it gives a
/// `where`, only those whose value at where's operand reads, as `value_text` reads it, a text equal to where's text),
/// the one fact's value at its operand, read by `value_text`, where that fact's status is `known`; none where there is
/// no such fact or more than one, and none where the one fact is not known, whatever its values hold.
fn release_text(facts: &AnswerFacts<'_>, release: &Release) -> Option<String> {
    let of_kind = facts.of_kind(&release.kind);
    let picked: Vec<&Value> = match &release.at {
        None => of_kind.to_vec(),
        Some(w) => {
            of_kind.iter().copied().filter(|f| value_text(f, &w.operand).as_deref() == Some(w.text.as_str())).collect()
        }
    };
    match picked.as_slice() {
        [one] if one.get("status").and_then(Value::as_str) == Some("known") => value_text(one, &release.operand),
        _ => None,
    }
}

/// The member `turned_by` of a claim turned by an item or by its line's own slot: the item's subject and text (null
/// for a slot), the kind, operand and `where` named, and the text the document held (null where it held none).
fn turned_by(subject: Option<&str>, release: &Release, item_text: Option<&str>, held: Option<&str>) -> Value {
    let at = match &release.at {
        None => Value::Null,
        Some(w) => obj(vec![("operand", text(&w.operand)), ("text", text(&w.text))]),
    };
    obj(vec![
        ("subject", subject.map(text).unwrap_or(Value::Null)),
        ("kind", text(&release.kind)),
        ("operand", text(&release.operand)),
        ("where", at),
        ("text", item_text.map(text).unwrap_or(Value::Null)),
        ("held", held.map(text).unwrap_or(Value::Null)),
    ])
}

/// The word of a claim the answer reads holds or disproven, by the footing rule over the premises `premise_ids` of
/// that reading: none where it stands, else the premise that fails first in the list's order and the work for it.
/// The floor is asked first; then, where there is a release, it stands for a premise whose footing is not null and
/// whose `releases` is a list where it is one of the footing's `releases` or the `release` of an item of its
/// `carried`, and the premise fails otherwise; a premise whose footing is null or whose `releases` is null passes.
/// The rule reads neither an entry's word nor its footing's `grade`: a premise of the genesis grade is asked the floor
/// and the release as any premise is, and one that does not meet the floor turns the claim with the print's `work`.
fn footing_rule(
    premise_ids: &[String],
    print: &[Entry],
    release: Option<&str>,
    reading_tools: &[String],
) -> Option<(Value, Value)> {
    for p in premise_ids {
        // the entry is there: every premise a line names was found in the print before any claim
        let Some(e) = print.iter().find(|e| &e.id == p) else {
            return Some((text(p), Value::Null));
        };
        if !e.meets_floor {
            return Some((text(p), e.work.clone()));
        }
        // A reading-tool premise carries the tool's own release, not the system-under-test release slot:
        // hold it to the footing floor only, never against the table or line's SUT release.
        let is_tool = reading_tools.iter().any(|t| t == p);
        if !is_tool
            && let (Some(r), Some(rs)) = (release, &e.releases)
            && !rs.iter().any(|x| x == r)
            && !e.carried.iter().any(|(x, _)| x == r)
        {
            return Some((text(p), text(WORK_AT_RELEASE)));
        }
    }
    None
}

/// What a claim carries beside its word: its reason, its gaps and their causes, the premises its word rested on and
/// what each was held at, the premise that turned it and the work for it, and the answer's own word or reason where
/// the claim gives them.
struct Said<'a> {
    reason: Option<&'a str>,
    gaps: Vec<String>,
    causes: Vec<Value>,
    rested_on: &'a [String],
    /// For each premise of `rested_on`, in its order, what it was held at; empty on every claim that is not decided.
    held_at: Vec<Value>,
    premise_id: Value,
    work: Value,
    answer_word: Value,
    answer_reason: Value,
    /// The item or the line's own slot that turned the claim; none on any other claim.
    turned_by: Option<Value>,
    /// The member `assumed`, where the interpreter item's reading (`interpreter_reading`) turned the claim or named
    /// the release it was read at; none on any other claim, and then no member is written.
    assumed: Option<Value>,
    /// The member `assumed_code`, the items of the classes whose facts bear on the claim (`shape_items`), where its word
    /// was decided or would have been; none on any other claim, and then no member is written.
    assumed_code: Option<Value>,
    code_premise: Option<(String, String)>,
}

impl<'a> Said<'a> {
    /// A claim with a reason and nothing else beside its word.
    fn reason(reason: Option<&'a str>) -> Said<'a> {
        Said {
            reason,
            gaps: Vec::new(),
            causes: Vec::new(),
            rested_on: &[],
            held_at: Vec::new(),
            premise_id: Value::Null,
            work: Value::Null,
            answer_word: Value::Null,
            answer_reason: Value::Null,
            turned_by: None,
            assumed: None,
            assumed_code: None,
            code_premise: None,
        }
    }
}

/// The word of the answer fact `fact`, the very fact `read_answer` read for the line (never a fact found again by its
/// id, though ids are now one fact each), where the fact is known and its word is listed among the table's
/// `authority_words`; none for any other fact.
fn authority_word<'a>(fact: &'a Value, words: &[String]) -> Option<&'a str> {
    known_word(fact).filter(|word| words.iter().any(|w| w == word))
}

/// The word of the answer fact `fact`, the very fact `read_answer` read for the line, as `authority_word` reads it:
/// its `values.word` where the fact is known and that word is a text; none for any other fact.
fn known_word(fact: &Value) -> Option<&str> {
    if fact.get("status").and_then(Value::as_str) != Some("known") {
        return None;
    }
    fact.get("values").and_then(|v| v.get("word")).and_then(Value::as_str)
}

/// The slot a line is read under, with the text the document holds for it (none where it holds none): the line's own
/// where its release is not null, else the table's; none where both are null. With it, whether it is the line's own.
type Slot<'t> = Option<(&'t Release, Option<String>, bool)>;

/// A claim whose answer read holds or disproven, by the rule in its order over `rested_on`, the line's list for that
/// reading. First the line's slot: where the document holds no text for it, the claim is turned with no premise, and
/// where the slot is the line's own it carries `turned_by`. Then each item of `under`, with the text the document
/// holds for it, in the list's order, the first that fails turning the claim and carrying `turned_by`. An item with a
/// text fails where it is not held, or is held at a text other than its own, and turns the claim with no premise. An
/// item that names its premises is passed over where none of them is in `rested_on`; else it fails where it is not
/// held, with no premise, or where, of its premises in `rested_on` in the item's order, one's entry in the print lists
/// no texts under the item's subject (its footing null, without `under`, or its `under` null or without the subject),
/// or lists them without the held text, letter for letter: the first such premise turns the claim. Then the footing
/// rule, with the slot's text where there is a slot. The word itself where nothing turns it, with what each premise of
/// `rested_on` was held at (`held_at`), else not established, premise_unfooted, the premise and its work.
fn footed<'a>(
    word: &'a str,
    rested_on: &'a [String],
    print: &[Entry],
    slot: &Slot,
    under: &[(&Item, Option<String>)],
    label: &str,
    reading_tools: &[String],
) -> (&'a str, Said<'a>) {
    let not_held = || (Value::Null, text(WORK_RELEASE_NOT_HELD));
    let mut by: Option<Value> = None;
    let turned = match slot {
        Some((r, None, own)) => {
            if *own {
                by = Some(turned_by(None, r, None, None));
            }
            Some(not_held())
        }
        _ => None,
    };
    let turned = turned.or_else(|| {
        under.iter().find_map(|(item, held)| {
            let mine: Vec<&String> = item.premises.iter().filter(|p| rested_on.contains(p)).collect();
            match (&item.text, held) {
                (Some(t), None) => {
                    by = Some(turned_by(Some(&item.subject), &item.release, Some(t), None));
                    Some(not_held())
                }
                (Some(t), Some(h)) if h != t => {
                    by = Some(turned_by(Some(&item.subject), &item.release, Some(t), Some(h)));
                    Some((Value::Null, text(WORK_AT_RELEASE)))
                }
                (Some(_), Some(_)) => None,
                // an item that names its premises, none of them this line's for this reading: passed over whole
                (None, _) if mine.is_empty() => None,
                (None, None) => {
                    by = Some(turned_by(Some(&item.subject), &item.release, None, None));
                    Some(not_held())
                }
                (None, Some(h)) => mine.into_iter().find_map(|p| {
                    let listed = print
                        .iter()
                        .find(|e| &e.id == p)
                        .and_then(|e| e.under.as_ref())
                        .and_then(|u| u.iter().find(|(s, _)| *s == item.subject))
                        .map(|(_, texts)| texts);
                    let work = match listed {
                        None => WORK_LISTS_SUBJECT,
                        Some(texts) if !texts.contains(h) => WORK_AT_RELEASE,
                        Some(_) => return None,
                    };
                    by = Some(turned_by(Some(&item.subject), &item.release, None, Some(h)));
                    Some((text(p), text(work)))
                }),
            }
        })
    });
    let slot_text = match slot {
        Some((_, Some(t), _)) => Some(t.as_str()),
        _ => None,
    };
    let turned = turned.or_else(|| footing_rule(rested_on, print, slot_text, reading_tools));
    match turned {
        None => (word, Said { rested_on, held_at: held_at(rested_on, print, slot_text, under, label, reading_tools), ..Said::reason(None) }),
        Some((premise_id, work)) => (
            NOT_ESTABLISHED,
            Said { rested_on, premise_id, work, turned_by: by, ..Said::reason(Some(PREMISE_UNFOOTED)) },
        ),
    }
}

/// What each premise of a decided claim's `rested_on` was held at, one item each in the list's order, made from what
/// the slot and the items already found, with no second reading of the document: `premise_id`; `release`, the text the
/// document holds for the slot the line is read under, null where there is no slot; `by`, `run` where that text is one
/// of the premise's footing's `releases` and `carried` where it is the `release` of an item of its `carried`, null
/// in three cases: where `release` is null, where the footing is null, and where the footing's `releases` is null;
/// `from`, that item's `from` where `by` is `carried`, else null; and `subjects`, in `under`'s order, the subject and
/// the held text of each item of `under` that names the premise among its premises. Those five members are the item
/// of every premise but one whose entry's word is `meets-genesis`: its item has two more, `grade`, the text `genesis`,
/// and `label`, the label's bytes (`GENESIS_LABEL`). A premise whose word is `proved` and whose footing carries
/// `grade` has the five and is labelled nothing. The document is written in its canonical form, so the members stand
/// in the order of their names.
fn held_at(
    rested_on: &[String],
    print: &[Entry],
    release: Option<&str>,
    under: &[(&Item, Option<String>)],
    label: &str,
    reading_tools: &[String],
) -> Vec<Value> {
    rested_on
        .iter()
        .map(|p| {
            let e = print.iter().find(|e| &e.id == p);
            let eff_release = if reading_tools.iter().any(|t| t == p) { None } else { release };
            let (by, from) = match (eff_release, e.and_then(|e| e.releases.as_ref().map(|rs| (e, rs)))) {
                (Some(r), Some((_, rs))) if rs.iter().any(|x| x == r) => (text("run"), Value::Null),
                (Some(r), Some((e, _))) => match e.carried.iter().find(|(x, _)| x == r) {
                    Some((_, f)) => (text("carried"), text(f)),
                    None => (Value::Null, Value::Null),
                },
                _ => (Value::Null, Value::Null),
            };
            let subjects: Vec<Value> = under
                .iter()
                .filter(|(item, _)| item.premises.contains(p))
                .map(|(item, held)| {
                    obj(vec![
                        ("subject", text(&item.subject)),
                        ("text", held.as_deref().map(text).unwrap_or(Value::Null)),
                    ])
                })
                .collect();
            // the footing's `footed`, as the print gives it, where the footing carries it
            let footed = e.and_then(|e| e.whole.get("footing")).and_then(|f| f.get("footed")).cloned();
            let mut item = vec![
                ("premise_id", text(p)),
                ("release", eff_release.map(text).unwrap_or(Value::Null)),
                ("by", by),
                ("from", from),
                ("subjects", Value::Arr(subjects)),
            ];
            // a premise whose entry's word is `meets-genesis`: its grade and the label, beside the five
            if e.is_some_and(meets_genesis) {
                item.push(("grade", text(GRADE_GENESIS)));
                item.push(("label", text(label)));
            }
            if let Some(fo) = footed {
                item.push(("footed", fo));
            }
            obj(item)
        })
        .collect()
}

/// Whether an entry's word is `meets-genesis`, read from the entry's own parsed copy (the entry as read keeps no
/// word): the one test of where the label stands, on a `held_at` item and on the entry copied into `premises`.
fn meets_genesis(e: &Entry) -> bool {
    e.whole.get("why").and_then(Value::as_str) == Some(MEETS_GENESIS)
}

/// An entry as it is copied into `premises`: the print's entry whole, and, where its word is `meets-genesis`, one
/// member more, `label`, the label's bytes.
fn copied_entry(e: &Entry, label: &str) -> Value {
    match &e.whole {
        Value::Obj(m) if meets_genesis(e) => {
            let mut m = m.clone();
            m.push(("label".to_string(), text(label)));
            Value::Obj(m)
        }
        whole => whole.clone(),
    }
}

/// What the walk reads of the answer document: each fact by its id (the one of that id), the answers (each fact
/// of the `facts` of the output of a reading of the deciding operator), and each answer's deciders as the readings'
/// member `deciders` names them, a second entry for one answer replacing the first. The member's form is held where
/// it is there on a reading of the deciding operator (a reading of another operator is passed whole): a list, each
/// entry an object of exactly `answer`, a text, and `deciders`, a list of texts; any other form, and `readings` that
/// is no list, is the document's refusal `answer_malformed`.
struct Deciders<'a> {
    facts: std::collections::HashMap<&'a str, &'a Value>,
    answers: std::collections::HashSet<&'a str>,
    entries: std::collections::HashMap<&'a str, Vec<&'a str>>,
}

fn deciders_index<'a>(facts: &'a [Value], readings: &'a Value) -> Result<Deciders<'a>, String> {
    let bad = || refused("answer_malformed");
    let mut ix = Deciders {
        facts: std::collections::HashMap::new(),
        answers: std::collections::HashSet::new(),
        entries: std::collections::HashMap::new(),
    };
    for f in facts {
        if let Some(id) = f.get("id").and_then(Value::as_str) {
            ix.facts.entry(id).or_insert(f);
        }
    }
    let Value::Arr(all) = readings else {
        return Err(bad());
    };
    for r in all {
        if r.get("operation").and_then(Value::as_str) != Some(DECIDING_OPERATOR) {
            continue;
        }
        if let Some(Value::Arr(out)) = r.get("output").and_then(|o| o.get("facts")) {
            for f in out {
                if let Some(id) = f.get("id").and_then(Value::as_str) {
                    ix.answers.insert(id);
                }
            }
        }
        match r.get("deciders") {
            None => {}
            Some(Value::Arr(es)) => {
                for e in es {
                    let m = exactly(e, &["answer", "deciders"]).ok_or_else(bad)?;
                    let answer = json::get(m, "answer").and_then(Value::as_str).ok_or_else(bad)?;
                    let ds = match json::get(m, "deciders") {
                        Some(Value::Arr(ds)) => ds.iter().map(|d| d.as_str().ok_or_else(bad)).collect::<Result<_, _>>()?,
                        _ => return Err(bad()),
                    };
                    ix.entries.insert(answer, ds);
                }
            }
            Some(_) => return Err(bad()),
        }
    }
    Ok(ix)
}

/// Recover the subject only from the aggregate source fact that actually decided
/// this O14 output. An unrelated or missing source cannot supply a premise.
fn express_guard_premise(facts: &[Value], readings: &Value, answer: &str) -> Result<Option<(String, String)>, String> {
    let index = deciders_index(facts, readings)?;
    let Some(&[source_id]) = index.entries.get(answer).map(Vec::as_slice) else {
        return Ok(None);
    };
    let Some(source) = index.facts.get(source_id) else { return Ok(None) };
    let values = source.get("values");
    let field = |key| values.and_then(|v| v.get(key)).and_then(Value::as_str);
    if !index.answers.contains(answer)
        || source.get("kind").and_then(Value::as_str) != Some("express.guard")
        || source.get("status").and_then(Value::as_str) != Some("known")
        || field("state") != Some("custom")
    {
        return Ok(None);
    }
    let Some(detail) = field("detail") else { return Ok(None) };
    let Ok(Value::Arr(rows)) = json::parse_unique(detail.as_bytes()) else { return Ok(None) };
    if rows.is_empty() { return Ok(None); }
    let mut conditions = Vec::new();
    let mut checks = Vec::new();
    for row in rows {
        let Value::Arr(fields) = row else { return Ok(None) };
        let [Value::Str(kind), Value::Str(guard), Value::Str(place), Value::Str(imports)] = fields.as_slice() else { return Ok(None) };
        if !one_line(guard) || !one_line(place) || (!imports.is_empty() && !one_line(imports)) { return Ok(None); }
        let (condition, check) = match kind.as_str() {
            "session_setup" => ("initializes and continues requests with the deployed session store and identity provider", "check startup and request continuation through"),
            "session" => ("identifies a signed-in user and is empty for unsigned requests", "trace identity writes and sign-out for"),
            "middleware" => ("rejects unsigned requests and passes signed-in requests", "check the rejecting and continuing paths of"),
            "unread_files" => (
                "are outside the declared entry import closure and register no unguarded routes or application mutations",
                "confirm no unguarded routes or application mutations exist in",
            ),
            _ => return Ok(None),
        };
        conditions.push(format!("At {place}, {guard} {condition}."));
        checks.push(format!("{check} {guard} at {place}"));
        if !imports.is_empty() {
            conditions.push(format!("The imports ({imports}) complete initialization and supply callable bindings at {place}."));
            checks.push(format!("confirm those imports and their registered callbacks at {place}"));
        }
    }
    let premise = conditions.join(" ");
    let act = format!("On Enterprise: {}.", checks.join(" and "));
    Ok(Some((premise, act)))
}

/// The deciding facts of a disproven claim's answer, never empty, or why they cannot be named (one of the three
/// closed words).
enum Walked<'a> {
    Facts(Vec<&'a Value>),
    Absent(&'static str),
}

/// The walk (F3): from the claim's answer downward, depth first in the deciders' order. An answer that is known and
/// not at the no-case word is expanded once, a step, and its deciders, as the readings name them, take its place in
/// order; where no reading names deciders for it, the walk ends with `no_deciders_written`. A fact of the document,
/// that is any fact that is not an answer, that is known, is a deciding fact at its first arrival, a step; a second
/// arrival at an answer or a fact adds no step and nothing. A member that is not known (or that names no fact of the
/// document) is never a decider, and an answer that is not known has none; an answer at the evaluating word's no-case
/// word is passed. Past `WALK_MAX_STEPS` steps the walk ends with `walk_bound`, and no count is given; the bound is
/// tested before the answer's entry is looked for. A walk that finishes having reached no deciding fact ends with
/// `no_fact_reached`: no empty list of facts is given.
fn walk<'a>(ix: &Deciders<'a>, start: &'a str) -> Walked<'a> {
    walk_seen(ix, start, &mut std::collections::HashSet::new())
}

/// The walk, the answers it expanded left in `expanded` (read by the assumed code's bearing, `shape_items`: a fact of
/// that kind bears where it names one of them, a deciding fact reached, or a controlling footing fact).
fn walk_seen<'a>(ix: &Deciders<'a>, start: &'a str, expanded: &mut std::collections::HashSet<&'a str>) -> Walked<'a> {
    let known = |f: &Value| f.get("status").and_then(Value::as_str) == Some("known");
    let mut stack: Vec<&'a str> = vec![start];
    let mut reached: std::collections::HashSet<&'a str> = std::collections::HashSet::new();
    let mut out: Vec<&'a Value> = Vec::new();
    let mut steps: usize = 0;
    while let Some(x) = stack.pop() {
        let Some(f) = ix.facts.get(x).copied() else {
            continue;
        };
        if !known(f) {
            continue;
        }
        if ix.answers.contains(x) {
            let no_case = f.get("values").and_then(|v| v.get("word")).and_then(Value::as_str) == Some(EVAL_NO_CASE);
            if no_case || !expanded.insert(x) {
                continue;
            }
            steps += 1;
            if steps > WALK_MAX_STEPS {
                return Walked::Absent(WALK_BOUND);
            }
            match ix.entries.get(x) {
                Some(ds) => stack.extend(ds.iter().rev()),
                None => return Walked::Absent(NO_DECIDERS_WRITTEN),
            }
        } else {
            if !reached.insert(x) {
                continue;
            }
            steps += 1;
            if steps > WALK_MAX_STEPS {
                return Walked::Absent(WALK_BOUND);
            }
            out.push(f);
        }
    }
    if out.is_empty() {
        return Walked::Absent(NO_FACT_REACHED);
    }
    Walked::Facts(out)
}

/// Every text of a value held to the bound of a copied text: a text itself, and each text within a list or an object.
fn copied_all(v: &Value, at: &str) -> Result<(), String> {
    match v {
        Value::Str(s) => copied(s, at).map(|_| ()),
        Value::Arr(a) => a.iter().try_for_each(|x| copied_all(x, at)),
        Value::Obj(m) => m.iter().try_for_each(|(k, x)| copied(k, at).and_then(|_| copied_all(x, at))),
        _ => Ok(()),
    }
}

/// The members of a gap cause the word copies from the answer: a gap's `construct`, `withholds_kind` and `cap` (from
/// the gap fact's values), and a withheld list's five (from the reading's entry). A cause's `reason` and
/// `ground_outcome` are the word's own and a withheld cause's `work` an id of the vocabulary list handed in.
const CAUSE_COPIED: [&str; 8] =
    ["construct", "withholds_kind", "cap", "withheld_kind", "by", "operand", "stands", "fact"];

/// Every text a value copied from the answer shows held to the bound of a copied text: a text, an integer's digits,
/// and each text, key and integer within a list or an object.
fn copied_shown(v: &Value, at: &str) -> Result<(), String> {
    match v {
        Value::Str(s) | Value::Int(s) => copied(s, at).map(|_| ()),
        Value::Arr(a) => a.iter().try_for_each(|x| copied_shown(x, at)),
        Value::Obj(m) => m.iter().try_for_each(|(k, x)| copied(k, at).and_then(|_| copied_shown(x, at))),
        _ => Ok(()),
    }
}

/// A disproven claim's three members of its deciding facts: `fact_ids`, `counterexample` and `counterexample_absent`.
/// Where the walk named them, the ids of every deciding fact written, in the walk's order, and the object of exactly
/// `facts` (the first `COUNTEREXAMPLE_MAX_FACTS`, each its `id`, `kind` and `values` as the document holds them),
/// `count` (all of them, never 0) and `cut`, with `counterexample_absent` null; else an empty list, null and the
/// closed word.
/// Each text written (an id, a kind, an operand's text) is held to `COPIED_TEXT_MAX_BYTES`, the fact's id in the tail.
fn counterexample(walked: Walked) -> Result<(Value, Value, Value), String> {
    let facts = match walked {
        Walked::Absent(why) => return Ok((Value::Arr(Vec::new()), Value::Null, text(why))),
        Walked::Facts(f) => f,
    };
    let count = facts.len();
    let mut ids: Vec<Value> = Vec::new();
    let mut shown: Vec<Value> = Vec::new();
    for f in facts.iter().take(COUNTEREXAMPLE_MAX_FACTS) {
        let id = f.get("id").and_then(Value::as_str).unwrap_or_default();
        let at = format!("counterexample: {id}");
        copied(id, &at)?;
        let kind = f.get("kind").and_then(Value::as_str).unwrap_or_default();
        copied(kind, &at)?;
        let values = f.get("values").cloned().unwrap_or(Value::Null);
        copied_all(&values, &at)?;
        ids.push(text(id));
        shown.push(obj(vec![("id", text(id)), ("kind", text(kind)), ("values", values)]));
    }
    let cut = shown.len() < count;
    let cx = obj(vec![("facts", Value::Arr(shown)), ("count", int(count)), ("cut", Value::Bool(cut))]);
    Ok((Value::Arr(ids), cx, Value::Null))
}

/// One claim, its fields every one present; `gap_causes` only where the word is not established, `turned_by` only
/// where an item or the line's own slot turned it. `answer_ref` is the id of the fact found for the line, none on a
/// null line and on a line read from its rule's reading. By the claim's own word, after the slot, the items and the
/// footing rule: where it is holds or disproven, `basis` is `theorem` where the line's `theorem` is not null and its
/// `unproved` is empty, and `judgement` on every other line; `theorem` is the line's copied, the object or null;
/// `unproved` is the line's list, empty where the basis is `theorem`; and `work` is null. Where it is not
/// established, `basis` and `theorem` are null, `unproved` is empty, and `work` is the text of work the slot, an item
/// or the footing rule gave where it gave a text, else the line's `work`. Its word decided, `stated` is filled: where
/// the word is holds or disproven, in `stated`'s order, the subject and text of each item for which `release_text`
/// gives a text, and an empty list on every other claim. `held_at` is written beside `premise_ids` as `footed` made
/// it: an item for each premise of a decided claim, of five members, or seven (with `grade` and `label`) for a premise
/// whose entry's word is `meets-genesis`, and an empty list on every other claim. A stated text, and the
/// `held` of `turned_by`, over `COPIED_TEXT_MAX_BYTES` is the word's refusal naming the place and the obligation.
/// Then, after the stated texts and `turned_by` are held and by nothing they decide, the three members of the deciding facts: on a disproven claim, from the walk,
/// `fact_ids`, `counterexample` and `counterexample_absent` as `counterexample` makes them, a text it writes over
/// `COPIED_TEXT_MAX_BYTES` being the refusal `copied_text_over_bound` with the tail `counterexample: ` and the fact's
/// id; on every other claim an empty list, null and null. Last, each text the claim copies from the answer is held to
/// `COPIED_TEXT_MAX_BYTES`, in this order, the refusal's tail its member's name, `: ` and the obligation: `answer_ref`,
/// each id of `gaps`, the members `CAUSE_COPIED` of each gap cause (`gap_causes.` and the member), `answer_word` and
/// `answer_reason`. Where the line carries `limits` and the word is holds or disproven, the claim carries `limits`,
/// the line's list copied whole, pushed directly after `unproved` in the writer's list below (the written document
/// orders each object's members by name, so in its bytes `limits` stands where its name sorts); on every other claim (a claim
/// the slot, an item or the footing rule turned among them) the member is absent. Nothing above reads it. `matched`
/// (a model-word record matches the claim, `run` says) is read by the basis and the fixed item alone: on a decided
/// claim whose line names a theorem the basis is `theorem` only where it is true and the line lists nothing unproved,
/// and where it is false the line's fixed item stands after the line's own items; the word, the reason and every
/// other member are as they would be without it, and on a claim that is not decided it is not read.
#[allow(clippy::too_many_arguments)]
fn claim(
    line: &Line,
    answer_ref: Option<&str>,
    word: &str,
    said: Said,
    facts: &AnswerFacts<'_>,
    stated: &[Stated],
    walked: Option<Walked>,
    matched: bool,
    reading: Option<&Value>,
    authority: Option<&Value>,
    answer_item: Option<&Value>,
) -> Result<Value, String> {
    let Said {
        reason,
        gaps,
        causes,
        rested_on,
        held_at,
        premise_id,
        work,
        answer_word,
        answer_reason,
        turned_by,
        assumed,
        assumed_code,
        code_premise,
    } = said;
    let judged = plain(word) == HOLDS || plain(word) == DISPROVEN;
    let mut shown: Vec<Value> = Vec::new();
    if judged {
        for s in stated {
            if let Some(t) = release_text(facts, &s.release) {
                let t = copied(&t, &format!("stated: {}", line.obligation_id))?;
                shown.push(obj(vec![("subject", text(&s.subject)), ("text", text(t))]));
            }
        }
    }
    if let Some(h) = turned_by.as_ref().and_then(|t| t.get("held")).and_then(Value::as_str) {
        copied(h, &format!("turned_by.held: {}", line.obligation_id))?;
    }
    // the deciding facts, filled after the word and every other member is decided; on a claim that is not disproven
    // an empty list, null and null
    let (fact_ids, cx, cx_absent) = match walked {
        Some(w) if plain(word) == DISPROVEN => counterexample(w)?,
        _ => (Value::Arr(Vec::new()), Value::Null, Value::Null),
    };
    // then each text the claim copies from the answer, where it is written, the member and the obligation in the tail
    let at = |member: &str| format!("{member}: {}", line.obligation_id);
    if let Some(r) = answer_ref {
        copied(r, &at("answer_ref"))?;
    }
    for g in &gaps {
        copied(g, &at("gaps"))?;
    }
    for c in &causes {
        for k in CAUSE_COPIED {
            if let Some(v) = c.get(k) {
                copied_shown(v, &at(&format!("gap_causes.{k}")))?;
            }
        }
    }
    copied_shown(&answer_word, &at("answer_word"))?;
    copied_shown(&answer_reason, &at("answer_reason"))?;
    // the basis: `theorem` only where the line names one, lists nothing unproved and a record matches; else, on a
    // decided claim, judgement with the line's theorem kept, and the fixed item after the line's own items where the
    // line names a theorem and no record matches
    let on_theorem = code_premise.is_none() && !matches!(line.theorem, Value::Null) && line.unproved.is_empty() && matched;
    let listed = || line.unproved.iter().cloned().chain(line.fixed.clone().filter(|_| !matched)).collect();
    let (basis, theorem, unproved, work) = match (judged, work) {
        (true, _) if on_theorem => (text("theorem"), line.theorem.clone(), Vec::new(), Value::Null),
        (true, _) => (text("judgement"), line.theorem.clone(), listed(), Value::Null),
        // a work of the answer, the print or the word; on a claim the reading turned, the grades document's texts
        (false, w @ (Value::Str(_) | Value::Arr(_))) => (Value::Null, Value::Null, Vec::new(), w),
        (false, _) => (Value::Null, Value::Null, Vec::new(), text(&line.work)),
    };
    let mut c = vec![
        ("claim_id", text(&format!("{}:0", line.obligation_id))),
        ("reader_ids", Value::Arr(Vec::new())),
        ("obligation_id", text(&line.obligation_id)),
        ("line", Value::Null),
        ("line_sha256", Value::Null),
        ("scope_id", Value::Null),
        ("word", text(word)),
        ("answer_ref", answer_ref.map(text).unwrap_or(Value::Null)),
        ("reason", reason.map(text).unwrap_or(Value::Null)),
        ("gaps", Value::Arr(gaps.iter().map(|g| text(g)).collect())),
        ("premise_ids", Value::Arr(rested_on.iter().map(|p| text(p)).collect())),
        ("held_at", Value::Arr(held_at)),
        ("premise_id", premise_id),
        ("answer_word", answer_word),
        ("answer_reason", answer_reason),
        ("fact_ids", fact_ids),
        ("theorem", theorem),
        ("basis", basis),
        ("unproved", Value::Arr(unproved)),
    ];
    // the line's limits, on a decided claim only, pushed after `unproved` in this writer's list (the written document
    // orders each object's members by name); copied, read by nothing that decides
    if let (true, Some(l)) = (judged, &line.limits) {
        c.push(("limits", Value::Arr(l.clone())));
    }
    c.extend([
        ("work", work),
        ("counterexample", cx),
        ("counterexample_absent", cx_absent),
        ("stated", Value::Arr(shown)),
    ]);
    if word == NOT_ESTABLISHED {
        c.push(("gap_causes", Value::Arr(causes)));
    }
    if let Some(t) = turned_by {
        c.push(("turned_by", t));
    }
    // the claim's reading, copied from the grades document's item of its obligation; absent where there is none
    if let Some(r) = reading {
        c.push(("reading", r.clone()));
    }
    // the authority of the baseline the answer's word is bound to, copied from the line; absent where the word is not
    if let Some(a) = authority {
        c.push((AUTHORITY_KEY, a.clone()));
    }
    // the item of the row that decided the claim's answer, copied from the table's `answer_items`, whatever the
    // claim's word; absent where the table keys no item to that row. Read by nothing that decides
    if let Some(i) = answer_item {
        c.push(("answer_item", i.clone()));
    }
    // the interpreter item's member, where its reading turned the claim or named the release it was read at; each
    // text it copies from the answer (a file's path and set text) held to the copied bound first
    if let Some(a) = assumed {
        if let Some(Value::Arr(fs)) = a.get("files") {
            for f in fs {
                for k in ["path", "set"] {
                    if let Some(Value::Str(x)) = f.get(k) {
                        copied(x, &format!("assumed: {}", line.obligation_id))?;
                    }
                }
            }
        }
        c.push(("assumed", a));
    }
    // the assumed code's items, where a shape of the code the reader did not read bears on the claim; each file path
    // copied from the answer held to the copied bound first
    if let Some(a) = assumed_code {
        if let Value::Arr(items) = &a {
            for p in items.iter().filter_map(|i| i.get("places")).filter_map(|p| match p {
                Value::Arr(ps) => Some(ps),
                _ => None,
            }) {
                for x in p.iter().filter_map(|x| x.get(PATH_OPERAND)).filter_map(Value::as_str) {
                    if x.len() > COPIED_TEXT_MAX_BYTES {
                        return Err(refused(&format!(
                            "{TEXT_OVER_BOUND}: A file path in the code assumptions for obligation {} exceeds the 4,096-byte limit.",
                            line.obligation_id
                        )));
                    }
                }
            }
        }
        c.push((ASSUMED_CODE_MEMBER, a));
    }
    if let Some((premise, act)) = code_premise {
        c.push(("premise", text(&premise)));
        c.push(("act", text(&act)));
    }
    if let Some(p) = &line.pack {
        c.push((PACK_KEY, p.clone()));
    }
    Ok(obj(c))
}

/// A claim's word read as its reading: an assumed word (`ASSUMED_WORDS`, `ASSUMED_CODE_WORDS`) as the reading it is
/// written over, every other word as itself. Read where the walk, the basis and the record are decided; never where a
/// count is made.
fn plain(word: &str) -> &str {
    ASSUMED_WORDS.iter().chain(&ASSUMED_CODE_WORDS).find(|(w, _)| *w == word).map_or(word, |(_, r)| match r {
        crate::eval::words::Reading::Holds => HOLDS,
        _ => DISPROVEN,
    })
}

/// The `--looked` record's kinds not looked for, each with its place, in the record's order, where its form is exact:
/// an object of exactly `schema` (`LOOKED_SCHEMA`) and `places`, a list of objects of exactly `place` and `kinds`:
/// first the top (`.`), then each app root's place, a one-line text named once, each with `kinds` an object of
/// exactly the seven kinds read at a place (`PLACE_KINDS`); last, once, the reserved place `**` with `kinds` an object
/// of exactly the three container kinds (`CONTAINER_KINDS`); each kind `sent`, `absent` or `not_looked_for`. Where the
/// form is not exact: `Err(None)`; where the cause is a reserved place, `Err(Some(reason))`, the reason the list's
/// own for a place the record may not name (`RESERVED_PLACES`), or one of `RESERVED_HOLDS_PLACE_KIND` (one of the
/// seven at `**`) and `CONTAINER_ELSEWHERE` (a container kind at the top or an app root), these two ending with the
/// first such kind and its place as the record writes them. Each is a usage refusal of the words that take the flag,
/// nothing written.
pub fn looked_read(bytes: &[u8]) -> Result<Vec<(String, String)>, Option<String>> {
    let doc = json::parse_unique(bytes).map_err(|_| None)?;
    let m = exactly(&doc, &["schema", "places"]).ok_or(None)?;
    if json::get(m, "schema").and_then(Value::as_str) != Some(LOOKED_SCHEMA) {
        return Err(None);
    }
    let Some(Value::Arr(places)) = json::get(m, "places") else {
        return Err(None);
    };
    // the reserved places' refusals first, for every place, before any other fault of form is read: a place of the
    // list the record may not name (through the list), then the kinds at `**`
    let ending = |why: &str, kind: &str, place: &str| why.replace("{kind}", kind).replace("{place}", place);
    for p in places {
        let Some(place) = p.get("place").and_then(Value::as_str) else {
            continue;
        };
        if let Some(why) = RESERVED_PLACES.iter().find(|r| r.place == place).and_then(|r| r.in_record) {
            return Err(Some(why.to_string()));
        }
        let Some(Value::Obj(k)) = p.get("kinds") else {
            continue;
        };
        if place == RESERVED_PLACE {
            if let Some((x, _)) = k.iter().find(|(x, _)| PLACE_KINDS.contains(&x.as_str())) {
                return Err(Some(ending(RESERVED_HOLDS_PLACE_KIND, x, place)));
            }
        } else if let Some((x, _)) = k.iter().find(|(x, _)| CONTAINER_KINDS.contains(&x.as_str())) {
            return Err(Some(ending(CONTAINER_ELSEWHERE, x, place)));
        }
    }
    if places.len() < 2 {
        return Err(None);
    }
    let mut seen: Vec<&str> = Vec::new();
    let mut out: Vec<(String, String)> = Vec::new();
    for (n, p) in places.iter().enumerate() {
        let p = exactly(p, &["place", "kinds"]).ok_or(None)?;
        let place = json::get(p, "place").and_then(Value::as_str).ok_or(None)?;
        let last = n + 1 == places.len();
        if (n == 0) != (place == TOP) || last != (place == RESERVED_PLACE) || !sentence(place) || seen.contains(&place) {
            return Err(None);
        }
        seen.push(place);
        let kinds: &[&str] = if last { &CONTAINER_KINDS } else { &PLACE_KINDS };
        let k = exactly(json::get(p, "kinds").ok_or(None)?, kinds).ok_or(None)?;
        for kind in kinds {
            let w = json::get(k, kind).and_then(Value::as_str).ok_or(None)?;
            if !LOOKED_WORDS.contains(&w) {
                return Err(None);
            }
            if w == NOT_LOOKED_FOR {
                out.push((kind.to_string(), place.to_string()));
            }
        }
    }
    Ok(out)
}

/// WITH NO `--looked` RECORD HANDED, every kind at every place is not looked for: the seven kinds read at a place
/// (`PLACE_KINDS`) at the top (`.`) and then at each app root's place (the roots given, each trimmed of its leading
/// and trailing slashes; a root that is empty or `.` is the top, and a place named twice is named once), in that
/// order; then the three container kinds (`CONTAINER_KINDS`) once, at the reserved place `**`, never at `.` or an app
/// root. An app root whose text is a reserved place is refused with the list's reason (`RESERVED_PLACES`). The
/// claims word is handed no declaration, so it hands no roots (`None`): its places are the top, the reserved place
/// `app roots, not handed` (`ROOTS_NOT_HANDED`) and `**`; the check word hands its declaration's (`Some`, perhaps
/// none), each named by its own name, and never this place.
pub fn not_looked_with_no_record(app_roots: Option<&[String]>) -> Result<Vec<(String, String)>, &'static str> {
    let mut places: Vec<String> = vec![TOP.to_string()];
    let Some(app_roots) = app_roots else {
        places.push(ROOTS_NOT_HANDED.to_string());
        let mut out: Vec<(String, String)> = Vec::new();
        for p in &places {
            out.extend(PLACE_KINDS.iter().map(|k| (k.to_string(), p.clone())));
        }
        out.extend(CONTAINER_KINDS.iter().map(|k| (k.to_string(), RESERVED_PLACE.to_string())));
        return Ok(out);
    };
    for r in app_roots {
        let r = r.trim_matches('/');
        if let Some(x) = RESERVED_PLACES.iter().find(|x| x.place == r) {
            return Err(x.as_root);
        }
        let r = if r.is_empty() { TOP } else { r };
        if !places.iter().any(|p| p == r) {
            places.push(r.to_string());
        }
    }
    let mut out: Vec<(String, String)> = Vec::new();
    for p in &places {
        out.extend(PLACE_KINDS.iter().map(|k| (k.to_string(), p.clone())));
    }
    out.extend(CONTAINER_KINDS.iter().map(|k| (k.to_string(), RESERVED_PLACE.to_string())));
    Ok(out)
}

/// A release of three numbers.
type Rel = [u64; 3];
/// A set of releases as the files' reader writes it: a low bound (in it) and a high bound (not in it), each absent
/// where the set has none.
type Span = (Option<Rel>, Option<Rel>);

fn rel(s: &str) -> Option<Rel> {
    let p: Vec<&str> = s.split('.').collect();
    if p.len() != 3 {
        return None;
    }
    let mut r = [0u64; 3];
    for (i, x) in p.iter().enumerate() {
        if x.is_empty() || !x.bytes().all(|b| b.is_ascii_digit()) {
            return None;
        }
        r[i] = x.parse().ok()?;
    }
    Some(r)
}

/// A set text of the files' reader's one canonical form (kernel/src/pysyn/interpreter_files.rs: `>=A.B.C,<D.E.F`, a
/// side left out where the set has no bound there, the empty text every release); none for any other text.
fn span(s: &str) -> Option<Span> {
    if s.is_empty() {
        return Some((None, None));
    }
    let (lo, hi) = match s.split_once(',') {
        Some((l, h)) => (Some(l), Some(h)),
        None if s.starts_with(">=") => (Some(s), None),
        None => (None, Some(s)),
    };
    let lo = match lo {
        Some(l) => Some(rel(l.strip_prefix(">=")?)?),
        None => None,
    };
    let hi = match hi {
        Some(h) => Some(rel(h.strip_prefix('<')?)?),
        None => None,
    };
    Some((lo, hi))
}

/// Two sets' meet: the higher low bound and the lower high bound. Every set of the reader's forms is ONE interval of
/// releases, so sets on a line meet two by two where they meet as a whole; a form that makes a set of more than one
/// interval looks at this rule again.
fn meet(a: Span, b: Span) -> Span {
    let lo = match (a.0, b.0) {
        (Some(x), Some(y)) => Some(x.max(y)),
        (x, y) => x.or(y),
    };
    let hi = match (a.1, b.1) {
        (Some(x), Some(y)) => Some(x.min(y)),
        (x, y) => x.or(y),
    };
    (lo, hi)
}

fn empty(s: Span) -> bool {
    matches!(s, (Some(l), Some(h)) if l >= h)
}

fn within(r: Rel, s: Span) -> bool {
    s.0.is_none_or(|l| r >= l) && s.1.is_none_or(|h| r < h)
}

/// What the interpreter item's reading gives where the declaration's member is absent: a turn, with its reason, its
/// work and the member `assumed`; or the one release named, with the member.
enum Interp {
    Turn { reason: &'static str, work: String, assumed: Value },
    Named { release: String, assumed: Value },
}

/// The construct a fact's values name, where it is a gap.
fn construct_of(f: &Value) -> Option<&str> {
    f.get("values").and_then(|v| v.get("construct")).and_then(Value::as_str)
}

/// THE INTERPRETER ITEM WHERE THE DECLARATION'S MEMBER IS ABSENT, read only where `--premise-floor` is asked: an
/// item of the subject `interpreter.release` on the declared release's kind, held at no text, where the answer holds
/// no fact of that kind and no gap of its construct (where the member IS stated, today's reading stands). In order:
/// (b) a gap of the files' reader, or a set text off its form: `interpreter_form_not_read`, the work naming the first
/// such file in path order; (c) any kind at any place not looked for (with no record handed, every kind at every place):
/// `interpreter_files_not_looked_at`, the member naming the kinds at their places; (d) the files' sets intersected,
/// empty: `interpreter_files_disagree`, the work naming the first disjoint pair in path order; no file: every release
/// ("none stated"); (e) of the releases at which every premise the item names has a record (the texts each
/// premise's footing lists under the subject; an item with a text: that text), those in the meet; none:
/// `interpreter_set_excludes_read_releases`; else the read release (the item's text, else `READ_RELEASE`) where it is
/// among them, else the highest, NAMED. The member: `subject`, `text` (the release named, or null), `grade`
/// (`assumed`), `basis` (`none_stated` where no file is read, else `files`), `files` (each file read, its path and set
/// text, null for a file not read, in path order) and `not_looked_at` (the kinds, at their places).
fn interpreter_reading(
    item: &Item,
    held: &Option<String>,
    facts: &AnswerFacts<'_>,
    print: &[Entry],
    looked: Option<&[(String, String)]>,
) -> Option<Interp> {
    if item.subject != INTERPRETER_SUBJECT || item.release.kind != DECLARED_KIND || held.is_some() {
        return None;
    }
    if !facts.of_kind(DECLARED_KIND).is_empty() || facts.all.iter().any(|f| construct_of(f) == Some(DECLARED_GAP))
    {
        return None;
    }
    let mut files: Vec<(String, Option<String>)> = Vec::new();
    for f in facts.of_kind(FILE_KIND) {
        if construct_of(f).is_some() || f.get("status").and_then(Value::as_str) != Some("known") {
            continue;
        }
        if let (Some(p), Some(s)) = (value_text(f, "file"), value_text(f, "set")) {
            files.push((p, Some(s)));
        }
    }
    for f in facts.all.iter().filter(|f| construct_of(f) == Some(FILE_GAP)) {
        files.push((value_text(f, "file").or_else(|| value_text(f, "path")).unwrap_or_default(), None));
    }
    files.sort();
    // the kinds not looked for at their places: the record's where one is handed, else every kind at every place
    // the caller knows (`not_looked_with_no_record`; with no roots handed, the places `.`, `app roots, not handed` and
    // `**`, as `RESERVED_PLACES` says)
    let not_looked: Vec<(String, String)> = match looked {
        Some(l) => l.to_vec(),
        None => not_looked_with_no_record(None).unwrap_or_default(),
    };
    let basis = if files.is_empty() { "none_stated" } else { "files" };
    // THE MEMBER's PLACES, as `not_looked_at` names them (each kind beside its place):
    // - "." is the top of the repository: a kind there is the file of that name directly inside the top;
    // - an app root's place is the root's text as the declaration's `app_roots` holds it, trimmed of its slashes: a
    //   kind there is the file of that name directly inside that folder, nothing deeper;
    // - "**" is every depth of the repository at once, the RESERVED place of the three container kinds alone, which
    //   the files' maker reads at every depth: named there once, never at "." or an app root (`RESERVED_PLACE`);
    // - "app roots, not handed" is the app roots where none is handed, RESERVED too: written by the claims word alone,
    //   which is handed no declaration; a kind there is the file of that name directly inside any app root
    //   (`ROOTS_NOT_HANDED`).
    let member = |t: Option<&str>| {
        obj(vec![
            ("subject", text(INTERPRETER_SUBJECT)),
            ("text", t.map(text).unwrap_or(Value::Null)),
            ("grade", text("assumed")),
            ("basis", text(basis)),
            (
                "files",
                Value::Arr(
                    files
                        .iter()
                        .map(|(p, s)| obj(vec![("path", text(p)), ("set", s.as_deref().map(text).unwrap_or(Value::Null))]))
                        .collect(),
                ),
            ),
            (
                "not_looked_at",
                Value::Arr(not_looked.iter().map(|(k, p)| obj(vec![("kind", text(k)), ("place", text(p))])).collect()),
            ),
        ])
    };
    let turn = |reason: &'static str, work: String| Some(Interp::Turn { reason, work, assumed: member(None) });
    // (b) a file not read, or a set off its form
    let mut spans: Vec<(&str, Span)> = Vec::new();
    for (p, s) in &files {
        match s.as_deref().and_then(span) {
            Some(x) => spans.push((p, x)),
            None => return turn(INTERPRETER_FORM_NOT_READ, WORK_FORM_NOT_READ.replace("{file}", p)),
        }
    }
    // (c) a kind at a place not looked for
    if !not_looked.is_empty() {
        return turn(INTERPRETER_FILES_NOT_LOOKED_AT, WORK_NOT_LOOKED_AT.to_string());
    }
    // (d) the sets intersected
    let whole = spans.iter().fold((None, None), |acc, (_, x)| meet(acc, *x));
    if empty(whole) {
        for (i, (a, x)) in spans.iter().enumerate() {
            if let Some((b, _)) = spans[i + 1..].iter().find(|(_, y)| empty(meet(*x, *y))) {
                return turn(INTERPRETER_FILES_DISAGREE, WORK_DISAGREE.replace("{a}", a).replace("{b}", b));
            }
        }
    }
    // (e) the releases with a record, in the meet
    let listed: Vec<String> = match &item.text {
        Some(t) => vec![t.clone()],
        None => {
            let lists: Vec<Option<&Vec<String>>> = item
                .premises
                .iter()
                .map(|p| {
                    print
                        .iter()
                        .find(|e| &e.id == p)
                        .and_then(|e| e.under.as_ref())
                        .and_then(|u| u.iter().find(|(s, _)| *s == item.subject))
                        .map(|(_, l)| l)
                })
                .collect();
            match lists.first() {
                Some(Some(first)) if lists.iter().all(Option::is_some) => first
                    .iter()
                    .filter(|t| lists.iter().flatten().all(|l| l.contains(t)))
                    .cloned()
                    .collect(),
                _ => Vec::new(),
            }
        }
    };
    let ok: Vec<(Rel, &String)> = listed.iter().filter_map(|t| rel(t).filter(|r| within(*r, whole)).map(|r| (r, t))).collect();
    let read = item.text.as_deref().unwrap_or(READ_RELEASE);
    let named = match ok.iter().find(|(_, t)| t.as_str() == read).or_else(|| ok.iter().max_by_key(|(r, _)| *r)) {
        Some((_, t)) => (*t).clone(),
        None => return turn(INTERPRETER_SET_EXCLUDES_READ_RELEASES, WORK_EXCLUDES.to_string()),
    };
    Some(Interp::Named { assumed: member(Some(&named)), release: named })
}

/// The interpreter item's turn laid on a claim `footed` turned at that item today (premise_unfooted, held at no
/// text, no premise): its own reason, its work and the member. Every other claim as it stands.
fn printable_ascii(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| (0x20..=0x7e).contains(&b))
}

fn packages_of_release(r: &Release) -> Vec<&str> {
    match &r.at {
        Some(w) if w.operand == "package" => vec![w.text.as_str()],
        Some(w) if w.operand == "primary_library" => w.text.split('.').filter(|s| !s.is_empty()).collect(),
        _ if r.kind == "flask.guard_basis" && r.operand == "flask_release" => vec!["flask"],
        _ => Vec::new(),
    }
}

/// Format a bounded printable-ASCII work sentence for a pinned-package declaration-vs-lock disagreement.
fn disagreement_work_sentence(pkg: Option<&str>, field: Option<&str>) -> String {
    let parsed = field.and_then(|raw| json::parse_unique(raw.as_bytes()).ok());
    let str_of = |key: &str| parsed.as_ref().and_then(|v| v.get(key)).and_then(Value::as_str);
    if let Some(p) = pkg.filter(|p| printable_ascii(p)) {
        if let (Some(lock), Some(loc)) = (
            str_of("lock").filter(|s| printable_ascii(s)),
            str_of("locator").filter(|s| printable_ascii(s)),
        ) {
            if let Some(decl) = str_of("declared").filter(|s| printable_ascii(s)) {
                let full = format!("Declared release {decl} for {p} disagrees with lock line {lock} at {loc}.");
                if full.len() <= WORK_DISAGREES_MAX_BYTES {
                    return full;
                }
            }
            let mid = format!("Declared release for {p} disagrees with lock line {lock} at {loc}.");
            if mid.len() <= WORK_DISAGREES_MAX_BYTES {
                return mid;
            }
        }
        let short = format!("Declared release for {p} disagrees with lock line.");
        if short.len() <= WORK_DISAGREES_MAX_BYTES {
            return short;
        }
    }
    "Declared release disagrees with lock line.".to_string()
}

/// Attach a `pysyn.pinned_package_version_disagrees` gap, its exact five-member cause, and bounded ASCII `work`
/// sentence when `footed` turned a claim to `premise_unfooted` because a package release slot or `under` item held no
/// text due to a declaration-vs-lock version disagreement.
fn pinned_package_disagreement(
    facts: &AnswerFacts,
    slot: &Slot,
    under: &[(&Item, Option<String>)],
    said: &mut Said,
) {
    if said.reason != Some(PREMISE_UNFOOTED) || !matches!(said.premise_id, Value::Null) || !said.gaps.is_empty() {
        return;
    }
    let pkgs: Vec<&str> = match slot {
        Some((r, None, _)) => packages_of_release(r),
        _ => match said.turned_by.as_ref().and_then(|by| by.get("subject")).and_then(Value::as_str) {
            Some(subj) => under
                .iter()
                .find(|(item, held)| item.subject == subj && held.is_none())
                .map(|(item, _)| packages_of_release(&item.release))
                .unwrap_or_default(),
            None => Vec::new(),
        },
    };
    attach_pinned_package_disagreement(facts, &pkgs, said);
}

/// Explain a missing package release using the pin reader's exact disagreement evidence.
fn attach_pinned_package_disagreement(facts: &AnswerFacts, pkgs: &[&str], said: &mut Said) {
    if pkgs.is_empty() {
        return;
    }
    let mut hits: Vec<(&str, &Value)> = facts
        .of_kind("syn.gap")
        .iter()
        .copied()
        .filter_map(|f| {
            if f.get("status").and_then(Value::as_str) != Some("known") {
                return None;
            }
            let id = f.get("id").and_then(Value::as_str)?;
            let v = f.get("values")?;
            if v.get("construct").and_then(Value::as_str) != Some(PINNED_PACKAGE_DISAGREES)
                || v.get("withholds_kind").and_then(Value::as_str) != Some("pysyn.pinned_package")
            {
                return None;
            }
            let name = v.get("withholds_name").and_then(Value::as_str)?;
            pkgs.contains(&name).then_some((id, v))
        })
        .collect();
    if hits.is_empty() {
        return;
    }
    hits.sort_by(|a, b| a.0.cmp(b.0));
    let mut seen_causes: std::collections::BTreeSet<Vec<u8>> = std::collections::BTreeSet::new();
    for (id, v) in &hits {
        if !said.gaps.iter().any(|g| g == id) {
            said.gaps.push((*id).to_string());
        }
        let cause = obj(vec![
            ("construct", text(PINNED_PACKAGE_DISAGREES)),
            ("withholds_kind", text("pysyn.pinned_package")),
            ("reason", text(GAP)),
            ("cap", v.get("cap").cloned().unwrap_or(Value::Null)),
            ("ground_outcome", Value::Null),
        ]);
        if seen_causes.insert(json::canonical(&cause)) {
            said.causes.push(cause);
        }
    }
    let (_, first_v) = hits[0];
    let sentence = disagreement_work_sentence(
        first_v.get("withholds_name").and_then(Value::as_str),
        first_v.get("withholds_field").and_then(Value::as_str),
    );
    said.work = text(&sentence);
}

fn interpreter_turn<'a>(
    word: &'a str,
    said: Said<'a>,
    under: &[(&Item, Option<String>)],
    interps: &[Option<Interp>],
) -> (&'a str, Said<'a>) {
    if said.reason != Some(PREMISE_UNFOOTED) || !matches!(said.premise_id, Value::Null) {
        return (word, said);
    }
    let Some(by) = said.turned_by.as_ref() else {
        return (word, said);
    };
    let hit = under.iter().zip(interps).find_map(|((i, _), x)| match x {
        Some(Interp::Turn { reason, work, assumed })
            if by.get("subject").and_then(Value::as_str) == Some(i.subject.as_str())
                && by.get("kind").and_then(Value::as_str) == Some(i.release.kind.as_str())
                && matches!(by.get("held"), Some(Value::Null)) =>
        {
            Some((*reason, work.clone(), assumed.clone()))
        }
        _ => None,
    });
    match hit {
        Some((reason, work, assumed)) => {
            (word, Said { reason: Some(reason), work: text(&work), assumed: Some(assumed), ..said })
        }
        None => (word, said),
    }
}

/// The release named laid on a claim that holds or reads disproven where an item it rests on was read at it: under
/// `general` the claim's own assumed word (never the plain word) with the member; under `strict` not established,
/// `interpreter_not_stated`, turned by the item, with the member. Every other claim as it stands.
fn interpreter_assumed<'a>(
    word: &'a str,
    said: Said<'a>,
    rested_on: &[String],
    under: &[(&Item, Option<String>)],
    interps: &[Option<Interp>],
    strict: bool,
) -> (&'a str, Said<'a>) {
    if word != HOLDS && word != DISPROVEN {
        return (word, said);
    }
    let hit = under.iter().zip(interps).find_map(|((i, _), x)| match x {
        Some(Interp::Named { assumed, .. }) if i.text.is_some() || i.premises.iter().any(|p| rested_on.contains(p)) => {
            Some((*i, assumed.clone()))
        }
        _ => None,
    });
    let Some((item, assumed)) = hit else {
        return (word, said);
    };
    if strict {
        let by = turned_by(Some(&item.subject), &item.release, item.text.as_deref(), None);
        let rested_on = said.rested_on;
        return (
            NOT_ESTABLISHED,
            Said {
                rested_on,
                premise_id: Value::Null,
                work: text(WORK_NOT_STATED),
                turned_by: Some(by),
                assumed: Some(assumed),
                ..Said::reason(Some(INTERPRETER_NOT_STATED))
            },
        );
    }
    let w = if word == HOLDS { HOLDS_ASSUMED } else { DISPROVEN_ASSUMED };
    (w, Said { assumed: Some(assumed), ..said })
}

/// On an explicitly enabled line, describe what remains when independent footing is
/// missing. The original premise, work, and decision are preserved. Only source
/// conditions reached through actual deciders are added to that premise's evidence.
fn explain_unfooted(line: &Line, said: &mut Said, print: &[Entry], items: impl FnOnce() -> Option<Value>) {
    if !line.explain_unfooted || said.reason != Some(PREMISE_UNFOOTED) {
        return;
    }
    let Some(id) = said.premise_id.as_str() else { return };
    let Some(entry) = print.iter().find(|entry| entry.id == id) else { return };
    if let Some(Value::Arr(limits)) = entry.whole.get("limit_items") {
        for limit in limits {
            if let (Some(missing), Some(work)) = (
                limit.get("not_established").and_then(Value::as_str).filter(|v| sentence(v)),
                limit.get("work").and_then(Value::as_str).filter(|v| sentence(v)),
            ) {
                said.causes.push(obj(vec![("premise_id", text(id)), ("missing", text(missing)), ("work", text(work))]));
            }
        }
    }
    if let Some(Value::Arr(items)) = items() {
        for item in items {
            if item.get("bearing").and_then(Value::as_str) == Some(BEARING_DECIDER) {
                said.causes.push(obj(vec![("premise_id", text(id)), ("pending_source_condition", item)]));
            }
        }
    }
}

/// The assumed code laid on a claim (THE ASSUMED CODE, above), after `interpreter_assumed`: where the claim holds or
/// reads disproven and `items` (`shape_items`, asked only here) names a class, under `general` (the default) the
/// claim's own assumed-code word with the member; under `strict` (`general` false) not established,
/// `assumed_code_not_read`, the closers as its work, its premises kept, no premise named, with the member. Where the
/// interpreter's word stands (its assumed word, or `interpreter_not_stated`), that word and all else stand and the
/// member rides beside. Every other claim as it stands, and `items` is not asked: no refusal becomes an assumption.
fn shape_assumed<'a>(
    word: &'a str,
    said: Said<'a>,
    general: bool,
    items: impl FnOnce() -> Option<Value>,
) -> (&'a str, Said<'a>) {
    let decided = word == HOLDS || word == DISPROVEN;
    let beside = ASSUMED_WORDS.iter().any(|(w, _)| *w == word)
        || (word == NOT_ESTABLISHED && said.reason == Some(INTERPRETER_NOT_STATED));
    if !decided && !beside {
        return (word, said);
    }
    let Some(items) = items() else {
        return (word, said);
    };
    if beside {
        return (word, Said { assumed_code: Some(items), ..said });
    }
    if general {
        let w = if word == HOLDS { HOLDS_ASSUMED_CODE } else { DISPROVEN_ASSUMED_CODE };
        return (w, Said { assumed_code: Some(items), ..said });
    }
    let closers: Vec<Value> = match &items {
        Value::Arr(a) => a.iter().filter_map(|i| i.get("closer").cloned()).collect(),
        _ => Vec::new(),
    };
    let rested_on = said.rested_on;
    (
        NOT_ESTABLISHED,
        Said {
            rested_on,
            premise_id: Value::Null,
            work: Value::Arr(closers),
            assumed: said.assumed,
            assumed_code: Some(items),
            ..Said::reason(Some(ASSUMED_CODE_NOT_READ))
        },
    )
}

/// The claims document's bytes: every input read and held, one claim for every line of the table, in its order; the
/// vocabulary list, where one is handed, read only for what withheld a list.
pub fn run(answer: &[u8], table: &[u8], footings: &[u8], kinds: Option<&KindList>) -> Result<Vec<u8>, String> {
    run_with_records(answer, table, footings, kinds, &[])
}

/// The claims document's bytes with the model-word records handed in and no reading grades document.
pub fn run_with_records(
    answer: &[u8],
    table: &[u8],
    footings: &[u8],
    kinds: Option<&KindList>,
    records: &[Vec<u8>],
) -> Result<Vec<u8>, String> {
    run_with_readings(answer, table, footings, kinds, records, None, None)
}

/// The claims document's bytes with the model-word records handed in (`--model-word`), each file's bytes in the flags'
/// order, the reading grades document where one is handed (`--reading-grades`) and the least grade asked
/// (`--reading-floor`, one `reading_floor_ok` holds; none is `read`); `run` hands none of them, and with none every
/// document is the one `run` writes.
pub fn run_with_readings(
    answer: &[u8],
    table: &[u8],
    footings: &[u8],
    kinds: Option<&KindList>,
    records: &[Vec<u8>],
    grades: Option<&[u8]>,
    floor: Option<&str>,
) -> Result<Vec<u8>, String> {
    run_with_floor(answer, table, footings, kinds, records, grades, floor, None)
}

/// Whether a word may be asked as the premise floor (`--premise-floor`): `general` or `strict`, and no other.
pub fn premise_floor_ok(word: &str) -> bool {
    word == PREMISE_GENERAL || word == PREMISE_STRICT
}

/// An entry of the print read under `strict`: a `meets-genesis` entry is read as the footing tool reads
/// `genesis-refused` under a floor whose genesis is refused (its `meets_floor` false, its work that word's own
/// sentence, `WORK_GENESIS_REFUSED`), in the entry as read and in its own copy alike; every other entry is as read.
fn strict_entry(mut e: Entry) -> Entry {
    if !meets_genesis(&e) {
        return e;
    }
    e.meets_floor = false;
    e.work = text(WORK_GENESIS_REFUSED);
    if let Value::Obj(m) = &mut e.whole {
        for (k, v) in m.iter_mut() {
            match k.as_str() {
                "why" => *v = text(GENESIS_REFUSED),
                "meets_floor" => *v = Value::Bool(false),
                "work" => *v = text(WORK_GENESIS_REFUSED),
                _ => {}
            }
        }
    }
    e
}

/// The claims document's bytes as `run_with_readings` writes them, with the premise floor asked (`--premise-floor`,
/// one `premise_floor_ok` holds) or none (which defaults to `general`, `PREMISE_GENERAL`). Under `strict` each
/// `meets-genesis` entry of the print is read as `genesis-refused` (`strict_entry`). Every document carries
/// `premise_floor`, the effective word, its schema word `SCHEMA_FLOORED`, and in its counts the two assumed words,
/// each apart and never inside holds or disproven. THE ASSUMED CODE (above) is read where the table carries
/// `assumed_shapes`: under `general` (including omitted floor) its two words, under `strict` `assumed_code_not_read`;
/// a table without the member carries no assumed-code counts or items.
#[allow(clippy::too_many_arguments)]
pub fn run_with_floor(
    answer: &[u8],
    table: &[u8],
    footings: &[u8],
    kinds: Option<&KindList>,
    records: &[Vec<u8>],
    grades: Option<&[u8]>,
    floor: Option<&str>,
    premise_floor: Option<&str>,
) -> Result<Vec<u8>, String> {
    run_with_looked(answer, table, footings, kinds, records, grades, floor, premise_floor, None)
}

/// The claims document's bytes as `run_with_floor` writes them, with the `--looked` record's kinds not looked for at
/// their places (`looked_read`), where one is handed. Where no premise floor is given (`None`), the effective floor is
/// `general` (`PREMISE_GENERAL`): an interpreter item whose declaration member is absent is always read by
/// `interpreter_reading`, and with no record handed every kind at every place the caller knows is not looked for
/// (`not_looked_with_no_record`).
#[allow(clippy::too_many_arguments)]
pub fn run_with_looked(
    answer: &[u8],
    table: &[u8],
    footings: &[u8],
    kinds: Option<&KindList>,
    records: &[Vec<u8>],
    grades: Option<&[u8]>,
    floor: Option<&str>,
    premise_floor: Option<&str>,
    looked: Option<&[(String, String)]>,
) -> Result<Vec<u8>, String> {
    run_with_answer(AnswerSource::Bytes(answer), table, footings, kinds, records, grades, floor, premise_floor, looked)
}

pub(crate) enum AnswerSource<'a> {
    Bytes(&'a [u8]),
    Generated(&'a BoundAnswer),
}

#[allow(clippy::too_many_arguments)]
pub(crate) fn run_with_answer(
    answer: AnswerSource<'_>,
    table: &[u8],
    footings: &[u8],
    kinds: Option<&KindList>,
    records: &[Vec<u8>],
    grades: Option<&[u8]>,
    floor: Option<&str>,
    premise_floor: Option<&str>,
    looked: Option<&[(String, String)]>,
) -> Result<Vec<u8>, String> {
    let t = load_table(table)?;
    let records = load_records(records, &t)?;
    // the reading grades document's form, its obligations and its tools against the table's list, before the answer
    let grades = match grades {
        Some(b) => Some(load_grades(b, &t.lines, t.reading_tools.as_deref())?),
        None => None,
    };
    let (floor, premise_floor) = (floor.unwrap_or(DEFAULT_READING_FLOOR), premise_floor.unwrap_or(PREMISE_GENERAL));
    let item_of = |ob: &str| grades.as_ref().and_then(|g| g.items.iter().find(|i| i.obligation_id == ob));
    let answer = match answer {
        AnswerSource::Bytes(bytes) => Cow::Owned(json::parse_unique(bytes).map_err(|_| refused("answer_malformed"))?),
        AnswerSource::Generated(doc) => Cow::Borrowed(doc.document()),
    };
    let (facts, readings, answer_declaration) = load_answer(&answer)?;
    let facts = &facts;
    // THE BINDING: a grades document is copied onto the claims only where it and the answer carry the sum of one
    // declaration's bytes; the two members alone are compared, nothing a caller says
    if let Some(g) = &grades {
        if answer_declaration != Some(g.declaration_sha256.as_str()) {
            return Err(refused(GRADES_DECLARATION_DIFFERS));
        }
    }
    let (print, shared) = load_print(footings)?;
    let print: Vec<Entry> = match premise_floor {
        PREMISE_STRICT => print.into_iter().map(strict_entry).collect(),
        _ => print,
    };
    // every premise a line names, in either list, is one the print holds
    for line in &t.lines {
        for p in line.premise_ids.iter().chain(&line.disproven_premise_ids) {
            if !print.iter().any(|e| &e.id == p) {
                return Err(refused(&format!("footing_absent: {p}")));
            }
        }
    }
    // every tool a reading names joins its claim's premises: each is one the print holds, else the same refusal
    for g in grades.iter().flat_map(|g| &g.items).filter(|g| g.grade != PARSED) {
        for p in &g.tools {
            if !print.iter().any(|e| &e.id == p) {
                return Err(refused(&format!("footing_absent: {p}")));
            }
        }
    }
    // each line's two lists, with its claim's reading's tools joined where its grade is not `parsed`
    let joined: Vec<(Vec<String>, Vec<String>)> = t
        .lines
        .iter()
        .map(|l| {
            let g = item_of(&l.obligation_id);
            (with_tools(&l.premise_ids, g), with_tools(&l.disproven_premise_ids, g))
        })
        .collect();
    // the release texts: asked of the document only for a slot the table or a line names, and for each item
    let release: Option<Option<String>> = t.release.as_ref().map(|r| release_text(facts, r));
    let own: Vec<Option<Option<String>>> =
        t.lines.iter().map(|l| l.release.as_ref().map(|r| release_text(facts, r))).collect();
    let under: Vec<(&Item, Option<String>)> = t.under.iter().map(|i| (i, release_text(facts, &i.release))).collect();
    // the interpreter item's reading where the declaration's member is absent (at both floors, general by default);
    // the items as `footed` reads them: an item whose release is named, held at it; every other as the document holds it
    let interps: Vec<Option<Interp>> = under
        .iter()
        .map(|(i, h)| interpreter_reading(i, h, facts, &print, looked))
        .collect();
    let read_under: Vec<(&Item, Option<String>)> = under
        .iter()
        .zip(&interps)
        .map(|((i, h), x)| match x {
            Some(Interp::Named { release, .. }) => (*i, Some(release.clone())),
            _ => (*i, h.clone()),
        })
        .collect();
    let strict = premise_floor == PREMISE_STRICT;
    // the assumed code: the facts of the table's member's kind, each held, before any line is read; where the table
    // carries the member and the document holds such a fact, what the walk reads is read here, for every line
    let shapes: Vec<ShapeFact> = match &t.assumed_shapes {
        Some(s) => shape_facts(facts, s)?,
        None => Vec::new(),
    };
    let shape_ix = if shapes.is_empty() { None } else { Some(deciders_index(facts.all, readings)?) };
    let general = premise_floor == PREMISE_GENERAL;
    let items_of = |id: Option<&str>, line: &Line, rested_on: &[String]| match &t.assumed_shapes {
        Some(s) if !shapes.is_empty() => {
            let extra = footing_facts(facts, &t, line, &under, &interps, rested_on);
            shape_items(s, &shapes, shape_ix.as_ref(), id, &extra)
        }
        _ => None,
    };
    // each line read whole, in the table's order
    // each line as read: its word, what it says, its answer's id, the word its answer's own fact binds to an
    // authority and the word that fact carries where the table asks it
    let label = GENESIS_LABEL;
    let mut tried: Vec<Option<(&str, Said, Option<&str>, Option<&str>, Option<&str>)>> = Vec::new();
    // beside each line tried, the item of the row that decided its answer, where the table keys one to that row: the
    // line's answer rule and the word of its known answer fact, as `known_word` reads it; none on every other line
    let mut answer_items: Vec<Option<&Value>> = Vec::new();
    for (n, line) in t.lines.iter().enumerate() {
        // A no-case answer skips the release variants of its own source. An independent source still gets a reading.
        if t.lines[..n].iter().zip(&tried).any(|(l, r)| {
            l.obligation_id == line.obligation_id
                && l.answer_kind == line.answer_kind
                && r.as_ref().is_some_and(|(_, s, _, _, _)| s.reason == Some(NO_CASE))
        }) {
            tried.push(None);
            answer_items.push(None);
            continue;
        }
        let read = match &line.answer_kind {
            None => None,
            Some(kind) => {
                Some(read_answer(facts, readings, line, kind, &t.word_readings, kinds, t.no_case.as_ref())?)
            }
        };
        // the fact the answer was read from, handed to the reading's turn below; the word bound to an authority, read
        // from that fact; a line whose answer's word is bound carries an authority, else the table is refused
        let fact = read.as_ref().and_then(|(_, _, f)| *f);
        let bound = fact.and_then(|f| authority_word(f, &t.authority_words));
        // the word the claim carries where the table asks every claim of a known answer to carry it: read from the
        // same fact, as `authority_word` reads it; none where the table does not ask, or the answer is not known
        let carried = fact.filter(|_| t.answer_words_carried).and_then(known_word);
        let keyed = fact.and_then(known_word).and_then(|w| {
            t.answer_items
                .iter()
                .find(|r| line.answer_rule.as_deref() == Some(r.rule_id.as_str()) && r.word == w)
                .map(|r| &r.item)
        });
        answer_items.push(keyed);
        let read = read.map(|(r, id, _)| (r, id));
        if bound.is_some() && line.authority.is_none() {
            return Err(refused(&format!("authority_missing: {}", line.obligation_id)));
        }
        // the line's slot, taken only where the answer read holds or disproven
        let slot = || -> Slot {
            match (&line.release, &own[n], &t.release, &release) {
                (Some(r), Some(held), _, _) => Some((r, held.clone(), true)),
                (None, _, Some(r), Some(held)) => Some((r, held.clone(), false)),
                _ => None,
            }
        };
        let (word, said, id) = match read {
            None => (NOT_ESTABLISHED, Said::reason(Some(UNIT_NOT_BUILT)), None),
            Some(read) => match read {
                (Read::NoCase { word, work }, id) => {
                    let said = Said { answer_word: text(&word), work: text(&work), ..Said::reason(Some(NO_CASE)) };
                    (NOT_ESTABLISHED, said, id)
                }
                // the footing rule over the line's list and its reading's tools, then the reading's turn
                (Read::Holds, id) => {
                    let line_slot = slot();
                    let (w, mut said) = footed(HOLDS, &joined[n].0, &print, &line_slot, &read_under, label, t.reading_tools.as_deref().unwrap_or(&[]));
                    pinned_package_disagreement(facts, &line_slot, &read_under, &mut said);
                    let (w, said) = interpreter_turn(w, said, &under, &interps);
                    let (w, said) = reading_turn(w, said, item_of(&line.obligation_id), floor, fact, &line.obligation_id)?;
                    let (w, said) = interpreter_assumed(w, said, &joined[n].0, &under, &interps, strict);
                    let (w, mut said) = shape_assumed(w, said, general, || items_of(id, line, &joined[n].0));
                    explain_unfooted(line, &mut said, &print, || items_of(id, line, &joined[n].0));
                    (w, said, id)
                }
                (Read::Disproven, id) => {
                    let line_slot = slot();
                    let (w, mut said) = footed(DISPROVEN, &joined[n].1, &print, &line_slot, &read_under, label, t.reading_tools.as_deref().unwrap_or(&[]));
                    pinned_package_disagreement(facts, &line_slot, &read_under, &mut said);
                    let (w, said) = interpreter_turn(w, said, &under, &interps);
                    let (w, said) = reading_turn(w, said, item_of(&line.obligation_id), floor, fact, &line.obligation_id)?;
                    let (w, said) = interpreter_assumed(w, said, &joined[n].1, &under, &interps, strict);
                    let (w, mut said) = shape_assumed(w, said, general, || items_of(id, line, &joined[n].1));
                    explain_unfooted(line, &mut said, &print, || items_of(id, line, &joined[n].1));
                    (w, said, id)
                }
                (Read::Word(w), Some(id))
                    if w == "external_guard"
                        && t.profile_id == "javascript/express" && line.obligation_id == "EXPRESS-AUTH-1"
                        && line.answer_rule.as_deref() == Some("express_guard_word") =>
                {
                    let subject = express_guard_premise(facts.all, readings, id)?;
                    let withheld = || Said {
                        answer_word: text(&w),
                        work: subject.as_ref().map_or(Value::Null, |(_, act)| text(act)),
                        ..Said::reason(Some(ANSWER_WORD))
                    };
                    if strict || subject.is_none() {
                        (NOT_ESTABLISHED, withheld(), Some(id))
                    } else {
                        let line_slot = slot();
                        let (base, mut said) = footed(HOLDS, &joined[n].0, &print, &line_slot, &read_under, label, t.reading_tools.as_deref().unwrap_or(&[]));
                        pinned_package_disagreement(facts, &line_slot, &read_under, &mut said);
                        let (base, said) = interpreter_turn(base, said, &under, &interps);
                        let (base, said) =
                            reading_turn(base, said, item_of(&line.obligation_id), floor, fact, &line.obligation_id)?;
                        if base == HOLDS {
                            (HOLDS_ASSUMED_CODE, Said { code_premise: subject, answer_word: text(&w), ..said }, Some(id))
                        } else {
                            (base, said, Some(id))
                        }
                    }
                }
                (Read::Word(w), id) => {
                    let mut said = Said { answer_word: text(&w), ..Said::reason(Some(ANSWER_WORD)) };
                    // The principal reader can stop before yielding a judged word when the
                    // Django pin disagrees. Its missing release still has a source gap.
                    if w == "walk_not_read"
                        && t.profile_id == "python/django"
                        && line.obligation_id == "IDENT-6"
                        && line.answer_rule.as_deref() == Some("django_principal_read")
                        && let Some((release, None, _)) = slot()
                    {
                        attach_pinned_package_disagreement(facts, &packages_of_release(release), &mut said);
                        if !said.causes.is_empty() {
                            said.reason = Some(PREMISE_UNFOOTED);
                            if !t.answer_words_carried {
                                said.answer_word = Value::Null;
                            }
                        }
                    }
                    (NOT_ESTABLISHED, said, id)
                }
                (Read::Uncertain { gaps, causes, reason, answer_reason }, id) => {
                    (NOT_ESTABLISHED, Said { gaps, causes, answer_reason, ..Said::reason(Some(reason)) }, id)
                }
            },
        };
        tried.push(Some((word, said, id, bound, carried)));
    }
    // what the walk reads of the answer document, read only where some line reads disproven (read already where the
    // assumed code asked it)
    let ix = match shape_ix {
        Some(ix) => Some(ix),
        None if tried.iter().flatten().any(|(w, _, _, _, _)| plain(w) == DISPROVEN) => {
            Some(deciders_index(facts.all, readings)?)
        }
        None => None,
    };
    let mut claims: Vec<Value> = Vec::new();
    let mut words: Vec<&str> = Vec::new();
    let mut reasons: Vec<String> = Vec::new();
    let mut causes_all: Vec<Value> = Vec::new();
    let mut cause_keys = HashSet::new();
    let mut findings: Vec<Value> = Vec::new();
    let stamp = stamp_sum(&answer);
    // one claim an obligation, at its first line's place: the first of its lines, in the table's order, that stands
    // (reads holds, disproven or an assumed word), else the first its reading turned (`reading_below_asked` or `read_back_unchecked`), else the
    // first turned with `assumed_code_not_read`, else the first turned with `interpreter_not_stated` carrying
    // `assumed_code`, else the first that was tried and whose own slot the answer holds a text for (its own release,
    // as `footed` reads it; a line left untried is never picked), else its first line as that line was read
    for (n, line) in t.lines.iter().enumerate() {
        if t.lines[..n].iter().any(|l| l.obligation_id == line.obligation_id) {
            continue;
        }
        let stands = |m: &usize| {
            t.lines[*m].obligation_id == line.obligation_id
                && tried[*m].as_ref().is_some_and(|(w, _, _, _, _)| *w != NOT_ESTABLISHED)
        };
        let turned = |m: &usize| {
            t.lines[*m].obligation_id == line.obligation_id
                && tried[*m].as_ref().is_some_and(|(_, s, _, _, _)| matches!(s.reason, Some(READING_BELOW_ASKED | READ_BACK_UNCHECKED)))
        };
        let code_turned = |m: &usize| {
            t.lines[*m].obligation_id == line.obligation_id
                && tried[*m].as_ref().is_some_and(|(_, s, _, _, _)| s.reason == Some(ASSUMED_CODE_NOT_READ))
        };
        let mixed_turned = |m: &usize| {
            t.lines[*m].obligation_id == line.obligation_id
                && tried[*m].as_ref().is_some_and(|(_, s, _, _, _)| {
                    s.reason == Some(INTERPRETER_NOT_STATED) && s.assumed_code.is_some()
                })
        };
        let own_held = |m: &usize| {
            t.lines[*m].obligation_id == line.obligation_id && tried[*m].is_some() && matches!(own[*m], Some(Some(_)))
        };
        let pick = (n..t.lines.len())
            .find(stands)
            .or_else(|| (n..t.lines.len()).find(turned))
            .or_else(|| (n..t.lines.len()).find(code_turned))
            .or_else(|| (n..t.lines.len()).find(mixed_turned))
            .or_else(|| (n..t.lines.len()).find(own_held))
            .unwrap_or(n);
        let Some((word, mut said, id, bound, carried)) = tried[pick].take() else {
            continue;
        };
        // the word the line's answer carries where the table binds it to an authority, with the line's authority, or
        // where the table asks every claim of a known answer to carry its word (the same fact's word, so the two
        // agree where both stand); the claim says that word whatever its own word is, and its reason is untouched
        if let Some(w) = bound.or(carried) {
            said.answer_word = text(w);
        }
        let authority = bound.and_then(|_| t.lines[pick].authority.as_ref());
        words.push(word);
        // a disproven claim's answer is a fact found for its line; the walk starts there
        let walked = match (&ix, id) {
            (Some(ix), Some(id)) if plain(word) == DISPROVEN => Some(walk(ix, id)),
            // not reached: a disproven word is read only from a fact found for the line, with its id
            (_, None) if plain(word) == DISPROVEN => Some(Walked::Absent(NO_DECIDERS_WRITTEN)),
            _ => None,
        };
        // the model-word record of this obligation, where one was handed, and the answer word it is held to: the word
        // of the fact found for the line; read by the basis, the fixed item and the findings, after the word is decided
        let decided = plain(word) == HOLDS || plain(word) == DISPROVEN;
        let rec = records.iter().find(|r| r.requirement == line.obligation_id).filter(|_| decided);
        let said_word = id
            .and_then(|i| facts.fact(i))
            .and_then(|f| f.get("values").and_then(|v| v.get("word")).and_then(Value::as_str));
        let matched = rec.is_some_and(|r| {
            r.word.as_deref().is_some_and(|w| w != "neither" && Some(w) == said_word)
                && stamp == Some(r.facts_sha256.as_str())
        });
        if let (Some(r), Some(w), Some(a)) = (rec, rec.and_then(|r| r.word.as_deref()), said_word)
            && w != "neither"
            && w != a && stamp == Some(r.facts_sha256.as_str())
        {
            findings.push(obj(vec![
                ("obligation_id", text(&line.obligation_id)),
                ("record_word", text(w)),
                ("answer_word", text(a)),
                ("facts_sha256", text(&r.facts_sha256)),
            ]));
        }
        let reading = item_of(&line.obligation_id).map(|g| &g.reading);
        let c = claim(
            &t.lines[pick],
            id,
            word,
            said,
            facts,
            &t.stated,
            walked,
            matched,
            reading,
            authority,
            answer_items[pick],
        )?;
        if let Some(r) = c.get("reason").and_then(Value::as_str)
            && !reasons.iter().any(|x| x == r)
        {
            reasons.push(r.to_string());
        }
        if let Some(Value::Arr(cs)) = c.get("gap_causes") {
            for x in cs {
                if cause_keys.insert(json::canonical(x)) {
                    causes_all.push(x.clone());
                }
            }
        }
        claims.push(c);
    }
    reasons.sort();
    // the print's entries for every premise any line names in either list, in first-named order, each copied whole,
    // and a `meets-genesis` entry with `label`, the label's bytes, beside the print's members
    let mut named: Vec<&str> = Vec::new();
    for line in &t.lines {
        for p in line.premise_ids.iter().chain(&line.disproven_premise_ids) {
            if !named.contains(&p.as_str()) {
                named.push(p);
            }
        }
    }
    // then each tool a reading names whose grade is not `parsed`, in the document's order, each once
    for p in grades.iter().flat_map(|g| &g.items).filter(|g| g.grade != PARSED).flat_map(|g| &g.tools) {
        if !named.contains(&p.as_str()) {
            named.push(p);
        }
    }
    // each entry copied, its `statement` (the later text's) held to the statement's own bound, never cut
    let premises: Vec<Value> = named
        .iter()
        .filter_map(|p| print.iter().find(|e| e.id == *p))
        .map(|e| match e.whole.get("statement") {
            Some(Value::Str(s)) if s.len() > STATEMENT_MAX_BYTES => {
                Err(refused(&format!("{TEXT_OVER_BOUND}: premises.statement: {}", e.id)))
            }
            _ => Ok(copied_entry(e, label)),
        })
        .collect::<Result<Vec<Value>, String>>()?;
    // the shared limit items the copied entries' pointers name, each once, whole, in the print's order (by id)
    let pointed: Vec<&str> =
        named.iter().filter_map(|p| print.iter().find(|e| e.id == *p)).flat_map(|e| pointers_of(&e.whole)).collect();
    let shared_limits: Vec<Value> =
        shared.iter().filter(|s| pointed.contains(&s.id.as_str())).map(|s| s.whole.clone()).collect();
    let count = |w: &str| words.iter().filter(|x| **x == w).count();
    // the texts held, each once: the table's slot's, then each line's own slot's in the lines' order, then, in the
    // list's order, each item's with a text that was held at that text and each held text of an item that names
    // its premises
    let mut in_use: Vec<&str> = Vec::new();
    let held_items = under.iter().filter_map(|(i, h)| match (&i.text, h) {
        (Some(t), Some(h)) if h == t => Some(h.as_str()),
        (None, Some(h)) => Some(h.as_str()),
        _ => None,
    });
    for r in std::iter::once(&release).chain(&own).flatten().flatten().map(String::as_str).chain(held_items) {
        if !in_use.contains(&r) {
            in_use.push(r);
        }
    }
    let releases_in_use: Vec<Value> =
        in_use.iter().map(|r| copied(r, "releases_in_use").map(text)).collect::<Result<Vec<Value>, String>>()?;
    let mut counts = vec![
        ("claims", int(words.len())),
        (HOLDS, int(count(HOLDS))),
        (DISPROVEN, int(count(DISPROVEN))),
        (NOT_ESTABLISHED, int(count(NOT_ESTABLISHED))),
        (HOLDS_ASSUMED, int(count(HOLDS_ASSUMED))),
        (DISPROVEN_ASSUMED, int(count(DISPROVEN_ASSUMED))),
    ];
    if t.profile_id == "javascript/express" && t.assumed_shapes.is_none() {
        counts.push((HOLDS_ASSUMED_CODE, int(count(HOLDS_ASSUMED_CODE))));
    }
    // the assumed code's counts, only where the table carries the member: the claims carrying it, whatever their word,
    // and its two words apart
    if t.assumed_shapes.is_some() {
        let carrying = claims.iter().filter(|c| c.get(ASSUMED_CODE_MEMBER).is_some()).count();
        counts.push((ASSUMED_CODE_MEMBER, int(carrying)));
        counts.push((HOLDS_ASSUMED_CODE, int(count(HOLDS_ASSUMED_CODE))));
        counts.push((DISPROVEN_ASSUMED_CODE, int(count(DISPROVEN_ASSUMED_CODE))));
    }
    let doc = obj(vec![
        ("schema", text(SCHEMA_FLOORED)),
        ("profile_id", text(&t.profile_id)),
        ("stacks", Value::Arr(vec![text(&t.stack)])),
        ("closed_list_sha256", text(&sha256::hex(table))),
        ("requirements_sha256", Value::Null),
        ("parameters_sha256", Value::Null),
        ("readers", Value::Arr(Vec::new())),
        ("releases_in_use", Value::Arr(releases_in_use)),
        ("match", Value::Arr(Vec::new())),
        ("match_profiles", Value::Arr(Vec::new())),
        ("claims", Value::Arr(claims)),
        ("facts", Value::Arr(Vec::new())),
        ("premises", Value::Arr(premises)),
        ("counts", obj(counts)),
        ("gap_causes", Value::Arr(causes_all)),
        ("judged_claims", int(count(HOLDS) + count(DISPROVEN))),
        ("reasons", Value::Arr(reasons.iter().map(|r| text(r)).collect())),
    ]);
    // the findings, a member only where there is one
    let doc = match doc {
        Value::Obj(mut m) if !findings.is_empty() => {
            m.push(("record_findings".to_string(), Value::Arr(findings)));
            Value::Obj(m)
        }
        d => d,
    };
    // the shared limit items, a member only where a copied entry points at one
    let doc = match doc {
        Value::Obj(mut m) if !shared_limits.is_empty() => {
            m.push(("shared_limits".to_string(), Value::Arr(shared_limits)));
            Value::Obj(m)
        }
        d => d,
    };
    // the effective premise floor (`general` by default, or the floor asked)
    let doc = match doc {
        Value::Obj(mut m) => {
            m.push(("premise_floor".to_string(), text(premise_floor)));
            Value::Obj(m)
        }
        d => d,
    };
    // the lines no reading names, copied from the grades document, a member only where one is handed
    let doc = match (doc, &grades) {
        (Value::Obj(mut m), Some(g)) => {
            m.push(("lines_unread".to_string(), g.lines_unread.clone()));
            Value::Obj(m)
        }
        (d, _) => d,
    };
    let mut out = json::canonical(&doc);
    out.push(b'\n');
    Ok(out)
}

#[cfg(test)]
mod source_gap_work_tests {
    use super::*;

    #[test]
    fn only_a_known_located_gap_from_the_bound_maker_gets_its_closing_act() {
        let request = br#"[{"producer":"fixture_reader","relation":"fixture.route","construct":"fixture.setup","work":"Resolve the deployed setup argument."}]"#;
        let rules = load_gap_work(Some(&json::parse_unique(request).unwrap())).unwrap();
        let document = r#"{"id":"g0","kind":"syn.gap","producer":"fixture_reader","status":"known","values":{"path":"routes.py","line":3,"construct":"fixture.setup","withholds_kind":"fixture.route","extent":"module"}}"#;
        let cause = |src: &str| {
            gap_cause(&json::parse_unique(src.as_bytes()).unwrap(), &rules)
                .unwrap()
                .0
        };
        let result = cause(document);
        assert_eq!(
            result.get("work").and_then(Value::as_str),
            Some("Resolve the deployed setup argument.")
        );
        assert_eq!(result.get("fact").and_then(Value::as_str), Some("g0"));
        for (from, to) in [
            ("fixture_reader", "another_reader"),
            ("fixture.route", "fixture.other"),
            ("fixture.setup", "fixture.missing"),
            ("routes.py", ""),
            ("\"line\":3", "\"line\":0"),
            ("known", "uncertain"),
            ("syn.gap", "fixture.row"),
        ] {
            assert!(cause(&document.replace(from, to)).get("work").is_none());
        }
    }
}

#[cfg(test)]
mod answer_item_tests {
    //! THE TERM CHECK of a table's `answer_items` against its rules (`hold_answer_items_to_rules`): a key names exactly
    //! one row of its rule, the row that writes its word, and no other row of that rule writes that word. The claims
    //! word's own form of the member, and the claim's `answer_item`, are the rows of ci/spec/kernel_claims
    //! (`answer-item-*`).
    use super::*;

    /// A table of one line whose answer rule is `kc.rule`, with the member's rows given.
    fn table(rows: &str) -> Vec<u8> {
        let member = if rows.is_empty() {
            String::new()
        } else {
            format!(
                r#","answer_items":{{"items":{{"a":{{"what":"An item of one row.","work":"The work of that row."}}}},"rows":[{rows}]}}"#,
            )
        };
        format!(
            r#"{{"schema":"assure-core.claims.answer-table/v1","profile_id":"kc-rows","stack":"kc","release":null,"under":[],"lines":[{{"obligation_id":"OB-1","answer_kind":"kc.answer","answer_rule":"kc.rule","premise_ids":[],"disproven_premise_ids":[],"disproven_rests_on_nothing":"the word is read from the facts alone","release":null,"theorem":null,"unproved":[{{"what":"No theorem states this line's reading.","work":"A statement of the line's reading."}}],"work":"A footing for each premise of this line."}}],"word_readings":{{"holds":"holds","fails":"disproven"}},"no_case":null,"stated":[]{member}}}"#,
        )
        .into_bytes()
    }

    /// Rules of one rule `kc.rule` whose table rows are the (rank, word) pairs given, and one other rule.
    fn rules(rows: &[(&str, &str)]) -> Vec<u8> {
        let rows: Vec<String> = rows
            .iter()
            .map(|(rank, word)| format!(r#"{{"rank":{rank},"when":[],"outcome":"selection","reason_ref":"{word}"}}"#))
            .collect();
        format!(
            r#"[{{"rule_id":"kc.part","parameters":{{"table":{{"rows":[{{"rank":1,"when":[],"outcome":"selection","reason_ref":"holds"}}]}}}}}},{{"rule_id":"kc.rule","parameters":{{"table":{{"rows":[{}]}}}}}}]"#,
            rows.join(",")
        )
        .into_bytes()
    }

    const KEY_1: &str = r#"{"rule_id":"kc.rule","rank":1,"word":"holds","item":"a"}"#;

    #[test]
    fn alternatives_belong_to_a_primary_obligation_and_have_an_independent_answer_source() {
        let primary = String::from_utf8(table("")).unwrap();
        let doc = json::parse_unique(primary.as_bytes()).unwrap();
        let Some(Value::Arr(lines)) = doc.get("lines") else { panic!("missing lines") };
        let ordinary = String::from_utf8(json::canonical(&lines[0])).unwrap();
        let selected = ordinary.replace("kc.answer", "kc.selected").replace("kc.rule", "kc.selection");
        let with = |base: &str, alternate: &str| base.replacen(
            r#""word_readings":"#, &format!(r#""alternative_lines":[{alternate}],"word_readings":"#), 1,
        );
        let parsed = load_table(with(&primary, &selected).as_bytes()).unwrap();
        let sources: Vec<_> = parsed.lines.iter().map(|l| (l.answer_kind.as_deref(), l.answer_rule.as_deref())).collect();
        assert_eq!(sources, [(Some("kc.selected"), Some("kc.selection")), (Some("kc.answer"), Some("kc.rule"))]);
        for malformed in [
            selected.replace("OB-1", "OB-2"),
            selected.replace(r#""kc.selection""#, "null"),
            selected.replace(r#""kc.selection""#, r#""""#),
            selected.replace("kc.selected", "kc.answer"),
        ] {
            assert!(load_table(with(&primary, &malformed).as_bytes()).is_err());
        }
        let second = selected.replace("OB-1", "OB-2");
        let shared = primary.replacen(r#""lines":["#, &format!(r#""lines":[{second},"#), 1);
        assert!(load_table(with(&shared, &selected).as_bytes()).is_err());
    }

    #[test]
    fn a_table_without_the_member_reads_no_rule() {
        assert_eq!(hold_answer_items_to_rules(&table(""), b"not json"), Ok(()));
    }

    #[test]
    fn a_key_naming_the_one_row_of_its_word_is_held() {
        assert_eq!(hold_answer_items_to_rules(&table(KEY_1), &rules(&[("1", "holds"), ("2", "fails")])), Ok(()));
    }

    #[test]
    fn a_key_naming_no_row_or_another_row_is_refused() {
        let not_held = Err("refused: answer_item_row_not_held: kc.rule 1".to_string());
        // no row at the rank
        assert_eq!(hold_answer_items_to_rules(&table(KEY_1), &rules(&[("2", "holds"), ("3", "fails")])), not_held);
        // the row at the rank writes another word: the ranks moved and the key did not
        assert_eq!(hold_answer_items_to_rules(&table(KEY_1), &rules(&[("1", "fails"), ("2", "holds")])), not_held);
        // two rows at the rank
        assert_eq!(hold_answer_items_to_rules(&table(KEY_1), &rules(&[("1", "holds"), ("1", "fails")])), not_held);
        // the word written by two rows: the claim could not tell its row by its word
        assert_eq!(hold_answer_items_to_rules(&table(KEY_1), &rules(&[("1", "holds"), ("2", "holds")])), not_held);
        // the rule absent
        assert_eq!(hold_answer_items_to_rules(&table(KEY_1), br#"[{"rule_id":"kc.part"}]"#), not_held);
    }

    /// HTTP-STS-PRESENT's answer rule `fold.http-sts-present` (kernel/profiles/http-observed/cache-sts/RULES.json),
    /// its ranks and words copied as they stand at this tree, no file read: the fixture tables' keys of the rows of
    /// ci/spec/kernel_claims `answer-item-a` to `-d` are held, and a rank 16, a rank of the part rule `sts_present`
    /// and of no row of the answer rule, is refused.
    #[test]
    fn the_fixture_keys_hold_against_the_served_answer_rule() {
        let words = [
            "fails",
            "deviates",
            "representation",
            "not_observed",
            "collector_cannot_tell_cause",
            "missing_baseline",
            "needs_intent",
            "vacuous",
            "holds",
            "no_case",
        ];
        let ranks: Vec<String> = (1..=words.len()).map(|n| n.to_string()).collect();
        let pairs: Vec<(&str, &str)> = ranks.iter().map(String::as_str).zip(words).collect();
        let served = String::from_utf8(rules(&pairs)).unwrap().replace("kc.rule", "fold.http-sts-present");
        let served = served.as_bytes();
        let t = |rows: &str| {
            String::from_utf8(table(rows))
                .unwrap()
                .replace("kc.rule", "fold.http-sts-present")
                .replace(r#""fails":"disproven""#, r#""fails":"disproven","not_observed":"not_established""#)
                .into_bytes()
        };
        let four = r#"{"rule_id":"kc.rule","rank":4,"word":"not_observed","item":"a"}"#;
        let nine = r#"{"rule_id":"kc.rule","rank":9,"word":"holds","item":"a"}"#;
        let sixteen = r#"{"rule_id":"kc.rule","rank":16,"word":"holds","item":"a"}"#;
        assert_eq!(hold_answer_items_to_rules(&t(four), served), Ok(()));
        assert_eq!(hold_answer_items_to_rules(&t(nine), served), Ok(()));
        assert_eq!(
            hold_answer_items_to_rules(&t(sixteen), served),
            Err("refused: answer_item_row_not_held: fold.http-sts-present 16".to_string())
        );
    }

    #[test]
    fn rules_of_another_form_and_a_refused_table_are_refused() {
        assert_eq!(
            hold_answer_items_to_rules(&table(KEY_1), b"{}"),
            Err("refused: answer_item_rules_malformed".to_string())
        );
        let other = r#"{"rule_id":"kc.other","rank":1,"word":"holds","item":"a"}"#;
        assert_eq!(
            hold_answer_items_to_rules(&table(other), &rules(&[("1", "holds")])),
            Err("refused: table_malformed".to_string())
        );
    }
}

#[cfg(test)]
mod reserved_places_tests {
    //! The reserved places, one closed list: each is refused as an app root's name with its own reason, and each the
    //! record may not name is refused as a handed record's place, through the list.
    use super::*;

    #[test]
    fn every_reserved_place_is_refused_as_an_app_root_with_its_reason() {
        for r in &RESERVED_PLACES {
            assert_eq!(not_looked_with_no_record(Some(&[format!("/{}/", r.place)])), Err(r.as_root));
        }
    }

    #[test]
    fn every_reserved_place_a_record_may_not_name_is_refused_as_its_place() {
        for r in RESERVED_PLACES.iter().filter(|r| r.in_record.is_some()) {
            let doc = format!(
                "{{\"schema\":\"{LOOKED_SCHEMA}\",\"places\":[{{\"place\":\".\",\"kinds\":{{}}}},{{\"place\":\"{}\",\"kinds\":{{}}}}]}}",
                r.place
            );
            assert_eq!(looked_read(doc.as_bytes()), Err(r.in_record.map(str::to_string)));
        }
    }

    #[test]
    fn with_no_roots_handed_the_seven_stand_at_the_top_and_at_the_roots_not_handed() {
        let got = not_looked_with_no_record(None).unwrap();
        let places: Vec<&str> = got.iter().map(|(_, p)| p.as_str()).collect();
        assert_eq!(got.len(), 2 * PLACE_KINDS.len() + CONTAINER_KINDS.len());
        assert!(places[..7].iter().all(|p| *p == TOP));
        assert!(places[7..14].iter().all(|p| *p == ROOTS_NOT_HANDED));
        assert!(places[14..].iter().all(|p| *p == RESERVED_PLACE));
        assert!(!not_looked_with_no_record(Some(&[])).unwrap().iter().any(|(_, p)| p == ROOTS_NOT_HANDED));
    }
}

#[cfg(test)]
mod assumed_code_tests {
    //! THE ASSUMED CODE: the table's closed list of shapes, the facts held to it, the bearing by the walk and by
    //! controlling footing facts, the words at each floor, the interpreter's word standing with the items beside,
    //! multi-line selection on strict runs, the refusal texts, and the counts. The planted rows of
    //! ci/spec/kernel_claims (`assumed-code-*`) show the same documents whole.
    use super::*;

    const P: &str = "55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23";
    const P_UNFOOTED: &str = "1111111111111111111111111111111111111111111111111111111111111111";
    /// Two sample classes, one of the surroundings and one of the subject, in the words a customer reads: each class's
    /// word, kind, sentence and closer as a profile writes them for its customers; their shape words are planted.
    const SURROUNDINGS: &str = r#"{"class":"guard_indirect_store","kind":"surroundings","shapes":["kc.guard_store_unresolved"],"sentence":"No assignment or setattr call at the listed lines through an alias, parameter, subscript, loop variable, call result, or sys.modules replaces the guard this answer rests on.","closer":"On Enterprise: add a whole-program alias and store trace that resolves the target of each listed write, or rewrite the listed writes with direct, statically resolved targets."}"#;
    const SUBJECT: &str = r#"{"class":"guard_form","kind":"subject","shapes":["kc.guard_ending_not_read"],"sentence":"The guard at the listed lines always refuses unauthenticated requests, even though its refusal statement or function signature uses a Python form not read directly on Free or Pro.","closer":"On Enterprise: add a profile rule that reads that guard ending or typed function signature directly, or rewrite the guard as a plain function whose refusal branch calls abort(401) or abort(403) directly."}"#;

    fn line_json(premise: &str, own_release: bool) -> String {
        let rel = if own_release { r#"{"kind":"rel.server","operand":"version","where":null}"# } else { "null" };
        format!(r#"{{"obligation_id":"OB-1","answer_kind":"kc.answer","answer_rule":null,"premise_ids":["{premise}"],"disproven_premise_ids":["{premise}"],"disproven_rests_on_nothing":null,"release":{rel},"theorem":null,"unproved":[{{"what":"No theorem states this line's reading.","work":"A statement of the line's reading."}}],"work":"A footing for each premise of this line."}}"#)
    }

    /// A table of one line, with the interpreter item where asked and `assumed_shapes` of the classes given (none: no
    /// member).
    fn table(classes: &[&str], interp: bool) -> Vec<u8> {
        table_lines(classes, interp, &[P], None)
    }

    fn table_lines(classes: &[&str], interp: bool, premises: &[&str], table_release: Option<&str>) -> Vec<u8> {
        let member = if classes.is_empty() {
            String::new()
        } else {
            format!(r#","assumed_shapes":{{"kind":"kc.assumed_shape","classes":[{}]}}"#, classes.join(","))
        };
        let under = if interp { r#"{"subject":"interpreter.release","kind":"pysyn.declared_interpreter_release","operand":"release","text":"3.14.8","where":null,"premises":null}"# } else { "" };
        let rel = table_release.unwrap_or("null");
        let own_release = table_release.is_none();
        let lines: Vec<String> = premises.iter().map(|p| line_json(p, own_release)).collect();
        format!(
            r#"{{"schema":"assure-core.claims.answer-table/v1","profile_id":"kc-rows","stack":"kc","release":{rel},"under":[{under}],"lines":[{}],"word_readings":{{"holds":"holds","fails":"disproven"}},"no_case":null,"stated":[]{member}}}"#,
            lines.join(",")
        )
        .into_bytes()
    }

    fn footings() -> Vec<u8> {
        format!(r#"{{"schema":"assure-core.premise-footings-print/v1","floor":{{"kinds":["run"]}},"premises":[{{"id":"{P}","status":"premised","footing":{{"kind":"run","releases":["14.24"],"record_sha256":"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8","not_established":["what the record leaves open"],"second_read":"a second hand read the run record"}},"meets_floor":true,"why":"meets","work":null}}]}}"#).into_bytes()
    }

    fn footings_two() -> Vec<u8> {
        format!(r#"{{"schema":"assure-core.premise-footings-print/v1","floor":{{"kinds":["run"]}},"premises":[{{"id":"{P_UNFOOTED}","status":"premised","footing":null,"meets_floor":false,"why":"no-record","work":"A footing for the first line's premise."}},{{"id":"{P}","status":"premised","footing":{{"kind":"run","releases":["14.24"],"record_sha256":"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8","not_established":["what the record leaves open"],"second_read":"a second hand read the run record"}},"meets_floor":true,"why":"meets","work":null}}]}}"#).into_bytes()
    }

    /// A shape fact of the member's kind on the fact `on`.
    fn shape(id: &str, shape: &str, path: &str, line: u64, on: &str) -> String {
        format!(r#"{{"id":"{id}","kind":"kc.assumed_shape","status":"known","values":{{"shape":"{shape}","path":"{path}","line":{line},"on":"{on}","on_kind":"kc.route"}}}}"#)
    }

    /// An answer at `word` whose deciders are `deciders` (none: no entry), the shape facts given beside two routes.
    fn answer_extra(word: &str, shapes: &[String], extra_facts: &[String], deciders: Option<&str>) -> Vec<u8> {
        let mut facts = vec![
            format!(r#"{{"id":"ans-1","kind":"kc.answer","status":"known","values":{{"obligation":"OB-1","word":"{word}"}}}}"#),
            r#"{"id":"srv-1","kind":"rel.server","status":"known","values":{"version":"14.24"}}"#.to_string(),
            r#"{"id":"route-1","kind":"kc.route","status":"known","values":{"name":"/admin"}}"#.to_string(),
            r#"{"id":"route-2","kind":"kc.route","status":"known","values":{"name":"/reports"}}"#.to_string(),
        ];
        facts.extend(extra_facts.iter().cloned());
        facts.extend(shapes.iter().cloned());
        let entry = match deciders {
            Some(d) => format!(r#","deciders":[{{"answer":"ans-1","deciders":["{d}"]}}]"#),
            None => String::new(),
        };
        format!(
            r#"{{"certificates":[],"facts":[{}],"readings":[{{"rule_id":"kc.rule","operation":"O14","status":"known","gaps":[],"output":{{"facts":[{{"id":"ans-1"}}]}}{entry}}}],"stamp":null}}"#,
            facts.join(",")
        )
        .into_bytes()
    }

    fn answer(word: &str, shapes: &[String], deciders: Option<&str>) -> Vec<u8> {
        answer_extra(word, shapes, &[], deciders)
    }

    fn run_with(
        answer: &[u8],
        table: &[u8],
        footings: &[u8],
        floor: Option<&str>,
        looked: Option<&[(String, String)]>,
    ) -> Result<Value, String> {
        run_with_looked(answer, table, footings, None, &[], None, None, floor, looked)
            .map(|b| json::parse(&b).expect("the document is JSON"))
    }

    fn run_at(answer: &[u8], table: &[u8], floor: Option<&str>, looked: Option<&[(String, String)]>) -> Result<Value, String> {
        run_with(answer, table, &footings(), floor, looked)
    }

    fn claim(doc: &Value) -> &Value {
        match doc.get("claims") {
            Some(Value::Arr(a)) => &a[0],
            _ => panic!("no claims"),
        }
    }

    fn word(doc: &Value) -> &str {
        claim(doc).get("word").and_then(Value::as_str).unwrap_or_default()
    }

    fn count(doc: &Value, key: &str) -> Option<String> {
        match doc.get("counts").and_then(|c| c.get(key)) {
            Some(Value::Int(n)) => Some(n.clone()),
            _ => None,
        }
    }

    fn on_route_1() -> Vec<String> {
        vec![shape("shape-1", "kc.guard_store_unresolved", "app/views.py", 12, "route-1")]
    }

    #[test]
    fn a_table_without_the_member_carries_no_item_and_no_count() {
        let doc = run_at(&answer("holds", &on_route_1(), Some("route-1")), &table(&[], false), Some(PREMISE_GENERAL), None)
            .unwrap();
        assert_eq!(word(&doc), HOLDS);
        assert!(claim(&doc).get(ASSUMED_CODE_MEMBER).is_none());
        assert_eq!(count(&doc, ASSUMED_CODE_MEMBER), None);
        assert_eq!(count(&doc, HOLDS_ASSUMED_CODE), None);
    }

    #[test]
    fn the_member_off_its_form_is_the_tables_refusal() {
        let bad = Err("refused: table_malformed: The answer table has an invalid format.".to_string());
        let other_kind = SURROUNDINGS.replace(r#""kind":"surroundings""#, r#""kind":"elsewhere""#);
        let same_shape = SUBJECT.replace("kc.guard_ending_not_read", "kc.guard_store_unresolved");
        let same_class = SUBJECT.replace("guard_form", "guard_indirect_store");
        let no_shapes = SURROUNDINGS.replace(r#"["kc.guard_store_unresolved"]"#, "[]");
        for t in [
            table(&[other_kind.as_str()], false),
            table(&[SURROUNDINGS, same_shape.as_str()], false),
            table(&[SURROUNDINGS, same_class.as_str()], false),
            table(&[no_shapes.as_str()], false),
            String::from_utf8(table(&[SURROUNDINGS], false)).unwrap().replace(r#""classes":["#, r#""classes":[],"x":["#).into_bytes(),
        ] {
            assert_eq!(run_at(&answer("holds", &[], Some("route-1")), &t, None, None).map(|_| ()), bad);
        }
        // a malformed table without `assumed_shapes` keeps the bare table_malformed code
        let plain_bad = String::from_utf8(table(&[], false))
            .unwrap()
            .replace(r#""stack":"kc""#, r#""stack":""#)
            .into_bytes();
        assert_eq!(
            run_at(&answer("holds", &[], Some("route-1")), &plain_bad, None, None).map(|_| ()),
            Err("refused: table_malformed".to_string())
        );
    }

    #[test]
    fn distinct_fact_kinds_keep_their_own_classes_and_deciders_at_both_floors() {
        let old = String::from_utf8(table(&[SURROUNDINGS], false)).unwrap();
        let member = format!(r#"{{"kind":"kc.assumed_shape","classes":[{SURROUNDINGS}]}}"#);
        let second = format!(r#"{{"kind":"kc.other_shape","classes":[{SUBJECT}]}}"#);
        let groups = format!("[{member},{second}]");
        let t = old.replace(&member, &groups);
        let mut facts = on_route_1();
        facts.push(shape("shape-2", "kc.guard_ending_not_read", "views.py", 3, "route-1")
            .replace("kc.assumed_shape", "kc.other_shape"));
        for (decision, conditional) in [("holds", HOLDS_ASSUMED_CODE), ("fails", DISPROVEN_ASSUMED_CODE)] {
            let both = answer(decision, &facts, Some("route-1"));
            let general = run_at(&both, t.as_bytes(), Some(PREMISE_GENERAL), None).unwrap();
            assert_eq!(word(&general), conditional);
            let Value::Arr(items) = claim(&general).get(ASSUMED_CODE_MEMBER).unwrap() else { panic!("no items") };
            assert_eq!(items.len(), 2);
            assert_eq!(items[0].get("class").and_then(Value::as_str), Some("guard_form"));
            assert_eq!(items[1].get("class").and_then(Value::as_str), Some("guard_indirect_store"));
            let strict = run_at(&both, t.as_bytes(), Some(PREMISE_STRICT), None).unwrap();
            assert_eq!(word(&strict), NOT_ESTABLISHED);
            assert_eq!(claim(&strict).get("reason").and_then(Value::as_str), Some(ASSUMED_CODE_NOT_READ));
        }
        let unrelated = answer("holds", &facts, Some("route-2"));
        assert_eq!(word(&run_at(&unrelated, t.as_bytes(), Some(PREMISE_GENERAL), None).unwrap()), HOLDS);
        let wrong_kind = answer("holds", &[shape("shape-3", "kc.guard_ending_not_read", "views.py", 3, "route-1")], Some("route-1"));
        assert!(run_at(&wrong_kind, t.as_bytes(), Some(PREMISE_GENERAL), None).unwrap_err().contains("assumed_shape_not_listed"));
        for invalid in [
            "[]".to_string(),
            format!("[{member},{member}]"),
            format!("[{member},{}]", second.replace("kc.guard_ending_not_read", "kc.guard_store_unresolved")),
        ] {
            let malformed = old.replace(&member, &invalid);
            assert!(run_at(&unrelated, malformed.as_bytes(), Some(PREMISE_GENERAL), None).unwrap_err().contains("table_malformed"));
        }
    }

    #[test]
    fn a_shape_no_class_lists_and_a_fact_off_its_form_are_refused() {
        let t = table(&[SURROUNDINGS], false);
        let other = vec![shape("shape-1", "kc.other_shape", "app/views.py", 12, "route-1")];
        assert_eq!(
            run_at(&answer("holds", &other, Some("route-1")), &t, Some(PREMISE_GENERAL), None).map(|_| ()),
            Err("refused: assumed_shape_not_listed: The answer table has no assumption class for the code pattern kc.other_shape.".to_string())
        );
        let wrong_target = vec![shape("shape-1", "kc.guard_store_unresolved", "views.py", 12, "srv-1")];
        assert!(run_at(&answer("holds", &wrong_target, Some("route-1")), &table(&[SURROUNDINGS], false),
            Some(PREMISE_GENERAL), None).is_err());
        let nowhere = vec![shape("shape-1", "kc.guard_store_unresolved", "app/views.py", 12, "route-9")];
        assert_eq!(
            run_at(&answer("holds", &nowhere, Some("route-1")), &t, Some(PREMISE_GENERAL), None).map(|_| ()),
            Err("refused: assumed_shape_malformed: Code-pattern record shape-1 is invalid. It must have known status, a pattern name, a file path, a nonnegative line number and a reference to an existing fact.".to_string())
        );
        let text_line = vec![on_route_1()[0].replace(r#""line":12"#, r#""line":"12""#)];
        assert_eq!(
            run_at(&answer("holds", &text_line, Some("route-1")), &t, None, None).map(|_| ()),
            Err("refused: assumed_shape_malformed: Code-pattern record shape-1 is invalid. It must have known status, a pattern name, a file path, a nonnegative line number and a reference to an existing fact.".to_string())
        );
    }

    #[test]
    fn a_shape_file_path_over_the_copied_bound_names_the_file_path_and_obligation() {
        let long_path = format!("a/{}", "x".repeat(COPIED_TEXT_MAX_BYTES));
        let shapes = vec![shape("shape-1", "kc.guard_store_unresolved", &long_path, 12, "route-1")];
        assert_eq!(
            run_at(&answer("holds", &shapes, Some("route-1")), &table(&[SURROUNDINGS], false), Some(PREMISE_GENERAL), None)
                .map(|_| ()),
            Err(
                "refused: copied_text_over_bound: A file path in the code assumptions for obligation OB-1 exceeds the 4,096-byte limit."
                    .to_string()
            )
        );
    }

    #[test]
    fn under_general_a_holds_on_a_bearing_shape_reads_its_own_word_with_the_item() {
        let doc = run_at(&answer("holds", &on_route_1(), Some("route-1")), &table(&[SURROUNDINGS], false), Some(PREMISE_GENERAL), None)
            .unwrap();
        assert_eq!(word(&doc), HOLDS_ASSUMED_CODE);
        let items = match claim(&doc).get(ASSUMED_CODE_MEMBER) {
            Some(Value::Arr(a)) => a,
            _ => panic!("no member"),
        };
        assert_eq!(items.len(), 1);
        assert_eq!(items[0].get("class").and_then(Value::as_str), Some("guard_indirect_store"));
        assert_eq!(items[0].get("bearing").and_then(Value::as_str), Some(BEARING_DECIDER));
        assert_eq!(items[0].get("grade").and_then(Value::as_str), Some("assumed"));
        assert_eq!(count(&doc, HOLDS).as_deref(), Some("0"));
        assert_eq!(count(&doc, HOLDS_ASSUMED_CODE).as_deref(), Some("1"));
        assert_eq!(count(&doc, ASSUMED_CODE_MEMBER).as_deref(), Some("1"));
        assert!(matches!(doc.get("judged_claims"), Some(Value::Int(n)) if n == "0"));
    }

    #[test]
    fn under_strict_it_reads_not_established_with_the_closer() {
        {
            let floor = Some(PREMISE_STRICT);
            let doc = run_at(&answer("holds", &on_route_1(), Some("route-1")), &table(&[SURROUNDINGS], false), floor, None)
                .unwrap();
            assert_eq!(word(&doc), NOT_ESTABLISHED);
            assert_eq!(claim(&doc).get("reason").and_then(Value::as_str), Some(ASSUMED_CODE_NOT_READ));
            let closer = "On Enterprise: add a whole-program alias and store trace that resolves the target of each listed write, or rewrite the listed writes with direct, statically resolved targets.";
            assert_eq!(claim(&doc).get("work").map(json::canonical), Some(json::canonical(&Value::Arr(vec![text(closer)]))));
            assert!(claim(&doc).get(ASSUMED_CODE_MEMBER).is_some());
            assert_eq!(count(&doc, ASSUMED_CODE_MEMBER).as_deref(), Some("1"));
        }
    }

    #[test]
    fn the_twin_with_no_shape_fact_holds_plain_at_every_floor() {
        for floor in [Some(PREMISE_GENERAL), Some(PREMISE_STRICT), None] {
            let doc = run_at(&answer("holds", &[], Some("route-1")), &table(&[SURROUNDINGS], false), floor, None).unwrap();
            assert_eq!(word(&doc), HOLDS);
            assert!(claim(&doc).get(ASSUMED_CODE_MEMBER).is_none());
            assert_eq!(count(&doc, ASSUMED_CODE_MEMBER).as_deref(), Some("0"));
        }
    }

    #[test]
    fn a_disproof_is_assumed_only_where_the_shape_stands_on_a_decider() {
        let t = table(&[SURROUNDINGS], false);
        let on = run_at(&answer("fails", &on_route_1(), Some("route-1")), &t, Some(PREMISE_GENERAL), None).unwrap();
        assert_eq!(word(&on), DISPROVEN_ASSUMED_CODE);
        let off = vec![shape("shape-1", "kc.guard_store_unresolved", "app/views.py", 12, "route-2")];
        let off = run_at(&answer("fails", &off, Some("route-1")), &t, Some(PREMISE_GENERAL), None).unwrap();
        assert_eq!(word(&off), DISPROVEN);
        assert!(claim(&off).get(ASSUMED_CODE_MEMBER).is_none());
    }

    #[test]
    fn where_the_walk_ends_without_facts_every_shape_bears() {
        let doc = run_at(&answer("holds", &on_route_1(), None), &table(&[SURROUNDINGS], false), Some(PREMISE_GENERAL), None)
            .unwrap();
        assert_eq!(word(&doc), HOLDS_ASSUMED_CODE);
        let bearing = match claim(&doc).get(ASSUMED_CODE_MEMBER) {
            Some(Value::Arr(a)) => a[0].get("bearing").and_then(Value::as_str).map(str::to_string),
            _ => None,
        };
        assert_eq!(bearing.as_deref(), Some(NO_DECIDERS_WRITTEN));
    }

    #[test]
    fn the_subject_classes_come_first_and_places_by_path_then_line() {
        let shapes = vec![
            shape("shape-1", "kc.guard_store_unresolved", "app/views.py", 40, "route-1"),
            shape("shape-2", "kc.guard_store_unresolved", "app/views.py", 7, "route-1"),
            shape("shape-3", "kc.guard_store_unresolved", "app/views.py", 40, "route-1"),
            shape("shape-4", "kc.guard_ending_not_read", "app/admin.py", 3, "route-1"),
        ];
        let doc = run_at(&answer("holds", &shapes, Some("route-1")), &table(&[SURROUNDINGS, SUBJECT], false), Some(PREMISE_GENERAL), None)
            .unwrap();
        let items = match claim(&doc).get(ASSUMED_CODE_MEMBER) {
            Some(Value::Arr(a)) => a.clone(),
            _ => panic!("no member"),
        };
        assert_eq!(items[0].get("kind").and_then(Value::as_str), Some(CLASS_SUBJECT));
        assert_eq!(items[1].get("kind").and_then(Value::as_str), Some(CLASS_SURROUNDINGS));
        let lines: Vec<String> = match items[1].get("places") {
            Some(Value::Arr(ps)) => ps
                .iter()
                .filter_map(|p| match p.get("line") {
                    Some(Value::Int(n)) => Some(n.clone()),
                    _ => None,
                })
                .collect(),
            _ => Vec::new(),
        };
        assert_eq!(lines, vec!["7".to_string(), "40".to_string()]);
    }

    #[test]
    fn the_interpreters_word_stands_and_the_items_ride_beside() {
        let t = table(&[SURROUNDINGS], true);
        let looked: Vec<(String, String)> = Vec::new();
        let general = run_at(&answer("holds", &on_route_1(), Some("route-1")), &t, Some(PREMISE_GENERAL), Some(looked.as_slice())).unwrap();
        assert_eq!(word(&general), HOLDS_ASSUMED);
        assert!(claim(&general).get("assumed").is_some());
        assert!(claim(&general).get(ASSUMED_CODE_MEMBER).is_some());
        assert_eq!(count(&general, ASSUMED_CODE_MEMBER).as_deref(), Some("1"));
        let strict = run_at(&answer("holds", &on_route_1(), Some("route-1")), &t, Some(PREMISE_STRICT), Some(looked.as_slice())).unwrap();
        assert_eq!(word(&strict), NOT_ESTABLISHED);
        assert_eq!(claim(&strict).get("reason").and_then(Value::as_str), Some(INTERPRETER_NOT_STATED));
        assert!(claim(&strict).get(ASSUMED_CODE_MEMBER).is_some());
    }

    #[test]
    fn a_shape_on_a_controlling_release_fact_or_under_item_bears() {
        // Line's own release slot fact (`srv-1`) bears even though the answer decider walk reaches only `route-1`
        let on_srv = vec![shape("shape-1", "kc.guard_store_unresolved", "app/config.py", 9, "srv-1").replace(r#""on_kind":"kc.route""#, r#""on_kind":"rel.server""#)];
        let t_own = table(&[SURROUNDINGS], false);
        let general = run_at(&answer("holds", &on_srv, Some("route-1")), &t_own, Some(PREMISE_GENERAL), None).unwrap();
        assert_eq!(word(&general), HOLDS_ASSUMED_CODE);
        assert_eq!(count(&general, HOLDS).as_deref(), Some("0"));
        assert_eq!(count(&general, HOLDS_ASSUMED_CODE).as_deref(), Some("1"));
        assert_eq!(count(&general, ASSUMED_CODE_MEMBER).as_deref(), Some("1"));
        assert!(matches!(general.get("judged_claims"), Some(Value::Int(n)) if n == "0"));
        {
            let floor = Some(PREMISE_STRICT);
            let strict = run_at(&answer("holds", &on_srv, Some("route-1")), &t_own, floor, None).unwrap();
            assert_eq!(word(&strict), NOT_ESTABLISHED);
            assert_eq!(claim(&strict).get("reason").and_then(Value::as_str), Some(ASSUMED_CODE_NOT_READ));
            assert!(claim(&strict).get(ASSUMED_CODE_MEMBER).is_some());
        }
        // Table-level release slot also bears when the line inherits it
        let t_tab = table_lines(
            &[SURROUNDINGS],
            false,
            &[P],
            Some(r#"{"kind":"rel.server","operand":"version","where":null}"#),
        );
        let gen_tab = run_at(&answer("holds", &on_srv, Some("route-1")), &t_tab, Some(PREMISE_GENERAL), None).unwrap();
        assert_eq!(word(&gen_tab), HOLDS_ASSUMED_CODE);
        // Declared `under` item fact (`py-1`) also bears
        let py_fact = vec![
            r#"{"id":"py-1","kind":"pysyn.declared_interpreter_release","status":"known","values":{"release":"3.14.8"}}"#.to_string(),
        ];
        let on_py = vec![shape("shape-1", "kc.guard_store_unresolved", "pyproject.toml", 4, "py-1").replace(r#""on_kind":"kc.route""#, r#""on_kind":"pysyn.declared_interpreter_release""#)];
        let gen_py = run_at(
            &answer_extra("holds", &on_py, &py_fact, Some("route-1")),
            &table(&[SURROUNDINGS], true),
            Some(PREMISE_GENERAL),
            None,
        )
        .unwrap();
        assert_eq!(word(&gen_py), HOLDS_ASSUMED_CODE);
        // An unrelated release fact does not bear
        let other_rel = vec![r#"{"id":"other-1","kind":"rel.other","status":"known","values":{"version":"1.0"}}"#.to_string()];
        let on_other = vec![shape("shape-1", "kc.guard_store_unresolved", "app/other.py", 1, "other-1").replace(r#""on_kind":"kc.route""#, r#""on_kind":"rel.other""#)];
        let plain = run_at(
            &answer_extra("holds", &on_other, &other_rel, Some("route-1")),
            &t_own,
            Some(PREMISE_GENERAL),
            None,
        )
        .unwrap();
        assert_eq!(word(&plain), HOLDS);
        assert!(claim(&plain).get(ASSUMED_CODE_MEMBER).is_none());
    }

    #[test]
    fn assumption_fact_sources_are_distinct_and_use_the_same_operand_contract() {
        let bytes = String::from_utf8(table(&[SURROUNDINGS], false)).unwrap();
        let extended = bytes.replace(r#""kind":"kc.assumed_shape""#,
            r#""kind":"kc.assumed_shape","additional_kinds":["kc.wrapper"]"#);
        let source = load_table(extended.as_bytes()).unwrap();
        assert_eq!(source.assumed_shapes.unwrap().kinds, ["kc.assumed_shape", "kc.wrapper"]);
        let sites: Vec<_> = on_route_1().into_iter()
            .map(|site| site.replace(r#""kind":"kc.assumed_shape""#, r#""kind":"kc.wrapper""#))
            .collect();
        let case = answer("holds", &sites, Some("route-1"));
        let general = run_at(&case, extended.as_bytes(), Some(PREMISE_GENERAL), None).unwrap();
        assert_eq!(word(&general), HOLDS_ASSUMED_CODE);
        let strict = run_at(&case, extended.as_bytes(), Some(PREMISE_STRICT), None).unwrap();
        assert_eq!(word(&strict), NOT_ESTABLISHED);
        let duplicate = extended.replace(r#"["kc.wrapper"]"#, r#"["kc.assumed_shape"]"#);
        assert!(load_table(duplicate.as_bytes()).is_err());
    }

    #[test]
    fn a_footed_line_turned_by_an_assumed_shape_beats_an_unfooted_line_of_the_same_obligation() {
        let t = table_lines(&[SURROUNDINGS], false, &[P_UNFOOTED, P], None);
        let ans = answer("holds", &on_route_1(), Some("route-1"));
        let f = footings_two();
        // General picks line 2 as holds_on_assumed_code
        let general = run_with(&ans, &t, &f, Some(PREMISE_GENERAL), None).unwrap();
        assert_eq!(word(&general), HOLDS_ASSUMED_CODE);
        assert_eq!(claim(&general).get("premise_ids").map(json::canonical), Some(json::canonical(&Value::Arr(vec![text(P)]))));
        // Strict also pick line 2 (assumed_code_not_read with Enterprise closer), never unfooted line 1
        let closer = "On Enterprise: add a whole-program alias and store trace that resolves the target of each listed write, or rewrite the listed writes with direct, statically resolved targets.";
        {
            let floor = Some(PREMISE_STRICT);
            let doc = run_with(&ans, &t, &f, floor, None).unwrap();
            assert_eq!(word(&doc), NOT_ESTABLISHED);
            assert_eq!(claim(&doc).get("reason").and_then(Value::as_str), Some(ASSUMED_CODE_NOT_READ));
            assert_eq!(claim(&doc).get("premise_ids").map(json::canonical), Some(json::canonical(&Value::Arr(vec![text(P)]))));
            assert_eq!(claim(&doc).get("work").map(json::canonical), Some(json::canonical(&Value::Arr(vec![text(closer)]))));
            assert!(claim(&doc).get(ASSUMED_CODE_MEMBER).is_some());
            assert_eq!(count(&doc, ASSUMED_CODE_MEMBER).as_deref(), Some("1"));
        }
        // Mixed strict (unfooted line 1, footed line 2 with interpreter_not_stated + assumed_code) also picks line 2
        let t_mixed = table_lines(&[SURROUNDINGS], true, &[P_UNFOOTED, P], None);
        let looked: Vec<(String, String)> = Vec::new();
        let mixed = run_with(&ans, &t_mixed, &f, Some(PREMISE_STRICT), Some(looked.as_slice())).unwrap();
        assert_eq!(word(&mixed), NOT_ESTABLISHED);
        assert_eq!(claim(&mixed).get("reason").and_then(Value::as_str), Some(INTERPRETER_NOT_STATED));
        assert!(claim(&mixed).get(ASSUMED_CODE_MEMBER).is_some());
        assert_eq!(claim(&mixed).get("premise_ids").map(json::canonical), Some(json::canonical(&Value::Arr(vec![text(P)]))));
    }

    #[test]
    fn the_term_check_passes_a_table_without_the_member_and_refuses_one_with_no_list() {
        assert_eq!(hold_assumed_shapes_to_kinds(&table(&[], false), None), Ok(()));
        assert_eq!(
            hold_assumed_shapes_to_kinds(&table(&[SURROUNDINGS], false), None),
            Err(
                "refused: assumed_shape_kind_not_held: Supply a vocabulary that defines kc.assumed_shape with text fields for the pattern and path, an integer line number and a reference to the affected fact."
                    .to_string()
            )
        );
    }
}

#[cfg(test)]
mod express_guard_premise_tests {
    use super::*;

    #[test]
    fn premise_names_only_the_middleware_that_decided_this_answer() {
        let source = json::parse_unique(br#"{"id":"in","kind":"express.guard","status":"known","values":{"state":"custom","detail":"[[\"middleware\",\"requireLogin\",\"GET /invoices at app.js:8\",\"\"]]","places":"GET /invoices"}}"#).unwrap();
        let readings = json::parse_unique(br#"[{"operation":"O14","output":{"facts":[{"id":"out"}]},"deciders":[{"answer":"out","deciders":["in"]}]}]"#).unwrap();
        let facts = [source];
        let (premise, act) = express_guard_premise(&facts, &readings, "out").unwrap().unwrap();
        assert!(premise.contains("GET /invoices") && premise.contains("requireLogin"));
        assert!(act.starts_with("On Enterprise: "));
        assert!(express_guard_premise(&facts, &readings, "other").unwrap().is_none());
        assert!(express_guard_premise(&[], &readings, "out").unwrap().is_none());
    }
}

#[cfg(test)]
mod default_floor_tests {
    //! The default premise floor (`general` when no floor is given) and the strict floor unchanged,
    //! covering both interpreter assumptions and assumed_code shapes.
    use super::*;

    fn sample_inputs() -> (Vec<u8>, Vec<u8>, Vec<u8>) {
        let answer = br#"{"certificates":[],"facts":[{"id":"ans-1","kind":"kc.answer","status":"known","values":{"obligation":"OB-1","word":"holds"}},{"id":"srv-1","kind":"rel.server","status":"known","values":{"version":"14.24"}}],"readings":[],"stamp":null}"#.to_vec();
        let table = br#"{"schema":"assure-core.claims.answer-table/v1","profile_id":"kc-df","stack":"kc","release":null,"under":[{"subject":"interpreter.release","kind":"pysyn.declared_interpreter_release","operand":"release","text":"3.14.8","where":null,"premises":null}],"lines":[{"obligation_id":"OB-1","answer_kind":"kc.answer","answer_rule":null,"premise_ids":["55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23"],"disproven_premise_ids":[],"disproven_rests_on_nothing":"the word is read from the facts alone","release":{"kind":"rel.server","operand":"version","where":null},"theorem":null,"unproved":[{"what":"No theorem states this line's reading.","work":"A statement of the line's reading."}],"work":"A footing for each premise."}],"word_readings":{"holds":"holds","fails":"disproven"},"no_case":null,"stated":[]}"#.to_vec();
        let footings = br#"{"schema":"assure-core.premise-footings-print/v1","floor":{"kinds":["run"]},"premises":[{"id":"55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23","status":"premised","footing":{"kind":"run","releases":["14.24"],"record_sha256":"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8","not_established":["what the record leaves open"],"second_read":"a second hand read the run record"},"meets_floor":true,"why":"meets","work":null}]}"#.to_vec();
        (answer, table, footings)
    }

    #[test]
    fn no_floor_equals_explicit_general_byte_for_byte() {
        let (answer, table, footings) = sample_inputs();
        let no_floor = run(&answer, &table, &footings, None).expect("no-floor run");
        let explicit_general = run_with_floor(&answer, &table, &footings, None, &[], None, None, Some("general"))
            .expect("general run");
        assert_eq!(no_floor, explicit_general);
        let text_unlooked = std::str::from_utf8(&no_floor).unwrap();
        assert!(text_unlooked.contains("\"schema\":\"assure-core.claims/v3\""));
        assert!(text_unlooked.contains("\"premise_floor\":\"general\""));
        assert!(text_unlooked.contains("\"reason\":\"interpreter_files_not_looked_at\""));
        assert!(text_unlooked.contains("\"holds_on_assumed_interpreter\":0"));

        let no_floor_looked = run_with_looked(&answer, &table, &footings, None, &[], None, None, None, Some(&[]))
            .expect("no-floor looked run");
        let gen_looked = run_with_looked(&answer, &table, &footings, None, &[], None, None, Some("general"), Some(&[]))
            .expect("general looked run");
        assert_eq!(no_floor_looked, gen_looked);
        let text = std::str::from_utf8(&no_floor_looked).unwrap();
        assert!(text.contains("\"schema\":\"assure-core.claims/v3\""));
        assert!(text.contains("\"premise_floor\":\"general\""));
        assert!(text.contains("\"holds_on_assumed_interpreter\":1"));
        assert!(text.contains("\"disproven_on_assumed_interpreter\":0"));
        assert!(text.contains("\"holds\":0"));
    }

    #[test]
    fn explicit_strict_turns_absent_interpreter_to_not_established() {
        let (answer, table, footings) = sample_inputs();
        let strict_doc = run_with_looked(&answer, &table, &footings, None, &[], None, None, Some("strict"), Some(&[]))
            .expect("strict run");
        let text = std::str::from_utf8(&strict_doc).unwrap();
        assert!(text.contains("\"schema\":\"assure-core.claims/v3\""));
        assert!(text.contains("\"premise_floor\":\"strict\""));
        assert!(text.contains("\"reason\":\"interpreter_not_stated\""));
        assert!(text.contains("\"holds_on_assumed_interpreter\":0"));
    }

    #[test]
    fn no_floor_assumed_code_equals_explicit_general_byte_for_byte() {
        let answer = br#"{"certificates":[],"facts":[{"id":"ans-1","kind":"kc.answer","status":"known","values":{"obligation":"OB-1","word":"holds"}},{"id":"srv-1","kind":"rel.server","status":"known","values":{"version":"14.24"}},{"id":"route-1","kind":"kc.route","status":"known","values":{"name":"/admin"}},{"id":"shape-1","kind":"kc.assumed_shape","status":"known","values":{"shape":"kc.guard_store_unresolved","path":"app/views.py","line":12,"on":"route-1","on_kind":"kc.route"}}],"readings":[{"rule_id":"kc.rule","operation":"O14","status":"known","gaps":[],"output":{"facts":[{"id":"ans-1"}]},"deciders":[{"answer":"ans-1","deciders":["route-1"]}]}],"stamp":null}"#;
        let table = br#"{"schema":"assure-core.claims.answer-table/v1","profile_id":"kc-df-ac","stack":"kc","release":null,"under":[],"lines":[{"obligation_id":"OB-1","answer_kind":"kc.answer","answer_rule":null,"premise_ids":["55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23"],"disproven_premise_ids":[],"disproven_rests_on_nothing":"the word is read from the facts alone","release":{"kind":"rel.server","operand":"version","where":null},"theorem":null,"unproved":[{"what":"No theorem states this line's reading.","work":"A statement of the line's reading."}],"work":"A footing for each premise."}],"word_readings":{"holds":"holds","fails":"disproven"},"no_case":null,"stated":[],"assumed_shapes":{"kind":"kc.assumed_shape","classes":[{"class":"guard_indirect_store","kind":"surroundings","shapes":["kc.guard_store_unresolved"],"sentence":"No unresolved store replaces the guard.","closer":"On Enterprise: resolve the target."}]}}"#;
        let footings = br#"{"schema":"assure-core.premise-footings-print/v1","floor":{"kinds":["run"]},"premises":[{"id":"55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23","status":"premised","footing":{"kind":"run","releases":["14.24"],"record_sha256":"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8","not_established":["what the record leaves open"],"second_read":"a second hand read the run record"},"meets_floor":true,"why":"meets","work":null}]}"#;
        let no_floor = run_with_looked(answer, table, footings, None, &[], None, None, None, None).expect("no-floor ac");
        let general_ac = run_with_looked(answer, table, footings, None, &[], None, None, Some("general"), None).expect("general ac");
        assert_eq!(no_floor, general_ac);
        let text = std::str::from_utf8(&no_floor).unwrap();
        assert!(text.contains("\"schema\":\"assure-core.claims/v3\""));
        assert!(text.contains("\"premise_floor\":\"general\""));
        assert!(text.contains("\"word\":\"holds_on_assumed_code\""));
        assert!(text.contains("\"holds_on_assumed_code\":1"));

        let strict = run_with_looked(answer, table, footings, None, &[], None, None, Some("strict"), None).expect("strict ac");
        let stext = std::str::from_utf8(&strict).unwrap();
        assert!(stext.contains("\"premise_floor\":\"strict\""));
        assert!(stext.contains("\"reason\":\"assumed_code_not_read\""));
        assert!(stext.contains("\"holds_on_assumed_code\":0"));
    }

    #[test]
    fn reading_tool_premise_skips_sut_release_slot_and_still_checks_floor() {
        let sut_pid = "55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23".to_string();
        let tool_pid = "04a8e52a7971a46941bd8ac83629ad81a4919b1b3400e4b5c003c24ae2306243".to_string();
        let entry = |id: &str, meets_floor: bool, rel: &str| Entry {
            id: id.to_string(),
            meets_floor,
            work: if meets_floor { Value::Null } else { text("needs footing") },
            releases: Some(vec![rel.to_string()]),
            carried: Vec::new(),
            under: None,
            whole: obj(vec![("id", text(id))]),
        };
        let print = vec![
            entry(&sut_pid, true, "14.24"),
            entry(&tool_pid, true, "claude-sonnet-5-5+6ec90569d65b"),
        ];
        let rested = vec![sut_pid.clone(), tool_pid.clone()];
        // Without reading_tools, the tool premise fails against the SUT release slot "14.24".
        assert!(footing_rule(&rested, &print, Some("14.24"), &[]).is_some());
        // Listed in reading_tools, it passes on floor alone; held_at clears release/by/from on the tool row only.
        assert!(footing_rule(&rested, &print, Some("14.24"), &[tool_pid.clone()]).is_none());
        let held = held_at(&rested, &print, Some("14.24"), &[], GENESIS_LABEL, &[tool_pid.clone()]);
        assert_eq!(held.len(), 2);
        assert_eq!(held[0].get("release").and_then(Value::as_str), Some("14.24"));
        assert_eq!(held[0].get("by").and_then(Value::as_str), Some("run"));
        assert!(matches!(held[1].get("release"), Some(Value::Null)));
        assert!(matches!(held[1].get("by"), Some(Value::Null)));
        assert!(matches!(held[1].get("from"), Some(Value::Null)));
        // A reading tool premise that fails the footing floor still turns the claim.
        let unfooted = vec![
            entry(&sut_pid, true, "14.24"),
            entry(&tool_pid, false, "claude-sonnet-5-5+6ec90569d65b"),
        ];
        assert!(footing_rule(&rested, &unfooted, Some("14.24"), &[tool_pid]).is_some());
    }
}

#[cfg(test)]
mod pack_provenance_tests {
    use super::*;

    const P: &str = "55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23";
    const PACK_SHA: &str = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    const PACK_SHA_B: &str = "fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210";

    fn answer_for(obligation: &str) -> Vec<u8> {
        format!(
            "{{\"certificates\":[],\"facts\":[{{\"id\":\"ans-1\",\"kind\":\"kc.answer\",\"status\":\"known\",\"values\":{{\"obligation\":\"{obligation}\",\"word\":\"holds\"}}}},{{\"id\":\"srv-1\",\"kind\":\"rel.server\",\"status\":\"known\",\"values\":{{\"version\":\"14.24\"}}}}],\"readings\":[],\"stamp\":null}}"
        )
        .into_bytes()
    }

    fn footings_doc(meets: bool) -> Vec<u8> {
        if meets {
            format!(
                "{{\"schema\":\"assure-core.premise-footings-print/v1\",\"floor\":{{\"kinds\":[\"run\"]}},\"premises\":[{{\"id\":\"{P}\",\"status\":\"premised\",\"footing\":{{\"kind\":\"run\",\"releases\":[\"14.24\"],\"record_sha256\":\"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8\",\"not_established\":[\"open\"],\"second_read\":\"second hand\"}},\"meets_floor\":true,\"why\":\"meets\",\"work\":null}}]}}"
            )
            .into_bytes()
        } else {
            format!(
                "{{\"schema\":\"assure-core.premise-footings-print/v1\",\"floor\":{{\"kinds\":[\"run\"]}},\"premises\":[{{\"id\":\"{P}\",\"status\":\"premised\",\"footing\":null,\"meets_floor\":false,\"why\":\"no-record\",\"work\":\"Add a footing.\"}}]}}"
            )
            .into_bytes()
        }
    }

    fn table_with_lines(lines_json: &str) -> Vec<u8> {
        format!(
            "{{\"schema\":\"assure-core.claims.answer-table/v1\",\"profile_id\":\"kc-pack\",\"stack\":\"kc\",\"release\":null,\"under\":[],\"lines\":[{lines_json}],\"word_readings\":{{\"holds\":\"holds\",\"fails\":\"disproven\"}},\"no_case\":null,\"stated\":[]}}"
        )
        .into_bytes()
    }

    fn line_json(obligation: &str, extra: &str, theorem: &str, unproved: &str) -> String {
        format!(
            "{{\"obligation_id\":\"{obligation}\",\"answer_kind\":\"kc.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":{{\"kind\":\"rel.server\",\"operand\":\"version\",\"where\":null}},\"theorem\":{theorem},\"unproved\":{unproved},\"work\":\"Provide footing.\"{extra}}}"
        )
    }

    #[test]
    fn private_pack_provenance_emitted_on_decided_and_not_established_and_native_unchanged() {
        let unp = "[{\"what\":\"Private pack rule has no equivalence theorem.\",\"work\":\"Prove equivalence.\"}]";
        let pack_extra = format!(
            ",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{PACK_SHA}\"}}"
        );

        // 1. Native line omits "pack" completely.
        let native_table = table_with_lines(&line_json("OB-1", "", "null", unp));
        let native_out = run_with_looked(
            &answer_for("OB-1"),
            &native_table,
            &footings_doc(true),
            None,
            &[],
            None,
            None,
            None,
            None,
        )
        .expect("native decided");
        let native_doc = json::parse_unique(&native_out).expect("parse native");
        let Value::Arr(native_claims) = native_doc.get("claims").expect("claims") else {
            panic!("claims not array");
        };
        assert!(native_claims[0].get("pack").is_none());
        assert_eq!(native_claims[0].get("word").and_then(Value::as_str), Some("holds"));

        // 2. Private pack line carries "pack" verbatim on decided claim with identical decision fields.
        let priv_table = table_with_lines(&line_json("PACK.acme-tls.r1", &pack_extra, "null", unp));
        let priv_decided = run_with_looked(
            &answer_for("PACK.acme-tls.r1"),
            &priv_table,
            &footings_doc(true),
            None,
            &[],
            None,
            None,
            None,
            None,
        )
        .expect("private decided");
        let dec_doc = json::parse_unique(&priv_decided).expect("parse decided");
        let Value::Arr(dec_claims) = dec_doc.get("claims").expect("claims") else {
            panic!("claims not array");
        };
        assert_eq!(dec_claims[0].get("word").and_then(Value::as_str), Some("holds"));
        assert_eq!(dec_claims[0].get("basis").and_then(Value::as_str), Some("judgement"));
        let expected_pack = format!(
            "{{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{PACK_SHA}\"}}"
        );
        assert_eq!(
            dec_claims[0].get("pack").map(json::canonical).as_deref(),
            Some(expected_pack.as_bytes())
        );

        // 3. Private pack line STILL carries "pack" verbatim on not_established claim.
        let priv_ne = run_with_looked(
            &answer_for("PACK.acme-tls.r1"),
            &priv_table,
            &footings_doc(false),
            None,
            &[],
            None,
            None,
            None,
            None,
        )
        .expect("private not_established");
        let ne_doc = json::parse_unique(&priv_ne).expect("parse not_established");
        let Value::Arr(ne_claims) = ne_doc.get("claims").expect("claims") else {
            panic!("claims not array");
        };
        assert_eq!(ne_claims[0].get("word").and_then(Value::as_str), Some("not_established"));
        assert_eq!(ne_claims[0].get("reason").and_then(Value::as_str), Some("premise_unfooted"));
        assert_eq!(
            ne_claims[0].get("pack").map(json::canonical).as_deref(),
            Some(expected_pack.as_bytes())
        );
    }

    #[test]
    fn private_pack_refuses_all_malformed_and_spoofed_shapes() {
        let unp = "[{\"what\":\"Private rule unproved.\",\"work\":\"Prove rule.\"}]";
        let thm = format!(
            "{{\"file\":\"grammar/Example.lean\",\"name\":\"ex_thm\",\"statement_sha256\":\"{PACK_SHA}\"}}"
        );
        let good_pack = format!(
            ",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{PACK_SHA}\"}}"
        );
        let alt_pack = format!(
            ",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{PACK_SHA_B}\"}}"
        );
        let upper_sha = "0123456789ABCDEF0123456789abcdef0123456789abcdef0123456789abcdef";
        let long_slug = "a".repeat(65);

        let bad_cases: Vec<(&str, String, String)> = vec![
            ("pack_null", "PACK.acme-tls.r1".into(), line_json("PACK.acme-tls.r1", ",\"pack\":null", "null", unp)),
            ("pack_array", "PACK.acme-tls.r1".into(), line_json("PACK.acme-tls.r1", ",\"pack\":[]", "null", unp)),
            (
                "pack_extra_key",
                "PACK.acme-tls.r1".into(),
                line_json(
                    "PACK.acme-tls.r1",
                    &format!(",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{PACK_SHA}\",\"note\":\"x\"}}"),
                    "null",
                    unp,
                ),
            ),
            (
                "pack_missing_key",
                "PACK.acme-tls.r1".into(),
                line_json("PACK.acme-tls.r1", ",\"pack\":{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\"}", "null", unp),
            ),
            (
                "pack_wrong_origin",
                "PACK.acme-tls.r1".into(),
                line_json(
                    "PACK.acme-tls.r1",
                    &format!(",\"pack\":{{\"origin\":\"hosted\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{PACK_SHA}\"}}"),
                    "null",
                    unp,
                ),
            ),
            (
                "pack_uppercase_sha",
                "PACK.acme-tls.r1".into(),
                line_json(
                    "PACK.acme-tls.r1",
                    &format!(",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"acme-tls\",\"pack_sha256\":\"{upper_sha}\"}}"),
                    "null",
                    unp,
                ),
            ),
            (
                "pack_bad_slug_upper",
                "PACK.Acme.r1".into(),
                line_json(
                    "PACK.Acme.r1",
                    &format!(",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"Acme\",\"pack_sha256\":\"{PACK_SHA}\"}}"),
                    "null",
                    unp,
                ),
            ),
            (
                "pack_bad_slug_long",
                format!("PACK.{long_slug}.r1"),
                line_json(
                    &format!("PACK.{long_slug}.r1"),
                    &format!(",\"pack\":{{\"origin\":\"private_pack\",\"pack_id\":\"{long_slug}\",\"pack_sha256\":\"{PACK_SHA}\"}}"),
                    "null",
                    unp,
                ),
            ),
            (
                "pack_obligation_other_slug",
                "PACK.other.r1".into(),
                line_json("PACK.other.r1", &good_pack, "null", unp),
            ),
            (
                "pack_obligation_empty_suffix",
                "PACK.acme-tls.".into(),
                line_json("PACK.acme-tls.", &good_pack, "null", unp),
            ),
            (
                "pack_on_native_obligation",
                "SU-1".into(),
                line_json("SU-1", &good_pack, "null", unp),
            ),
            (
                "native_spoofs_pack_prefix",
                "PACK.acme-tls.r1".into(),
                line_json("PACK.acme-tls.r1", "", "null", unp),
            ),
            (
                "pack_with_theorem",
                "PACK.acme-tls.r1".into(),
                line_json("PACK.acme-tls.r1", &good_pack, &thm, unp),
            ),
            (
                "pack_with_empty_unproved",
                "PACK.acme-tls.r1".into(),
                line_json("PACK.acme-tls.r1", &good_pack, &thm, "[]"),
            ),
            (
                "pack_with_authority",
                "PACK.acme-tls.r1".into(),
                line_json("PACK.acme-tls.r1", &format!("{good_pack},\"authority\":{{\"source\":\"vendor\"}}"), "null", unp),
            ),
            (
                "pack_multiline_disagreement",
                "PACK.acme-tls.r1".into(),
                format!(
                    "{},{}",
                    line_json("PACK.acme-tls.r1", &good_pack, "null", unp),
                    line_json("PACK.acme-tls.r1", &alt_pack, "null", unp)
                ),
            ),
        ];

        let foot = footings_doc(true);
        for (label, ob, lines) in bad_cases {
            let tbl = table_with_lines(&lines);
            let ans = answer_for(&ob);
            let err = run_with_looked(&ans, &tbl, &foot, None, &[], None, None, None, None)
                .expect_err(&format!("expected refusal for {label}"));
            assert!(
                err.contains("table_malformed"),
                "case {label} returned unexpected error: {err}"
            );
        }
    }
}

#[cfg(test)]
mod pinned_package_disagreement_tests {
    use super::*;

    const P_DJ: &str = "55b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a23";
    const P_JWT: &str = "66b95748bfdf08a1923834bcb02a590ef79e823f715aedba4a9c65eb197d1a24";

    fn footings_two() -> Vec<u8> {
        format!(
            "{{\"schema\":\"assure-core.premise-footings-print/v1\",\"floor\":{{\"kinds\":[\"run\"]}},\"premises\":[{{\"id\":\"{P_DJ}\",\"status\":\"premised\",\"footing\":{{\"kind\":\"run\",\"releases\":[\"5.2.2\"],\"record_sha256\":\"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8\",\"not_established\":[\"open\"],\"second_read\":\"second hand\",\"under\":{{\"werkzeug.release\":[\"3.1.2\"]}}}},\"meets_floor\":true,\"why\":\"meets\",\"work\":null}},{{\"id\":\"{P_JWT}\",\"status\":\"premised\",\"footing\":{{\"kind\":\"run\",\"releases\":[\"2.9.0\"],\"record_sha256\":\"8ce2145b470f9e451e5e81e21254f5e753d728f7941ee0344d5ef6bbf02da3a8\",\"not_established\":[\"open\"],\"second_read\":\"second hand\"}},\"meets_floor\":true,\"why\":\"meets\",\"work\":null}}]}}"
        )
        .into_bytes()
    }

    fn str_array(v: Option<&Value>) -> Vec<&str> {
        match v {
            Some(Value::Arr(items)) => items.iter().filter_map(Value::as_str).collect(),
            _ => panic!("expected string array"),
        }
    }

    fn gap_fact(id: &str, pkg: &str, declared: &str, lock: &str, locator: &str) -> String {
        let field = String::from_utf8(json::canonical(&obj(vec![
            ("declared", text(declared)),
            ("lock", text(lock)),
            ("locator", text(locator)),
        ]))).expect("utf8 field");
        let field_json = String::from_utf8(json::canonical(&text(&field))).expect("utf8 field_json");
        format!(
            "{{\"id\":\"{id}\",\"kind\":\"syn.gap\",\"status\":\"known\",\"values\":{{\"path\":\"requirements.txt\",\"node\":null,\"line\":1,\"col\":null,\"end_line\":null,\"end_col\":null,\"construct\":\"pysyn.pinned_package_version_disagrees\",\"withholds_kind\":\"pysyn.pinned_package\",\"extent\":\"input\",\"withholds_path\":\"requirements.txt\",\"withholds_scope\":null,\"origin_scope\":null,\"withholds_name\":\"{pkg}\",\"withholds_fact\":null,\"withholds_field\":{field_json},\"cap\":null,\"met_by_kind\":null,\"met_by\":null,\"gap_reason\":\"ambiguous\",\"index\":0,\"language\":\"python\"}}}}"
        )
    }

    fn assert_five_member_disagreement_cause(cause: &Value) {
        let Value::Obj(m) = cause else {
            panic!("cause not object");
        };
        let mut keys: Vec<&str> = m.iter().map(|(k, _)| k.as_str()).collect();
        keys.sort_unstable();
        assert_eq!(keys, ["cap", "construct", "ground_outcome", "reason", "withholds_kind"]);
        assert_eq!(cause.get("construct").and_then(Value::as_str), Some("pysyn.pinned_package_version_disagrees"));
        assert_eq!(cause.get("withholds_kind").and_then(Value::as_str), Some("pysyn.pinned_package"));
        assert_eq!(cause.get("reason").and_then(Value::as_str), Some("gap"));
        assert!(matches!(cause.get("cap"), Some(Value::Null)));
        assert!(matches!(cause.get("ground_outcome"), Some(Value::Null)));
    }

    #[test]
    fn table_release_slot_withholds_with_five_member_cause_and_work() {
        let unp = "[{\"what\":\"Test rule unproved.\",\"work\":\"Prove rule.\"}]";
        let table = format!(
            "{{\"schema\":\"assure-core.claims.answer-table/v1\",\"profile_id\":\"python/django\",\"stack\":\"python-django\",\"release\":{{\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{{\"operand\":\"package\",\"text\":\"django\"}}}},\"under\":[],\"lines\":[{{\"obligation_id\":\"OB-DEP\",\"answer_kind\":\"dj.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P_DJ}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":null,\"theorem\":null,\"unproved\":{unp},\"work\":\"Provide footing.\"}},{{\"obligation_id\":\"OB-OTHER\",\"answer_kind\":\"dj.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P_JWT}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":{{\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{{\"operand\":\"package\",\"text\":\"pyjwt\"}}}},\"theorem\":null,\"unproved\":{unp},\"work\":\"Provide footing.\"}}],\"word_readings\":{{\"holds\":\"holds\",\"fails\":\"disproven\"}},\"no_case\":null,\"stated\":[]}}"
        );
        let gap = gap_fact("syn.gap:input:0", "django", "5.2.1", "5.2.2", "requirements.txt:1");
        let answer = format!(
            "{{\"certificates\":[],\"facts\":[{{\"id\":\"ans-dep\",\"kind\":\"dj.answer\",\"status\":\"known\",\"values\":{{\"obligation\":\"OB-DEP\",\"word\":\"holds\"}}}},{{\"id\":\"ans-other\",\"kind\":\"dj.answer\",\"status\":\"known\",\"values\":{{\"obligation\":\"OB-OTHER\",\"word\":\"holds\"}}}},{{\"id\":\"pin-jwt\",\"kind\":\"pysyn.pinned_package\",\"status\":\"known\",\"values\":{{\"package\":\"pyjwt\",\"release\":\"2.9.0\",\"locator\":\"requirements.txt:2\"}}}},{gap}],\"readings\":[],\"stamp\":null}}"
        );

        let out = run_with_looked(
            answer.as_bytes(),
            table.as_bytes(),
            &footings_two(),
            None,
            &[],
            None,
            None,
            None,
            None,
        )
        .expect("claims write");
        let doc = json::parse_unique(&out).expect("parse claims");
        let Value::Arr(claims) = doc.get("claims").expect("claims") else {
            panic!("claims not array");
        };
        assert_eq!(claims.len(), 2);

        let dep = &claims[0];
        assert_eq!(dep.get("obligation_id").and_then(Value::as_str), Some("OB-DEP"));
        assert_eq!(dep.get("word").and_then(Value::as_str), Some("not_established"));
        assert_eq!(dep.get("reason").and_then(Value::as_str), Some("premise_unfooted"));
        assert!(matches!(dep.get("premise_id"), Some(Value::Null)));
        assert!(dep.get("turned_by").is_none());
        assert_eq!(str_array(dep.get("gaps")), vec!["syn.gap:input:0"]);
        let Value::Arr(causes) = dep.get("gap_causes").expect("gap_causes") else {
            panic!("gap_causes not array");
        };
        assert_eq!(causes.len(), 1);
        assert_five_member_disagreement_cause(&causes[0]);
        assert_eq!(
            dep.get("work").and_then(Value::as_str),
            Some("Declared release 5.2.1 for django disagrees with lock line 5.2.2 at requirements.txt:1.")
        );

        let other = &claims[1];
        assert_eq!(other.get("obligation_id").and_then(Value::as_str), Some("OB-OTHER"));
        assert_eq!(other.get("word").and_then(Value::as_str), Some("holds"));

        let Value::Arr(top_causes) = doc.get("gap_causes").expect("top gap_causes") else {
            panic!("top gap_causes not array");
        };
        assert_eq!(top_causes.len(), 1);
        assert_five_member_disagreement_cause(&top_causes[0]);
    }

    #[test]
    fn line_own_primary_library_and_under_item_withhold_with_five_member_cause() {
        let unp = "[{\"what\":\"Test rule unproved.\",\"work\":\"Prove rule.\"}]";
        let table = format!(
            "{{\"schema\":\"assure-core.claims.answer-table/v1\",\"profile_id\":\"python/django\",\"stack\":\"python-django\",\"release\":null,\"under\":[{{\"subject\":\"werkzeug.release\",\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{{\"operand\":\"package\",\"text\":\"werkzeug\"}},\"text\":null,\"premises\":[\"{P_DJ}\"]}}],\"lines\":[{{\"obligation_id\":\"OB-OWN\",\"answer_kind\":\"dj.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P_DJ}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":{{\"kind\":\"django.opt_guard_listing\",\"operand\":\"primary_release\",\"where\":{{\"operand\":\"primary_library\",\"text\":\"django\"}}}},\"theorem\":null,\"unproved\":{unp},\"work\":\"Provide footing.\"}},{{\"obligation_id\":\"OB-UNDER\",\"answer_kind\":\"dj.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P_DJ}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":{{\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{{\"operand\":\"package\",\"text\":\"django-ok\"}}}},\"theorem\":null,\"unproved\":{unp},\"work\":\"Provide footing.\"}}],\"word_readings\":{{\"holds\":\"holds\",\"fails\":\"disproven\"}},\"no_case\":null,\"stated\":[]}}"
        );
        let gap_dj = gap_fact("syn.gap:input:0", "django", "5.2.1", "5.2.2", "requirements.txt:1");
        let gap_wz = gap_fact("syn.gap:input:1", "werkzeug", "3.1.1", "3.1.2", "requirements.txt:3");
        let answer = format!(
            "{{\"certificates\":[],\"facts\":[{{\"id\":\"ans-1\",\"kind\":\"dj.answer\",\"status\":\"known\",\"values\":{{\"obligation\":\"OB-OWN\",\"word\":\"holds\"}}}},{{\"id\":\"ans-2\",\"kind\":\"dj.answer\",\"status\":\"known\",\"values\":{{\"obligation\":\"OB-UNDER\",\"word\":\"holds\"}}}},{{\"id\":\"pin-ok\",\"kind\":\"pysyn.pinned_package\",\"status\":\"known\",\"values\":{{\"package\":\"django-ok\",\"release\":\"5.2.2\",\"locator\":\"requirements.txt:2\"}}}},{gap_dj},{gap_wz}],\"readings\":[],\"stamp\":null}}"
        );

        let out = run_with_looked(
            answer.as_bytes(),
            table.as_bytes(),
            &footings_two(),
            None,
            &[],
            None,
            None,
            None,
            None,
        )
        .expect("claims write");
        let doc = json::parse_unique(&out).expect("parse claims");
        let Value::Arr(claims) = doc.get("claims").expect("claims") else {
            panic!("claims not array");
        };

        assert_eq!(claims[0].get("word").and_then(Value::as_str), Some("not_established"));
        assert_eq!(claims[0].get("reason").and_then(Value::as_str), Some("premise_unfooted"));
        assert!(claims[0].get("turned_by").is_some());
        assert_eq!(str_array(claims[0].get("gaps")), vec!["syn.gap:input:0"]);
        assert_eq!(
            claims[0].get("work").and_then(Value::as_str),
            Some("Declared release 5.2.1 for django disagrees with lock line 5.2.2 at requirements.txt:1.")
        );
        let Value::Arr(c0) = claims[0].get("gap_causes").expect("c0") else { panic!() };
        assert_eq!(c0.len(), 1);
        assert_five_member_disagreement_cause(&c0[0]);

        assert_eq!(claims[1].get("word").and_then(Value::as_str), Some("not_established"));
        assert_eq!(claims[1].get("reason").and_then(Value::as_str), Some("premise_unfooted"));
        assert!(claims[1].get("turned_by").is_some());
        assert_eq!(str_array(claims[1].get("gaps")), vec!["syn.gap:input:1"]);
        assert_eq!(
            claims[1].get("work").and_then(Value::as_str),
            Some("Declared release 3.1.1 for werkzeug disagrees with lock line 3.1.2 at requirements.txt:3.")
        );
        let Value::Arr(c1) = claims[1].get("gap_causes").expect("c1") else { panic!() };
        assert_eq!(c1.len(), 1);
        assert_five_member_disagreement_cause(&c1[0]);
    }

    #[test]
    fn django_principal_read_walk_gap_names_the_disagreeing_release() {
        let table = b"{\"schema\":\"assure-core.claims.answer-table/v1\",\"profile_id\":\"python/django\",\"stack\":\"python-django\",\"release\":{\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{\"operand\":\"package\",\"text\":\"django\"}},\"under\":[],\"lines\":[{\"obligation_id\":\"IDENT-6\",\"answer_kind\":\"djangoa.principal_read\",\"answer_rule\":\"django_principal_read\",\"premise_ids\":[],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":null,\"theorem\":null,\"unproved\":[{\"what\":\"No theorem states this reading.\",\"work\":\"Prove the reading.\"}],\"work\":\"Trace each principal read.\"}],\"word_readings\":{\"holds\":\"holds\",\"fails\":\"disproven\",\"walk_not_read\":\"not_established\"},\"no_case\":null,\"stated\":[]}";
        let answer_fact = "{\"id\":\"principal-answer\",\"kind\":\"djangoa.principal_read\",\"status\":\"known\",\"values\":{\"obligation\":\"IDENT-6\",\"word\":\"walk_not_read\"}}";
        let other = gap_fact("syn.gap:input:1", "werkzeug", "3.1.1", "3.1.2", "requirements.txt:2");
        let django = gap_fact("syn.gap:input:0", "django", "5.2.1", "5.2.2", "requirements.txt:1");
        let matching_pin = "{\"id\":\"pin-django\",\"kind\":\"pysyn.pinned_package\",\"status\":\"known\",\"values\":{\"package\":\"django\",\"release\":\"5.2.2\",\"locator\":\"requirements.txt:1\"}}";
        for (additional_fact, disagrees) in [(&django[..], true), (matching_pin, false)] {
            let answer = format!(
                "{{\"certificates\":[],\"facts\":[{answer_fact},{other},{additional_fact}],\"readings\":[],\"stamp\":null}}"
            );
            let out = run_with_looked(
                answer.as_bytes(), table, &footings_two(), None, &[], None, None, None, None,
            ).expect("claims write");
            let doc = json::parse_unique(&out).expect("parse claims");
            let Value::Arr(claims) = doc.get("claims").expect("claims") else { panic!("claims not array") };
            let claim = &claims[0];
            assert_eq!(claim.get("word").and_then(Value::as_str), Some("not_established"));
            let Value::Arr(causes) = claim.get("gap_causes").expect("gap_causes") else { panic!("causes not array") };
            assert_eq!(doc.get("gap_causes").map(json::canonical), claim.get("gap_causes").map(json::canonical));
            if disagrees {
                assert_eq!(claim.get("reason").and_then(Value::as_str), Some("premise_unfooted"));
                assert!(matches!(claim.get("answer_word"), Some(Value::Null)));
                assert_eq!(str_array(claim.get("gaps")), ["syn.gap:input:0"]);
                assert_eq!(causes.len(), 1);
                assert_five_member_disagreement_cause(&causes[0]);
                assert_eq!(
                    claim.get("work").and_then(Value::as_str),
                    Some("Declared release 5.2.1 for django disagrees with lock line 5.2.2 at requirements.txt:1.")
                );
            } else {
                assert_eq!(claim.get("reason").and_then(Value::as_str), Some("answer_word"));
                assert_eq!(claim.get("answer_word").and_then(Value::as_str), Some("walk_not_read"));
                assert!(str_array(claim.get("gaps")).is_empty());
                assert!(causes.is_empty());
                assert_eq!(claim.get("work").and_then(Value::as_str), Some("Trace each principal read."));
            }
        }
    }

    #[test]
    fn non_ascii_or_overlong_declared_version_uses_bounded_ascii_fallback_work() {
        let unp = "[{\"what\":\"Test rule unproved.\",\"work\":\"Prove rule.\"}]";
        let table = format!(
            "{{\"schema\":\"assure-core.claims.answer-table/v1\",\"profile_id\":\"python/django\",\"stack\":\"python-django\",\"release\":{{\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{{\"operand\":\"package\",\"text\":\"django\"}}}},\"under\":[],\"lines\":[{{\"obligation_id\":\"OB-DEP\",\"answer_kind\":\"dj.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P_DJ}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":null,\"theorem\":null,\"unproved\":{unp},\"work\":\"Provide footing.\"}}],\"word_readings\":{{\"holds\":\"holds\",\"fails\":\"disproven\"}},\"no_case\":null,\"stated\":[]}}"
        );
        let long_ver = "5.".to_string() + &"9".repeat(260);
        for bad_decl in ["5.2.1-\u{00e9}", long_ver.as_str()] {
            let gap = gap_fact("syn.gap:input:0", "django", bad_decl, "5.2.2", "requirements.txt:1");
            let answer = format!(
                "{{\"certificates\":[],\"facts\":[{{\"id\":\"ans-dep\",\"kind\":\"dj.answer\",\"status\":\"known\",\"values\":{{\"obligation\":\"OB-DEP\",\"word\":\"holds\"}}}},{gap}],\"readings\":[],\"stamp\":null}}"
            );
            let out = run_with_looked(
                answer.as_bytes(),
                table.as_bytes(),
                &footings_two(),
                None,
                &[],
                None,
                None,
                None,
                None,
            )
            .expect("claims write");
            let doc = json::parse_unique(&out).expect("parse claims");
            let Value::Arr(claims) = doc.get("claims").expect("claims") else { panic!() };
            let work = claims[0].get("work").and_then(Value::as_str).expect("work");
            assert!(work.len() <= 256 && work.bytes().all(|b| (0x20..=0x7e).contains(&b)));
            assert_eq!(work, "Declared release for django disagrees with lock line 5.2.2 at requirements.txt:1.");
            let Value::Arr(cs) = claims[0].get("gap_causes").expect("gap_causes") else { panic!() };
            assert_eq!(cs.len(), 1);
            assert_five_member_disagreement_cause(&cs[0]);
        }
    }

    #[test]
    fn absent_pin_without_disagreement_gap_keeps_default_work_and_empty_gaps() {
        let unp = "[{\"what\":\"Test rule unproved.\",\"work\":\"Prove rule.\"}]";
        let table = format!(
            "{{\"schema\":\"assure-core.claims.answer-table/v1\",\"profile_id\":\"python/django\",\"stack\":\"python-django\",\"release\":{{\"kind\":\"pysyn.pinned_package\",\"operand\":\"release\",\"where\":{{\"operand\":\"package\",\"text\":\"django\"}}}},\"under\":[],\"lines\":[{{\"obligation_id\":\"OB-DEP\",\"answer_kind\":\"dj.answer\",\"answer_rule\":null,\"premise_ids\":[\"{P_DJ}\"],\"disproven_premise_ids\":[],\"disproven_rests_on_nothing\":\"read from facts\",\"release\":null,\"theorem\":null,\"unproved\":{unp},\"work\":\"Provide footing.\"}}],\"word_readings\":{{\"holds\":\"holds\",\"fails\":\"disproven\"}},\"no_case\":null,\"stated\":[]}}"
        );
        let answer = "{\"certificates\":[],\"facts\":[{\"id\":\"ans-dep\",\"kind\":\"dj.answer\",\"status\":\"known\",\"values\":{\"obligation\":\"OB-DEP\",\"word\":\"holds\"}}],\"readings\":[],\"stamp\":null}";
        let out = run_with_looked(
            answer.as_bytes(),
            table.as_bytes(),
            &footings_two(),
            None,
            &[],
            None,
            None,
            None,
            None,
        )
        .expect("claims write");
        let doc = json::parse_unique(&out).expect("parse claims");
        let Value::Arr(claims) = doc.get("claims").expect("claims") else { panic!() };
        assert_eq!(claims[0].get("word").and_then(Value::as_str), Some("not_established"));
        assert_eq!(claims[0].get("reason").and_then(Value::as_str), Some("premise_unfooted"));
        assert!(str_array(claims[0].get("gaps")).is_empty());
        assert!(matches!(claims[0].get("gap_causes"), Some(Value::Arr(v)) if v.is_empty()));
        assert_eq!(claims[0].get("work").and_then(Value::as_str), Some(WORK_RELEASE_NOT_HELD));
    }
}
