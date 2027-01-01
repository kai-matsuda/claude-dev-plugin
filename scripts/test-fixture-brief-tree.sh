#!/usr/bin/env bash
# Test that the brief a live fixture's seed prints tells every agent to follow the skill text of the
# tree under test (dev-lr0h, INFRA-52): the Skill tool loads the installed plugin's copy, so a run
# whose brief leaves the line out can pass on skills it was never meant to test.
# The seam is the seed's printed brief, read with no live agent: each fixture script listed in
# $briefed is seeded in a scratch directory (its FIXTURE_BASE), once per listed case, and its stdout is
# searched for the line's fixed wording. A fixture whose run spawns agents that load a dev skill
# belongs in $briefed; the others are single sessions that load the tree with claude --plugin-dir
# and spawn no agent (retro, triage, spec-to-stories, story-to-tasks).
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo_root/scripts/fixture-test-lib.sh"

# "<script> <case>" per seed whose brief must carry the line
briefed=("test-fixture-backlog.sh plan" "test-fixture-backlog.sh run")
# The line's wording a driver reads, spelled out here and not taken from the lib's definition, so
# a lib that loses it fails the test.
tree_wording="follow the skill text in $repo_root/skills/<name>/SKILL.md wherever the Skill tool loads a copy from outside $repo_root"
pass_on_wording="this same line to the brief of each agent you spawn"

fx_scratch_dir brief-tree || { echo "FAIL make the scratch dir"; exit 1; }

for entry in "${briefed[@]}"; do
  read -r script one <<<"$entry"
  brief=$(FIXTURE_BASE=$scratch "$repo_root/scripts/$script" seed "$one" 2>&1) \
    || { echo "FAIL $script seed $one"; fails=$((fails+1)); continue; }
  fx_check "$script seed $one: the brief has the follow-the-tree line" grep -qF -- "$tree_wording" <<<"$brief"
  fx_check "$script seed $one: the brief has the pass-it-on clause" grep -qF -- "$pass_on_wording" <<<"$brief"
done

fx_report_fails
