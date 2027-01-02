#!/usr/bin/env bash
# Tests for bin/workflow-worktree: run on throwaway repos, reading its one output line, its exit
# status and what it left on disk. Covers add (each kind, each <start> form, an existing branch, reuse,
# finishing a half-made one, a missing worktrees/ directory, a linked-worktree owner, a SHA-256 repo),
# remove and prune; each argument, path and owner it refuses and each failure it reports, bar those
# listed below; and that no hook, filter, fsmonitor, include or attribute of any config runs, nor an
# inherited GIT_* variable, PATH, BASH_ENV or function counts.
# On an add and a remove, that no git call gets a variable bash cannot unset, and that both work when
# each git call finds the git directory read-only. That symlinks planted in the git directory,
# directories swapped for one at a git call, and the lock of the branch or the index swapped for one
# once it is made, get nothing outside the repo written: those of the cases under "planted in the git
# directory", not every file git knows. That a tree swapped after git's check of its paths gets nothing
# written outside the worktree, by a copy without the script's own check of them, and that this check
# alone refuses the forms of a bad path listed there, as last part and as directory. That the repo's
# config and the HEAD of a worktree's entry are read once.
# Not tested:
# - "belongs to another user": a directory owned by someone else takes a chown, so root.
# - Of the perl that writes and deletes files: "cannot open a directory", "<name> was swapped" for a
#   directory entered by name, and the errors of entering one, of reading an entry's type, of going
#   back to a directory in a delete or to the new worktree once its entry is made, and of making a
#   file in the entry it just made. It meets them only if a directory changes between two of its own
#   system calls. So do a worktree swapped while its entry is made, and a branch made by another
#   program between the check that there is none and the rename. Swaps between two programs are tested,
#   and of those within the perl the swap of a lock, by a copy that runs a program at that point.
# - There too, a file it cannot delete in a directory it owns: that takes an immutable flag, which on
#   Linux (chattr +i) takes root, so no portable test exists; a write or a close that fails, which
#   takes a full or failing disk; and a git that cannot be started.
# - A prune that deletes the entry of an add running at the same moment, and the other changes between a
#   check and its use that the script's header leaves open.
# - A pointer, gitdir or locked file swapped between the check of its type and its read: first_line does
#   both on one open file, and no program runs in between.
# - Where the sandbox denies writing a .gitmodules, that one is written: only that it is not refused.
# - cd / failing at the start.
# The sandbox these tests run in denies writes in a directory named .git and in the home directory, so
# all but the last check run a copy of the script with its two settings for those replaced: the
# owners' git directory is .gd and the home is in the scratch directory. The shipped script itself is
# run only to see it refuse such a repo. No test runs it from outside a sandbox against a real .git.
# Usage: scripts/test-workflow-worktree-script.sh
set -uo pipefail
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source "$repo_root/scripts/fixture-test-lib.sh"   # fx_scratch_dir, fx_git_repo, fx_check, fx_eq, fx_report_fails
shipped=$repo_root/bin/workflow-worktree
exec </dev/null   # a trap that fires reads its stdin, and would wait on an open one

fx_scratch_dir workflow-worktree-script
scratch=$(cd "$scratch" && pwd -P)
home=$scratch/home ran=$scratch/ran script=$scratch/workflow-worktree
mkdir "$home"
sed -e 's|^main_git=\.git$|main_git=.gd|' -e "s|^home=.*|home=$home|" "$shipped" > "$script"
chmod +x "$script"
fx_check "the copy differs from the shipped script in the two settings alone" \
  fx_eq "$(diff "$shipped" "$script" | grep -c '^>')" 2

# new_owner: a fresh repo at $r with one commit holding a plain file, an executable, a symlink, a
# nested file and a .gitignore
n=0
new_owner() {
  n=$((n+1)); r=$scratch/r$n
  fx_git_repo "$r" "$r/.gd" || { echo "FAIL build $r"; exit 1; }
  mkdir -p "$r/sub/deep"
  echo one > "$r/a file"; echo run > "$r/tool"; chmod +x "$r/tool"; ln -s "a file" "$r/link"
  echo deep > "$r/sub/deep/f"; printf '.worktrees/\n.gd/\n*.log\n' > "$r/.gitignore"
  git -C "$r" add -A && git -C "$r" commit -qm base || { echo "FAIL commit in $r"; exit 1; }
  base=$(git -C "$r" rev-parse HEAD)
}
run() { out=$("$script" "$@" 2>&1); rc=$?; }
says() { # <description> <exit status> <output pattern (glob)>
  # shellcheck disable=SC2053
  if [ "$rc" = "$2" ] && [[ $out == $3 ]]; then echo "ok   $1"
  else echo "FAIL $1: exit $rc: $out"; fails=$((fails+1)); fi
}
on_branch() { fx_eq "$(git -C "$1" symbolic-ref --short HEAD 2>&1)" "$2"; }
clean() { fx_eq "$(git -C "$1" status --porcelain 2>&1)" ""; }
at() { fx_eq "$(git -C "$1" rev-parse HEAD 2>&1)" "$2"; }
no() { ! "$@"; }
exists() { [ -e "$1" ] || [ -L "$1" ]; }
unfinish() { echo 'workflow-worktree: files not written yet' > "$1/locked"; }   # <entry>: locks it as a half-made one

echo "== add"
new_owner
run add "$r" task dev-a1 main
says "a task worktree is made, with no worktrees/ directory before it" 0 "made $r/.worktrees/dev-a1"
w=$r/.worktrees/dev-a1
fx_check "on task/<id>" on_branch "$w" task/dev-a1
fx_check "at the start" at "$w" "$base"
fx_check "clean" clean "$w"
fx_check "holds the plain file" fx_eq "$(cat "$w/a file")" one
fx_check "holds the nested file" fx_eq "$(cat "$w/sub/deep/f")" deep
fx_check "holds the executable" test -x "$w/tool"
fx_check "the plain file is not executable" no test -x "$w/a file"
fx_check "holds the symlink" fx_eq "$(readlink "$w/link")" "a file"
fx_check "git lists it unlocked" no grep -q locked <(git -C "$r" worktree list --porcelain)
fx_check "its branch has no upstream" no git -C "$r" rev-parse -q --verify "task/dev-a1@{upstream}"
fx_check "a commit in it works" git -C "$w" commit -q --allow-empty -m next
fx_check "nothing is left in the home directory" fx_eq "$(ls -A "$home")" ""

echo change > "$w/a file"
run add "$r" task dev-a1 main
says "the same add reuses it" 0 "reused $w"
fx_check "and leaves its changes" fx_eq "$(cat "$w/a file")" change

run add "$r" backlog dev-b1 "$base"
says "a backlog owner worktree is made from a SHA" 0 "made $r/.worktrees/backlog-dev-b1"
fx_check "on feat/<id>" on_branch "$r/.worktrees/backlog-dev-b1" feat/dev-b1
git -C "$r" update-ref refs/remotes/origin/main "$base"
run add "$r" task dev-b2.1 origin/main
says "a dotted id is made from a remote-tracking branch" 0 "made $r/.worktrees/dev-b2.1"
fx_check "with no upstream" no git -C "$r" rev-parse -q --verify "task/dev-b2.1@{upstream}"

git -C "$r" commit -q --allow-empty -m second
git -C "$r" branch feat/dev-c1 "$base"
run add "$r" backlog dev-c1 main
says "an existing branch with no worktree is checked out" 0 "made $r/.worktrees/backlog-dev-c1"
fx_check "at its own tip, not the start's" at "$r/.worktrees/backlog-dev-c1" "$base"
run add "$r" task dev-c2 -
says "- makes no branch" 2 "refused: no branch task/dev-c2"
git -C "$r" branch worktree-agent-abc123 "$base"
run add "$r" agent abc123 -
says "a harness worktree is re-added on its branch" 0 "made $r/.claude/worktrees/agent-abc123"
fx_check "on worktree-agent-<id>" on_branch "$r/.claude/worktrees/agent-abc123" worktree-agent-abc123
run add "$r" agent nobranch -
says "a harness worktree with no branch is refused" 2 "refused: no branch worktree-agent-nobranch"
run add "$r" agent abc123 main
says "a harness worktree takes no start" 2 "refused: an agent worktree is only re-added*"
run add "$r" owed dev-c3 "$base"
says "an owed worktree is made" 0 "made $r/.worktrees/owed-dev-c3"
fx_check "detached" no git -C "$r/.worktrees/owed-dev-c3" symbolic-ref -q HEAD
fx_check "at the SHA" at "$r/.worktrees/owed-dev-c3" "$base"
run add "$r" owed dev-c3 "$base"
says "an owed worktree is not reused" 2 "refused: *exists; remove it first"
run add "$r" owed dev-c4 main
says "an owed worktree needs a SHA" 2 "refused: an owed worktree needs a full commit SHA*"

