# Orchestration rules

How the agents that run a feature behave: one loop, run at three tiers. Read by every
orchestrating skill: `/dev:implement-spec` (the **epic orchestrator**),
`/dev:implement-story` and `/dev:implement-task` (the **story orchestrator**) and
`/dev:task-orchestrator` (the **task orchestrator** it spawns). `/dev:implement-backlog`
(the **backlog orchestrator**) is no tier and reads only the rules it cites. A skill owns
its own steps; the rules here are the ones they share. Terms are those of `GLOSSARY.md` in
the plugin repo. The cut skills, `/dev:spec-to-stories` and `/dev:spec-to-tasks`, read only
the Orchestrator role's epic-level sentence and its "Working-directory preflight", and
the task cut also reads the Waiting rule in `harness.md` for its cutter waves.

The harness mechanics (waiting, the Idle rule, commits, cut-off agents, scratch space, shell
commands) are in `harness.md`, which also carries the Waiting rule the task cut reads; the
working-directory preflight is the one mechanic that stays here.

## The loop

Every tier runs one loop: claim a unit, have a subagent build it, check it, review it, send a failure to a fresh fix-up or land it at the tier above, and report one line.

The table gives each tier its parameters; the loop's text, the two scoping rules and the six
trust rules below are shared by all three tiers. The unit is a task, a story or an epic. The
human is not a tier: a ready PR is theirs to merge.

| Tier | Orchestrator | Builds | Checks | Review spec axis | Review standards axis | Reviewer and model | Fix-up | Lands by | Exits when | Budget |
|---|---|---|---|---|---|---|---|---|---|---|
| **Task** | task orchestrator | one implementer in a worktree | the check command, and a live run of each fixture case the task's diff adds or changes, except a case owed to the top-level session (Owed run) | the task's body | the task diff | both axes, at the task's review model; at `low`, the standards axis alone at `sonnet`, only for a diff that changes a comment, doc, skill text or test header describing behaviour (Tier gates) | an implementer by pointer brief, same worktree | reports its reviewed branch, which the story orchestrator merges | the checks green on the tip the review called clean | three fix-ups |
| **Story** | story orchestrator | task orchestrators in parallel over the frontier | the check command | the story's body | what entered since the last standards review: conflict resolutions, cross-task coherence and the story gate's fix-up commits | both axes, at the review model of the story's max complexity | an implementer by pointer brief in a fix-up worktree | merges each reviewed task branch after the stray-commit check; push, the PR staying a draft | the checks green on the tip the review called clean | three fix-ups; three conflict resolutions per landing |
| **Epic** | epic orchestrator | story orchestrators in parallel over the frontier | the check command as the forge runs it | the Jira Epic's spec | none, the axis is skipped | the spec axis only, at the review model of the epic's max complexity | findings filed as `ready-for-agent` tasks under the story, that story re-run in add mode | the PR marked ready, the human merges, then `/dev:close-story` and `/dev:close-epic` | the checks green on the tip the review called clean | three per story |

