#!/usr/bin/env bash
# Runs the ledger workflow's shell step, taken from the workflow file itself, in a throwaway git repository with
# python3 replaced by a recorder, and checks which copies of the check it would run.
#
#   bash .github/test_ledger_workflow.sh [path/to/ledger.yml]
#
# Case 1, a new branch's first push (BEFORE is zeros, no pull request): the previous copy of the check, taken from
#   where the branch forked from the default branch, must run. Before 2026-12-06 it was skipped, because the
#   previous-copy block was guarded by a non-empty PREV and a new branch's PREV is empty.
# Case 2, a push to an existing branch: the previous copy is taken from BEFORE, as it always was.
# What this cannot see: GitHub's own event values and checkout; the verifier is not run, only recorded.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
wf="${1:-$here/workflows/ledger.yml}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# The `run: |` block of the step, with the step's indentation removed.
awk '
  /^        run: \|/ { on = 1; next }
  on && /^[^ ]/ { exit }
  on && /^ {0,9}[^ ]/ { exit }
  on { sub(/^          /, ""); print }
' "$wf" > "$tmp/step.sh"
[ -s "$tmp/step.sh" ] || { echo "FAIL: no run block found in $wf"; exit 1; }

mkdir -p "$tmp/bin"
cat > "$tmp/bin/python3" <<'EOF'
#!/usr/bin/env bash
echo "python3 $*" >> "$CALLS"
EOF
chmod +x "$tmp/bin/python3"

g() { git -C "$tmp/repo" -c core.autocrlf=false -c user.name=t -c user.email=t@example.invalid "$@"; }
git init -q -b main "$tmp/repo"
mkdir -p "$tmp/repo/.github"
echo 'print("check") # --root' > "$tmp/repo/.github/verify_ledger.py"
echo a > "$tmp/repo/audit.jsonl"
g add -A && g commit -q -m base
base="$(g rev-parse HEAD)"
g update-ref refs/remotes/origin/main "$base"
g checkout -q -b feature
echo b >> "$tmp/repo/audit.jsonl"
g commit -q -am one
one="$(g rev-parse HEAD)"
echo c >> "$tmp/repo/audit.jsonl"
g commit -q -am two

fails=0
run_case() {  # name, BEFORE, expected --previous of the previous copy
  : > "$tmp/calls"
  ( cd "$tmp/repo" && CALLS="$tmp/calls" PATH="$tmp/bin:$PATH" RUNNER_TEMP="$tmp/rt" GITHUB_WORKSPACE="$tmp/repo" \
      BEFORE="$2" PR_BASE="" DEFAULT_TIP="origin/main" bash -e "$tmp/step.sh" >/dev/null 2>&1 )
  if grep -q -- "$tmp/rt/previous/verify_ledger.py .*--previous $3 " "$tmp/calls"; then
    echo "PASS: $1: the previous copy of the check ran against ${3:0:12}"
  else
    echo "FAIL: $1: the previous copy of the check did not run against ${3:0:12}"; fails=$((fails + 1))
    sed 's/^/  recorded: /' "$tmp/calls"
  fi
}
run_case "new branch, first push (BEFORE zeros)" 0000000000000000000000000000000000000000 "$base"
run_case "new branch, first push (BEFORE empty)" "" "$base"
run_case "existing branch (BEFORE is its old tip)" "$one" "$one"
echo "$((3 - fails)) of 3 cases pass"
[ "$fails" -eq 0 ]