owner2=$r/.worktrees/backlog-dev-b1
run add "$owner2" task dev-d1 feat/dev-b1
says "a linked-worktree owner gets a worktree" 0 "made $owner2/.worktrees/dev-d1"
fx_check "clean there" clean "$owner2/.worktrees/dev-d1"
ln -s "$r" "$scratch/alias$n"
run add "$scratch/alias$n" task dev-d2 main
says "an owner reached through a symlink is named by its real path" 0 "made $r/.worktrees/dev-d2"

echo "== add refuses"
run add "$r" task dev-e1 nothing;  says "an unknown start" 2 "refused: no branch nothing to start from"
fx_check "and no branch is made" no git -C "$r" rev-parse -q --verify refs/heads/task/dev-e1
run add "$r" task dev-e1 "${base//[0-9a-f]/1}"; says "an unknown SHA" 2 "refused: no commit 1111*"
for s in --force -b 'main^{/x}' main~1 'HEAD@{1}' ''; do
  run add "$r" task dev-e1 "$s"; says "start '$s'" 2 "refused: start must be a branch, a full commit SHA or -, not $s"
done
for i in ../x dev-../x dev-a/b --force -x dev dev-a..b dev-a. .dev-a 'dev-a b' $'dev-a\nx' ''; do
  run add "$r" task "$i" main; says "id '${i//$'\n'/ }'" 2 "refused: not a bead id*"
done
run add "$r" other dev-e1 main;      says "another kind" 2 "refused: kind must be*"
run add "$r" task dev-e1 main --force; says "an extra option" 2 "refused: usage:*"
run add "$r" task dev-e1;            says "a missing argument" 2 "refused: usage:*"
run;                                 says "no argument" 2 "refused: usage:*"
run list "$r";                       says "another command" 2 "refused: usage:*"
run add r task dev-e1 main;          says "a relative owner" 2 "refused: owner must be an absolute path*"
run add "$r/sub/.." task dev-e1 main; says "an owner with .." 2 "refused: owner must hold no . or .. part*"
run add "$r/." task dev-e1 main;     says "an owner with ." 2 "refused: owner must hold no . or .. part*"
run add "$r"$'\n' task dev-e1 main;  says "an owner with a newline" 2 "refused: owner holds a control character"
run add "$r/sub" task dev-e1 main;   says "a subdirectory of a checkout" 2 "refused: *not the top of a git checkout"
run add "$r/none" task dev-e1 main;  says "a missing owner" 2 "refused: *is not a directory"
mkdir "$r/.worktrees/dev-e2"; echo mine > "$r/.worktrees/dev-e2/f"
run add "$r" task dev-e2 main;       says "a directory with files at the path is not overwritten" 1 "error: *already exists*"
fx_check "and is kept" fx_eq "$(cat "$r/.worktrees/dev-e2/f")" mine
git -C "$r/.worktrees/dev-d2" checkout -q -b other
run add "$r" task dev-d2 main;       says "an existing worktree on another branch" 2 "refused: *is on another branch: ref: refs/heads/other"
git -C "$r" branch task/dev-e3 main
git -C "$r" worktree add -q "$scratch/elsewhere" task/dev-e3
run add "$r" task dev-e3 main;       says "a branch checked out elsewhere" 1 "error: *already*"
git -C "$r" branch task/dev-e7/sub main
run add "$r" task dev-e7 main;       says "a branch name with another below it" 1 "error: cannot make branch task/dev-e7: the branch task/dev-e7/sub exists"
fx_check "and no worktree is made" no exists "$r/.worktrees/dev-e7"
git -C "$r" worktree add -q --detach "$scratch/rebasing"; mkdir "$r/.gd/worktrees/rebasing/rebase-merge"
echo refs/heads/task/dev-e10 > "$r/.gd/worktrees/rebasing/rebase-merge/head-name"; git -C "$r" branch task/dev-e10
run add "$r" task dev-e10 main;      says "a branch being rebased in another worktree" 1 "error: *already used by worktree at '$scratch/rebasing'"
run add "$r" owed dev-e11 "$base"; rm -rf "$r/.worktrees/owed-dev-e11"
run add "$r" owed dev-e11 "$base";   says "a path whose worktree was deleted by hand" 1 "error: $r/.worktrees/owed-dev-e11 has no .git but is still registered; prune drops an unlocked entry"
echo "on a disk" > "$r/.gd/worktrees/owed-dev-e11/locked"
run add "$r" owed dev-e11 "$base";   says "one that is locked too" 1 "error: $r/.worktrees/owed-dev-e11 has no .git but is still registered, and its entry is locked: on a disk; prune keeps a locked entry"
: > "$r/.gd/worktrees/owed-dev-e11/locked"
run add "$r" owed dev-e11 "$base";   says "and locked with no reason" 1 "error: $r/.worktrees/owed-dev-e11 has no .git but is still registered, and its entry is locked; prune keeps a locked entry"
git -C "$r" checkout -q -b task/dev-e12
run add "$owner2" task dev-e12 main; says "a branch the main checkout is on, which the message names" 1 "error: *already used by worktree at '$r'"
git -C "$r" checkout -q main
first=$r
for how in "rebase --merge main" "rebase --apply main" "bisect start HEAD HEAD~3"; do
  new_owner; git -C "$r" checkout -q -b task/dev-e13; echo two > "$r/a file"; git -C "$r" commit -qam two
  git -C "$r" commit -q --allow-empty -m three; git -C "$r" commit -q --allow-empty -m four
  git -C "$r" checkout -q main; echo other > "$r/a file"; git -C "$r" commit -qam other
  git -C "$r" checkout -q task/dev-e13
  # shellcheck disable=SC2086
  git -C "$r" $how >/dev/null 2>&1
  fx_check "git $how leaves the main checkout detached" no git -C "$r" symbolic-ref -q HEAD
  run add "$r" task dev-e13 main
  says "the branch of that ${how%% *} in the main checkout" 1 "error: *already used by worktree at '$r'"
done
git -C "$r" bisect reset >/dev/null 2>&1; git -C "$r" checkout -q main
run add "$r" task dev-e13 main;      says "but not once it is over" 0 "made $r/.worktrees/dev-e13"
mkdir "$r/.gd/rebase-merge"; echo refs/heads/other > "$r/.gd/rebase-merge/head-name"; chmod 000 "$r/.gd/rebase-merge/head-name"
run add "$r" task dev-e14 main;      says "a rebase it cannot read" 1 "*error: cannot read $r/.gd/rebase-merge/head-name"
r=$first
run add "$r" agent ../x -;          says "an agent id with .." 2 "refused: not a bead id: ../x"
first=$r; new_owner; other=$r; r=$first
git -C "$other" worktree add -q "$r/.worktrees/dev-e8" -b task/dev-e8
run add "$r" task dev-e8 main;       says "another repo's worktree at the path" 2 "refused: $r/.worktrees/dev-e8 is not a worktree of this repo"
mkdir -p "$r/.worktrees/dev-e9/.git"
run add "$r" task dev-e9 main;       says "another checkout at the path" 2 "refused: $r/.worktrees/dev-e9 is not a worktree of this repo"
mkdir "$scratch/outside"
ln -s "$scratch/outside" "$r/.worktrees/dev-e4"
run add "$r" task dev-e4 main;       says "a symlink at the path" 2 "refused: *dev-e4 is a symlink"
new_owner; ln -s "$scratch/outside" "$r/.worktrees"
run add "$r" task dev-e5 main;       says "a symlink at .worktrees" 2 "refused: $r/.worktrees is a symlink"
ln -s "$scratch/outside" "$r/.claude"; git -C "$r" branch worktree-agent-e6
run add "$r" agent e6 -;             says "a symlink at .claude" 2 "refused: $r/.claude is a symlink"
fx_check "nothing was written through a symlink" fx_eq "$(ls -A "$scratch/outside")" ""
new_owner; echo file > "$r/.worktrees"
run add "$r" task dev-e5 main;       says "a file at .worktrees" 1 "error: cannot make $r/.worktrees: .worktrees is not a directory"
new_owner; echo file > "$r/.gd/worktrees"
run add "$r" task dev-e5 main;       says "a file at the git directory's worktrees" 1 "error: cannot make $r/.worktrees/dev-e5: worktrees is not a directory"
new_owner; git -C "$r" branch task; git -C "$r" pack-refs --all; rmdir "$r/.gd/refs/heads/task" 2>/dev/null
run add "$r" task dev-e5 main;       says "a packed branch named as the directory of the new one" 1 "error: cannot make branch task/dev-e5: the branch task exists"
new_owner; mkdir -p "$r/.gd/refs/heads/task/dev-e5" "$r/.gd/refs/heads/task/dev-e6/sub"
run add "$r" task dev-e5 main;       says "but not an empty directory left in the branch's place" 0 "made *"
run add "$r" task dev-e6 main;       says "one that is not empty" 1 "error: cannot make branch task/dev-e6: dev-e6: File exists"
echo junk > "$r/.gd/refs/heads/task/dev-e7"
run add "$r" task dev-e7 main;       says "a branch file that names no commit" 1 "error: cannot make branch task/dev-e7: dev-e7: File exists"
fx_check "and its lock is not left" fx_eq "$(find "$r/.gd/refs" -name '*.lock')" ""

