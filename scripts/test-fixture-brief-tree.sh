#!/usr/bin/env bash
# Test that the brief a live fixture's seed prints tells every agent to follow the skill text of the
# tree under test (dev-lr0h, INFRA-52): unless the session runs under claude --plugin-dir <tree>, the
# Skill tool loads the installed plugin's copy, so a run whose brief leaves the line out can pass on
# skills it was never meant to test.
# The seam is the seed's printed brief (its stdout and stderr), read with no live agent: each fixture
# script listed in $briefed is seeded in a scratch directory (its FIXTURE_BASE), once per case it
# lists, and the output is searched for the line's fixed wording. The other fixtures are left out
# because each brief there names the tree's SKILL.md by absolute path, and the skill it drives spawns
# no agent and loads no other dev skill; dag, stories and stage-boundary print no brief.
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo_root/scripts/fixture-test-lib.sh"

# The fixture scripts whose seed must print the line, each seeded once per case it lists
briefed=(test-fixture-backlog.sh)
# The line's wording a driver reads, spelled out here and not taken from the lib's definition, so
# a lib that loses it fails the test.
tree_wording="follow the skill text in $repo_root/skills/<name>/SKILL.md wherever the Skill tool loads a copy from outside $repo_root"
pass_on_wording="this same line to the brief of each agent you spawn"

fx_scratch_dir brief-tree || { echo "FAIL make the scratch dir"; exit 1; }

for script in "${briefed[@]}"; do
  # a script's own usage line lists its cases: "cases: plan run"
  cases=$("$repo_root/scripts/$script" seed none 2>&1 | sed -n 's/.*cases: //p')
  fx_check "$script lists its cases" test -n "$cases"
  for one in $cases; do
    brief=$(FIXTURE_BASE=$scratch "$repo_root/scripts/$script" seed "$one" 2>&1) \
      || { echo "FAIL $script seed $one"; echo "$brief"; fails=$((fails+1)); continue; }
    fx_check "$script seed $one: the brief has the follow-the-tree line" grep -qF -- "$tree_wording" <<<"$brief"
    fx_check "$script seed $one: the brief has the pass-it-on clause" grep -qF -- "$pass_on_wording" <<<"$brief"
  done
done

fx_report_fails