**The standalone task.** `/dev:implement-task <id>`, typed in the repo whose beads hold a
standalone task, or spawned with a brief naming its owner worktree (`Owner <path>`, a
worktree of that repo already on `feat/<id>`), is the story tier with a frontier of one: a
story orchestrator with no story bead and no story gate. The two forms are one procedure
with the owner as its parameter, the session's repo when typed and the brief's worktree
when spawned, and both deliver a PR. A spawned run has no user to ask, so a merge state
the guard cannot decide ends it `failed:` for its caller to hand to the person, and it
never removes its owner worktree: its caller does, in the cases `/dev:implement-task`'s
**Clean up and report** names. It runs the story tier's plumbing (Repo plumbing
and Cut-off probe below: the check target, the forge decision, the Gitignore
commit and the merge guard; the branch off the default branch with a `branch:` note),
spawns one task orchestrator with the same brief (a spawned run adds `worktree route:
hand-rolled`, so the implementer's worktree lies inside the owner, where the Cut-off probe
looks), lands its reviewed branch by a fast-forward, since nothing else moves the branch,
and delivers it by the Delivery section as a PR opened ready, not draft, since no spec
sits above the task's own body: the task gate's review is the only review of what the
task builds, and its green record on the same tip is the check run. It
closes the task at delivery, after the
`delivered:` and `pr:` notes, and a rerun applies the merge guard on the `pr:` note only
to an open task; a closed task with one is finished and reported from its notes, unless its
open PR is conflicted or an earlier branch update is left undelivered: then the rerun runs
the branch update (`/dev:implement-task`'s "Branch update"), whose resolution gets a check
run and a standards review of its own. It is a
parameter of the story tier, so the table keeps its three rows.

**Landing a task.** The story tier lands: the task orchestrator reports its reviewed
branch and never touches the owner checkout, and the story orchestrator, in the turn that
report resumes it, runs the stray-commit check and merges the task branch onto the
integration branch. A `git merge` that applies is a command, not an edit, so it does not
break the never-implement rule. Landings are serial, one per report, so no lock is
needed. A conflict goes to an implementer in the task's worktree, briefed to merge the
integration tip into the task branch; the story orchestrator checks the resolved tree, a
new tree, with the Check record script, then lands the resolved tip through the Land script with `--ff-only` (a plain retry without it on `diverged`). The resolved tree is not reviewed
again: the story tier's standards axis sees it. A landing closes the task. The story gate's
fix-up branches land by the same procedure.
A landing takes at most three conflict resolutions, apart from the fix-up budget, since a
sibling that moved the integration branch is no failure of the task's. A landing runs from
its first merge until a merge applies, a refused fast-forward's conflict counting among
its three, and the fourth conflict ends the task `failed` with the merge aborted. A red on a
resolved tree ends the landing `failed: red after conflict resolution`: the story
orchestrator never gates a landing task itself, so the task's one retry is a fresh task
orchestrator entering at the gate on the resolved branch, whose fix-up spends the task's
budget, and the budget bounds the landings and the cap the resolutions in each (dev-6qi).
A standalone task's branch update is not a landing: there the story orchestrator does send
a red or a blocking verdict to a fix-up, within the update's own limit (dev-o703.1.4).
The **Land script** makes one landing attempt: `<plugin root>/scripts/land.sh <owner> <branch> <task branch> <tip> [--ff-only]`, one foreground Bash call, with `<branch>` the integration branch (or the standalone task's base) and `<tip>` the task branch's reported tip. It confirms the owner checkout is on `<branch>` and clean, untracked files counted, and that `<task branch>` is at `<tip>`, runs the stray-commit script on `<branch>..<tip>`, then makes one merge attempt of `<tip>` itself, never the branch name, so a task branch that moves after the check lands nothing unchecked (a fast-forward only under `--ff-only`; a plain merge's message is the one `git merge` writes, `Merge branch '<task branch>'`, with ` into <branch>` added unless `<branch>` is `main` or `master`), and touches git only, never `bd`. It prints one line: `landed <sha>` with exit 0, `<sha>` being `<branch>`'s tip; `conflict` with exit 1, after the script's own `merge --abort` left the owner checkout clean; or `refused: <reason>` with exit 2 and nothing merged (bar the dirty-merge reason below), the reason being `not on <branch>`, `owner checkout dirty: <files>`, `<task branch> moved past <tip>`, `stray commit <sha> <subject>`, or `diverged` (only under `--ff-only`), and also a wrong usage, an owner that is not a git checkout, a merge that failed without a conflict (`merge failed`), or a stray-commit script refusal, each with its own reason. The `stray commit <sha> <subject>` reason reads `stray merge <sha> changes <path>` for a merge commit that changes a path of its own. A `<task branch>` that does not exist is not at `<tip>`, so it is the `moved past` refusal. A merge that failed and left the owner checkout dirty after its `merge --abort` is the one refusal that may leave that checkout changed: its reason is `merge failed and left <owner> dirty`. Landing a tip already in `<branch>` runs the guards and reports `landed <sha>` with nothing merged.

**The epic tier.** The epic orchestrator runs its review once every story reports
delivered, one PR at a time in its owner repo: the diff from the default branch to the
story's integration branch, the Jira Epic's spec as the spec axis. Every PR stays a draft
until its verdict is clean, then is marked ready, so the human's review comes after the
agents' loop. There the checks are green when the forge reports them green on the PR's tip,
and the delivered tip's check record is the PR's Evidence. On a blocking verdict or a red check the epic orchestrator cuts the findings itself into
`ready-for-agent` tasks under the story, one per blocking finding, a red check being one
finding that carries its check, its command and its log pointer, and re-runs that story's
orchestrator in add mode; three such fix-ups per story per invocation, red or blocking alike. A pending
check is neither: the PR stays a draft and a later invocation reads it again. Whatever its
verdict, an epic review's minors take no last fix-up at this tier, since the epic orchestrator
implements nothing and its one fix-up is a task under the story, where no minor goes
(Review verdict): they go to the inbox as deferrals at once, the tracker doc's "capture a retro item", and on a clean
verdict the PR is marked ready once its checks are green.
A finding from outside the story's epic reviewer, about a story's delivered tip, is one of
the epic review's findings: blocking when it names wrong behaviour, and then it spends the same
budget and is filed at once, wherever the story stands,
its task first and its `epic fix-up <k>: <tip SHA> blocking` note after, and a PR already marked ready goes back to draft first;
any other is a minor for the inbox. Only a closed or landed story takes no task: its finding goes to the inbox too. A story whose tip moved still takes the task and its note, which spends a round of this invocation only; the task waits for a later run.
A story with an open `ready-for-agent` child is not skipped, not re-polled, not marked ready and not Done:
it goes to add mode on the tasks already filed.
The spent budget is counted from the story's `epic round start` note, which the epic orchestrator writes once per invocation, before any delivery or review and once the preflight passes, on every open story of the epic that the preflight covered, except one, startable or finished, whose story orchestrator an earlier invocation spawned and that still runs (`/dev:implement-spec`'s **Running orchestrators**; a finished one gets no epic review until that orchestrator has reported);
a story with no marker from this invocation gets one before anything is filed on it and before its first review or task, which is at the latest when its report is in and is when that exception gets its marker, so the count is always this invocation's (a cut-off orchestrator the user restarts by typing the command again is a new invocation).
An add-mode pass on tasks already filed is a fix-up round of its own, and each round spends once: it files nothing, writes its `epic fix-up <k>: <tip SHA>` note first, `blocking` unless the story's last `epic fix-up` note says `red`, and spends the budget only when the story has no `epic fix-up` note since its last `epic round start` note or an add-mode batch was spawned after its last `epic fix-up` note, so a re-run of a task whose round already had its batch spends. A pass on a task whose filing wrote the round's note, with no batch spawned since, writes no second note and spends nothing. The fourth round alone fails, with the Tier gates' wording: it writes no fourth note, files nothing and reports `failed:`.

## Orchestrator role

Five roles run a feature, named by their tier: the **epic orchestrator**, the **story
orchestrator**, the **task orchestrator**, the **implementer** and the **reviewer**. The
plain word "orchestrator" in these rules means any of the three. A fix-up is a
brief shape of the implementer, not a role, and only the story orchestrator merges: it lands
each task's reviewed branch (Landing a task, above).

- The **epic orchestrator** is the session running `/dev:implement-spec`: it spawns one story
  orchestrator per startable story (none for a story, startable or finished, whose orchestrator from an earlier
  invocation still runs, which it waits on), runs the epic tier's review and reads the end state;
  nothing below it touches a task. It is the one agent of its run a `SendMessage` reply
  reaches, so it alone resumes a cut-off story orchestrator there (Cut-off agents, in
  `harness.md`, which gives the backlog orchestrator the same part in its own run), and its
  `TaskStop` reaches every agent of the run, since both belong to being the session.
- The **story orchestrator** implements one story: it works the story's frontier in its
  owner repo, one task orchestrator per task, lands each reviewed task branch serially and
  closes its task, runs the story gate and delivers the
  integration branch and its PR. Spawned per story by the epic orchestrator, or the session
  itself when `/dev:implement-story` is typed in the story's repo.
- The **task orchestrator**, the subagent running `/dev:task-orchestrator`, owns one task
  from claim to a reviewed branch: its implementer, its gate and its fix-ups. It never
  touches the owner checkout, reports one line to its story orchestrator and is discarded,
  so no task's churn outlives it.
- The **implementer** builds a unit or fixes one, test-first at the story's test seams, and
  commits; it is the only role that edits a file.
- The **reviewer** runs the tier's review and reports its findings and its verdict line.

An orchestrator never implements. Every change to source, tests, docs, or build files is
made by a subagent spawned at the complexity's model; no change is small enough to be an
exception. A one-line fix is a `complexity:low` task's worth of work and gets a `haiku`
implementer, not an inline edit.

The orchestrator does: read the spec, story and tasks; spawn exploration, implementer and
reviewer subagents (or, at the story tier, task orchestrators, which own those per task)
with the right `model:`; pass context pointers; track the frontier; run the check command through the Check record script, which writes
its check record; run `bd` operations (claim, split, note, close); create and report the
integration branch; and do repo plumbing that no task owns, namely the branch itself and
the `.gitignore` entries from Scratch space.

An **epic-level stage** (the story cut, the task cut and the `/dev:implement-spec` epic
orchestrator) writes to an owner repo only through its beads database (`bd -C <owner>`), never a file, a
`.gitignore` line or a commit, which belong to the story orchestrator on that story's
integration branch (ADR 0010 in the plugin repo). Reading an owner repo's code stays
allowed, which is what the working-directory preflight is for. The one exception is an
owed run the epic orchestrator's session carries out (Owed run): its seed writes into the
detached worktree `owed-<task-id>`, with no commit, removed afterwards, and it keeps an
assert record under `.tmp/checks/` and notes the result on the task.

The orchestrator never: calls `Edit`/`Write` on anything a task could own; runs `tdd`; runs
tests in order to fix them; resolves a merge conflict by hand; patches a review finding
itself; or "finishes off" a subagent's work when it comes back incomplete. When a subagent
fails, bails, or leaves a gap, the answer is always another subagent (a fresh implementer, a
split, or a fix-up at the right model) with a better brief. Opening a source file to change it
is the signal to spawn.

Communication to and from subagents is sparse and goes through context pointers (spec,
story, tasks, notes, previous commits). Every orchestrator waits the same way, the epic
orchestrator and a nested one (a story or task orchestrator, which is itself a subagent)
alike: it spawns, ends its turn and is resumed by each child's completion notification,
since an Agent call returns at once in this harness (Waiting, in `harness.md`). A nested
orchestrator never resumes a child with `SendMessage`: the reply lands in the top-level
session, not in the orchestrator, whose turn is over (INFRA-27's run, 2026-10-19; ADR 0012
in the plugin repo). Only a top-level orchestrator, epic or backlog, resumes an agent, and
only a cut-off story orchestrator it spawned (for the backlog orchestrator, an agent running
`/dev:implement-task`). A child that needs another pass gets a fresh subagent, same model,
same worktree, with the findings in its brief.

**Delivery authority.** The typed command is the authority for what it delivers. `/dev:implement-spec`,
`/dev:implement-story` and `/dev:implement-task` are typed to deliver a PR, so the commits, the push of the
integration branch (or the standalone task's branch) and the PR are what the user asked for, the "explicitly asked" of the
Beads profile block in the user-level `CLAUDE.md`: the orchestrator pushes and opens the
PR as steps of the run (ADR 0009 in the plugin repo). For `/dev:implement-backlog`, typing
the command and then confirming its plan
authorises the push and the PR of every task that invocation starts; the typing alone does
not, since the plan names which tasks run. A story orchestrator spawned by the epic or the
backlog orchestrator has no user to ask in any case (INFRA-28's run 2, 2026-10-20: its
deliver step waited for an approval that could not come, and the feature needed a hand push
and a third run). A push or PR command that fails (no `origin`, no login, a prompt the user
denied) ends the run with a `failed: push <command>: <error>` line, the merges safe on
the local branch, and the next run's plain push is the retry (`git push --force` is
denied in settings).

**Subagent type.** A story orchestrator and a task orchestrator are spawned with
`subagent_type: "general-purpose"`, the type that carries the Agent tool; `Explore` and
`Plan` do not, and an orchestrator without it can spawn no one (INFRA-28's run 1, where
`chezmoi-gfu.1.6`'s orchestrator handed its seams to a reviewer instead). A subagent that
finds it has no Agent tool reports `failed: no Agent tool` at once; the work is never done
inline.

## Scoping rules

**Review scope.** One review tool, `mattpocock-skills:code-review` at every tier, runs with
two axes, on the next model up (Complexity).
The spec axis takes the tier's own unit: the task's body (its acceptance criteria and the
story's test seams), the story's body, the Jira Epic's spec.
The standards axis reviews what entered since the last standards review: the task diff at
the task tier; the conflict resolutions, the coherence across tasks and the story gate's own fix-up commits at the story tier,
since each task's diff was reviewed at its own tier; nothing at the epic tier, where the axis
is skipped. So no line is read for standards twice (ADR 0014 in the plugin repo).

**Standards scope.** The plugin ships no coding standards; they are the user's, the personal
standards and the repo standards, and every brief names them by path, so none depends on what
Claude Code loads into a subagent (ADR 0018 in the plugin repo).
Every implementer brief at the task tier and the story tier, a fix-up's and a conflict resolution's included, reads the coding standards in `~/.claude/rules/` and `<owner>/.claude/rules/` (the repo's win where the two conflict; a missing or empty folder is not an error; a rule applies only where its own text or path scope says it does).
The standards axis of the review at those tiers is read against the coding standards in `~/.claude/rules/` and `<owner>/.claude/rules/`, with `<owner>`'s root `CODING_STANDARDS.md` or `CONTRIBUTING.md` where it has one counted with the repo's (the repo's win where the two conflict; a missing or empty folder is not an error; a rule applies only where its own text or path scope says it does), plus `GLOSSARY.md` and `docs/adr/` in `<owner>` where they exist, each breach reported as the rule's heading, the file and line, and the reader who would be misled or broken.
The epic tier's review names no standards: it runs the spec axis only.

**Check scope.** Every tree is checked once green. A check run is one run of the check command through the Check record script
on a tree, named by the tip's tree SHA, and a tree with a green check record (`exit=0`) counts as checked at
any tier, whichever orchestrator wrote it, so a later agent spends no check run on it.
A red record skips nothing: a later pass or a resumed run checks that tree again, its record
replacing the red one, so a flaky or environmental red never sticks to its tree (dev-6qi). A
sibling landing, a conflict resolution or a fix-up's commit
changes the tree, so it is checked again;
after a red, a fix-up that commits nothing leaves it red-recorded, so it is checked again too
(Tier gates).

## Trust rules

Six rules hold at every tier:

1. The reviewer runs on the next model up from the implementer, since a same-model reviewer shares its blind spots (Complexity).
2. A fix-up is a fresh implementer in the unit's worktree, never a message back to the agent that built the unit.
3. An implementer's own check runs never count: only a check record an orchestrator wrote does.
4. The stray-commit check runs before every merge and every push.
5. Only `ready-for-agent` tasks are claimed (Frontier).
6. The typed command authorises delivery (Delivery authority; ADR 0009 in the plugin repo).

The list is closed: a rule that wants to join needs an ADR.

## Scratch space

**Exploration notes** go in `.spec-notes/<epic-id>/`, repo-relative, written by
`/dev:implement-story`'s exploration subagent and shared by every later subagent of that story.
The directory is that skill's alone: the story cut's orientation is the story bead's design
field, not a file.

**Gitignore.** Before the first task, `.gitignore` covers `/.claude/worktrees/`,
`/.worktrees/`, `/.spec-notes/` and `/.tmp/` (the TMPDIR rule in `harness.md`, read at the root of a
worktree too, since a worktree checks out the same `.gitignore`). Add what is missing and
commit that first, so no task branch carries scratch files. The entries and their commit
are the story orchestrator's alone (the Gitignore commit in Repo plumbing and Cut-off probe): no earlier stage
adds a line, and an edit of the user's beside them is never committed.

**Plugin root.** These reference docs, the runbook (`docs/WORKFLOW.md`) and the hooks ship in
the dev plugin, so every skill reaches them through the plugin root, `<plugin root>`, the
directory the harness names in its plugin-root variable `CLAUDE_PLUGIN_ROOT`. A skill
resolves it once per session: its text writes `${CLAUDE_PLUGIN_ROOT}/references/<doc>.md`,
which the harness fills in with the absolute path when it loads the skill (as it fills in
`hooks/hooks.json`'s `guard-rm.sh` command). Bash never has the variable, in the
session or a subagent, so only if the text still shows it does the session fall back to the
`Base directory for this skill: <path>` line the Skill tool prints on loading a plugin skill:
that path is `<plugin root>/skills/<skill>`, so the root is two levels up (under
`claude --plugin-dir .` it is that checkout). With neither, it ends with
`failed: plugin root unresolved` rather than guessing a path. From then on the session
spells the absolute orchestration doc path literally in every brief,
`<plugin root>/references/orchestration.md` with `<plugin root>` replaced by the path it
resolved, as the TMPDIR rule in `harness.md` spells `<worktree>`: never `$CLAUDE_PLUGIN_ROOT`, never a `~/`
path. A subagent's Bash has no such variable (unset in this rule's own task run,
2026-10-24) and the worktree guard refuses a path
built from one (Literal paths in `harness.md`), so a brief that names a variable sends its subagent to a
doc it cannot open. Every pointer a brief carries, "the harness doc's TMPDIR rule" or "the
harness doc's Idle rule", names that doc by its own absolute path, `<plugin root>/references/harness.md`.

## Complexity

Each task carries a `complexity:low|medium|high` label that maps to an implementation model
and a review model. The table and its rules are in `issue-tracker.md`, "Complexity labels";
the mapping is mechanical.

The reviewer is always on the next model up from the implementer (trust rule 1). Set `model:`
on every Agent call explicitly; never let it default to the orchestrator's own model. The
review tool runs at whatever model invokes it, so reviewers are spawned at the review model
and never run by the implementer. An implementer resolving a task's conflict runs at that
task's implementation model. The story tier's review and fix-up run at the max complexity of the
story's tasks, the epic tier's at the max complexity of the epic's: review at that complexity's review
model, fix-up at its implementation model.

## Review

**Check command.** One command per owner repo, `make check`, and every owner repo has a `check`
target (ADR 0015): `/dev:setup-repo` adds one, and a story run in a repo with none ends at once
with `failed: no check target`. So every tree is checked, and a commit that moves the tip after
the review always has its new tree checked. The task gate and the story gate run the same
command, and the forge runs it for the forge gate; it runs every check the repo has. The story orchestrator resolves it once per run and hands it to each task orchestrator in its brief, so the parallel tasks of one run
share one gate (dev-yyu). Test seams are not checks: no order
among them and no log per seam. A test seam stays the story's testing boundary, named in its
body: the implementer's brief names the seams as where its tests go, and the reviewer's as
where the unit's criteria must be exercised.
A worktree brief at every tier names the seam run (the Seam run term in `GLOSSARY.md`):
the tests at the unit's seams, or
the touched modules' tests for a standalone task that names no seams.
A red fix-up's brief names each failing test script as its seam run.
It never says the check command or the script; only an orchestrator checks a tree.
`make check` is the gate in every repo and the forge runs it.
A repo whose forge needs steps it cannot run locally may add a `ci` target
whose first prerequisite is `check` plus those steps, and its workflow then runs `make ci`;
`ci` is never a subset of `check`.
No other repo has a `ci` target, and `/dev:setup-repo` writes none.

**Check record.** The orchestrator that runs the check command on a tree writes a check
record, the command, its exit and the log, under the owner checkout's scratch directory
(`<owner>/.tmp/`) keyed by the tree SHA; a later agent at any tier that reaches a tree with a
green record treats it as checked, and one with a red record checks it again (Check scope). Only an orchestrator writes a check record: an
implementer's own runs never count (trust rule 3). The PR's Evidence is the record of the delivered tip's tree.

The call that writes a record is `<plugin root>/scripts/check.sh <worktree path> <owner>`, one foreground Bash call with `timeout: 600000`, run once per tree. `<tree>` is the tip's tree, `git -C <worktree path> rev-parse HEAD^{tree}`, and `<worktree path>` the checkout holding that tip: the task's worktree, or `<owner>` when the owner checkout is on the branch. A green costs one `exit=0` line and no check output enters the orchestrator's context; a red is read from the tail the script prints, never a whole log.

**Tier gates.** At every tier the gate exits when the checks are green on the tip the review called clean.
Each pass runs the Check record script on the tip, unless its tree has a green record, then the review.
A `low` task's gate is the checks alone, with no review, unless its diff adds or changes a comment, doc, skill text or test header describing behaviour: then one standards reviewer at `sonnet`, the low complexity's review model, reads each touched sentence against the personal standard "Doc claims carry their conditions" and the code it describes, and its verdict is handled as a `medium` task's is. A `low` task whose diff touches no comment, doc, skill text or test header describing behaviour keeps the checks alone.
At the task tier, a fixture case the task's diff adds or changes (seed, subagent run, assert) is run end to end on the green tip, since the check command skips an unrun one, and its assert record is kept beside the check record; a new or changed case with no assert record is a blocking finding (dev-lf9v). A case whose printed brief needs agent levels below its runner is the exception: it is owed, not run (Owed run, below).
A red or a blocking verdict goes to a fresh implementer by pointer brief and the loop starts over
(at the epic tier, to `ready-for-agent` tasks under the story, The epic tier above);
three such fix-ups per unit (at the epic tier, three per story), and the fourth is `failed`,
one line whose reason names the last failure's cause, a red check or a blocking verdict (dev-aeo).
At the epic tier it is `failed: <story-id> checks red after three fix-ups` after a red check and `failed: <story-id> epic review not clean after three fix-ups` after a blocking verdict, and no other wording.
A fix-up that commits nothing (a flaky red it could not reproduce, say) leaves the tip and its tree
where they were, and the loop starts over from the checks all the same: after a red that tree's
record is red, and a red record skips nothing (Check scope), so the checks rerun on the unchanged tree
rather than one red record spending the whole budget, and a flaky red can go green there (dev-vnf).
After a blocking verdict the unchanged tree keeps its green record, so the pass makes no check run and
the review runs again; at the story tier a green on a tip the `review:` note still names exits.
A fix-up that commits nothing still spends the budget, so a red that stays red on an unchanged tree
still fails at the fourth.
A fresh orchestrator at any tier starts its unit's budget at three whatever notes earlier invocations left,
and an agent resumed with its context keeps its own count (Cut-off agents in `harness.md`).
The epic orchestrator's spent budget for a story is the number of its `epic fix-up` notes that follow its last `epic round start` note, whatever their tip (The epic tier, above).
An add-mode re-run of tasks already filed is a round of its own and spends the budget like any other, so it cannot repeat past the fourth round. Each round spends once: a round whose filing already wrote its `epic fix-up` note is not charged again by the add-mode pass that follows it.
The bound a person wants is per invocation (dev-l4j): a person who types
`/dev:implement-spec`, `/dev:implement-story`, `/dev:implement-task` or
`/dev:implement-backlog` again starts a new invocation,
and a replaced task orchestrator's budget starts afresh, from the integration branch tip at the claim entry or from the tip its brief hands it at the gate entry (`/dev:task-orchestrator`'s "Two entries"),
so neither the task tier nor the story tier records spent fix-ups for a later invocation to count from.
A minors fix-up and a conflict resolution move the tip, so the checks rerun, but no reviewer
runs again and no budget is spent: the gate exits on the moved tip once its checks are green.
A branch update's resolution is the exception: no later gate reads it, so a standards
reviewer does (`/dev:implement-task`'s "Branch update").
The story orchestrator records the reviewed tip in its notes, the reviewed-tip note on the story bead
(`review: <tip SHA>`), which names that moved tip, so a rerun knows the tip the review called
clean and reviews only a tip that has moved past it; the task tier writes no such note.
On delivery it records the delivered tip and its check record, `delivered: <tip SHA> <check record>`,
which the epic tier reads as the story's delivered tip.

**Owed run.** The task gate does not run a fixture case whose printed brief needs levels of
agents below the session that follows the brief, its **runner** (the run case of
`scripts/test-fixture-backlog.sh` needs three). The trigger is that need alone, wider than
"more levels than the gate has" on purpose: a task orchestrator cannot see its level from
its brief, and on Claude Code in this harness an agent at level 3 has no Agent tool (the
harness doc's Agent depth), so an agent it spawns may lack the levels. A case whose brief
spawns no agent passes with no Agent tool, needs no levels, and is run at the gate. The
case that needs them is **owed**: it is not run, spends no fix-up or retry, and is no case
with no assert record, so no blocking finding (dev-hscs).

- The task orchestrator reads the brief after `seed <case>`, notes `owed <script>:<case>:
  <levels> agent levels below its runner` on the task (`<script>` the test script's
  basename), and ends its report line with ` owed: <script>:<case>`, several joined by
  commas.
- An owed run is **unsettled** while its task has no later `assert <script>:<case>: pass`
  or `assert <script>:<case>: fail, final` note; the gate's own `assert <case>:` note names
  no script and settles none.
- Every tier that delivers reads the unsettled owed runs of its tasks from the beads, not
  only from the reports, after its delivery and also when it finds the unit already
  delivered, so a rerun, a branch update or a finished story lists one again until it is
  settled. It repeats each on an `owed:` line of its report block: `owed: <task-id>
  <script>:<case> <branch> <tip SHA> <state>`, `<branch>` the delivered branch, `<tip SHA>`
  the tip the run uses (below) and `<state>` `owed`, `pass` or `fail`.
- The top-level session carries out each one, after the delivery and before it reports the
  work done or picks its end state: a typed `/dev:implement-task` or `/dev:implement-story`,
  the `/dev:implement-spec` session and the `/dev:implement-backlog` session. A spawned run
  cannot, nor can a top-level session with no Agent tool: the state stays `owed`.
- The run is at the tip of the delivered branch as it stands when the run starts, so a fix
  pushed to the PR's branch is what runs. With an `origin`, `git -C <owner> ls-remote
  origin refs/heads/<branch>` (run as the push is) prints `<tip SHA>`, which `git -C
  <owner> fetch origin <branch>` brings in; it exits 0 with no output when the remote has no
  such branch, which reads as **gone**, and any other exit, a network error among them,
  leaves the state `owed` for the next run, as does a `git fetch` that then fails. With no
  `origin` the tip is the local `<branch>`, gone when that is missing. A gone branch runs
  at the last `delivered:` note's tip, never at a local or remote-tracking `<branch>` left
  stale by the merge. `<tree>` is that tip's tree.
- The run is always in a worktree detached at that tip, in every session and never in the
  owner checkout: `workflow-worktree add <owner> owed <task-id> <tip SHA>` makes
  `<owner>/.worktrees/owed-<task-id>` (the harness doc's Worktree command), which meets no
  branch another worktree holds, as a kept `backlog-<id>` does.
  One already there, a cut-off run's, is removed first; the task's owed cases share it, and
  it is removed after the last, each time with
  `workflow-worktree remove <owner> <owner>/.worktrees/owed-<task-id>`. An add that fails or
  is refused leaves the state `owed`. There the session runs
  the script's `seed <case>`, follows the printed brief itself and runs `assert <case>` in
  one foreground call with `timeout: 600000`. It keeps the output as
  `<owner>/.tmp/checks/<tree>/assert-<script>-<case>`, notes
  `assert <script>:<case>: <pass, fail or fail, final>` on the task and sets the line's
  state. That worktree, which holds no commit, the record and the note are the exception
  to the epic-level stages' beads-only rule (ADR 0010) and to the backlog session's
  no-bead-write rule (ADR 0019).
- A `fail` is also a `failed:` line, `failed: <task-id> owed <script>:<case>: assert
  failed`, and spends no fix-up: the task is closed, so the person fixes the case on the
  PR's branch while the PR is open (with no forge, while the branch exists). A `fail` is
  **final** otherwise, the Merge guard's forge query telling the PR state: a merged or
  closed PR takes no fix, so a new task fixes the case, and the note reads
  `assert <script>:<case>: fail, final`, which settles the run. The PR body's Owed runs
  line (Delivery, step 3) is written before the run and not edited after it: the note and
  the report carry the result.
- A standalone task's run left `owed` or `fail` is carried out by the typed
  `/dev:implement-task <task-id>`, whose finished-task path reads it with the PR open or
  merged and with no forge, and runs it at the branch's tip then, so a fix settles a
  `fail` with a later `pass` while the PR is open (with no forge, while the branch
  exists). A bare `/dev:implement-backlog` rerun does not: it skips a closed task, except
  one whose open PR conflicts, which it plans as a branch update.

**Review verdict.** Every reviewer, at every tier, tags every finding **blocking** or **minor** and ends its report on one verdict line. A
finding is blocking when an acceptance criterion is unmet, a behaviour is wrong, a test is
missing, or no test at a story seam exercises the criteria the unit names
(a standalone task whose body has no `## Test seams` names no seam, and the case does not apply to it);
the `low` task's standards reviewer (Tier gates) has narrower blocking cases: a touched sentence that misstates the
behaviour it describes or drops a condition it holds under, and none of the cases above;
it is minor when it changes no behaviour an acceptance criterion names (wording, naming, a nit). The last line is
`verdict: clean` when no finding is blocking, else `verdict: blocking (<n>)`, `<n>` the
count of blocking findings. A reviewer that fans its review out to sub-agents
waits, by ending its turn, until every one of them has reported, then sends one report
whose verdict covers the whole review; no orchestrator acts on a partial verdict
(dev-f7k8). A round with no blocking findings is **clean**, whatever its
minors: they go to one last fix-up, or to the inbox as a deferral when the
orchestrator judges them out of the unit's scope (the tracker doc's "capture a retro item";
Frontier, Deferrals, below), never to a bead of the story, and at the epic tier, which has
no last fix-up, always to the inbox (The epic tier, above); then the unit lands, and no
reviewer runs over that last fix-up. A blocking round's minors are sorted the same way:
those in the unit's scope go to its fix-up, pointed at the round's note, with its blockers,
and the rest to the inbox at once. Every fix-up's report names each minor it fixed and each
it left unfixed. No minor is dropped (dev-a9a):
every minor still unfixed when the unit lands or fails goes to the inbox as a deferral, the
tracker doc's "capture a retro item". When the unit lands, that is each minor a fix-up
reports it left unfixed, and a minor reported fixed
whose named file and line the fix-up's diff does not touch counts as unfixed (dev-ioa4).
A false fixed claim that names a file and line the diff does touch is outside this
check. When the unit ends `failed`, it is also every minor of its review notes that no
fix-up's report names as fixed (a false fixed claim names none), since a later clean
round need not report a minor again and its review note would be its only trace. At the
epic tier
every round's minors go to the inbox at once (The epic tier, above).
Every fix-up, red or blocking, spends the loop's budget (the Tier gates rule above); a
minors fix-up spends none, at any tier. A round that reports
every acceptance criterion met plus three wording nits is clean, and the task lands after
one fix-up. Before this rule a round was clean only with no finding of either kind
(INFRA-29's runs, 2026-10-22 to 2026-10-23): `chezmoi-9v4.1.5` failed twice on rounds that
reported every criterion met plus four, then one, wording findings, costing two restarts of
its orchestrator and a fourth run of the feature, and `chezmoi-9v4.1.1` took seven Fable
rounds.

## Delivery

The delivery procedure, parametrised by the unit it delivers: a **story** (`/dev:implement-story`, and `/dev:implement-spec`'s story orchestrators) or a **standalone task** (delivered by its own skill). `<unit-id>` is the unit's bead, `<branch>` the branch it delivers (the story's integration branch, or the standalone task's branch), `<tip SHA>` that branch's tip, `<tree>` the tip's tree (`git -C <owner> rev-parse <branch>^{tree}`), the one the check script keyed its record on, and `<check record>` the record of that tree, which the Check record script wrote, `<owner>/.tmp/checks/<tree>/record`. The typed command is the authority for the push and the PR (the Delivery authority paragraph above). What stays with each skill: opening the PR (a draft for a story, ready for a standalone task), the lines it appends to the PR body, the sibling refresh, and where a `failed:` line below goes in its report. A step below that ends the delivery on a `failed:` line writes no `delivered:` or `pr:` note and no `PR:` line.

1. **Stray-commit check**, before any push: run the **stray-commit script**, `<plugin root>/scripts/stray-commit.sh <owner> <default branch>..<branch>`, which reads every non-merge commit the push would carry against the repo's `user.email` and `Bead:` trailer (a merge commit is not read for either) and compares each two-parent merge with the merge of its parents (`git merge-tree`), and prints `stray commit <sha> <subject>` for the first non-merge commit with another author or no `Bead:` trailer, or `stray merge <sha> changes <path>` for the first merge that changes a path its parents' merge does not (for a merge made with git's default `ort` strategy and default options, a clean merge or a conflict resolution changes only the conflicted paths and, for a file/directory conflict's side path `<path>~<parent>` (`<parent>` being the parent's SHA as passed to `git merge-tree`), `<path>` itself and a path under `<path>/` that the merge removed, so it passes; a merge made otherwise, with `-X`, `-s recursive` or a different `merge.renames` or rename limit, can show its auto-merged paths as `stray merge`), exit 1, or nothing with exit 0; exit 2 is a one-line `refused: <reason>` (a wrong usage, a non-repo, no `user.email`, an unreadable range, no scratch directory to make, an octopus merge, which has more than two parents, a merge whose parents `git merge-tree` cannot merge, or a failed `git diff-tree`) that ends the delivery with nothing pushed and a `failed: <reason>` line. Such a commit came from outside the run (a test whose throwaway repo failed to init commits into the enclosing checkout), and a stray merge is content an agent inside the run added in a merge (merge c52b89e of INFRA-39's story). A standalone task's branch may hold default-branch commits that the local `<default branch>` lacks, merged in by a branch update, and the range above would show them as stray, so a test picks its range (dev-o703.1.4): `<base>` is what `git -C <owner> merge-base origin/<default branch> <branch>` prints, nothing when there is no `origin/<default branch>`. The range stays `<default branch>..<branch>` when `git -C <owner> merge-base --is-ancestor <base> <default branch>` exits 0 or there is no `<base>`. Otherwise the range is `origin/<default branch>..<branch>`. On either stray line push nothing and end the delivery with a `failed: stray commit <sha> <subject>` line (`failed: stray merge <sha> changes <path>` for a stray merge).
2. **Push.** With a forge: `git -C <owner> push -u origin <branch>`, so the PR carries every merge. The push runs as every forge command does (the Forge decision's plain-first rule); a plain error that is not a rerun case, or one that outlasts the rerun outside the sandbox, is a refused push, and a sandbox denial of the push (the cases the Forge decision names) reruns as that decision says, never read as a refused push, and only a refusal that outlasts the rerun is a refused push (dev-dbhs). A refused push ends the delivery with a `failed: push <command>: <error>` line. With no forge: push the branch when `<owner>` has an `origin` (the same command, the same `failed: push` line when refused); with no `origin` the branch stays local and the report names it.
3. **PR body.** With a forge, call the Skill tool with `mattpocock-skills:pr` to write the body, its Evidence the delivered tip's check record (`<check record>`: its command and exit, and `tail -n 20` of its log), an **Owed runs** line for each unsettled owed run of the delivered tasks (the case, its task and "owed: the top-level session runs it after this PR opens"; Owed run), then append the skill's own lines and write the body back on stdin (`gh pr edit <n> --repo <forge-slug> --body-file -`, or `tea pr edit <n> --repo <owner> --description-file -`).
4. **Forge gate**, before the delivery is recorded, so a unit is never finished on a PR its CI rejects. Read whether the PR can merge on every forge PR, ahead of the workflows read, skipped only with no forge, because GitHub fires no `pull_request` run for a conflicted PR and a repo's push trigger may be limited to the default branch, so such a tip has no run for the wait to catch and no workflows read would stop it. On `gh`: `gh pr view <n> --repo <forge-slug> --json mergeable,headRefOid -q '.mergeable + " " + .headRefOid'`, a `mergeable` of `CONFLICTING` a conflict, `MERGEABLE` clean, and a head other than `<tip SHA>` (the push not yet seen) read like `UNKNOWN`. The `gh` merge read and its `UNKNOWN` re-reads (below) are plain forge commands and run plain first, as the Forge decision says. On `tea`, git decides, since by Gitea's source tea's `mergeable` is also false for a WIP PR and while the forge is still checking (Forgejo and a live server unconfirmed), and a story PR is a WIP draft: `git -C <owner> fetch origin <default branch>` (run as the push is), then `git -C <owner> rev-parse --verify origin/<default branch>` and `git -C <owner> merge-tree --write-tree origin/<default branch> <branch>`, a ref that does not resolve a forge error as below, else exit 1 a conflict, exit 0 clean. A PR git cannot merge ends the delivery on `failed: merge conflict <PR URL>`, then `bd -C <owner> note <unit-id> "checks red: <tip SHA> merge conflict"`, so the unit is not finished even when an earlier delivery left a `pr:` note, with no `delivered:` or `pr:` note, so the unit stays open (a closed standalone task in a branch update stays closed); the wait is not entered and its `timeout` is not spent. A story's fix is the human's (or a task added in add mode): resolve the conflict on the branch, and a rerun pushes it again and reads the merge state again. A standalone task's fix is a branch update (`/dev:implement-task`'s "Branch update"), which the next `/dev:implement-task <task-id>` runs. Clean goes on. A `gh` merge state of `UNKNOWN` is not yet known: it is read again, never read as a conflict (a `sleep 10` call between reads, at most six reads, each a plain call); one still `UNKNOWN` after the sixth read goes on. A merge read that fails or returns no state is a forge error, never a skip: the delivery ends at it with `failed: forge check <command>: <error>`. Whether the forge has checks to wait for is then read from the pushed tip's tree: `git -C <owner> ls-tree -d --name-only <branch> .github/workflows` on `gh`, and the same for `.forgejo/workflows`, `.gitea/workflows` and `.github/workflows` on `tea`; no directory listed means no checks: skip the wait, with `checks: skipped: no workflows` in the report (a GitHub repo whose only checks come from an outside app is skipped too). With no forge there are no checks to wait for, and the report carries `checks: skipped: no forge`. A skip for no workflows or no forge has no wait for a conflict to appear in, so the read above stands. With a forge, workflows and a PR that can merge or whose state is still `UNKNOWN`, wait with the **forge-wait script**, `forge-wait <owner> <gh|tea> <forge-slug> <n> <tip SHA>`, by its bare name (when the bare name resolves is stated in `/dev:setup`; `tea` finds its repo from `<owner>` and reads the status by `<tip SHA>`, but the script checks `<forge-slug>`, `<n>` and `<tip SHA>` on `tea` too; `<tip SHA>` is the tip just pushed), as one plain command in one foreground Bash call with `timeout: 600000` (the Idle rule in `harness.md`; never a background call or a `Monitor`), run plain first as the Forge decision says. It waits until the PR's head is `<tip SHA>` and its checks have registered, so the last tip's finished checks never stand in for them, then until they have finished. It prints `checks finished` and exits 0 once no check is pending, a red check included (the read below decides); it prints `forge error: <text>` and exits 1 at once on the forge CLI's config error (defined in the Forge decision), or on a `gh` watch that failed with checks still pending or unreadable, never looping to its `timeout`; on `gh` it reads the head again after the watch (the checks are read by PR number) and prints `forge error: head moved: the PR head is <head>, not the verified tip <tip SHA>` and exits 1 when the head is no longer `<tip SHA>` (a push to the PR during the wait); a failed head read other than the config error is retried, as the loop reads are, so `checks finished` is for the tip's checks as of that read, and the read of the checks below is by PR number again. Plain first applies to it: a plain run's `forge error` that is the config error reruns the script once with the sandbox disabled, and only the rerun's `forge error` ends the delivery with `failed: forge check forge-wait: <text>` (a `forge error` that is not the config error ends it at the plain run). It prints `refused: <reason>` and exits 2 on a wrong usage, a forge other than `gh` or `tea`, a `<forge-slug>` not `owner/name`, an `<n>` not digits, a `<tip SHA>` not 7 to 64 hex digits, or `tea` without `jq` on `PATH`, which ends the delivery with `failed: forge check forge-wait: <reason>`, with no rerun. Workflows that never run on the PR (push-only triggers, path filters) leave it waiting until the `timeout` ends it, with no output; so does a loop read that keeps failing for another reason (a sandbox network denial), and the read of the checks that follows then shows it. Whether the call returns or its `timeout` ends it, then read the checks: on `gh`, one plain forge command, `gh pr checks <n> --repo <forge-slug> --json name,bucket,link`, each check its `name`, `bucket` and `link`; on `tea`, one plain forge command, `tea api --repo <owner> repos/{owner}/{repo}/commits/<tip SHA>/status`, each of its `statuses` a check with its `context`, `status` and `target_url`, a failed `tea` call a forge error (its config error reruns that one call once with the sandbox disabled, as the Forge decision says, and only the rerun's failure is the forge error), so empty output is never read as no status line. A read that fails with anything but gh's `no checks reported` is a forge error, never a skip: the delivery ends at it as at a red check, with `failed: forge check <command>: <error>`. No check at all (gh's `no checks reported`, or no status line) is a forge with no checks, for a repo whose workflows never run on PRs, but a state that was still `UNKNOWN`, or a conflict that appeared during the wait, would reach it too, so read the merge state once more first, one read with the same command (on `gh`; on `tea` the same `merge-tree`): a conflict ends as above, anything else (a state still `UNKNOWN`, a head other than `<tip SHA>`) goes on to `checks: skipped: none reported` in the report, and delivery goes on. A red check (`bucket` `fail` or `cancel`, status `failure` or `error`) wins over any check still pending. With none red, a check still pending (`bucket` `pending`, status `pending`) runs the wait call again, at most six calls in all; one pending after the sixth counts as red. A red check ends the delivery: `bd -C <owner> note <unit-id> "checks red: <tip SHA>"`, so the unit is not finished even when an earlier delivery left a `pr:` note, and no `delivered:` or `pr:` note is written; one `failed: forge check <name> <run URL>` line per red check. The fix is the human's (or a task added in add mode): a rerun on the same tip pushes it again and waits on the same checks, or, for a standalone task whose PR has since conflicted, runs the branch update. Every check green (`pass` or `skipping`, status `success` or `warning`): delivery goes on.
5. **Record the delivery**, in this order. `bd -C <owner> note <unit-id> "delivered: <tip SHA> <check record>"` first, `<tip SHA>` the tip just delivered (`git -C <owner> rev-parse <branch>`) and `<check record>` its record's path. Only a delivery writes it, so a run that fails anywhere before it leaves the last `delivered:` line naming an earlier tip, and the epic tier reviews a story only on the tip that line names. Then `bd -C <owner> note <unit-id> "pr: <url>"`, or `pr: <branch> <tip SHA>` when there is no forge. The `delivered:` note goes ahead of the `pr:` note, since a `pr:` note makes a closed task finished (the delivery closes the task after both notes) and a story finished once its last `delivered:` note names the branch's current tip: a run cut off between the two leaves no `pr:` note, and the next run delivers again.

## Repo plumbing and Cut-off probe

The repo plumbing a story orchestrator runs once, before its first task orchestrator (Check target to Merge guard), and the Cut-off probe it runs once per cut-off or failed task in the frontier loop (where `<task-id>` is the task probed), stated once for a **story** (`/dev:implement-story`) and a **standalone task** (`/dev:implement-task`), which cite it as they cite the Delivery section. `<unit-id>` is the unit's bead, `<branch>` the branch it works on (the story's integration branch, or the standalone task's `feat/<task-id>`), `<owner>` its repo and `<KEY>-<n>` its `external_ref`. What stays with each skill: finding the default branch and making the branch, when its merge guard fires, the guard's refusal lines and what it does when the merge state is unknown, and the other lines of its own steps.

1. **Check target.** Resolve the check command once per run, with the owner checkout on `<branch>`: `make check`, since every owner repo has a `check` target (Check command, above); with none, end the run now with `failed: no check target in <owner>; run /dev:setup-repo there, then re-run`, before any task orchestrator starts. Ask make whether it has one, never grep a Makefile: `make -C <owner> -pRrq : 2>/dev/null | awk '/^# Not a target:/{n=1;next} /^check::?([^=:]|$)/&&!n{c=1; if (/^check::? *[^ :]/) f=1} c&&/^#  (commands|recipe) to execute/{f=1} /^$/{c=0} {n=0} END{exit !f}'` prints GNU make's database without running the `check` recipe (parsing still expands `$(shell ...)`, and a makefile with a rule to remake it is remade, as on any make call), so it finds a `check` target in `GNUmakefile`, `makefile` or `Makefile`, in an included file, or as one of several targets in a rule, and exits 0 when there is one with prerequisites or a recipe; a `check:=` variable is listed as `check := ...`, never as a target, a `check` named only in `.PHONY` is listed with neither prerequisites nor a recipe, and a missing Makefile prints no database and exits 1, so all three read as no check target. The result, `<check command>`, is `make check`: every task orchestrator brief carries it, so every task of the run, parallel siblings included, is gated by the same command even when one of them adds or drops a `check` target mid-run. Each invocation resolves it again, a re-typed one included; only a skill's resumed run (a `resume:` line) keeps the result, as its own step says.
2. **Forge decision.** Decide **once** which forge fronts the repo (a merge guard that runs first decides it first). Pre-check `git -C <owner> remote get-url origin`: `github.com` → `gh`; a Forgejo/Gitea host → `tea`; a plain `ssh://host/path.git`, a bare path, or no remote → none. Both CLIs otherwise act on the working directory's repo, so every forge command names its repo: `gh … --repo <forge-slug>`, with `<forge-slug>` the `owner/name` part of the `origin` URL, or `tea … --repo <owner>`, which takes the repo's absolute path (a sibling's: `<workspace>/<repo>`) and finds the remote and login from it. Prove the forge with `gh repo view <forge-slug>` or `tea pr list --repo <owner> --limit 1`. **Plain first:** run each forge command (`gh`, `tea`, and `git push` or `git fetch` to a forge) plainly, with the sandbox on. Forge CLIs keep their tokens outside the sandbox, so on a machine whose settings list them in `sandbox.excludedCommands` the plain call just works and raises no permission prompt (`git push` and `git fetch` are reached when a pattern matching them (the baseline's `git push*`, `git fetch*`) is listed there, else their ssh `Permission denied (publickey)` is a sandbox denial and reruns), and on any other it fails inside the sandbox. Each runs as its own plain command: a sandbox exemption matches a plain forge command but not one inside a compound call (a pipe counts as compound), so a forge call the plugin repeats lives in a script, as Delivery step 4's forge-wait script does, and the setup baseline exempts that script from the sandbox and allows it, so on a machine that has pasted the pair (the bare command `forge-wait`, valid across plugin updates), its plain run should need no rerun (seen on Claude Code 2.1.308 with the exact-path form of the pair, the bare-name form unprobed, and unverified on other versions, as `/dev:setup` says; `/dev:setup` also states when the bare name resolves; the rerun below stays the fallback otherwise). A push refused inside the sandbox with `Permission to <repo> denied to <account>` (GitHub saw another identity) is a sandbox denial like the publickey one, so that one push reruns outside the sandbox (dev-dbhs). Only a plain call that fails with the forge CLI's config error (`unable to get or create config file` or `failed to read configuration`; not a missing login) or with a sandbox denial is rerun, that one command, with the sandbox disabled; any other failure is not a reason to rerun. A failure outside the sandbox is real (`no available login` → the user runs `gh auth login` or `tea login add`): stop and report it.
3. **Gitignore commit.** Apply the Gitignore rule on `<branch>`: append each missing entry with one shell command (`printf '%s\n' /.claude/worktrees/ >> <owner>/.gitignore`, and so on). Then, when `git -C <owner> status --porcelain -- .gitignore` prints anything, the file is dirty: with an entry appended here, or with one an earlier run appended and was cut off before committing. When every added line in `git -C <owner> diff -- .gitignore` (every line of the file, when it is untracked) is one of the rule's four entries and no line is removed, commit it as the harness doc's Commits rule says, with the owner checkout in the worktree's place: `git -C <owner> add <owner>/.gitignore`, then write `chore: ignore agent scratch space`, a blank line, `Bead: <unit-id>` and `Refs: <KEY>-<n>` (no `Refs:` with no key) to `<owner>/.tmp/commit-msg` with the Write tool (scratch space no task could own; the `/.tmp/` entry appended above keeps it untracked) and run `git -C <owner> commit -F <owner>/.tmp/commit-msg`. Any other line is an edit of the user's, which the Commits rule would stop at the first merge: end the run now with `failed: <owner>/.gitignore has uncommitted edits; commit or stash them and re-run`, and a switch git refused over that file ends the run the same way. This is the repo plumbing the Orchestrator role allows; `.gitignore` is never touched with `Edit` or `Write`.
4. **Merge guard.** A unit the skill names, one whose notes carry a `pr:` line, passes the guard before anything else. A URL goes to one forge query, the forge decided and run as the Forge decision says (plain first), as `/dev:close-story`'s "The forge shows MERGED" section does: `gh pr view <url> --json state`, or `tea api --repo <owner> repos/{owner}/{repo}/pulls/<n>` and its `"merged"` and `state` fields (a Forgejo `state` reads `closed` for merged and unmerged alike). MERGED: refuse with the skill's merged line and create nothing. CLOSED unmerged: refuse with its closed-unmerged line and create nothing. OPEN: continue on the `branch:` note's branch and deliver again. The branch form of the `pr:` note (`pr: <branch> <tip SHA>`) or no forge is decided locally first, then asked: `git -C <owner> fetch origin` (run as the Forge decision says, skipped with no `origin`), then `git -C <owner> merge-base --is-ancestor <tip SHA> origin/<default branch>` (exit 0: as MERGED; exit 1: as OPEN; a failed fetch of an existing origin or any other exit: it cannot decide (ask)), with the local `<default branch>` in place of `origin/<default branch>` when there is no `origin`; the skill says what asking is. A failing forge command is an error, reported as `<unit-id> refused: forge check failed: <error>`, never as "no forge".
5. **Cut-off probe.** A task left `in_progress` by a cut-off or failed run, once unclaimed, is probed for the commits that run left, to choose its next task orchestrator's entry (`/dev:task-orchestrator`'s "Two entries"). In `git -C <owner> worktree list --porcelain`, an entry inside `<owner>` (its `worktree` path starts with `<top>/`, `<top>` being what `git -C <owner> rev-parse --show-toplevel` prints, both resolved; detached entries are skipped, having no branch; a hand-rolled `<owner>/.worktrees/<slug>` or a harness `isolation` worktree alike) whose branch is not `<branch>` and whose `git -C <owner> log --format='%(trailers:key=Bead,valueonly)' <branch>..<its branch>` lists `<task-id>` (an exact line match: `dev-b8d.1` does not match `dev-b8d.1.4`) carries a failed or cut-off attempt's work, so the next spawn is a gate entry on that branch, that worktree path and its tip (`git -C <worktree path> rev-parse HEAD`), the newest by `git -C <owner> log -1 --format=%ct <its branch>` when there are several. A worktree pruned or removed leaves its branch behind, so the probe also runs the same trailer query on each local branch with no registered worktree (`git -C <owner> for-each-ref --format='%(refname:short)' refs/heads/`, less `<branch>` and the branches the worktree list names; a listed entry marked `prunable`, its directory gone but not yet pruned, counts as unregistered, not as a worktree): a local branch with no registered worktree that lists `<task-id>` is a gate entry too. The newest hit across both kinds wins, and only the winner's worktree is restored; with none, a claim entry. Find the work by its `Bead:` trailer, never by branch name: a harness worktree's branch is not `task/<slug>`.

   **Restoring the winner's worktree** (only a winner with no registered worktree), as the Worktrees rule in `harness.md` re-adds one on a surviving branch, in a shape the **Clean up** sweep of `/dev:implement-story` removes. First `workflow-worktree prune <owner>` (the harness doc's Worktree command). Then a `worktree-agent-<id>` branch goes back to its harness path, `<owner>/.claude/worktrees/agent-<id>`, with `workflow-worktree add <owner> agent <id> -`, and a `task/<slug>` branch to `<owner>/.worktrees/<slug>` with `workflow-worktree add <owner> task <slug> -`, `<slug>` the part of the branch name after `task/`. When that directory still exists after the prune, the add fails or is refused, or the branch has neither name, stop and report it rather than choose another path. The gate entry carries the restored path and the branch's tip.

## Frontier

The **frontier** is the set of tasks an orchestrator may start now. Work only the frontier.
A task is on it when all of these hold:

- it is open and unclaimed, and `bd ready` lists it in its owner repo (`bd -C <owner> ready
  -n 0 --json`, since the default limit is 100). Native edges stay inside one database, so
  `bd ready` honours them;
- it is labelled `ready-for-agent`. `bd ready` does not treat labels specially, so the
  orchestrator does: a task without that label (`ready-for-human`, `needs-triage`,
  `needs-info`, `wontfix`, or no triage label at all) is never claimed and never gets a
  task orchestrator, implementer or reviewer. Lacking `ready-for-human` is not enough: a review
  deferral filed as a `needs-triage` child of the story is listed by `bd ready` and has
  nothing to implement (INFRA-27's resumed run, 2026-10-20: four such children of
  `chezmoi-a0q.1` sat in `bd ready`, one of them a list of seven deferrals, and the run
  stopped to ask for a triage);
- it has not failed twice in this run (`/dev:implement-story`'s **Act on every report of the batch**). Unclaimed, it is back in
  `bd ready`, so only the run's own count keeps it off;
- no **text blocker** of the task's story is open.

A text blocker is a line `<repo> <bead-id>` under the `## Blocked by` section of the
task's story, one edge of the feature's **story DAG** (`issue-tracker.md`'s "Before the
story quiz"); a task has none of its own, and a story may carry several. Each line names
either a **human gate task**, a `ready-for-human` task that clears when a person closes
it (a publish task, closed with the published version), or a story, which clears when
`/dev:close-story` closes it after its PR merges, so once that story is finished its line
waits on a merge and a `/dev:close-story` run, never on any agent. `bd ready` knows nothing of
text blockers and lists a task whose story's blocker is still open, so the orchestrator
reads each line and checks that bead in its own database: `bd -C <owner> show <bead-id>
--json`, status `closed`, where `<owner>` is `<repo>`'s path by the one test in
`issue-tracker.md`'s opening. An open text blocker holds back every task of the story,
until every line's bead is `closed`. A line that names no id (`(not created: no beads
database)`) and a blocker that cannot be read both count as open. In a repo session
`<home>` is the only owner, so a text blocker in another repo is unreadable and counts as
open: such a story is run from the workspace session that cut it. A story with no text
blocker holds back nothing beyond `bd ready`.

A publish task, like every human gate task, is `ready-for-human`, so it is off the frontier, yet it appears in `bd ready`
(and under `--parent <story-id>`) as soon as its story's implementation tasks close.

**Unclaim.** A claim outlives its task orchestrator and hides the task from `bd ready`
(Cut-off agents in `harness.md`), so a task left claimed is off every later run's frontier
until someone unclaims it (INFRA-27's run 1, 2026-10-20: `chezmoi-a0q.1.5` stayed
`in_progress` and assigned after two failed runs of its orchestrator, and the user ran
`bd unclaim` by hand twice). So the story orchestrator `bd -C <owner> unclaim <id>`s every
task that ended unlanded, a `failed` report (its task orchestrator's or its landing's) or a
cut-off, before its next frontier read, and when a task leaves the frontier after its
second failure it also notes the resume pointer on the task: open, unassigned, listed by
`bd ready`, the note saying what to type. A person runs `bd unclaim` by hand only when the
orchestrator could not. A run that ended in an error instead of a report leaves its tasks
claimed, and the re-run's own unclaim covers them, so the hand run only saves waiting for
it. A claim bd refuses to release because another actor holds it needs `--force`, which the
orchestrator never adds: it reports the holder on a `failed:` line and leaves the call to a
person. `/dev:implement-story`'s **Clean up** names both beside its `resume:` line.

**Deferrals.** A finding the story review puts off (out of the story's scope, a follow-up,
a note with nothing to implement) is a retro item: the story orchestrator captures it in
the inbox as the tracker doc's "capture a retro item" says, with plain `bd` in `<home>`,
that section's labels and the finding as the body's Moment, and never creates a child of
the story for it; the reviewer reports findings and creates no bead either. A child is a task, and one carrying `needs-triage`
stays open until `/dev:triage` decides it, which no run of the orchestrator can do. So a story
is **finished** (`GLOSSARY.md`) when every child is `closed` or carries `ready-for-human`,
`needs-triage` or `wontfix` and its `pr:` note exists (no `checks red:` line after it), with its
last `delivered:` note naming the branch's current tip (a story with no `delivered:` note counts;
a `delivered:` line with no `branch:` note, or one whose branch does not resolve locally, names no current tip, so the story is not finished): an untriaged child an earlier run
left under a story holds back neither its review nor its PR, and `/dev:implement-story`'s
**Re-evaluate the frontier** counts the same way before its review.

A `closed` task is never on the frontier, so a resumed run skips everything earlier runs
closed. Re-evaluate the frontier after every close: a closed task may release native and
text blockers, and each newly released task goes to a task orchestrator at once.

When nothing is in flight (task orchestrator, implementer, reviewer) and the frontier is
empty, the invocation ends. It is a **human stop** if a `ready-for-human` task is open, or if a story
is held only by text blockers naming finished stories (each with its `pr:` note, waiting on
a merge and a `/dev:close-story`; `GLOSSARY.md`'s Human stop), and a **stall** otherwise. A
human stop's report names the open task, and for each such blocker the blocking story,
its PR and the action: merge its PR, then run `/dev:close-story <story-id>` in its repo. A
stall's report names each stuck task with its open blocker. A run
whose tasks are all closed ends the same way when the checks stay red or the push is
refused (the Delivery section), with the check command or the push and its command on a `failed:` line.

## Working-directory preflight

Run by `/dev:spec-to-stories`, `/dev:spec-to-tasks` and `/dev:implement-spec`, each at the step that
names it, before any non-home repo is read and before any subagent is spawned. The skill
names the directories to check. Each must be a working directory of the session: the
"Primary working directory" or one of the "Additional working directories" in the
environment block (a directory inside one counts). Compare absolute paths against that
listing; `Read` and `ls` are permitted only on a working directory, so they cannot tell you
a directory is missing. `<home>` (the one test in `issue-tracker.md`'s opening) never
counts as missing. In a repo session the only owner is `<home>`, so in practice nothing
is missing. In a workspace session `<home>` is the workspace, and every
`<workspace>/<owner repo>` is normally inside the primary working directory, so in
practice only a manifest `path` that leaves the workspace is missing; the comparison
above still decides. `/dev:implement-spec` checks only the owner repos it starts.

Any missing → refuse, with no override: print one line per missing directory, its
absolute path in place of `<dir>`, then stop. Create nothing, spawn nothing and write
nothing.

```
/add-dir <dir>
```

The remedy is the user's visible action; rerunning the command once they have run it
should pass. If the refusal repeats after `/add-dir`, the environment block did not
refresh mid-session: restart the session with the directory added (`claude --add-dir
<dir>`, or `/add-dir` before invoking the skill). A `/add-dir` typed at the story cut
carries the task cut and `/dev:implement-spec` in the same session.