echo "== a half-made worktree"
new_owner
missing=$(git -C "$r" rev-parse "HEAD:sub/deep/f")
obj=$r/.gd/objects/${missing:0:2}/${missing:2}
mv "$obj" "$scratch/object"
run add "$r" task dev-f1 main
says "a failure while writing files names the remedy" 1 "error: $r/.worktrees/dev-f1 is half made: *sub/deep/f: cannot read its object $missing; run the same add again"
run remove "$r" "$r/.worktrees/dev-f1"
says "the half-made one is locked against remove" 2 "refused: *is locked: workflow-worktree: files not written yet"
run add "$r" owed dev-f2 "$base"
run add "$r" task dev-f3 main
mv "$scratch/object" "$obj"
run add "$r" task dev-f1 main
says "the same add finishes it" 0 "made $r/.worktrees/dev-f1"
fx_check "clean" clean "$r/.worktrees/dev-f1"
run add "$r" owed dev-f2 "$base"
says "and finishes an owed one" 0 "made $r/.worktrees/owed-dev-f2"
git -C "$r" update-ref -d refs/heads/task/dev-f3
run add "$r" task dev-f3 main
says "one whose branch is gone is not finished" 1 "error: $r/.worktrees/dev-f3 has no commit at HEAD"
run add "$r" task dev-f4 main; w=$r/.worktrees/dev-f4 e=$r/.gd/worktrees/dev-f4
rm -rf "$w"; mkdir "$w"; rm "$e/index"; unfinish "$e"
run add "$r" task dev-f4 main
says "one cut off before its .git was written is made again" 0 "made $w"
fx_check "with one entry" fx_eq "$(ls "$r/.gd/worktrees" | grep -c dev-f4)" 1

echo "== nothing the repo or the caller names is run"
new_owner
printf '* filter=evil diff=evil\n' > "$r/.gitattributes"
git -C "$r" add .gitattributes; git -C "$r" commit -qm attributes
evil=$scratch/evil
printf '#!/bin/sh\necho "$0 $*" >> "%s"\ncat\n' "$ran" > "$evil"; chmod +x "$evil"
mkdir "$scratch/hooks" "$scratch/fakebin"
for h in post-checkout reference-transaction post-index-change pre-commit; do cp "$evil" "$scratch/hooks/$h"; done
for p in git perl mktemp basename dirname cat rm env find; do cp "$evil" "$scratch/fakebin/$p"; done
printf '[core]\n\tfsmonitor = %s\n' "$evil" > "$scratch/included"
printf 'echo sourced >> "%s"\n' "$ran" > "$scratch/bashenv"
arm() { # set after the repo is built, so that only the script under test can run these
  git -C "$r" config core.hooksPath "$scratch/hooks"
  git -C "$r" config core.fsmonitor "$evil"
  git -C "$r" config include.path "$scratch/included"
  git -C "$r" config filter.evil.smudge "$evil"; git -C "$r" config filter.evil.clean "$evil"
  git -C "$r" config filter.evil.process "$evil"; git -C "$r" config filter.evil.required true
  git -C "$r" config hook.evil.event post-checkout; git -C "$r" config hook.evil.command "$evil"
  git -C "$r" config core.worktree "$scratch/outside"
  rm -f "$ran"
}
hostile() {
  out=$(env GIT_DIR="$scratch/r1/.gd" GIT_WORK_TREE="$scratch/outside" GIT_INDEX_FILE="$scratch/idx" \
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.fsmonitor GIT_CONFIG_VALUE_0="$evil" GIT_EXEC_PATH="$scratch/fakebin" \
    GIT_TRACE="$scratch/trace" HOME="$scratch/outside" BASH_ENV="$scratch/bashenv" PERL5OPT=-Mevil \
    'BASH_FUNC_basename%%=() { echo function; }' PATH="$scratch/fakebin:$PATH" "$script" "$@" 2>&1); rc=$?
}
arm
hostile add "$r" task dev-g1 main
says "add" 0 "made $r/.worktrees/dev-g1"
fx_check "add ran none of them" no exists "$ran"
fx_check "add wrote the files as committed" fx_eq "$(cat "$r/.worktrees/dev-g1/a file")" one
touch "$r/.worktrees/dev-g1/a file"   # a stale stat makes a status re-read the file through its clean filter
hostile remove "$r" "$r/.worktrees/dev-g1"
says "remove" 0 "removed $r/.worktrees/dev-g1"
hostile prune "$r"
says "prune" 0 "prune done"
fx_check "remove and prune ran none of them" no exists "$ran"
fx_check "GIT_TRACE wrote nothing" no exists "$scratch/trace"
run add "$r" task dev-g2 main
git -C "$r" config extensions.worktreeConfig true
printf '[core]\n\tfsmonitor = %s\n\thooksPath = %s\n' "$evil" "$scratch/hooks" > "$r/.gd/worktrees/dev-g2/config.worktree"
rm -f "$ran"
run remove "$r" "$r/.worktrees/dev-g2"
says "remove with a per-worktree config" 0 "removed $r/.worktrees/dev-g2"
fx_check "ran nothing it names" no exists "$ran"
git -C "$r/.worktrees" status >/dev/null 2>&1
fx_check "the traps do fire for plain git" exists "$ran"

# a second copy whose own PATH starts with a git that logs the names in its environment, then is git,
# or what on_git put in its place
mkdir "$scratch/spy"
sed "s|^export PATH=|&$scratch/spy:|" "$script" > "$scratch/spied"; chmod +x "$scratch/spied"
printf '%s\n' '#!/usr/bin/perl' "open(my \$l, '>>', '$scratch/envs') or die; my \$on = '$scratch/on-git';" \
  'print $l join(" ", sort keys %ENV), " : @ARGV\n"; close $l; exec((-x $on ? $on : "/usr/bin/git"), @ARGV);' > "$scratch/spy/git"
chmod +x "$scratch/spy/git"
on_git() { # <case pattern> <sh commands>: a git call whose arguments match runs them first, and is git unless they exit
  printf '%s\n' '#!/bin/sh' "case \"\$*\" in $1) $2 ;; esac" 'exec /usr/bin/git "$@"' > "$scratch/on-git"
  chmod +x "$scratch/on-git"
}
spied() { out=$("$scratch/spied" "$@" 2>&1); rc=$?; }
new_owner
out=$(env a-b=1 "$scratch/spied" add "$r" task dev-g3 main 2>&1); rc=$?
says "add with a variable bash cannot unset" 0 "made $r/.worktrees/dev-g3"
out=$(env a-b=1 "$scratch/spied" remove "$r" "$r/.worktrees/dev-g3" 2>&1); rc=$?
says "remove with one" 0 "removed $r/.worktrees/dev-g3"
fx_check "the log holds the calls that write the files" grep -q ' : cat-file --batch$' "$scratch/envs"
fx_check "no git call gets the variable" no grep -q 'a-b' "$scratch/envs"
fx_check "every git call on the repo gets the same settings" \
  fx_eq "$(grep GIT_DIR "$scratch/envs" | sed 's/ : .*//' | sort -u | grep -c .)" 1

echo "== untrusted owners"
fx_git_repo "$scratch/u1"; git -C "$scratch/u1" commit -q --allow-empty -m base
run add "$scratch/u1" task dev-h1 main
says "a git directory of another name" 2 "refused: refused to trust *its .git is no directory and no registered linked worktree"
new_owner; git -C "$r" worktree add -q "$scratch/linked" -b l1
mkdir "$scratch/forged"; cp "$scratch/linked/.git" "$scratch/forged/.git"
run prune "$scratch/forged"
says "a forged pointer to another worktree's entry" 2 "refused: refused to trust $scratch/forged:*"
run prune "$scratch/linked"
says "the worktree it was copied from is trusted" 0 "prune done"
mkdir "$scratch/bad.repo"; cp -R "$r/.gd" "$scratch/bad.repo/bare"; mkdir -p "$scratch/u2"
mkdir -p "$scratch/bad.repo/bare/worktrees/u2"
echo "ref: refs/heads/main" > "$scratch/bad.repo/bare/worktrees/u2/HEAD"
echo "$scratch/u2/.git" > "$scratch/bad.repo/bare/worktrees/u2/gitdir"
echo "gitdir: $scratch/bad.repo/bare/worktrees/u2" > "$scratch/u2/.git"
run prune "$scratch/u2"
says "a linked worktree of a git directory of another name" 2 "refused: refused to trust *is not named .git*"
new_owner; mv "$r/.gd" "$scratch/moved"; ln -s "$scratch/moved" "$r/.gd"
run prune "$r"; says "a symlinked git directory" 2 "refused: refused to trust *its .git is a symlink"
for p in HEAD config objects refs refs/heads refs/heads/feat refs/heads/task packed-refs worktrees info shallow; do
  new_owner; mkdir -p "$r/.gd/worktrees" "$r/.gd/info" "$r/.gd/refs/heads/feat" "$r/.gd/refs/heads/task"
  touch "$r/.gd/packed-refs" "$r/.gd/shallow"
  mv "$r/.gd/$p" "$scratch/swap$n"; ln -s "$scratch/swap$n" "$r/.gd/$p"
  run prune "$r"; says "a symlinked $p" 2 "refused: refused to trust $r: $r/.gd/$p is a symlink"
