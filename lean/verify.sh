#!/usr/bin/env bash
# Run from any directory. Redirect stdout and stderr to preserve the transcript.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
project=$(cd -- "${1:-$HOME/open-math-agents/.oma/formal-conjectures}" && pwd)
mathlib="$project/.lake/packages/mathlib"
if [[ ! -d "$mathlib" && -f "$project/Mathlib.lean" ]]; then
    mathlib="$project"
fi
export PATH="$HOME/.elan/bin:$PATH"
ELAN_TOOLCHAIN=$(cat "$project/lean-toolchain")
export ELAN_TOOLCHAIN
build=$(mktemp -d)
trap 'rm -rf -- "$build"' EXIT
mkdir "$build/OMAStatements"
# Resolve the two local modules explicitly. All other imports use Lake's paths.
python3 - "$build" <<'PYTHON'
import json
from pathlib import Path
import sys

build = Path(sys.argv[1])
statement = "OMAStatements.S_mo_157725"
artifacts = {statement: [[str(build / "OMAStatements" / "S_mo_157725.olean")]]}
for name in ("Proof", "Audit"):
    setup = {"name": name, "isModule": False, "importArts": artifacts,
             "options": {}, "plugins": [], "dynlibs": []}
    (build / (name + ".json")).write_text(json.dumps(setup))
    if name == "Proof":
        artifacts[name] = [[str(build / "Proof.olean")]]
PYTHON
run() {
    printf '$'
    printf ' %q' "$@"
    printf '\n'
    local status=0
    "$@" > "$build/output" 2>&1 || status=$?
    cat "$build/output"
    printf 'exit %d\n' "$status"
    return "$status"
}
lake_env=(lake --dir "$project" env)
cd "$here"
date -u '+Verification started %Y-%m-%d %H:%M:%S UTC'
run sha256sum mo-157725.lean OMAStatements/S_mo_157725.lean
run "${lake_env[@]}" lean --version
run git -C "$mathlib" rev-parse HEAD
grep -Fqx '0df444a360eaa60ab8c11dca51a86af692955474' "$build/output"
# This exact source has only line comments and contains no string literals.
run python3 - <<'PYTHON'
from pathlib import Path
import hashlib
import re

proof = Path("mo-157725.lean").read_bytes()
statement = Path("OMAStatements/S_mo_157725.lean").read_bytes()
for data, expected in (
    (proof, "3de03febce397a6b5d0f1d46c2ddb091dcd681b8ecd70c5c1e32760d4dc48836"),
    (statement, "d431745876a7cb82020a6ea44c543619310729f3e5fd9eb63e5a4fc66f7aa44c"),
):
    if hashlib.sha256(data).hexdigest() != expected:
        raise SystemExit("Source differs from the merged artifact")
code = re.sub(r"--[^\n]*", "", proof.decode("utf-8"))
declarations = re.findall(r"^(?:private )?(theorem|lemma) ", code, re.MULTILINE)
holes = len(re.findall(r"\b(?:sorry|admit)\b", code))
print(f"Proof: {len(proof)} bytes, {len(proof.splitlines())} lines, "
      f"{declarations.count('theorem')} theorem, {declarations.count('lemma')} lemma, "
      f"{holes} sorry/admit terms")
print(f"Statement: {len(statement)} bytes, {len(statement.splitlines())} lines")
if holes:
    raise SystemExit("Proof contains a placeholder")
PYTHON
printf 'Statement context (upstream placeholder)\n'
run "${lake_env[@]}" lean -R "$here" -o "$build/OMAStatements/S_mo_157725.olean" OMAStatements/S_mo_157725.lean
printf 'Exact proof file, default diagnostics\n'
proof_args=(--setup="$build/Proof.json" -R "$here")
run "${lake_env[@]}" lean "${proof_args[@]}" mo-157725.lean
printf 'Default proof warnings: %s\n' "$(grep -c ': warning:' "$build/output" || true)"
printf 'Exact proof file, excluding the haveI style preference only\n'
run "${lake_env[@]}" lean "${proof_args[@]}" -Dlinter.style.haveILetI=false -DwarningAsError=true -o "$build/Proof.olean" mo-157725.lean
printf 'Proof diagnostics with this style setting: 0 warnings, 0 errors.\n'
run "${lake_env[@]}" lean --setup="$build/Audit.json" -DwarningAsError=true -R "$here" Audit.lean
grep -Fqx "'OMA.solution' depends on axioms: [propext, Classical.choice, Quot.sound]" "$build/output"
printf 'Proof dependency audit: 0 sorry (no sorryAx), 0 project-specific axioms.\n'
date -u '+Verification finished %Y-%m-%d %H:%M:%S UTC'
