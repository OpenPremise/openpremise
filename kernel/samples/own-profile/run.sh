#!/bin/sh
# Run the sample profile over one case: sh kernel/samples/own-profile/run.sh CASE OUT
# CASE is all-tls or one-plain; OUT is a folder that does not exist yet. Run it from the tree's root, after
# `cargo build --locked --offline --release -p assure-kernel`.
set -eu
here=kernel/samples/own-profile
case_dir="$here/$1"
out="$2"
kernel=target/release/assure-kernel
digest() { python3.14 -I -B -c 'import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],"rb").read()).hexdigest())' "$1"; }

mkdir "$out"
# 1. your collector makes the facts
python3.14 -I -B "$here/collect.py" --input "$case_dir/listeners.json" --out "$out/facts.json"
# 2. the footings of the premises the claims table names (this profile names none)
echo '[]' > "$out/ids.json"
python3.14 -I -B ci/tools/premise_footings.py print --repo "$PWD" --ids "$out/ids.json" --out "$out/footings.json"
# 3. the kernel applies the rules to the facts
"$kernel" eval --served true --rules "$here/RULES.json" --facts "$out/facts.json" --out "$out/answer.json" \
    --kinds "$(digest "$here/KINDS.facts.json")=$here/KINDS.facts.json" \
    --kinds "$(digest "$here/KINDS.answers.json")=$here/KINDS.answers.json" \
    --words "$(digest "$here/WORDS.json")=$here/WORDS.json"
# 4. the kernel reads each obligation's word from the answer, held to the footings
"$kernel" claims --answer "$out/answer.json" --table "$here/CLAIMS-TABLE.json" --footings "$out/footings.json" \
    --out "$out/claims.json"
# 5. read it
python3.14 -I -B tools/read_verdict.py --out "$out"