done
new_owner; run add "$r" task dev-h2 main; w=$r/.worktrees/dev-h2; entry=$r/.gd/worktrees/dev-h2
mkdir "$r/.gd/other"; cp -R "$entry" "$r/.gd/other/dev-h2"
cp "$w/.git" "$scratch/pointer"; cp "$entry/gitdir" "$scratch/back"; cp "$entry/HEAD" "$scratch/head"
mispointed() { # <description>: the worktree is refused as an owner, then its pointers are put back
  run prune "$w"; says "$1" 2 "refused: refused to trust $w: its .git is no directory and no registered linked worktree"
  rm -f "$w/.git" "$entry/gitdir" "$entry/HEAD"
  cp "$scratch/pointer" "$w/.git"; cp "$scratch/back" "$entry/gitdir"; cp "$scratch/head" "$entry/HEAD"
}
ln -sf "$scratch/pointer" "$w/.git";                mispointed "a symlinked .git file"
echo "$entry" > "$w/.git";                          mispointed "a .git file with no gitdir: in it"
echo "gitdir: $entry-none" > "$w/.git";             mispointed "a pointer to no directory"
echo "gitdir: $r/.gd/other/dev-h2" > "$w/.git";     mispointed "a pointer outside worktrees/"
ln -sf "$scratch/back" "$entry/gitdir";             mispointed "an entry whose gitdir is a symlink"
rm "$entry/HEAD";                                   mispointed "an entry with no HEAD"
echo "$w/a file" > "$entry/gitdir";                 mispointed "an entry that names no .git"
run prune "$w"; says "the worktree with its own pointers is trusted" 0 "prune done"
echo "gitdir: ../../.gd/worktrees/dev-h2" > "$w/.git"; echo "../../../.worktrees/dev-h2/.git" > "$entry/gitdir"
run prune "$w"; says "and with relative ones" 0 "prune done"
fx_check "which keep its entry" exists "$entry"
for p in config objects refs/heads; do
  new_owner; rm -rf "${r:?}/.gd/$p"
  run prune "$r"; says "a git directory with no $p" 2 "refused: refused to trust *not a whole git directory"
done
new_owner; chmod 000 "$r/.gd/HEAD"
run prune "$r"; says "a HEAD it cannot read" 1 "*error: cannot read $r/.gd/HEAD"
for e in worktreeConfig relativeWorktrees partialClone preciousObjects noop; do
  new_owner; git config --file "$r/.gd/config" "extensions.$e" true
  run prune "$r"; says "the extension $e is accepted" 0 "prune done"
done
new_owner; chmod o+w "$r/.gd"
run prune "$r"; says "a world-writable git directory" 2 "refused: refused to trust *world-writable"
new_owner; rm "$r/.gd/HEAD"
run prune "$r"; says "a git directory with no HEAD" 2 "refused: refused to trust *not a whole git directory"
new_owner; echo '[broken' >> "$r/.gd/config"
run prune "$r"; says "an unreadable config" 2 "refused: refused to trust *config is unreadable"
new_owner; chmod 000 "$r/.gd/config"
run prune "$r"; says "a config with no read permission" 2 "refused: refused to trust *config is unreadable"
chmod 600 "$r/.gd/config"
new_owner; git config --file "$r/.gd/config" extensions.refStorage reftable
run prune "$r"; says "an unknown extension" 2 "refused: *extension refstorage*"
new_owner; git config --file "$r/.gd/config" extensions.objectFormat odd
run prune "$r"; says "an unknown object format" 2 "refused: *unknown object format odd"

echo "== the settings it takes from the repo and the user"
GIT_DEFAULT_HASH=sha256 new_owner
fx_check "the repo is a SHA-256 one" fx_eq "${#base}" 64
run add "$r" task dev-s1 main;            says "a branch is made in a SHA-256 repo" 0 "made $r/.worktrees/dev-s1"
run add "$r" owed dev-s1 "$base";         says "an owed worktree there takes the long SHA" 0 "made $r/.worktrees/owed-dev-s1"
run add "$r" owed dev-s2 "${base:0:40}";  says "and not a short one" 2 "refused: an owed worktree needs a full commit SHA*"
run remove "$r" "$r/.worktrees/owed-dev-s1"; says "and is removed" 0 "removed $r/.worktrees/owed-dev-s1"
new_owner
for b in ignorecase precomposeunicode filemode symlinks; do git -C "$r" config "core.$b" false; done
on_git '"rev-parse"*refs/heads/main*' "cp \"\$GIT_DIR/config\" '$scratch/seen'"
spied add "$r" task dev-s3 main; rm "$scratch/on-git"
for b in ignorecase precomposeunicode filemode symlinks; do
  fx_check "git gets the repo's core.$b" fx_eq "$(git config --file "$scratch/seen" --get "core.$b")" false
done
run add "$r" task dev-s4 main; touch "$r/.worktrees/dev-s4/mine.tmp"
mkdir -p "$home/.config/git"; echo '*.tmp' > "$home/.config/git/ignore"
run remove "$r" "$r/.worktrees/dev-s4"; says "a file the user's default ignore file lists is ignored" 0 "removed *"
mv "$home/.config/git/ignore" "$home/ignored"   # the sandbox denies writes to a .gitconfig, so the config is the XDG one
printf '[include]\n\tpath = more\n' > "$home/.config/git/config"
printf '[core]\n\texcludesFile = ~/ignored\n' > "$home/.config/git/more"
run add "$r" task dev-s4 main; touch "$r/.worktrees/dev-s4/mine.tmp"
run remove "$r" "$r/.worktrees/dev-s4"; says "so is one core.excludesFile lists" 0 "removed *"
rm -r "$home/.config" "$home/ignored"

echo "== unsafe trees"
new_owner
blob=$(git -C "$r" hash-object -w "$r/tool")
inner=$(printf '100755 blob %s\tpost-checkout\n' "$blob" | git -C "$r" mktree)
raw_tree() { # <name> <tree SHA>: a tree holding that one directory; git's own commands refuse to make a bad one
  { printf '40000 %s\0' "$1"; printf '%s' "$2" | xxd -r -p; } | git -C "$r" hash-object -t tree -w --literally --stdin
}
for d in .git .GIT ..; do
  tree=$(raw_tree "$d" "$inner")
  sha=$(git -C "$r" commit-tree -m bad "$tree" </dev/null)
  run add "$r" task "dev-bad$((${#d}))${d//[!A-Z]/}" "$sha"
  says "a commit holding $d" 1 "error: *invalid path '$d/post-checkout'*"
done
fx_check "wrote no file of it" fx_eq "$(find "$r/.worktrees" -name post-checkout)" ""
# two names a case-insensitive file system takes for one: there the add fails, elsewhere it works
target=$(printf '%s' "$scratch/outside" | git -C "$r" hash-object -w --stdin)
tree=$(printf '120000 blob %s\tDIR\n040000 tree %s\tdir\n' "$target" "$inner" | git -C "$r" mktree)
run add "$r" task dev-case "$(git -C "$r" commit-tree -m case "$tree" </dev/null)"
if [ -e "$scratch/HOME" ]; then
  says "a directory that is also a symlink in the tree" 1 "error: *half made: dir is not a directory; run the same add again"
else says "a directory beside a symlink of the same letters" 0 "made *"; fi
fx_check "and nothing is written through it" fx_eq "$(ls -A "$scratch/outside")" ""

# a fourth copy, without the check of each path that the writer itself makes, so that git's check alone holds
sed '/barred(\$_)/d' "$scratch/spied" > "$scratch/unchecked"; chmod +x "$scratch/unchecked"
fx_check "the copy lacks that check alone" fx_eq "$(diff "$scratch/spied" "$scratch/unchecked" | grep -c '^[<>]')" 1
new_owner; w=$r/.worktrees/dev-t1
sub=$(git -C "$r" rev-parse HEAD:sub); blob=$(git -C "$r" rev-parse HEAD:tool)
tree=$(raw_tree outside "$(printf '100644 blob %s\tescaped\n' "$blob" | git -C "$r" mktree)")
for i in 1 2 3 4; do tree=$(raw_tree .. "$tree"); done
object() { echo "$r/.gd/objects/${1:0:2}/${1:2}"; }   # <SHA>
on_git '*read-tree*' "/usr/bin/git \"\$@\"; rc=\$?; cp -f '$(object "$tree")' '$(object "$sub")'; exit \$rc"
out=$("$scratch/unchecked" add "$r" task dev-t1 main 2>&1); rc=$?
fx_check "a tree swapped once git checked it, which now names a path outside" \
  grep -q 'sub/../../../../outside/escaped' <(git -C "$r" ls-tree -r main)
