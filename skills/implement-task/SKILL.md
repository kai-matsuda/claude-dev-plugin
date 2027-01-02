---
name: implement-task
description: "Implement one standalone task bead in its repo: spawn one task orchestrator, land its reviewed branch, deliver it as a PR opened ready and close the task. Use when given a task bead id with no story (an accepted retro item, a small bug) to implement, typed in the repo whose beads hold it or spawned by a caller whose brief names its owner worktree, and again on a delivered one whose open PR conflicts with the default branch."
---

<!-- The story tier with a frontier of one (INFRA-37): `/dev:implement-story`'s plumbing, one
     `/dev:task-orchestrator`, a fast-forward landing and the orchestration doc's Delivery section, with no
     story bead, no story gate and the PR opened ready. -->

You have been given a **standalone task** bead id: a task with no story (`GLOSSARY.md`), typed in the repo whose beads hold it, a workspace's own tasks included, or spawned with a brief that names its owner worktree (Owner repo, below). The issue tracker rules are in `${CLAUDE_PLUGIN_ROOT}/references/issue-tracker.md`.

The goal is the task built and reviewed by one task orchestrator on the branch `feat/<task-id>`, delivered as a PR **opened ready** (or, with no forge, the pushed branch), and the task closed at delivery.

## Shared rules

