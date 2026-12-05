# Cases: the shape maker's own-kind test

Eight cases of the shape maker (`kernel/src/pysyn/shape.rs`) under a gap of extent input, or of extent file for a
path, made before it. The maker writes none of a file's facts only under such a gap whose withheld kind is one of
its own fourteen (`KINDS`); a gap of any other kind, one of the outcome maker's list among them, leaves the file's
facts all written.

| case | what is handed | at this tree |
|---|---|---|
| `own-control` | no gap | both files written |
| `own-a-file-own-kind` | a gap of extent file on `app/main.py` withholding `pysyn.boolean_operand` (the maker's own, not on the outcome maker's list) | `app/main.py` none, `app/other.py` written |
| `own-b-file-outcome-kind` | a gap of extent file on `app/main.py` withholding `syn.scope` (the outcome maker's, not the maker's own) | both written |
| `own-b-input-outcome-kind` | a gap of extent input withholding `syn.binding` (the same) | both written |
| `own-c-input-own-kind` | a gap of extent input withholding `pysyn.boolean_operand` | both none |
| `own-c-input-both-lists` | a gap of extent input withholding `syn.import` (on both lists) | both none |
| `own-c-handed-input` | no gap; the input holds one file under `__pycache__`, so the walk leaves one out and the outcome maker writes its gaps of extent input | both none |
| `own-module-name` | a gap of extent file on `app/main.py` withholding `pysyn.module_name` (on neither list) | both written |

`INPUTS.json` holds the two sources (one text, two paths), the declaration, and each case's handed gaps with its
expected lines at the tree before this test was mended (`expect_base`) and at this tree (`expect_head`);
`EXPECTED.txt` is the lines at this tree. A line `shape=written kinds=14` says the shape step returned facts of all
fourteen kinds for the path; `shape=none kinds=0` says it returned none for it.

CASES OF HANDED FACTS. Seven of the eight are of facts that no run of the tree makes: no maker before the shape
maker writes a gap of extent file or input that withholds one kind alone, so each such gap is handed to the shape
step alone, after the facts made before it, by a run program kept outside the tree; no word of the kernel does
this, and such a case is a try of one line of a maker and no run of an application. The eighth,
`own-c-handed-input`, is made from a handed input alone (the tree's own snapshot tool over the folder) and is the
same before and after the mend: the outcome maker's gaps of extent input withhold kinds on both lists.

REACH. The maker is entered once, so it meets no gap of its own. A run of the tree meets the outcome maker's gaps
alone, and each of those that withholds one of the shape maker's kinds is written beside gaps of every kind on the
outcome maker's list, at the same extent; that list holds thirteen of the fourteen and not
`pysyn.boolean_operand`. So the mend changes no run of the tree: only handed facts tell the two tests apart.

No program of this tree runs these cases.