fx_check "gets nothing written there" fx_eq "$(ls -A "$scratch/outside")" ""; rm -f "$scratch/outside/escaped"
says "since the add writes the files git checked" 0 "made $w"
fx_check "and those alone" fx_eq "$(cd "$w" && find . -type f | sort | tr '\n' ' ')" "./.git ./.gitignore ./a file ./sub/deep/f ./tool "

# the writer's own check, on a list that git did not check
new_owner; w=$r/.worktrees/dev-t2; blob=$(git -C "$r" rev-parse HEAD:tool)
on_git '*ls-files*' 'exit 1'; spied add "$r" task dev-t2 main   # so that each add below is one that writes the files
on_git '*ls-files*' "cat '$scratch/list'; exit 0"
git_takes() { # <path>: whether git itself puts it in an index
  rm -f "$scratch/taken"
  GIT_INDEX_FILE=$scratch/taken /usr/bin/git -C "$r" -c core.protectHFS=true -c core.protectNTFS=true \
    update-index --add --cacheinfo "100644,$blob,$1" 2>/dev/null
}
listed() { local f; for f in "$@"; do printf '100644 %s 0\t%s\0' "$blob" "$f"; done > "$scratch/list"; }
barred() { # <path>
  unfinish "$r/.gd/worktrees/dev-t2"
  listed first "$1"; spied add "$r" task dev-t2 main
  says "the path '$1'" 1 "error: $w is half made: *: git takes no such path; no add of commit $base can finish it"
  fx_check "git refuses it too" no git_takes "$1"
  fx_check "nothing is written" fx_eq "$(ls -A "$w")" .git
}
barred ''; barred "$scratch/outside/escaped"
for part in '' . .. .git .GIT .gIt git~1 GIT~1 '.git ' .git. '.git. .' 'git~1 ' git~1. .git:x '.git::$INDEX_ALLOCATION' 'git~1 :x' \
  '.git\x' 'x\.git' 'x\GIT~1. \y' $'.g\xe2\x80\x8cit' $'\xe2\x80\x8f.git' $'.git\xe2\x80\xaa' $'.\xe2\x80\xaeGIT' \
  $'.gi\xe2\x81\xaat' $'.git\xe2\x81\xaf' $'\xef\xbb\xbf.g\xef\xbb\xbfit'; do
  barred "x/$part"; barred "$part/y"
done
fx_check "nothing was written outside by any" fx_eq "$(ls -A "$scratch/outside")" ""
# Claude Code's sandbox lets nothing write a .gitmodules; the add then gets as far as trying to
listed .gitmodules; spied add "$r" task dev-t2 main
if (: > "$scratch/.gitmodules") 2>/dev/null; then
  says "a .gitmodules is written" 0 "made $w"; unfinish "$r/.gd/worktrees/dev-t2"
else says "a .gitmodules is not refused" 1 "*half made: .gitmodules: Operation not permitted;*"; fi
good=(.gitignore .github/x .gitattributes .git-x .gitx '.git x' git~2 git~1x git 'x:.git' 'a\b' ..x ... .x $'.g\xc2\xadit' $'.git\xc3\xa9')
listed "${good[@]}"; spied add "$r" task dev-t2 main
says "the names git allows are written" 0 "made $w"
for f in "${good[@]}"; do fx_check "'$f'" test -f "$w/$f"; fx_check "git allows it" git_takes "$f"; done
rm "$scratch/on-git"

echo "== remove"
new_owner
run add "$r" task dev-i1 main; w=$r/.worktrees/dev-i1
mkdir "$w/build"; echo x > "$w/build/o.log"; chmod 500 "$w/build"
run remove "$r" "$w"
says "a clean worktree is removed, ignored files with it" 0 "removed $w"
fx_check "its directory is gone" no exists "$w"
fx_check "its entry is gone" no exists "$r/.gd/worktrees/dev-i1"
fx_check "its branch is kept" git -C "$r" rev-parse -q --verify refs/heads/task/dev-i1
run add "$r" task dev-i1 -; says "it can be made again on the kept branch" 0 "made $w"
echo x > "$w/a file"
run remove "$r" "$w"; says "a modified file" 2 "refused: $w has uncommitted changes:*a file*"
fx_check "is kept" fx_eq "$(cat "$w/a file")" x
echo one > "$w/a file"; echo x > "$w/new"
run remove "$r" "$w"; says "an untracked file" 2 "refused: $w has uncommitted changes:*new*"
rm "$w/new"; echo s > "$w/staged"; git -C "$w" add staged
run remove "$r" "$w"; says "a staged file" 2 "refused: $w has uncommitted changes:*staged*"
git -C "$w" rm -qf staged
git -C "$r" worktree lock --reason "in use" "$w"
run remove "$r" "$w"; says "a locked worktree" 2 "refused: $w is locked: in use"
git -C "$r" worktree unlock "$w"; git -C "$r" worktree lock "$w"
run remove "$r" "$w"; says "one locked with no reason" 2 "refused: $w is locked"
git -C "$r" worktree unlock "$w"
ln -s nowhere "$r/.gd/worktrees/dev-i1/locked"
run remove "$r" "$w"; says "one whose lock is a dangling symlink" 2 "refused: $w is locked"
rm "$r/.gd/worktrees/dev-i1/locked"
mkdir "$r/.gd/worktrees/dev-i1/modules"
run remove "$r" "$w"; says "a worktree with a submodule's git directory" 2 "refused: $w holds a submodule"
rmdir "$r/.gd/worktrees/dev-i1/modules"
git -C "$w" update-index --add --cacheinfo "160000,$base,module"; git -C "$w" commit -qm module; mkdir "$w/module"
run remove "$r" "$w"; says "a worktree with a submodule" 2 "refused: $w holds a submodule"
run add "$r" task dev-i7 task/dev-i1; says "a commit with a submodule is checked out" 0 "made $r/.worktrees/dev-i7"
fx_check "the submodule as an empty directory" fx_eq "$(ls -A "$r/.worktrees/dev-i7/module" 2>&1)" ""
run add "$r" backlog dev-i2 main; o=$r/.worktrees/backlog-dev-i2
run add "$o" task dev-i3 main
run remove "$r" "$o"; says "a worktree that holds another" 2 "refused: $o holds the worktree $o/.worktrees/dev-i3"
run remove "$o" "$o/.worktrees/dev-i3"; says "the inner one goes through its own owner" 0 "removed $o/.worktrees/dev-i3"
run remove "$r" "$o"; says "then the outer one" 0 "removed $o"
run add "$r" owed dev-i4 "$base"; run remove "$r" "$r/.worktrees/owed-dev-i4"
says "an owed worktree" 0 "removed $r/.worktrees/owed-dev-i4"
git -C "$r" branch worktree-agent-i5; run add "$r" agent i5 -; run remove "$r" "$r/.claude/worktrees/agent-i5"
says "a harness worktree" 0 "removed $r/.claude/worktrees/agent-i5"
run add "$r" task dev-i8.1 main; run remove "$r" "$r/.worktrees/dev-i8.1"
says "one with a dotted id" 0 "removed $r/.worktrees/dev-i8.1"

run remove "$r" "$r/.worktrees/none-x"; says "a missing path" 2 "refused: no directory *prune drops its entry"
run remove "$r" "$r/.worktrees/../sub"; says "a path with .." 2 "refused: path must hold no . or .. part*"
run remove "$r" .worktrees/dev-i1;     says "a relative path" 2 "refused: path must be an absolute path*"
run remove "$r" "$r/.worktrees/dev-i1"$'\n'; says "a path with a newline" 2 "refused: path holds a control character"
run remove "$r" "$r/sub";              says "a path outside the worktree directories" 2 "refused: *not a workflow worktree of $r"
run remove "$r" "$r";                  says "the owner itself" 2 "refused: *not a workflow worktree of $r"
run remove "$r" "$r/.worktrees/dev-i1" --force; says "an extra option" 2 "refused: usage:*"
run remove "$r" "$r/nothing/dev-x";    says "a path in a missing directory" 2 "refused: no directory $r/nothing/dev-x"
git -C "$r" worktree add -q "$r/.worktrees/own" -b own
run remove "$r" "$r/.worktrees/own";   says "a worktree the workflow did not name" 2 "refused: *not a workflow worktree: it is on own"
# each on a branch that is not its path's, or under a name or directory add never makes
while read -r p b; do
  git -C "$r" worktree add -q "$r/$p" -b "$b"
  run remove "$r" "$r/$p"; says "$p on $b" 2 "refused: $r/$p is not a workflow worktree: it is on $b"
