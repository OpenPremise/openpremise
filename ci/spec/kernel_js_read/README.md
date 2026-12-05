# kernel_js_read: the JavaScript reader's rows, one kernel group

Each row runs the kernel's reader word on one planted snapshot document (the row's `snapshot.jsonl`, JSON lines
inside the row's overlay, never a tracked file of a language suffix) against the planted pinned copy under
`BASES/js-planted-pinned/pinned/`, a planted goal function (aux `goal.json`) and the reader's bounds (aux
`bounds.json`):

    js-read --snapshot {{tree}}/snapshot.jsonl --pinned {{tree}}/pinned --goals {{aux:goal.json}}
            --bounds {{aux:bounds.json}} --out {{state}}/reading.json

Every row expects exit 0, empty stdout and stderr, and the reading file by sha256 and length (its text where it
is 1024 bytes or fewer). A load refusal and the document's own stop line are the reading's stop, written, exit 0.

## The reading's form ("form 0", stated once here)

The reading is canonical JSON: keys sorted, no white space, ASCII only (every other character in backslash-u form),
then one line feed. It is one of two objects:

- `{"reading":"stop","stop":{"name":N,...}}`, with NO `paths` member; N is one of TsIngest's four stops
  (`frameUnreadable`, `otherRelease`, `tooManyFiles` with `count` and `bound`, `tooManyBytes` with `total` and
  `bound`);
- `{"reading":"paths","paths":[{"path":B64,"answer":A},...]}`, one item per entry in the document's order, B64
  the path's bytes in base64; A is `{"name":"source"}`, `{"name":"data","bytes":B64}` (a data answer carries its
  bytes) or `{"name":"listed","reason":{"name":R,...}}`, R one of TsIngest's fourteen reasons with its arguments
  by TsIngest's constructor argument names (`fault`, `which`, `bytes`, `bound`, `offset`, `step`, `c`, `code`,
  `place`, `index`, `depth`), each enumeration by its constructor's name. A document of no entry reads
  `{"paths":[],"reading":"paths"}`.

## Path-byte order (stated once here)

A planted document's entries stand in PATH-BYTE ORDER: ordered by their paths' bytes compared as unsigned bytes,
a path before every longer path it begins. A listing follows the document's order, so it is in the same order.
A row restated from a tar stream lists its members in this order, whatever order the stream held them in.

## The bounds file

`bounds.json` is one JSON object of TsIngest's six bounds by their names (`fileBytes`, `fileCount`, `jsonDepth`,
`pathBytes`, `totalBytes`, `treeDepth`), each a whole number. A row restated from another group's row gives that
row's own values. The rows first written for this group give pathBytes 64, fileBytes 1048576, totalBytes
268435456, jsonDepth 64, treeDepth 64 and fileCount 64, inside the range each of their READMEs states.

## Each row's why

The house row has no `why` key; each row's why is its overlay `README.md`. A row restated from another group's
row begins `[READ]`, names its source row and says it is a hand-written document. TO-TRY.json holds the inputs
whose expectation is owed (a figure not pinned, or a release not pinned).