The session running this skill, or the subagent running it when spawned, is a **story orchestrator**, the story tier with a frontier of one: no story bead and no story gate (the orchestration doc's The standalone task). It follows `${CLAUDE_PLUGIN_ROOT}/references/orchestration.md`: Orchestrator role, Scratch space, Complexity, Frontier, Tier gates, Repo plumbing and Cut-off probe and Delivery, with the harness mechanics in `${CLAUDE_PLUGIN_ROOT}/references/harness.md`. Read both before step 1. There is one task, so there is no story gate: the task gate is the review, and the task gate's green record on the delivered tip is the check run (a branch update, below, has a check and a standards review of its own). You never implement and never resolve a conflict by hand: every change comes from a subagent.

## Owner repo

`<owner>` is the session's repo, `git rev-parse --show-toplevel`, when `/dev:implement-task` is typed. Spawned, it is the absolute path in the brief's `Owner <path>`: a worktree of the repo whose beads hold the task, already on `feat/<task-id>`, which the caller made. The procedure below is the same either way, with `<owner>` as its parameter. A spawned run works in `<owner>` and leaves the session's own checkout alone, which rests on the caller's brief: the check below also passes for a main checkout on `feat/<task-id>`. Before step 1 a spawned run checks the path: `git -C <owner> rev-parse --show-toplevel` prints `<owner>` (both resolved) and `git -C <owner> branch --show-current` prints `feat/<task-id>`; otherwise it ends with `<task-id> refused: <owner> is not a worktree on feat/<task-id>` and creates nothing. Because the task orchestrator's brief then orders the hand-rolled route (step 3), its implementer's worktree is hand-rolled inside `<owner>`, so the orchestration doc's Cut-off probe, whose test is that a worktree lies inside `<owner>`, finds it. The limit: a worktree left outside `<owner>` by an earlier `/dev:implement-task`, typed in the repo or spawned with another owner worktree, is not found by that probe. If it is on a `worktree-agent-<id>` branch, the probe's next spawn is a claim entry and the earlier commits go unused; if `task/<task-id>` is checked out there, the hand-rolled `workflow-worktree add` fails in the task orchestrator's step 2, which reports `failed:`, and step 4 ends the run after its one retry. The caller removes such a worktree before it spawns, with `workflow-worktree remove`, which keeps its branch, and the probe then finds that branch by its commits' `Bead:` trailer. Every `bd` command is `bd -C <owner> …`; every `git` command you run is `git -C <owner> …`; every file path is absolute; paths are spelled out literally, one command per Bash call (the harness doc's Literal paths); every forge command names the repo (the orchestration doc's Repo plumbing and Cut-off probe, its Forge decision). `<plugin root>` is resolved as the orchestration doc's Plugin root rule says. `<KEY>-<n>` is the task's `external_ref`; with none, commits carry `Bead:` alone. `<branch>` is `feat/<task-id>`, the integration branch, as the story tier's is `feat/<story-id>`. `<task-slug>` is the task id, so the task orchestrator's hand-rolled worktree branch `task/<task-slug>` is `task/<task-id>`, never the integration branch.

## Steps

1. **Read the task.** `bd -C <owner> show <task-id> --json` (an array; `.[0]`). Refuse with one line and create nothing when:
   - the bead is not of `issue_type` `task`: `<id> is of type <type>, not a task; /dev:implement-task takes a standalone task bead id.`;
   - its `.parent` is a bead of `issue_type` `story` (`bd -C <owner> show <parent> --json`): `<id> refused: its parent <story-id> is a story; run /dev:implement-story <story-id>` (a story's task is delivered only in its story's PR);
   - it is not `closed` and not labelled `ready-for-agent`: `<id> refused: not ready-for-agent (labels: <labels>); run /dev:triage first`.

   The task's notes (`.[0].notes`) are what earlier runs left behind, one line each, the last of a kind winning: `branch:` (step 2), `review:` (step 4) and `delivered:`, `pr:` and `checks red:` (step 5), the last four also written by a branch update (below). A `closed` task with no `pr:` note was closed by hand: `<id> refused: closed without a pr: note`.

   **Closed task.** A `closed` task whose `pr:` note is a URL has that PR's state read
   first: the Forge decision is made, then the Merge guard's forge query runs (the
   orchestration doc's Repo plumbing and Cut-off probe), a failing one ending the run as it
   says there. An OPEN PR's merge state is then read as the Delivery section's forge gate
   reads it, its `UNKNOWN` re-reads included, except that the head `gh` prints is not
   compared, since this run has pushed nothing. The `<default branch>` a `tea` read needs
   is found as step 2 says.
   - OPEN and conflicted: run the **branch update** (Branch update, below) in place of
     steps 3 to 5.
   - OPEN, not conflicted, and a branch update is left undelivered (Where it starts, in
     Branch update): run the branch update from there.
   - A closed task in any other state is finished (merged, closed unmerged, not conflicted,
     still `UNKNOWN` after the last read, or a branch-form `pr:` note): touch nothing (no
     worktree removed), run only step 5's **Owed runs** and step 6's stray scan, and report
     from its notes.

   **Delivery ended at the forge gate.** This is an open task, not reopened (step 3),
   whose last `checks red:` note names `<branch>`'s tip, with or without `merge conflict`
   after it, since a PR whose checks went red may have conflicted afterwards. It
   passes the Merge guard below when it has a `pr:` note; a first delivery that ended there
   wrote none, so its PR is found by `<branch>` with step 5's reuse query, the Forge
   decision made first. If that PR is open and its merge state, read as above, is a
   conflict, run the branch update in place of steps 3 to 5. If that PR is open and not
   conflicted, and an update is left undelivered on a tip that is not yet `<branch>`'s, run
   the branch update from Where it starts: step 3 would send that tip to the Land script,
   which can read the default branch's commits in it as stray. Otherwise go on with step 2.

   **Merge guard.** An open task with a `pr:` note (a run cut off between the `pr:` note and the close, or a task reopened for more work) passes the orchestration doc's Repo plumbing and Cut-off probe, its Merge guard before anything else, its Forge decision made first (its remote pre-check and proof run here). MERGED: refuse with `<task-id> refused: PR <url> already merged; file the rest as a new standalone task (bd create, then /dev:implement-task <new-id>)` and create nothing. CLOSED unmerged: refuse with `<task-id> refused: PR <url> is closed unmerged` and create nothing. OPEN: the Merge guard's outcome, and build and deliver again (steps 2 to 5 once more, on it). `<default branch>` is found as step 2 says. When the section cannot decide a branch form or no forge, ask the user whether the branch has merged into the default branch, and wait. That form has no URL, so the `pr:` value stands in for `<url>` in the refusals. A spawned run has no user to ask: it ends instead with `failed: <task-id> merge state unknown (<pr: value>): say whether it merged, then re-run` and creates nothing. Its caller does not spawn again with the same brief, which reaches the same undecided guard; it hands the `failed:` line to the person, who types `/dev:implement-task <task-id>` after the caller removes the owner worktree, so that typed step 1 asks.

2. **Branch and plumbing**, as the story tier's. Find the default branch: `git -C <owner> symbolic-ref --short refs/remotes/origin/HEAD` minus `origin/`; with no `origin/HEAD`, whichever of `main` and `master` exists. A `branch:` note means an earlier run made the branch: `git -C <owner> switch <branch>` if the owner checkout is off it. Otherwise `git -C <owner> switch -c feat/<task-id> <default branch>`, then `bd -C <owner> note <task-id> "branch: feat/<task-id>"`. The owner checkout stays on `<branch>` until the run ends. A spawned run's `<owner>` is already on `<branch>` (the check in Owner repo), so neither switch runs and only the `branch:` note is written when there is none.

   Apply the orchestration doc's Repo plumbing and Cut-off probe on `<branch>`, `<unit-id>` being `<task-id>`: its Gitignore commit; its Check target, resolved with the owner checkout on `<branch>`, whose refusal ends the run before the task orchestrator starts (the check command is `make check`); and its Forge decision, already made in step 1 when the merge guard ran.

3. **Spawn the task orchestrator.** A task is **reopened** when its last `delivered:` note names the same tip as its last `review:` note and `bd -C <owner> history <task-id> --events` (newest first, every notes update carrying the whole notes so far; a `closed` event's `New:` line is the close reason, `delivered: <pr url>`, not the notes) lists a `closed` or a `reopened` event above (later than) the lowest `updated` event whose New notes carry that `delivered:` line, the one whose Old notes lack it (step 5 closes it at delivery, and a closed task's branch update writes that line after the close, so only the `reopened` event is above it; plain `bd history` shows no notes and cannot order the two): it was delivered in full and wanted again for more work, so the run does not re-deliver the old tip and goes on to the unclaim and the Cut-off probe below, which a reopened task passes like any other. When its last `review:` note names `<branch>`'s tip (`git -C <owner> rev-parse <branch>`), and the task is not reopened (its last `delivered:` note names another tip or none, or names that tip with no close or reopen after it: a run cut off between the `delivered:` and `pr:` notes, or between the `pr:` note and the close, as when a reopened task rebuilt to tip B is cut off after `delivered: B` before the close, whose `closed` and `reopened` events predate `delivered: B`), that means an earlier run landed the reviewed tip and failed at delivery: it first calls the Land script as step 4 does, with `<branch>` as `<task branch>`, the note's tip as `<tip SHA>` and `--ff-only`: that tip is already in `<branch>`, so the script runs its guards, merges nothing and reports `landed <sha>`, and a `refused: <reason>` ends the run with `failed: <task-id> <reason>`; it then goes straight to step 5. A task that is `in_progress` while no task orchestrator of this run holds it was claimed by a cut-off or failed run: `bd -C <owner> unclaim <task-id>` first; one bd refuses because another actor holds it is never forced, and ends the run with `failed: <task-id> claimed by <actor>`. Then probe for a failed run's commits as the orchestration doc's Cut-off probe says: a hit means its next spawn is a gate entry on the branch, worktree path and tip the probe found, a miss a claim entry. A gate entry re-enters at the gate on those commits with a fresh budget (`/dev:task-orchestrator`'s "Two entries"), so nothing built is thrown away.

   A branch holding default-branch commits `<branch>` lacks does not count as a hit: it is
   an unfinished branch update, which the Land script would refuse, reading those commits as
   stray, and which added no work to keep.
   The test, run on each hit when there is an `origin/<default branch>`: `<base>` is what
   `git -C <owner> merge-base origin/<default branch> <its branch>` prints, and
   `git -C <owner> merge-base --is-ancestor <base> <branch>` exits 1. The newest hit that is
   left wins; with none the next spawn is a claim entry, whose implementer resets the
   worktree it reuses onto `<branch>`. Git refuses that reset in the middle of a merge, so
   when `<owner>/.worktrees/<task-slug>` is registered, first clear a cut-off merge there
   (Branch update's step 1 has the test, the commands and the line a failed one ends on).

   Spawn one **task orchestrator** with `subagent_type: "general-purpose"` (the orchestration doc's Subagent type) at `model: opus`, then end your turn: its report line arrives as the Agent tool's completion notification and resumes you (the harness doc's Waiting; you never poll). Its brief, filled in:

   > Call the Skill tool with `dev:task-orchestrator` and follow it as the task orchestrator for task `<task-id>`. Owner `<owner>`; integration branch `<branch>`; check command `make check`; plugin root `<plugin root>`, spelled out as the absolute path. A retry adds `retry: <first failure's reason>`. A gate entry adds `gate entry: <task branch> <worktree path> <tip SHA>`. A spawned run adds `worktree route: hand-rolled` to it. Report the skill's one line and nothing after it.

4. **Act on the report.**
   - `<task-id> reviewed: <task branch> <worktree path> <tip SHA>`: land it through the orchestration doc's **Land script**, `<plugin root>/scripts/land.sh <owner> <branch> <task branch> <tip SHA> --ff-only`, in one foreground Bash call, `<plugin root>` spelled as the path this session resolved. It makes the owner-checkout guards, the stray-commit check and the one fast-forward, and prints one line: nothing else moves `<branch>`, so the merge fast-forwards to the reviewed tip. `landed <sha>` lands the task: note the landed tip, `bd -C <owner> note <task-id> "review: <tip SHA>"`, and go to step 5 (a trailing ` owed: <script>:<case>` names cases owed to the top-level session, which step 5 carries on). A `refused: <reason>` ends the run with `failed: <task-id> <reason>`, the refusal's reason wrapped in the `failed:` line shape (a `moved past <tip>` names the reviewed `<tip SHA>`; a `diverged` is ended as `failed: <task-id> <branch> diverged from <task branch>`, `<branch>` having moved). A `conflict` cannot come from a fast-forward, so it is a script fault: end the run with `failed: <task-id> conflict landing <task branch>`.
   - `<task-id> needs split: <cut>`: create each proposed bead as a standalone task, `bd -C <owner> create --type task --labels complexity:<complexity>,ready-for-agent --deps blocked-by:<new-id>,... "<title>" --body-file -` with the cut's edges and complexity (else the original's), move every bead the original blocked onto the new ones (`bd -C <owner> dep add <dependent> <new-id>`), close the original with `bd -C <owner> close <task-id> --reason "split into <ids>"`, and go to step 6 with a `split:` line per new bead.
   - `<task-id> failed: <reason>`: `bd -C <owner> unclaim <task-id>` (a refusal as in step 3). A first failure gets one fresh task orchestrator, step 3's probe deciding its entry and `retry: <reason>` in its brief. A second ends the run: `bd -C <owner> note <task-id> "failed twice: <reason>; resume: /dev:implement-task <task-id>"` and a `failed:` line in step 6. An API error in place of a report line is a cut-off, not a failure: spawn its replacement as step 3 says, the failure count unchanged.

5. **Deliver**, as the orchestration doc's Delivery section says, with the standalone task as its unit (`<unit-id>` is `<task-id>`, `<branch>` the task's branch, `<check record>` the record of its tip's tree): its stray-commit check before any push (run through the orchestration doc's **stray-commit script**, `<plugin root>/scripts/stray-commit.sh <owner> <range>`, in one foreground Bash call, `<plugin root>` spelled as the path this session resolved), `<range>` being the one that check picks for a standalone task's branch, the push, the PR body, the forge gate, then the `delivered:` and `pr:` notes in that order. Its `<tree>` is the reviewed tip's, which the task orchestrator's last check recorded green. Run the orchestration doc's Check record script, `<plugin root>/scripts/check.sh <owner> <owner>`, with `<owner>` as its `<worktree path>`, in one foreground Bash call with `timeout: 600000`, `<plugin root>` spelled as the path this session resolved. The script reads the tip's tree record itself: on a green record it runs nothing, and a red or missing record is checked; a red ends the run with `failed: check make check`. Each `failed:` line the Delivery section ends on goes to step 6 with no `PR:` line, and the task stays open.

   With a forge, the PR is opened **ready**, not draft, after the push and before the PR body: no epic review sits above a standalone task, so the human's review starts at once. Reuse the open PR an earlier run opened for `<branch>` (`gh pr list --repo <forge-slug> --head <branch> --json url -q '.[0].url'`, or `tea pr list --repo <owner> --state open --fields head,url --output json` filtered on `head`); otherwise `gh pr create --repo <forge-slug> --head <branch> --base <default branch> --title "<task title>" --body-file -`, or `tea pr create --repo <owner> --head <branch> --base <default branch> --title "<task title>" --description "<body>"`. The body names the task and the Jira key when there is one; the Delivery section's PR body step then writes it whole. With no forge there is no PR: the Delivery section's no-forge path applies, the pushed branch is the deliverable (the local branch with no `origin`), and the report carries `checks: skipped: no forge`.

   **Close at delivery.** After the `pr:` note, `bd -C <owner> close <task-id> --reason "delivered: <pr: value>"`: no close skill runs after a standalone task's merge, and nothing waits on a person to close the bead.

   **Owed runs.** A delivered task, and a finished one a rerun finds, may owe runs: its
   unsettled owed runs (the orchestration doc's Owed run). A typed run is the top-level
   session, so it carries out each one as that rule says, after the delivery and before
   step 6's report. A spawned run cannot, so each goes on the report's `owed:` line with
   state `owed`, for its caller to carry out.

6. **Clean up and report.** Remove the landed task's worktree when it is merged into `<branch>` (`git -C <owner> merge-base --is-ancestor <task branch> <branch>` exits 0): `workflow-worktree remove <owner> <worktree path>`, then `workflow-worktree prune <owner>` (the harness doc's Worktree command). One the command does not remove stays, on the `worktrees:` line with the command's line as the reason. Leave every other worktree in place, an unmerged failed attempt's above all (the next run's gate entry), and name it on the `worktrees:` line. `<owner>` itself is never removed here: a spawned run's caller removes its owner worktree, when it is clean, after a delivery, a split or a `merge state unknown` line, and keeps it after any other failure or a cut-off. The check records under `<owner>/.tmp/checks/` stay, after a delivery and after a `failed:` line alike. Name every path on a `??` line of `git -C <owner> status --porcelain --untracked-files=all` on a `stray:` line, and delete none.
   Each line of `git -C <owner> stash list`
   holding `<task-id> cut-off merge` goes on a `stash:` line: the edits a run found in a
   cut-off merge, which it leaves for a person to apply or drop. The person
   finds the stash by that message, since a later stash shifts the `stash@{<n>}` in the
   line.

   Final report, one block:

   ```
   task:    <task-id> <title>
   repo:    <owner>
   PR:      <url>    (or  branch: <name> @ <tip SHA>)
   failed:  <reason>                                  (the task orchestrator's second failure,
            or push <command>: <error>                or the push the Delivery section could not make,
            or forge check <name> <run URL>           or each forge check that went red,
            or merge conflict <PR URL>                or the PR git cannot merge,
            or branch update: <reason>                or a branch update that did not land)
   checks:  skipped: <no forge | no workflows | none reported>
   split:   <new-id> <title>                          (one per bead of a needs-split cut)
   owed:    <task-id> <script>:<case> <branch> <tip SHA> <owed | pass | fail>
   worktrees: <absolute path> <unmerged <worktree branch> | <error>>
   stray:   <path>
   stash:   <stash list line>
   resume:  /dev:implement-task <task-id>
   ```

   A run that did not deliver has no `PR:` line. The `failed:`, `checks:`, `split:`, `owed:`, `worktrees:`, `stray:` and `stash:` lines appear only with content (a `fail` state also gives the `failed:` line of the orchestration doc's Owed run); the `resume:` line always appears, naming the first new bead after a split. A spawned run ends with the same block, read by its caller. When `resume:` names `<task-id>` and the task is not delivered, typing it in the repo would stop at step 2's switch while the owner worktree holds `<branch>` (git refuses to switch to a branch another worktree has checked out), so the caller spawns again with the same brief. After a split, `resume:` names the first new bead, which no worktree holds on `feat/<new-id>`: it is typed in the repo, or spawned with a brief naming an owner worktree of its own. A delivered task needs no spawn: a rerun reports it from its notes, unless its open PR is conflicted or a branch update is left undelivered (next paragraph). A `merge state unknown` line is the exception, answered as step 1 says.

   A delivered task whose open PR has since conflicted, or whose branch update is left
   undelivered, gets the update from either form: typed in the repo when no other worktree
   holds `<branch>`, or spawned with a brief naming an owner worktree. A spawned
   update that ends on `failed:` is spawned again with the same brief, as an
   undelivered task is. A branch update that delivers runs step 5's **Owed runs** after its
   delivery, as any delivery does.

## Branch update

Step 1 sends a task here when the forge reports its open PR conflicted, so the same PR, with
its review comments, can merge again. The update adds no work to the task, so there is no
task orchestrator: you spawn the implementer and the reviewer yourself.
A closed task stays closed: it is never reopened, claimed, unclaimed or closed again. First
do step 2 of Steps, Branch and plumbing. A `failed:` line below goes to step 6 of Steps and
ends the run, and the next `/dev:implement-task <task-id>` comes back here while the PR is
conflicted. The step numbers below are this section's unless they say "of Steps".

**Where it starts.** An update is left undelivered when the last `review:` note names a tip
that the last `delivered:` note does not, that tip contains `<branch>`'s
(`git -C <owner> merge-base --is-ancestor <branch> <that tip>` exits 0), and the last
`checks red:` note is not `<that tip> merge conflict`. Such an update
starts at step 1 when the PR is conflicted and that tip is already pushed, since pushing it
again cannot clear the conflict: `git -C <owner> ls-remote origin refs/heads/<branch>`, run
as the Delivery section's push is, prints that tip. A read that fails ends the run with
`failed: <task-id> branch update: <error>`. Otherwise it starts at step 5 on that tip,
`<task branch>` and `<worktree path>` being those of the entry of
`git -C <owner> worktree list --porcelain` inside `<owner>` whose `HEAD` is that tip, if one
is left. Every other update starts at step 1.

1. **Merge.** Run `git -C <owner> fetch origin <default branch>`, as the Forge decision
   says. Then look for an earlier update's commits with the orchestration doc's Cut-off
   probe; a hit counts only when its branch contains `<branch>`'s tip, and its branch and
   worktree are then `<task branch>` and `<worktree path>`, its commits kept. When that
   branch holds the default branch already
   (`git -C <owner> merge-base --is-ancestor origin/<default branch> <task branch>` exits
   0), skip the rest of this step and go to step 2.

   With no hit that counts, `<task branch>` is `task/<task-slug>` and `<worktree path>` is
   `<owner>/.worktrees/<task-slug>`, typed or spawned, so that the next probe finds it in
   `<owner>`. Run `workflow-worktree prune <owner>`, then
   `workflow-worktree add <owner> task <task-slug> <branch>`, which reuses a worktree
   registered there already, checks out the branch when only that is left, and with neither
   makes both (the harness doc's Worktree command).

   An add that fails or is refused ends the run with
   `failed: <task-id> branch update: <reason>`.

   An earlier run may have been cut off in the middle of its merge, where git refuses a
   reset and a new merge alike. So on a hit's worktree and on a reused one, when
   `git -C <worktree path> rev-parse -q --verify MERGE_HEAD` exits 0, clear the merge before
   the spawn. Nothing there tells a half-made resolution from a person's edit, so all of it
   is stashed, each changed or untracked file as it stands on disk, and no commit moves;
   ignored files stay where they are. In this order:
   - `git -C <worktree path> add -A`, since git refuses to stash unmerged paths;
   - `git -C <worktree path> stash push -m "<task-id> cut-off merge"`, which also ends the
     merge, except that it saves nothing and leaves the merge open when the files equal the
     tip's;
   - `git -C <worktree path> merge --quit`, which ends a merge left open so and otherwise
     does nothing.

   One that fails ends the run, the rest not run, with
   `failed: <task-id> branch update: cannot clear the merge in <worktree path>: <error>`.
   When there was no merge to clear and `git -C <worktree path> status --porcelain` prints
   something, discard nothing and end the run with
   `failed: <task-id> branch update: <worktree path> is dirty; stash or discard its edits`.
   With no hit, the implementer first runs `git -C <worktree path> reset --keep <branch>`;
   on a hit it never resets.

   Spawn one implementer there at the complexity's implementation model, with no
   `isolation`, briefed as the conflict implementer of `/dev:implement-story`'s "Landing"
   is, except for what it merges: on `<task branch>` it
   merges `origin/<default branch>` into it, never a rebase, so the PR's commits keep their
   SHAs and the push needs no force. The merge commit resolves the conflict and nothing
   else, with git's default merge options; a change the merge needs outside the conflicted
   paths goes in a commit of its own after the merge, since step 5's stray-commit check
   refuses a merge that holds one. End your turn; its report resumes you.
2. **Check.** Confirm `git -C <worktree path> status --porcelain` prints nothing (a dirty
   worktree counts as red), then run the Check record script,
   `<plugin root>/scripts/check.sh <worktree path> <owner>`, in one foreground Bash call
   with `timeout: 600000`. A red goes to step 4. A green goes to step 3, or to step 5 when
   all that moved the tip since a clean verdict is the fix-up of its minors. A red after
   that fix-up goes to step 4 too, and the green that follows it to step 3.
3. **Standards review.** On a green tip spawn
   one **standards reviewer** and no spec reviewer, since the update meets no new criterion.
   It runs at the complexity's review model, briefed as the standards reviewer of
   `/dev:task-orchestrator`'s **Task gate** is for a `medium` task, at every complexity,
   except for its diff. That is what the update wrote by hand, its range being
   `HEAD --not <branch> origin/<default branch>`:
   - each merge of `git -C <worktree path> log --merges --format=%H <range>`, read with
     `git -C <worktree path> show --remerge-diff <merge>`;
   - the other commits, `git -C <worktree path> log -p --no-merges <range>`.

   Note its findings and verdict as that gate does. A blocking verdict goes to step 4. A
   clean one goes to step 5, its minors first handled as the orchestration doc's Review
   verdict says; a minors fix-up moves the tip, so step 2 runs again.
4. **Fix-ups.** A red or a blocking verdict goes to a fresh implementer in the same
   worktree, briefed as that gate's fix-up is, except that it merges neither `<branch>` nor
   the default branch, and the update starts over from step 2.
   Three fix-ups at most, red or blocking alike; the fourth red or blocking verdict ends the
   run with `failed: <task-id> branch update: not clean after three fix-ups`, the worktree
   left for the next probe.
5. **Fast-forward.** `<tip SHA>` is the tip steps 2 and 3 passed,
   `git -C <worktree path> rev-parse HEAD`, or the one Where it starts names. The Land
   script is not used: its stray-commit check would read the default branch's own commits as
   the task's. Run `<plugin root>/scripts/stray-commit.sh <owner> <range>`, `<range>` being
   the range the Delivery section's stray-commit check picks for a standalone task's
   branch, with `<tip SHA>` in place of `<branch>`; its output ends the run as that check
   says. Confirm that `git -C <owner> branch --show-current` prints `<branch>` and
   `git -C <owner> status --porcelain` prints nothing. Write
   `bd -C <owner> note <task-id> "review: <tip SHA>"`, noted before the merge below so that
   a run cut off between the two starts here again. Then run
   `git -C <owner> merge --ff-only <tip SHA>`, after which
   `git -C <owner> rev-parse <branch>` prints `<tip SHA>`. A guard or a merge that fails
   ends the run with `failed: <task-id> branch update: <reason>`.
6. **Push.** `git -C <owner> push -u origin <branch>`, with no force of any kind, run and
   refused as the Delivery section's push is. A push refused because the PR's branch has
   commits `<branch>` lacks is the human's to sort out. The PR and its body stay as they
   are.
7. **Forge gate.** Run the Delivery section's forge gate on `<tip SHA>`. A conflict there
   means the default branch moved again: the run ends as that gate says, and the next one
   merges again from step 1.
8. **Notes.** Record the delivery as the Delivery section does:
   a new `delivered:` note, then a new `pr:` note naming the same PR. A task
   left open by a merge conflict or a red check closes here, by step 5 of Steps (Close at
   delivery); a closed one gets the two notes alone. Go to step 5's **Owed runs** of
   Steps, then to step 6, the update's worktree being the landed task's.