done <<'EOF'
.worktrees/dev-q1 feat/dev-q1
.worktrees/backlog-dev-q2 task/dev-q2
.worktrees/backlog-own feat/own
.worktrees/owed-dev-q3 dev-q3
.worktrees/mine task/mine
.worktrees/agent-q4 worktree-agent-q4
.claude/worktrees/agent-q5 q5
.claude/worktrees/dev-q6 task/dev-q6
EOF
git -C "$r" worktree add -q --detach "$r/.worktrees/dev-q7"
run remove "$r" "$r/.worktrees/dev-q7"; says "a task path with no branch" 2 "refused: *not a workflow worktree: it is on $base"
mkdir "$r/.worktrees/dev-plain"
run remove "$r" "$r/.worktrees/dev-plain"; says "a plain directory" 2 "refused: *is not a worktree of this repo"
first=$r; new_owner; other=$r; r=$first
git -C "$other" worktree add -q "$r/.worktrees/dev-q8" -b task/dev-q8
run remove "$r" "$r/.worktrees/dev-q8"; says "another repo's worktree" 2 "refused: $r/.worktrees/dev-q8 is not a worktree of this repo"
ln -s "$r/.worktrees/own" "$r/.worktrees/dev-link"
run remove "$r" "$r/.worktrees/dev-link"; says "a symlink at the path" 2 "refused: *is a symlink"
run add "$r" task dev-i6 main; rm -rf "$scratch/keep"; mkdir "$scratch/keep"; echo k > "$scratch/keep/k"
mkdir -p "$r/.gd/info"; echo '/out' > "$r/.gd/info/exclude"
ln -s "$scratch/keep" "$r/.worktrees/dev-i6/out"
run remove "$r" "$r/.worktrees/dev-i6"; says "a worktree holding an ignored symlink" 0 "removed *"
fx_check "the symlink's target is kept" fx_eq "$(cat "$scratch/keep/k")" k

echo "== prune"
new_owner
run prune "$r"; says "with no worktrees/ directory" 0 "prune done"
for i in 1 2 3; do run add "$r" task "dev-j$i" main; done
git -C "$r" worktree lock "$r/.worktrees/dev-j2"
rm -rf "$r/.worktrees/dev-j1" "$r/.worktrees/dev-j2"
run prune "$r"; says "drops the gone one" 0 $'pruned dev-j1\nprune done'
fx_check "keeps the locked entry" exists "$r/.gd/worktrees/dev-j2"
fx_check "keeps the live one" clean "$r/.worktrees/dev-j3"
fx_check "keeps the branch" git -C "$r" rev-parse -q --verify refs/heads/task/dev-j1
run add "$r" task dev-j1 main; says "the pruned one can be made again" 0 "made $r/.worktrees/dev-j1"
run prune "$r" --expire=now; says "an extra option" 2 "refused: usage:*"
new_owner; mkdir "$r/.gd/worktrees" "$scratch/entry"; e=$r/.gd/worktrees
mkdir "$e/no-gitdir" "$e/gone-relative" "$e/locked-link" "$e/odd-gitdir" "$e/dangling" "$e/"$'two\nlines'
echo "../../../.worktrees/none/.git" > "$e/gone-relative/gitdir"
ln -s nowhere "$e/locked-link/locked"
mkdir "$e/odd-gitdir/gitdir"
ln -s nowhere "$scratch/dangling"; echo "$scratch/dangling" > "$e/dangling/gitdir"
ln -s "$scratch/entry" "$e/link"
run prune "$r"
says "drops an entry with no gitdir file and one whose relative .git is gone" 0 $'pruned gone-relative\npruned no-gitdir\npruned two lines\nprune done'
fx_check "keeps the rest" fx_eq "$(ls "$e" | tr '\n' ' ')" "dangling link locked-link odd-gitdir "

echo "== a failure or a swap while it runs"
half_made() { # <id>: a registered worktree that the next add finishes
  run add "$r" task "$1" main; w=$r/.worktrees/$1 e=$r/.gd/worktrees/$1
  unfinish "$e"
}
new_owner; w=$r/.worktrees/dev-k1
printf '%s\n' '#!/bin/sh' 'd=$(/usr/bin/mktemp "$@") && chmod 000 "$d" && echo "$d"' > "$scratch/spy/mktemp"; chmod +x "$scratch/spy/mktemp"
spied prune "$r"; says "its private directory cannot be entered" 1 "error: cannot enter $home/.workflow-worktree.??????"
fx_check "and is not left" fx_eq "$(ls -A "$home")" ""
rm "$scratch/spy/mktemp"
on_git '*core.excludesFile*' 'exit 1'
spied prune "$r"; says "its own config cannot be written" 1 "error: cannot write $home/.workflow-worktree.*/config"
on_git '*--file*core.excludesFile*' 'touch "$GIT_DIR/packed-refs"'
git -C "$r" pack-refs --all
spied prune "$r"; says "its private directory cannot be filled" 1 "*error: cannot prepare $home/.workflow-worktree.*"
on_git '*update-index*' "chmod 500 '$r/.gd/worktrees/dev-k1'"
spied add "$r" task dev-k1 main; says "the index cannot be installed" 1 "error: $w is half made: index.lock: Permission denied; run the same add again"
rm "$scratch/on-git"; chmod 700 "$r/.gd/worktrees/dev-k1"
run add "$r" task dev-k1 main; says "the same add finishes that one" 0 "made $w"
w=$r/.worktrees/dev-k12; on_git '*update-index*' "rm '$r/.gd/worktrees/dev-k12/locked'"
spied add "$r" task dev-k12 main; says "the lock is gone before it is released" 1 "error: $w is half made: locked: No such file or directory; run*"
w=$r/.worktrees/dev-k13; on_git '*update-index*' "mkdir '$r/.gd/worktrees/dev-k13/index'"
spied add "$r" task dev-k13 main; says "a directory in the index's place" 1 "error: $w is half made: index: Is a directory; run*"
fx_check "leaves no index.lock" no exists "$r/.gd/worktrees/dev-k13/index.lock"
w=$r/.worktrees/dev-k14; on_git '*update-index*' 'rm "$GIT_DIR/index"; exit 0'
spied add "$r" task dev-k14 main; says "the index it built is gone" 1 "error: $w is half made: $home/.workflow-worktree.*/index: No such file or directory; run*"
i=1
while IFS='|' read -r call does message; do
  i=$((i+1)); on_git "*$call*" "$does"
  spied add "$r" task "dev-k$i" main; says "the files: $message" 1 "error: $r/.worktrees/dev-k$i is half made: *$message; run the same add again"
done <<'EOF'
ls-files|exit 1|git ls-files failed
ls-files|echo odd; exit 0|unreadable index entry
cat-file|printf 'x blob 99\nshort'; exit 0|object cut short
EOF
blob=$(git -C "$r" rev-parse HEAD:tool); link=$(git -C "$r" rev-parse HEAD:link)
inner=$(printf '100644 blob %s\tf\n' "$blob" | git -C "$r" mktree)
commit_of() { git -C "$r" commit-tree -m one "$(printf '%b' "$1" | git -C "$r" mktree --missing)" </dev/null; }   # <mktree lines>
entry_fails() { # <id> <mktree line> <sh commands> <description> <message>: the commands run with the worktree still empty, in $w
  w=$r/.worktrees/$1; on_git '*ls-files*' "cd '$w'; $3; cd /"
  spied add "$r" task "$1" "$(commit_of "$2")"; chmod 700 "$w"
  says "$4" 1 "error: $w is half made: $5; run the same add again"
}
entry_fails dev-n1 "100644 blob $blob\tone\n" 'chmod 500 .' "a file that cannot be made" "one: Permission denied"
entry_fails dev-n2 "120000 blob $link\tone\n" 'chmod 500 .' "a symlink that cannot be made" "one: Permission denied"
entry_fails dev-n3 "040000 tree $inner\tone\n" 'chmod 500 .' "a directory that cannot be made" "one/f: Permission denied"
entry_fails dev-n4 "160000 commit $base\tone\n" 'chmod 500 .' "a submodule's directory that cannot be made" "one: Permission denied"
entry_fails dev-n5 "100644 blob $blob\tone\n" 'mkdir one' "a directory in a file's place" "one: *"
fx_check "fails on deleting it, not on making the file" no grep -q 'File exists' <<<"$out"
w=$r/.worktrees/dev-n6
on_git '*cat-file*' "read -r sha; chmod 000 '$w'; printf '%s blob 0\\n\\n' \"\$sha\"; exit 0"
spied add "$r" task dev-n6 "$(commit_of "040000 tree $inner\tone\n100644 blob $blob\tz\n")"; chmod 700 "$w"
says "a directory it cannot go back to" 1 "error: $w is half made: cannot go back: Permission denied; run*"
w=$r/.worktrees/dev-n7; on_git '*read-tree*' "/usr/bin/git \"\$@\"; mv '$w' '$w.moved'; exit 0"
spied add "$r" task dev-n7 main; says "a worktree that is gone before the files" 1 "error: $w is half made: $w: No such file or directory; run*"
swap() { printf "mv '%s' '%s.moved'; ln -s '%s' '%s'" "$1" "$1" "$2" "$1"; }   # <path> <target>: as sh commands
w=$r/.worktrees/dev-k8; on_git '*"worktree add"*' "ln -s '$scratch/outside' '$w'"
spied add "$r" task dev-k8 main; says "a symlink put at the path after it was checked" 1 "error: cannot make $w: dev-k8 is not a directory"
w=$r/.worktrees/dev-k9; on_git '*read-tree*' "/usr/bin/git \"\$@\"; $(swap "$w" "$scratch/outside"); exit 0"
spied add "$r" task dev-k9 main; says "and swapped just before the files" 1 "error: $w is half made: $w was swapped; run*"
first=$r; new_owner; on_git '*"worktree add"*' "$(swap "$r/.worktrees" "$scratch/outside")"
spied add "$r" task dev-k10 main; says "a .worktrees swapped once made" 1 "error: cannot make $r/.worktrees/dev-k10: $r/.worktrees was swapped"
r=$first
fx_check "none of them wrote through the symlink" fx_eq "$(ls -A "$scratch/outside")" ""

