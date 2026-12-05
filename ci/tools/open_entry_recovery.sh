# The pusher can prove its own successful write even when check marks are unavailable.
# A later judge calls this only for a landing already identified by the app's push mark.
recover_landing() {
  local landing="$1" attempt store tip undo status receipt
  local policy="$GITHUB_WORKSPACE/protected-policy"
  for ((attempt=1; attempt<=ATTEMPTS; attempt++)); do
    store="$W/recover-$attempt"
    new_store "$store" && fetch_loose "$store" "+refs/heads/main:refs/heads/recovery" && no_pack "$store" || continue
    tip="$(git -C "$store" rev-parse --verify 'refs/heads/recovery^{commit}')" || continue
    receipt="$W/recovery-$attempt.json"
    python3 -I -B "$policy/ci/tools/open_entry_transport.py" recover --repo "$store" --head "$landing" \
      --ref refs/heads/recovery --gates "$policy" --name "$MERGE_NAME" --email "$MERGE_EMAIL" \
      --timestamp "$(date -u +%s)" >"$receipt" || return 1
    undo="$(python3 -I -B -c '
import json, re, sys
landing, tip = sys.argv[1:]
record = json.load(sys.stdin)
if record.get("undone") != landing or record.get("base") != tip:
    sys.exit("recovery receipt does not match the landing and tip")
fields = [field for field in ("undo", "already_undone") if field in record]
if len(fields) != 1:
    sys.exit("recovery receipt needs one undo decision")
field = fields[0]
commit = record[field]
if not isinstance(commit, str) or not re.fullmatch(r"[a-f0-9]{%d}" % len(tip), commit):
    sys.exit("recovery receipt has an invalid commit")
print("complete" if field == "already_undone" else commit)
' "$landing" "$tip" <"$receipt")" || return 1
    if [ "$undo" = complete ]; then
      say "Recovery already stands on main for $landing"
      return 0
    fi
    [ "$(git -C "$store" rev-parse --verify "$undo^")" = "$tip" ] || return 1
    mint push || return 1
    status=0; push_main "$store" "$undo" "$tip" || status=$?
    if [ "$status" = 0 ]; then
      say "Recovery removed the admitted blobs of $landing in $undo"
      # Losing this mark cannot resurrect the contribution. Never undo an undo.
      ( push_mark "$undo" ) || say "The recovery commit $undo is on main without a confirmed push mark"
      return 0
    fi
    [ "$status" != 3 ] || return 1
    # A lost response or a moved tip is reconciled from the ref on the next attempt.
  done
  return 1
}
bounded_landing() {
  GH_TOKEN="$API_TOKEN" python3 -I -B "$GITHUB_WORKSPACE/protected-policy/ci/tools/open_entry_attest.py" \
    --repo "$REPO" --head "$1" --app "$APP_ID" --timeout-seconds "${ATTEST_TIMEOUT_SECONDS:-3180}"
}

# A push mark identifies the pusher. The gate judgment belongs to the current landing.
current_landing() {
  walk_now "$2"
  if [ -z "$OPENED_BY" ] && [ "$NEAR" = "$1" ] && [ "$NEARKIND" = landing ]; then
    return 0
  fi
  say "Landing $1 was superseded on main. This observer makes no landing decision."
  return 1
}

confirm_landing() {
  local landing="$1" decision=0
  current_landing "$landing" attest-before || return 1
  mint mark || return 2
  mark_unjudged "$landing" || decision=$?
  case "$decision" in
    0) judge_mark "$landing" success "" || say "The positive mark response was unavailable. Reading the judgment." ;;
    3) ;;  # another observer recorded green
    4) return 4 ;;  # red was earlier
    *) return 2 ;;
  esac
  # A lost mark response, a simultaneous earlier red, or a completed undo can all change the answer.
  current_landing "$landing" attest-after || return 1
  case "$JUDG" in
    GREEN) return 0 ;;
    RED) RW="$(red_words "$NMK")" || return 2; return 4 ;;
    *) return 2 ;;
  esac
}