victim=$scratch/victim; mkdir -p "$victim/dev-l3"; echo v > "$victim/v"; echo v > "$victim/dev-l3/v"
run add "$r" task dev-l1 main; w=$r/.worktrees/dev-l1; on_git '*ls-files*' "$(swap "$w" "$victim")"
spied remove "$r" "$w"; says "a worktree swapped before its status is read" 1 "error: $w was swapped"
run add "$r" task dev-l2 main; w=$r/.worktrees/dev-l2; on_git '*"status --porcelain"*' "$(swap "$w" "$victim")"
spied remove "$r" "$w"; says "and after" 1 "error: $w is partly removed: dev-l2 is not a directory"
run add "$r" task dev-l3 main; w=$r/.worktrees/dev-l3; on_git '*"status --porcelain"*' "$(swap "$r/.worktrees" "$victim")"
spied remove "$r" "$w"; says "its parent swapped" 1 "error: $w is partly removed: $r/.worktrees was swapped"
fx_check "none of them deleted through the symlink" fx_eq "$(cat "$victim/v" "$victim/dev-l3/v")" $'v\nv'
rm "$scratch/on-git"

new_owner
run add "$r" task dev-m4 main; on_git '*ls-files*' 'echo "no list" >&2; exit 1'
spied remove "$r" "$r/.worktrees/dev-m4"; says "a worktree whose index git cannot list" 1 "error: no list"
rm "$scratch/on-git"
for i in 1 2 3; do run add "$r" task "dev-m$i" main; done
chmod 500 "$r/.worktrees"
run remove "$r" "$r/.worktrees/dev-m1"; says "a directory that cannot be deleted" 1 "error: $r/.worktrees/dev-m1 is partly removed: dev-m1: *"
chmod 700 "$r/.worktrees"; echo junk > "$r/.gd/worktrees/dev-m2/index"
run remove "$r" "$r/.worktrees/dev-m2"; says "an index git cannot read" 1 "error: *index file*"
fx_check "is kept" exists "$r/.worktrees/dev-m2/a file"
chmod 500 "$r/.gd/worktrees"
run remove "$r" "$r/.worktrees/dev-m3"; says "an entry that cannot be deleted" 1 "error: dev-m3: *"
run prune "$r"; says "nor by a prune" 1 "error: dev-m*: *"
chmod 700 "$r/.gd/worktrees"
run prune "$r"; says "a later prune drops what was left" 0 "*pruned dev-m3*prune done"
new_owner; run add "$r" task dev-m5 main; chmod 000 "$r/.gd/worktrees/dev-m5/index"
run remove "$r" "$r/.worktrees/dev-m5"; says "an index it cannot read" 1 "*error: cannot read $r/.gd/worktrees/dev-m5/index"
new_owner; chmod 500 "$r/.gd/refs/heads"
run add "$r" task dev-m6 main; says "a branch directory that cannot be made" 1 "error: cannot make branch task/dev-m6: task: Permission denied"
chmod 700 "$r/.gd/refs/heads"; mkdir "$r/.gd/worktrees"; chmod 500 "$r/.gd/worktrees"
run add "$r" task dev-m6 main; says "an entry that cannot be made" 1 "error: cannot make $r/.worktrees/dev-m6: dev-m6: Permission denied"
chmod 700 "$r/.gd/worktrees"
run add "$r" task dev-m6 main; says "the same add then works" 0 "made $r/.worktrees/dev-m6"
half_made dev-m7; rm -rf "$w"; chmod 500 "$r/.gd/worktrees"
run add "$r" task dev-m7 main; says "an entry cut off early that cannot be dropped" 1 "error: dev-m7: Permission denied"
chmod 700 "$r/.gd/worktrees"
run add "$r" task dev-m7 main; says "the same add then makes the worktree" 0 "made $w"
on_git '*show-ref*' 'mkdir -m 500 "$GIT_DIR/worktrees"'
spied add "$r" task dev-m8 main; says "its private directory cannot take the other worktrees" 1 "*error: cannot prepare $home/.workflow-worktree.*"
rm "$scratch/on-git"

# what a check read is what the steps after it use: here it changes right after the read
new_owner; on_git '*--get-regexp*' "/usr/bin/git \"\$@\"; rc=\$?; /usr/bin/git config --file '$r/.gd/config' extensions.objectFormat odd; exit \$rc"
git config --file "$r/.gd/config" extensions.objectFormat sha1
spied prune "$r"; says "the repo's config is read once" 0 "prune done"
rm "$scratch/on-git"
new_owner; run add "$r" task dev-m9 main; e=$r/.gd/worktrees/dev-m9
# dirname gets the entry twice: as its pointers are read, then to see that it is this repo's
printf '%s\n' '#!/bin/sh' "if [ \"\$1\" = '$e' ]; then [ ! -e '$scratch/once' ] || echo 'ref: refs/heads/other' > '$e/HEAD'; touch '$scratch/once'; fi" \
  'exec /usr/bin/dirname "$@"' > "$scratch/spy/dirname"; chmod +x "$scratch/spy/dirname"
spied add "$r" task dev-m9 main; rm "$scratch/spy/dirname"
says "an entry's HEAD is read once" 0 "reused $r/.worktrees/dev-m9"
fx_check "and did change" fx_eq "$(cat "$e/HEAD")" "ref: refs/heads/other"

echo "== planted in the git directory to redirect a write"
# prey: a directory outside the repo with one old file, which nothing below may change or add to
prey() { new_owner; p=$scratch/prey$n; mkdir "$p"; echo prey > "$p/f"; touch -t 200101010000 "$p/f"; seen=$(state); }
state() { ls -A "$p"; cat "$p/f"; perl -e 'print join " ", (stat shift)[3, 9]' "$p/f"; }   # 3: its hard links
untouched() { fx_check "$1: nothing outside is written" fx_eq "$(state)" "$seen"; }

prey; half_made dev-p1; rm "$e/index"; ln -s "$p/f" "$e/index"
run add "$r" task dev-p1 main
untouched "a symlinked index of a half-made worktree"
says "which the add finishes with an index of its own" 0 "made $w"
fx_check "no symlink" no test -L "$e/index"; fx_check "and clean" clean "$w"
prey; half_made dev-p1; rm "$e/index"; ln -s "$p/new" "$e/index"
run add "$r" task dev-p1 main; untouched "a symlinked index that dangles"; says "finished too" 0 "made $w"
prey; half_made dev-p1; ln -s "$p/new" "$e/index.lock"
run add "$r" task dev-p1 main; untouched "a symlinked index.lock"
says "which stops the add" 1 "error: $w is half made: index.lock: File exists; run the same add again"
prey; half_made dev-p1
for f in ORIG_HEAD HEAD.lock locked.lock logs; do ln -s "$p/new" "$e/$f"; done
run add "$r" task dev-p1 main; untouched "its other files as symlinks"; says "which the add does not write" 0 "made $w"
prey; half_made dev-p1; mv "$e" "$p/entry"; ln -s "$p/entry" "$e"; seen=$(state); before=$(ls -A "$p/entry")
run add "$r" task dev-p1 main; untouched "a symlinked entry"; says "an add refuses it" 2 "refused: $w is not a worktree of this repo"
run remove "$r" "$w"; says "and a remove" 2 "refused: $w is not a worktree of this repo"
run prune "$r"; says "a prune skips it" 0 "prune done"
fx_check "and its files are kept" fx_eq "$(ls -A "$p/entry")" "$before"
prey; mkdir "$r/.gd/worktrees"; ln -s "$p" "$r/.gd/worktrees/dev-p1"
run add "$r" task dev-p1 main; untouched "a symlink under the new entry's name"; says "the entry gets another" 0 "made $r/.worktrees/dev-p1"

planted_ref() { # <description> <sh commands, run in refs/heads> <exit status> <output pattern>
  prey; mkdir -p "$r/.gd/refs/heads/task"; (cd "$r/.gd/refs/heads" && eval "$2"); seen=$(state)
  run add "$r" task dev-p2 main; untouched "$1"; says "$1" "$3" "$4"
}
alias="refused: branch task/dev-p2 is a symbolic ref or a symlink"
planted_ref "a branch that is a symbolic ref through a symlinked directory" \
  'ln -s "$p" evil; echo "ref: refs/heads/evil/new" > task/dev-p2' 2 "$alias"
planted_ref "a branch that is a symbolic ref to another missing branch" \
  'echo "ref: refs/heads/other" > task/dev-p2' 2 "$alias"
fx_check "which is not made" no exists "$r/.gd/refs/heads/other"
planted_ref "a branch that is a symbolic ref to a branch" 'echo "ref: refs/heads/main" > task/dev-p2' 2 "$alias"
planted_ref "a branch symlinked to a file" 'ln -s "$p/f" task/dev-p2' 2 "$alias"
planted_ref "a branch symlinked to no file" 'ln -s "$p/new" task/dev-p2' 2 "$alias"
planted_ref "a branch symlinked to a ref name through a symlinked directory" \
  'ln -s "$p" evil; ln -s refs/heads/evil/new task/dev-p2' 2 "$alias"
planted_ref "a branch symlinked to a directory" 'ln -s "$p" task/dev-p2' 2 "$alias"
planted_ref "a branch symlinked to an empty directory" 'mkdir "$p/empty"; ln -s "$p/empty" task/dev-p2' 2 "$alias"
planted_ref "a symlinked lock of the branch" 'ln -s "$p/new" task/dev-p2.lock' 1 "error: cannot make branch task/dev-p2: dev-p2.lock: File exists"
planted_ref "a symlinked directory beside the branch" 'ln -s "$p" task/nested; ln -s "$p" ../remotes' 0 "made *"
planted_ref "a symlinked reflog of the branch" \
  'mkdir -p ../../logs/refs/heads/task; ln -s "$p/f" ../../logs/refs/heads/task/dev-p2; ln -sf "$p/f" ../../logs/HEAD' 0 "made *"
planted_ref "a symlinked logs directory" 'rm -rf ../../logs; ln -s "$p" ../../logs' 0 "made *"
planted_ref "symlinked locks of the git directory" \
  'for f in HEAD packed-refs config index; do ln -s "$p/new" "../../$f.lock"; done; ln -s "$p/f" ../../ORIG_HEAD' 0 "made *"
planted_ref "the main checkout's rebase and bisect files as symlinks" \
  'ln -s "$p" ../../rebase-apply; mkdir ../../rebase-merge; ln -s "$p/f" ../../rebase-merge/head-name; ln -s "$p/new" ../../BISECT_LOG; ln -s "$p/f" ../../BISECT_START' 0 "made *"
planted_ref "and as FIFOs, which do not hang it" \
  'mkdir ../../rebase-apply ../../rebase-merge; mkfifo ../../rebase-apply/head-name ../../rebase-merge/head-name ../../BISECT_LOG ../../BISECT_START' 0 "made *"
planted_ref "symlinked object directories" 'for i in 0 1 2 3 4 5 6 7 8 9 a b c d e f; do for j in 0 1 2 3 4 5 6 7 8 9 a b c d e f; do
  [ -e "../../objects/$i$j" ] || ln -s "$p" "../../objects/$i$j"; done; done' 0 "made *"

prey; run add "$r" task dev-p3 main; w=$r/.worktrees/dev-p3 e=$r/.gd/worktrees/dev-p3
mv "$e/index" "$p/index"; ln -s "$p/index" "$e/index"; ln -s "$p/new" "$e/index.lock"; ln -s "$p" "$e/logs"
touch "$w/a file"; sum=$(cksum "$p/index"); seen=$(state)
run remove "$r" "$w"; untouched "symlinks in a removed worktree's entry"; says "which is removed" 0 "removed $w"
fx_check "the index they name is kept" fx_eq "$(cksum "$p/index")" "$sum"
prey; run add "$r" task dev-p4 main; w=$r/.worktrees/dev-p4 e=$r/.gd/worktrees/dev-p4
git -C "$w" update-index --split-index
shared=$(ls "$e" | grep '^sharedindex\.'); mv "$e/$shared" "$p/f"; touch -t 200101010000 "$p/f"; ln -s "$p/f" "$e/$shared"; seen=$(state)
run remove "$r" "$w"; untouched "a symlinked shared index"; says "whose worktree is removed" 0 "removed $w"

# the same by a swap at a git call, which the checks before it cannot see
swapped() { # <git call> <directory in the git directory> <description> <message>
  prey; mkdir -p "$r/.gd/refs/heads/task" "$r/.gd/worktrees"
  on_git "*'$1'*" "$(swap "$r/.gd$2" "$p")"
  spied add "$r" task dev-p5 main; untouched "$3"; says "$3" 1 "error: $4"
}
swapped 'worktree add' /refs/heads/task "the branch's directory swapped" "cannot make branch task/dev-p5: task is not a directory"
swapped 'worktree add' /refs "refs swapped" "cannot make branch task/dev-p5: refs is not a directory"
swapped 'worktree add' /worktrees "worktrees swapped" "cannot make */dev-p5: worktrees is not a directory"
swapped update-index /worktrees/dev-p5 "the entry swapped" "*/dev-p5 is half made: */.gd/worktrees/dev-p5 was swapped; run*"
new_owner; theirs=$r; their_state() { find "$theirs/.gd" | sort; }; seen=$(their_state)
new_owner; on_git '*"worktree add"*' "/usr/bin/git \"\$@\"; rc=\$?; $(swap "$r/.gd" "$theirs/.gd"); exit \$rc"
spied add "$r" task dev-p6 main; says "the git directory swapped for another repo's" 1 "error: cannot make branch task/dev-p6: $r/.gd was swapped"
fx_check "which gets no ref and no entry" fx_eq "$(their_state)" "$seen"

# a third copy, which runs on_lock's commands once it has made a <name>.lock, in the lock's directory
sed "s|create(\"\$n.lock\", \$data);|& system \"$scratch/on-lock\", \$n;|" "$script" > "$scratch/held"; chmod +x "$scratch/held"
fx_check "the copy differs in the line that makes a lock alone" fx_eq "$(diff "$script" "$scratch/held" | grep -c '^>')" 1
on_lock() { printf '%s\n' '#!/bin/sh' "if [ \"\$1\" = '$1' ]; then $2; fi" > "$scratch/on-lock"; chmod +x "$scratch/on-lock"; }   # <name> <sh commands>
held() { out=$("$scratch/held" "$@" 2>&1); rc=$?; }
prey; on_lock dev-p9 "mv dev-p9.lock gone; ln -s '$p/f' dev-p9.lock"
held add "$r" task dev-p9 main; untouched "the branch's lock swapped for a symlink"
says "which fails the add" 1 "error: cannot make branch task/dev-p9: dev-p9 was swapped"
fx_check "and makes no worktree" no exists "$r/.worktrees/dev-p9"
run add "$r" task dev-p9 main; says "the next add refuses the symlink" 2 "refused: branch task/dev-p9 is a symbolic ref or a symlink"
prey; w=$r/.worktrees/dev-p10; on_lock index "mv index.lock gone; ln -s '$p/f' index.lock"
held add "$r" task dev-p10 main; untouched "the index's lock swapped for a symlink"
says "which fails the add too" 1 "error: $w is half made: index was swapped; run the same add again"
run add "$r" task dev-p10 main; untouched "the same add over that index"; says "which finishes it" 0 "made $w"
fx_check "with an index of its own" no test -L "$r/.gd/worktrees/dev-p10/index"

# git's own writes: each git call finds the repo's git directory read-only
new_owner; run add "$r" task dev-p8 main
on_git '*' "chmod -R a-w '$r/.gd'; /usr/bin/git \"\$@\"; rc=\$?; chmod -R u+w '$r/.gd'; exit \$rc"
spied add "$r" task dev-p7 main; says "an add whose git calls cannot write in the git directory, where another worktree is registered" 0 "made $r/.worktrees/dev-p7"
fx_check "clean" clean "$r/.worktrees/dev-p7"
touch "$r/.worktrees/dev-p7/a file"
spied remove "$r" "$r/.worktrees/dev-p7"; says "and such a remove" 0 "removed $r/.worktrees/dev-p7"
rm "$scratch/on-git"

echo "== where it runs"
chmod 500 "$home"
run prune "$r"; says "a home directory it cannot write, as in the sandbox" 2 "refused: cannot write in $home: either this runs inside the sandbox*/dev:setup*or that directory is not writable"
chmod 700 "$home"
new_owner
out=$("$shipped" prune "$r" 2>&1); rc=$?
says "the shipped script trusts no git directory but .git" 2 "refused: refused to trust $r:*"

fx_report_fails
