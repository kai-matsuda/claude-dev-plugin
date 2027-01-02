#!/usr/bin/env bash
# Reference lint for skill-facing docs (INFRA-26): named commands exist, stale phrases are absent.
# Not the test seam for any skill; that is a subagent following the skill against the fixture.
# One section per doc (INFRA-27 added 3-6):
#   1. the /implement-spec epic orchestrator text (chezmoi-0jp.24): no task-level procedure, names the
#      refusals, the spawn with its pointer at the waiting rule (chezmoi-p4q) and the end states,
#      the story-closure human stop and the add-mode stall hint pinned (chezmoi-9v4.1.6); the
#      epic tier (dev-9k5.1.8): the role named, the harness doc cited, the epic review (one PR at
#      a time, the default-branch diff, the Jira Epic's spec, no standards axis, the epic's max
#      complexity), draft until clean with the mark-ready commands, the add-mode fix-up (one task per
#      blocking finding, three per story, the fourth failed in one of the Tier gates' two lines
#      and no other, dev-aeo) and the review: end-state line, with
#      no epic-tier role and no PR opened here; its home database gate cites the tracker doc's
#      "Has a database" rule (dev-e87);
#   2. the human runbook docs/WORKFLOW.md (chezmoi-0jp.25) and the /workflow skill:
#      names only commands that exist, no stale cross-repo wording, the cut skills' argument
#      written in the runbook and filled in on /workflow's next lines (chezmoi-nz0);
#      the /close-epic doc block (dev-9k5.1.10);
#   3. /spec-to-stories: user-typed, the required argument with its usage line and no
#      no-argument epic recovery (chezmoi-nz0), the refusals, preflight, the orientation written
#      to the story bead's design field behind its header line, no file and no git write in any
#      owner repo (chezmoi-cdf, ADR 0010), no Jira comment; the story DAG detected per edge,
#      a split proposed only for a deprecate-then-remove and the user's split for any reason,
#      the cycle refusal before any bead exists, the topological order with one Blocked by
#      line per edge in both forms, and every edge and publish in the orientation and the end
#      report (ADR 0011); the frontmatter's one story per PR, the deprecate-then-remove
#      split's full shape, a story with an edge on a skipped story skipped too and reported
#      only (the epic bead note is for a no-database skip), the cycle refusal ahead of step
#      7's epic bead, the deploy as the
#      earlier story's last step, a quiz cycle rejected without ending the skill, and the
#      tracker doc's out-of-scope cases (git tag or ssh URL, several crates in one story);
#      add mode on a feature whose stories exist (the refusal only when every story is
#      closed, never the unconditional "stories exist"), its story states, its additions
#      answering failed twice: notes, one forge query per finished story it
#      touches with the MERGED, OPEN and no-forge paths, and its additions-only publish
#      with the dependent's body rewritten and Jira untouched (chezmoi-9v4.1.7), and its home
#      database checked with bd where after the user's bd init, refused when none was made
#      (dev-zyx);
#   4. /spec-to-tasks: user-typed, the same argument rule as 3, the refusals,
#      cutters pointed at the waiting rule and without a model override, explicit dependent
#      lines, the closed and publish-failed lines, a Jira comment over every story, no
#      story-cut procedure; the cycle refusal, topological waves with every upstream
#      breakdown in a dependent's brief, the inline re-cut of an already cut dependent keyed on
#      its missing bump, a dependent with a PR excluded at step 1, a skipped repo's publish line
#      as an edge with no dependency, the held-back cascade narrowed to a dependency without
#      its publish task, and no two-wave cap (ADR 0011);
#   (3, 4 and 1 point at the shared preflight and epic gather that section 6 checks; 3, 4 and 7
#   cite the "epic bead writes" convention that section 6 checks)
#   5. one sweep over one file list: every file under references/, docs/agents and the skills
#      dir, the project CLAUDE.md, the runbook, docs/SEQUENCES.md and the implement-spec skill
#      passed as $1, each read as one line so a phrase wrapped across a line break is caught (dev-86j):
#      no retired "cut one", "cut two" or <spec-slug>, as whole words, and no story-cut.md (the
#      notes moved to the story bead's design field, chezmoi-cdf); none of the retired walk-up
#      phrases ("nearest ancestor", "walking up", "walk up", "one level up", "the home repo
#      included", "the workspace root included", "no repos.yaml above", "workspace inbox",
#      "workspace's inbox", the "home repo <home repo>" Parent form); no "run_in_background:
#      false", since no foreground spawn exists (chezmoi-p4q); none of the retired story-DAG
#      wording ("one story per repo", feat/<key>-<n>, "chains are out of scope", "only text
#      blocker", "two waves suffice"; ADR 0011); none of the Tier gates' retired
#      two-gate wording ("Evidence run", "a later run reviews the fix", "a third round of
#      either kind", "a second red", dev-1xf.1.4), which the root GLOSSARY.md lacks too; and
#      none of the retired vocabulary (dev-9k5.1.11): the epic, task and landing roles, the
#      built-in review by name, the two-review-tools paragraph, the review marker, the lint
#      command and the test seams as checks (the glossary lists them under _Avoid_, docs/adr/
#      keeps them as a frozen record); and no rule that moved to harness.md cited at the
#      orchestration doc (dev-zra), nor a beads database gate on the .beads/ directory alone
#      (dev-e87). docs/specs keeps every list. No other section repeats a phrase this
#      sweep covers, so a seeded one fails here alone;
#   6. the shared rules: orchestration.md's working-directory preflight, and harness.md's
#      waiting rule (an Agent call returns at once, the orchestrator ends its turn and the
#      completion notification resumes it, never a Bash poll loop; pgrep is dead in the
#      sandbox) with its idle rule (Bash in the foreground only below the top-level orchestrator,
#      chezmoi-p4q), the
#      model (dev-9k5.1.3): the loop sentence, the table's header and each of its three rows, the
#      two scoping rules (only a green check record skips a run, dev-6qi), the six trust rules as a
#      closed list, the check command, the check record, the one gate exit, the epic tier's two
#      fourth-failure lines and no third (dev-aeo), a fix-up that commits
#      nothing rerunning the checks and spending budget (dev-vnf), a landing's cap of three
#      conflict resolutions, the seam-test blocking case and the one review tool, with the two-level
#      loop's lint-first order retired (section 5 sweeps the review marker and the built-in
#      code-review); ADR 0014 (its
#      frontmatter status line accepted, Supersedes ADR 0001, its considered options and
#      decisions) and ADR 0001 (its status superseded by ADR 0014, its pointer at 0014), and
#      the Review scope's pointer to ADR 0014; the
#      Orchestrator role's beads-only principle for the epic-level stages (ADR 0010), the
#      Frontier's unclaim rule (chezmoi-jvc) and its ready-for-agent-only admission with the
#      finished story that tolerates an untriaged child (chezmoi-wgi), the Review verdict rule
#      with its verdict lines, its blocking-or-minor tags and its blocking-rounds-only count
#      (chezmoi-49k), issue-tracker.md's
#      one test of the session mode in its opening (ADR 0008), its epic bead gather with its
#      refusals, its spec fetch with the Spec: fallback, its "epic bead writes" convention,
#      and its close rule counting a story's children as the finished story does (chezmoi-afn),
#      and its "First time in a repo" running bd init from the repo's top level alone, never
#      reinitialising on an abort, checked with bd where whose failure names the init commit,
#      which /setup-repo cites without restating and the story publish follows, a failed
#      init there a no (dev-zyx), and its "Has a database" rule (.beads/ exists and bd where
#      names it), which every other gating skill cites (dev-e87); harness.md's Worktree command
#      forms and how it is called, and /setup's warning on where its rule pairs are not merged
#      (dev-god2);
#   7. /story-to-tasks: the spec fetch pointer, the story cutter and publish triggers, the
#      design field read, the one test and "home <home name>" in the template's Parent line,
#      the pair read per edge (one bump per publish blocker, Dependency:/Dependent: lines),
#      the two refusals (two publish tasks; a finished story pointing at add mode) and the
#      re-cut's added bump, re-edge and citation of the per-edge rules (ADR 0011);
#   8. /implement-story: the deliver step pushes and opens the PR on the typed command's
#      authority (orchestration.md's delivery rule, checked in 6; ADR 0009), a refused push
#      is a failed: line, so no step waits on the user, the Gitignore step commits a dirty
#      .gitignore made of the rule's entries alone while an edit of the user's in it is a
#      failed: line (chezmoi-hkn), its exploration subagent reads the story's design field
#      and owns .spec-notes/<epic-id>/ (chezmoi-cdf), and a task whose task orchestrator failed is
#      unclaimed before the next frontier read, with the resume pointer noted on a second
#      failure and step 9's resume: line naming when a human runs the unclaim (chezmoi-jvc),
#      the Frontier's unclaim rule being checked in 6, its frontier read keeps ready-for-agent
#      tasks only, its review step captures deferred findings in the inbox through the
#      retro capture, its finished story tolerates an untriaged child (chezmoi-wgi), and its
#      frontier spawn ends the turn after spawning and carries the idle rule (chezmoi-p4q), and
#      it lands each reviewed task branch itself, serially with no lock, the stray-commit check
#      then the merge, a conflict to an implementer in the task's worktree, the resolved tree
#      checked, then a fast-forward, three resolutions per landing, a red on a resolved tree
#      a failed landing whose retry enters at the gate, a landing closing the task, and sends
#      the short brief to /dev:task-orchestrator at opus (dev-b8d.1.4), and its integration branch is
#      feat/<story-id> keyed or not, a delivered story with an open agent task passes one
#      merge guard (MERGED, CLOSED unmerged, OPEN, ask), a story-closure wait says to merge
#      and run /close-story, and the sibling line is <repo> <story-id> <url> (chezmoi-9v4.1.5,
#      ADR 0011), and its clean-up step prunes and removes worktrees with the Worktree command
#      (dev-god2), sweeps every worktree-agent-* and .worktrees/ worktree whose branch is merged into the
#      integration branch, earlier runs' included, and reports a locked or unmerged one in the
#      report's worktrees: line instead of forcing it (chezmoi-73d), only inside the owner
#      checkout's resolved top level and not inside a linked worktree nested there (dev-114,
#      dev-f61), nor that nested checkout itself while it holds a listed worktree (dev-wcv),
#      nor any .worktrees/ entry but a hand-rolled task worktree (dev-dzu),
#      then names every untracked, non-ignored file on the report's stray: line
#      without deleting it (dev-9ft), its deliver
#      step waits for the PR's forge checks and makes a red one a failed: line, a missing forge
#      or check a checks: skipped line (dev-xc2), and its story fix-up and conflict-resolution
#      briefs start with the TMPDIR line, whose rule section 6 checks in orchestration.md
#      (chezmoi-3eg), and its story review step 7 points at the orchestration doc's Review verdict,
#      whose rule section 6 checks (chezmoi-49k), and its step 3 applies the orchestration doc's
#      Repo plumbing and Cut-off probe (check target resolved once, forge decision, Gitignore commit and merge
#      guard, which section 6 pins, dev-yykg), a red record checked again and a
#      fix-up that commits nothing checked again at step 7, the story gate exiting on a
#      reviewed tip (dev-vnf), with the lint-command resolution retired (dev-9k5.1.7),
#      and its story gate (step 7) is the orchestration doc's Tier gates loop at the story tier: it exits
#      when the checks are green on the tip the review called clean, reads the checks from the
#      check records, keeps the reviewed tip in the story's review: note, reviews the story's body
#      (spec) and what entered since the task reviews (standards), sends a red or a blocking
#      verdict to a fresh fix-up, three per story, the fourth failed, and spends nothing on the
#      minors fix-up; its deliver step (8) leaves the PR a draft, its Evidence the delivered tip's
#      check record, and step 9 leaves the records in place; "Running the checks" and "the command and
#      its output" are gone (section 5's sweep covers the review marker, the merger, the keyed
#      branch, the Evidence run and the second-red stall) (dev-cq0.1.5, dev-1xf.1.3, dev-9k5.1.9); section 6 checks the
#      orchestration doc's Tier gates;
#   9. /close-story: its Forgejo/Gitea query carries --repo <path> as the intro and
#      /implement-story's merge guard do (dev-hac); its task check skips a child carrying
#      needs-triage or wontfix, as the finished story does, and its refusal names each open
#      child's status and label (chezmoi-afn);
#  10. the tracker and orchestration docs: both name the story DAG and the human gate task,
#      and neither puts chains out of scope in any wording (section 5 sweeps "only text
#      blocker" and "chains are out of scope"); the orchestration
#      doc ends a story-closure wait as a human stop and readies a publish task on its
#      story's tasks; the tracker doc's story body shows no unfillable gate task line
#      and orders a middle story of a chain in one topological pass, creates every
#      repo-session story under the epic bead, and makes a deploy split wait on the
#      earlier story's closure (ADR 0011).
#  11. the namespace rule: in every .md file under the skills dir, references/, docs/ (docs/agents,
#      ADRs, specs), the runbook, the project CLAUDE.md, the root GLOSSARY.md and the
#      implement-spec skill passed as $1, a /<command> is dev:<skill> or mattpocock-skills:<skill> naming a skill that exists, or a
#      built-in or a path; a bare /<skill> or another namespace fails. The /command extraction
#      (cmd_tokens) and the existence check (cmds) moved here from section 2, which no longer
#      calls them. A bare name in the root docs passed before they joined the scan (dev-9np).
#  12. /retro: step 2 names the transcript shape (one JSON object per line with its own type
#      and timestamp, tool_use and tool_result objects in message.content) and two recipes, a
#      jq per-agent call timeline and a grep tally across agents, each run with
#      `timeout: 600000` on a directory-wide scan; the bare "grep the whole slug directory" is
#      gone (dev-qfz, INFRA-30).
#  13. the brief rule: in every .md file under the skills dir, a brief block (a markdown quote,
#      from a line starting with `>`, indented or not, to the next blank line: the blocks the
#      orchestration skills send to task orchestrators, cutters, implementers and reviewers) never
#      names the plugin-root variable CLAUDE_PLUGIN_ROOT, which Bash never has and the harness
#      fills in only in the skill text it loads (the orchestration doc's Plugin root rule); the skill's
#      path and the line are named. Outside a brief, where the skill itself resolves the
#      variable, it passes (dev-rc9, INFRA-30);
#  15. the mermaid rule: no ";" on a line of a ```mermaid block in any doc the sweeps read, since
#      mermaid ends the statement there and the diagram fails to render (dev-1xf.1.4).
#  16. /task-orchestrator (dev-b8d.1.4): typed bare it refuses in one line naming the two skills
#      that spawn it; its brief carries only what the story run knows; two entries (claim, gate)
#      selected by the brief; one report line (reviewed: <task branch> <worktree path> <tip SHA>,
#      needs split:, failed:); no write to the owner checkout and no close; and the pins that
#      moved with the old task orchestrator brief: the task tier's parameters, the run's check
#      command from the brief, the harness doc in one line, the turn ended after a spawn, the
#      TMPDIR and plain-command lines, a check record per tree SHA, the two-axis review with its
#      verdict line, the fix-up budget and the minors rule. Section 5 sweeps the lock wait.
#  17. /implement-task (dev-b8d.1.6): the non-task, story-task and not-ready refusals, the story
#      tier's plumbing (the make probe and its refusal, the forge decided once, the gitignore rule,
#      task/<id> with a branch: note), one task orchestrator with the short brief, the landing by
#      the Land script with --ff-only, the orchestration doc's Delivery with the PR opened ready and never a draft,
#      delivered: before pr: and the close at delivery, no forge's pushed branch and skipped-checks
#      line, the merge guard and the gate entry on a rerun, the branch update's entry, steps and
#      their order (dev-o703.1.4), and the report minus the story lines
#      ending on resume:. Section 6 pins the orchestration doc's one paragraph on it (the table keeps three
#      rows) and the no-seam-test case skipping a standalone task without ## Test seams.
#  18. the cross-skill cite rule (dev-q47w): the cross-skill cite rule file states it, and
#      no other reference doc, agent doc (docs/agents/*.md) or SKILL.md cites another skill's heading
#      bare after a possessive, even
#      split across a line break. Nor does a step name of a skill in quotes, a heading in bold,
#      either one bare before "of"/"in" /dev:x or bare after "'s step"/"'s section" (dev-mnz6),
#      a step or heading in backticks (alone, or with the bold or quotes inside or around the
#      pair), or the right marking beside a skill not in backticks (dev-hcn9). The names are read
#      from that skill's SKILL.md (numbered or ## to #### headings; bold steps, hyphens,
#      punctuation and indents included, regex characters escaped), in the closed list of shapes
#      section 18's "Limits" comment below states and nothing beside it (the cross-skill cite rule file
#      point there); a changed SKILL.md has every reference doc, agent doc and SKILL.md re-read.
#      A FAIL can also come from the rule file's paths: frontmatter, which must name exactly the file
#      sets of cite_sets, the one list the sweep reads (dev-nl7c), each way.
#  19. the forge CLI's config-error strings (dev-42ag): the Forge decision's list in orchestration.md
#      and the config-error case pattern of bin/forge-wait name the same strings, each way; a string
#      on one side only fails here, since the wait would loop to its `timeout` on the other.
#  20. `/implement-backlog`: typed by a person only, its refusals, each skipped: line, the prediction
#      brief's read-only rule and the fallback with no Agent tool, the plan script, its native edge
#      records, the wording of a missing url, the duplicate? line and the confirmation step; no bead
#      write (dev-o703.1.5). After the confirmation: what starts nothing, the signal of a cut-off
#      agent, the probe of an unlisted one, the resume line that cannot be sent, the
#      owner worktrees, the spawn and its brief, the report lines and the two named end states
#      (dev-o703.1.6).
# Usage: scripts/lint-skill-docs.sh [implement-spec SKILL.md [WORKFLOW.md]]
# A section whose doc is missing fails naming it ("missing document: <path>") rather than being
# skipped, so a renamed skill or reference doc cannot turn its checks off (dev-dov); each section
# opens with a "== <n>. " header, under which its FAIL lines print (the regression test reads
# them to tell which section failed). The plugin layout is skills/, references/, docs/agents/,
# docs/WORKFLOW.md, CLAUDE.md and GLOSSARY.md under the repo root.
# SKILLS_DIR and REFERENCES_DIR override the skills and reference docs directories (scratch
# copies); the docs/agents directory is the one under the docs directory (DOCS_DIR).
# RULES_DIR overrides this repo's rule files directory (default: .claude/rules under the repo root).
# DOCS_DIR overrides the docs directory the namespace rule scans (default: docs under the repo root).
# USER_CLAUDE_MD overrides the project CLAUDE.md (default: CLAUDE.md under the repo root).
# GLOSSARY_MD overrides the root glossary (default: GLOSSARY.md under the repo root).
# LINT_PINS_DIR overrides the directory of the pin tables (default: scripts under the repo root); a
# missing directory or table fails, as a missing doc does.
# LINT_PIN_LIST names a file every check goes to in place of the queue, so none of them runs, for
# the regression test to derive its drop cases from. The one exception is sec_before, a direct
# check that never goes to the list, so a LINT_PIN_LIST run still runs it.
# PLUGIN_SKILLS overrides the plugin skills directory (default: newest installed mattpocock-skills).
# The last section is the version-bump rule (INFRA-30): a change to what the plugin ships
# needs a changed version in .claude-plugin/plugin.json. VERSION_BUMP_REPO overrides the repo it
# reads (default: the repo root); VERSION_BUMP_BASE overrides the diff base (default: the
# merge-base with origin/HEAD, else origin/main).
# LINT_UNCHANGED names a file listing paths, one per line, unchanged from a tree every check
# passed on (the regression test's pristine copy): a file byte-identical to its copy there, or as
# "<dir>/" a dir laid out as there (the same paths under it, each of the same kind). A check on
# such a file is skipped wherever its verdict depends on nothing the list leaves out: that file
# and its fixed pattern for most, plus the skills and plugin dirs' layout for the namespace
# rule, and the skills' cite names for section 18: every SKILL.md listed, or the names as
# LINT_CITE_BASE holds them, a file a LINT_PIN_LIST run wrote beside its list (<list>.cites). A
# listed pin table counts too: with every table listed, a listed doc skips its section whole. The
# list vouches for a file only in the role it had there, so a caller leaves out every path it
# passes as an argument or override. Unset, every check runs.
set -u
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
fail=0
bad() { echo "FAIL: $*"; fail=1; }
# has (grep -iF), hasc (-F), hase (-E), lacks (-iE), lacksf (-iF) and lackse (-E) check <pattern>
# against $f line by line, as those greps would; lacksw (-iE, lackswc -E) against $f read as one line, each
# line's leading blanks and quote markers dropped and a space joining it to the next, so a
# phrase wrapped across a line break matches too; line_has (-F), line_hase (-E) and line_lacks (-F) check it
# on the lines matching <anchor> (-E), as a grep -E <anchor> | grep -q pipeline would; para_has
# (-iF) on the first paragraph opening with <heading> (that line to the next empty one), and
# opening_has (-F) on the lines before the first "## ". Each only queues its check: a section's
# checks run in one awk pass when the next section opens (section) and at the end (checks_run),
# so their FAIL lines print under their own section's header, at a cost of one process per
# section rather than one or two per check (the regression test runs the lint hundreds of
# times, and its pool is CPU-bound).
queue=
unchanged=$'\n'
[ -z "${LINT_UNCHANGED:-}" ] || unchanged+="$(<"$LINT_UNCHANGED")"$'\n'
# unchanged_file: true when $f is a file LINT_UNCHANGED lists; a sweep skips such a file whole.
# The last answer is kept: a section asks about one $f for check after check, and the match
# against the whole list costs as much as the rest of the run
unchanged_f=/ unchanged_rc=1
unchanged_file() {
  if [ "$f" != "$unchanged_f" ]; then
    unchanged_f=$f unchanged_rc=1
    case $unchanged in *$'\n'"$f"$'\n'*) unchanged_rc=0 ;; esac
  fi
  return $unchanged_rc
}
# drop_unchanged: stdin's paths, one per line, less the ones LINT_UNCHANGED lists, in one pass,
# for a sweep over many files (where unchanged_file would match the list once per file); a
# LINT_PIN_LIST run keeps them all, since the pin list takes every check
drop_unchanged() {
  # -s: an empty list would leave NR == FNR true on stdin too, and the sweep would print nothing
  if [ -s "${LINT_UNCHANGED:-}" ] && [ -z "${LINT_PIN_LIST:-}" ]; then
    awk 'NR == FNR { u[$0]; next } !($0 in u)' "$LINT_UNCHANGED" -
  else cat; fi
}
# enqueue <check line>: queues it unless $f is a file LINT_UNCHANGED lists
# LINT_PIN_LIST names a file every check is appended to instead, one per line as
# <type> <file> <description> <phrase> [<field 5>] (the queue's own line; field 5 is an anchor, or a
# names list on a w or W line), for the regression test
# to derive its drop cases from; such a run lists its checks and runs none of them, since section
# 18 alone lists thousands and the test's baseline case runs them, with the names each file holds
enqueue() {
  if [ -n "${LINT_PIN_LIST:-}" ]; then printf '%s\n' "$1" >> "$LINT_PIN_LIST"; return; fi
  unchanged_file || queue+="$1"$'\n'
}
has() { enqueue "i	$f	$1	$2"; }
hasc() { enqueue "c	$f	$1	$2"; }
hase() { enqueue "e	$f	$1	$2"; }
lacks() { [ -f "$f" ] || return 0; enqueue "x	$f	$1	$2"; }
lacksf() { [ -f "$f" ] || return 0; enqueue "f	$f	$1	$2"; }
lackse() { [ -f "$f" ] || return 0; enqueue "y	$f	$1	$2"; }
lacksw() { [ -f "$f" ] || return 0; enqueue "w	$f	$1	$2	${3:-}"; }   # [<names>]: a |-list the FAIL line names the match by, three hits a name (section 18)
lackswc() { [ -f "$f" ] || return 0; enqueue "W	$f	$1	$2	${3:-}"; }   # lacksw, case-sensitive (-E)
line_has() { enqueue "a	$f	$2	$3	$1"; }   # <anchor> <description> <phrase>
line_hase() { enqueue "A	$f	$2	$3	$1"; }   # <anchor> <description> <pattern>
line_lacks() { [ -f "$f" ] || return 0; enqueue "X	$f	$2	$3	$1"; }   # <anchor> <description> <phrase>
para_has() { enqueue "p	$f	$2	$3	$1"; }   # <heading> <description> <phrase>
sec_has() { enqueue "S	$f	$2	$3	$1"; }   # <heading line> <description> <phrase>: searched between that heading and the next ##
opening_has() { enqueue "o	$f	$1	$2"; }
# sec_before <heading line> <description> <first> <second>: a direct check (never in the pin list):
# inside that section of $f, the first line holding <first> comes before the first line holding
# <second> (both -F), so a section wrapped across lines is compared by where each phrase starts.
# A section or a phrase that is missing fails too
sec_before() {
  [ -f "$f" ] || return 0
  unchanged_file && return 0
  local r
  r=$(awk -v h="$1" -v a="$3" -v b="$4" '
    $0 == h { on = 1; next }
    on && index($0, "## ") == 1 { exit }
    on && !na && index($0, a) { na = NR }
    on && !nb && index($0, b) { nb = NR }
    END { if (!na || !nb) print "missing"; else if (na >= nb) print "swapped" }' "$f")
  case $r in
    missing) bad "missing in the $1 section: $2 ($3 before $4)" ;;
    swapped) bad "out of order: $2 ($3 does not come before $4 in the $1 section)" ;;
  esac
}
# pins_from <table> [<heading>]: queues the checks of a pin table, one row per line as
# <check>	<description>	<phrase>[	<sweep>], tab-separated: has (-iF), hasc (-F) or sec (-F inside the
# <heading> section of $f, sec_has); the sweep field, a part of the phrase, is read by row_sweep, and a row
# whose sweep is not inside its phrase fails. The one schema of
# every pin table, so a whole phrase is written once, in its table row, and the regression test derives
# its drop case from LINT_PIN_LIST. A line opening with # and an empty line are skipped; a row short of
# a field, or with another check, fails
pins_from() {
  local check d phrase sweep
  [ -f "$1" ] || { bad "missing pin table: $1"; return 0; }
  while IFS=$'\t' read -r check d phrase sweep; do
    case $check in '#'*|'') continue ;; esac
    if [ -z "$d" ] || [ -z "$phrase" ]; then bad "${1##*/}: a row needs a check, a description and a phrase: $check"; continue; fi
    # a sweep is a part of its row's phrase, so rewording the phrase moves it; one left behind
    # would guard the old wording while every check passed
    case $phrase in *"$sweep"*) ;; *) bad "${1##*/}: the sweep of '$d' is not inside its phrase" ;; esac
    case $check in
      has|hasc) "$check" "$d" "$phrase" ;;
      sec) if [ -n "${2:-}" ]; then sec_has "$2" "$d" "$phrase"; else bad "${1##*/}: sec needs a heading: $d"; fi ;;
      *) bad "${1##*/}: unknown check $check" ;;
    esac
  done < "$1"
}
# table_field <table> <row description> <field>: sets table_value to that field (3 the phrase, 4 the
# sweep) of the pin table's row of that description, as the table writes it, empty with no such row or
# table. A run asks dozens of times, so a table is read once, as \036<description>\037<phrase>\t<sweep>
# rows, and asked with builtins
table_field() {
  local text=table_text_${1//-/_} row LC_ALL=C
  [ -n "${!text+set}" ] || printf -v "$text" '%s' \
    "$(awk -F '\t' '$1 !~ /^#/ { print "\036" $2 "\037" $3 "\t" $4 }' "$pins_dir/$1.tsv" 2>/dev/null)"
  table_value=
  case ${!text} in *$'\036'"$2"$'\037'*) ;; *) return 0 ;; esac
  row=${!text}; row=${row#*$'\036'"$2"$'\037'}; row=${row%%$'\n'*}
  if [ "$3" = 3 ]; then table_value=${row%%$'\t'*}; else table_value=${row#*$'\t'}; fi
}
# row_phrase <table> <row description>: sets row_text to that row's phrase, as the table writes it, for
# a check in another doc that must follow the row when it is reworded (dev-yqpz); a missing row
# fails the lint and leaves row_text empty
row_phrase() {
  table_field "$1" "$2" 3
  row_text=$table_value
  # a missing table is reported once, by pins_from, in the section that reads it
  [ -n "$row_text" ] || [ ! -f "$pins_dir/$1.tsv" ] || { bad "no row '$2' in $1.tsv"; return 1; }
  [ -n "$row_text" ]
}
# row_sweep <table> <row description>: sets row_text to what a skill must not restate of that row: its
# sweep field, else its phrase less the backtick a code span opens or closes it with
row_sweep() {
  row_phrase "$1" "$2" || return 1
  table_field "$1" "$2" 4
  if [ -n "$table_value" ]; then row_text=$table_value; else row_text=${row_text#\`} row_text=${row_text%\`}; fi
}
# hasc_row, lacksf_row <description> <table> <row description>: hasc or lacksf of that row
hasc_row() { row_phrase "$2" "$3" && hasc "$1" "$row_text"; }
lacksf_row() { row_sweep "$2" "$3" && lacksf "$1" "$row_text"; }
# what a skill that cites the orchestration doc's Repo plumbing and Cut-off probe must not restate
plumbing_copies() {
  lacksf_row "a second copy of the check target probe" repo-plumbing-pins "the check target is read from make's database"
  lacksf_row "a second copy of the check target refusal" repo-plumbing-pins "a repo with no check target fails the run with the setup line, before any task orchestrator starts"
  lacksf_row "a second copy of the forge decision" repo-plumbing-pins "the forge is decided once"
  lacksf_row "a second copy of the Gitignore commit recipe" repo-plumbing-pins "the Gitignore commit is keyed on a dirty file"
  lacksf_row "a second copy of the Gitignore commit's message file" repo-plumbing-pins "the Gitignore commit goes through a message file"
  lacksf_row "a second copy of the merge guard's forge query" repo-plumbing-pins "the merge guard's GitHub query"
  lacksf_row "a second copy of the merge guard's Forgejo query" repo-plumbing-pins "the merge guard's Forgejo query names the repo"
  lacksf_row "a second copy of the merge guard's ancestry check" repo-plumbing-pins "the merge guard compares by ancestry"
}
# the roles and review tools the three-row restatement retired (INFRA-33), swept in section 5
retired_row_names() {
  lacksw "the retired driver role in $f" '(^|[^a-z])[Dd]rivers?([^a-z]|$)'
  lacksw "the retired ticket runner role in $f" '[Tt]icket runners?'
  lacksw "the retired merger role in $f" '(^|[^a-z])[Mm]ergers?([^a-z]|$)'
  lacksw "the retired fix-up implementer role in $f" '[Ff]ix-up implementers?'
  lacksw "the built-in code-review named in $f" 'built-in `code-review`'
  lacksw "the two review tools paragraph in $f" 'Two review tools'
}
# the epic tier's fourth failure reads only the Tier gates' two lines, red or blocking (dev-aeo):
# both are blanked, so any other `failed: <story-id> ...` naming a fix-up left in $f is a FAIL
epic_fourth_failure_lines() {
  local scan other='failed: <story-id> [^`]*fix-up' red blocking
  unchanged_file && return 0
  # the two lines the Tier gates rule allows are the pin table's rows, so a reword of one follows it;
  # they are blanked as literal text by index, not as a pattern (a phrase may hold a / or a pattern
  # character), and not by bash's ${//}, which is quadratic in bash 3.2
  row_phrase implement-spec-pins "red-check budget failure line" || return 0
  red=$row_text
  row_phrase implement-spec-pins "blocking-verdict budget failure line" || return 0
  blocking=$row_text
  scan=$(red=$red blocking=$blocking awk '{
    for (k = 1; k <= 2; k++) {
      p = ENVIRON[k == 1 ? "red" : "blocking"]
      while ((i = index($0, p))) $0 = substr($0, 1, i - 1) substr($0, i + length(p))
    }
    print }' "$f")
  if grep -q "$other" <<<"$scan"; then
    bad "present: an epic-tier fourth-failure line the Tier gates rule does not allow"
    grep -n "$other" <<<"$scan" | head -3
  fi
}
# run the queued checks: a missing pattern or a present lacks one is a FAIL line; a lacks, lacksf,
# lackse or lacksw one is followed by its first three matching lines, numbered as grep -n numbers them,
# an anchored one names its anchor, a paragraph or opening one the scope it searched; a lacksw or
# lackswc one with a names list gets one FAIL line a matched name, that name its phrase, each with
# its first three hits
checks_run() {
  local out
  [ -n "$queue" ] || return 0
  out=$(printf '%s' "$queue" | LC_ALL=C awk -F '\t' '
    BEGIN { meta = "^$.[]()*+?{}\\" }
    { k[NR] = $1; f[NR] = $2; d[NR] = $3; p[NR] = $4; lp[NR] = tolower($4)
      # a lacksw/lackswc check carries a names list in field 5, every other kind its anchor
      if ($1 == "w" || $1 == "W") {
        # split the |-list at its unescaped bars: nameRe is a name as a pattern, nameShown as text
        nnames[NR] = 0; cur = ""; shown_cur = ""
        # c runs one past the end so the last name is pushed by the same branch as the rest
        for (c = 1; c <= length($5) + 1; c++) {
          ch = substr($5, c, 1)
          if (c > length($5) || ch == "|") { if (cur != "") { nnames[NR]++; nameRe[NR, nnames[NR]] = cur; nameShown[NR, nnames[NR]] = shown_cur }; cur = ""; shown_cur = "" }
          else if (ch == "\\") { cur = cur ch substr($5, c + 1, 1); shown_cur = shown_cur substr($5, c + 1, 1); c++ }
          else { cur = cur ch; shown_cur = shown_cur ch }
        }
      } else a[NR] = $5
      if (!($2 in nat)) files[++nf] = $2
      at[$2, ++nat[$2]] = NR
      # a lacks (-iE) pattern of plain words, or of alternatives of them, is matched with index
      # rather than as a regex: cheap in every awk, where the regex is slow in gawk
      if ($1 == "x") {
        s = lp[NR]; gsub(/\\\./, "", s)
        for (c = 1; c <= length(meta); c++) if (index(s, substr(meta, c, 1))) break
        if (c > length(meta)) {
          nw[NR] = split(lp[NR], w, "|")
          for (q = 1; q <= nw[NR]; q++) { gsub(/\\\./, ".", w[q]); W[NR, q] = w[q] }
        }
      }
      # the checks sharing a kind, pattern and field 5 (an anchor, or a names list) run back to back (below)
      g = $1 SUBSEP $4 SUBSEP $5
      if (!(g in gn)) gs[++ng] = g
      G[g, ++gn[g]] = NR }
    END {
      for (j = 1; j <= nf; j++) {
        fn = files[j]; n = 0
        while ((getline line < fn) > 0) { n++; L[fn, n] = line; LO[fn, n] = tolower(line) }
        close(fn); N[fn] = n
      }
      # each check scans its file start to end, stopping at its first hit (its third for a
      # lacks), and the checks run grouped by pattern, so a dynamic regex is compiled once per
      # pattern rather than once per line or per file (gawk caches only the last one at each
      # match)
      for (gi = 1; gi <= ng; gi++) for (gm = 1; gm <= gn[gs[gi]]; gm++) {
        i = G[gs[gi], gm]; t = k[i]; fn = f[i]; n = N[fn]
        # a wrapped (lacksw) check matches the file read as one line, every line trimmed of its
        # blanks and quote markers and joined to the last at JO[fn, ln] by one space, or by
        # two where a block starts (a blank line, a heading, list item, table row or fence, and
        # the line after a heading, table row or fence), which no phrase spans; a hit names the
        # line it starts on, and the next search starts on the line after it
        if (t == "w" || t == "W") {
          if (!((fn, t) in J)) {
            s = ""; pblk = 0
            for (ln = 1; ln <= n; ln++) {
              x = (t == "W" ? L[fn, ln] : LO[fn, ln]); sub(/^[ \t>]+/, "", x); sub(/[ \t]+$/, "", x)
              blk = (x == "" || x ~ /^(#|\||```|[-*+] |[0-9]+\. )/)
              JO[fn, ln] = length(s) + 1
              s = s (ln == 1 ? "" : (blk || pblk ? "  " : " ")) x
              pblk = (x ~ /^(#|\||```)/)
            }
            J[fn, t] = s
          }
          ln = 1; pos = 1
          while (match(substr(J[fn, t], pos), (t == "W" ? p[i] : lp[i]))) {
            at0 = pos + RSTART - 1
            while (ln < n && JO[fn, ln + 1] <= at0) ln++
            if (nnames[i] > 0) {
              # a check with a names list (section 18) shows each name that matched, up to three
              # hits a name, and scans on to the end of the file for the rest
              matched = substr(J[fn, t], at0, RLENGTH)
              best = 0; shown_name = matched   # a match no name explains is shown as the text matched
              for (nj = 1; nj <= nnames[i]; nj++) {
                name_re = nameRe[i, nj]; if (t == "w") name_re = tolower(name_re)
                # a name counts only where the cite puts it, at the start of the match or one boundary character in
                if (match(matched, name_re) && RSTART <= 2 && RLENGTH > best) { best = RLENGTH; shown_name = nameShown[i, nj] }
              }
              if (!((i, shown_name) in nhits)) nameOrder[i, ++nnamed[i]] = shown_name
              if (++nhits[i, shown_name] <= 3) nameLines[i, shown_name] = nameLines[i, shown_name] ln ":" L[fn, ln] "\n"
              hit[i] = 1
              if (ln == n) break
            } else {
              shown[i] = shown[i] ln ":" L[fn, ln] "\n"
              if (++hit[i] == 3 || ln == n) break
            }
            ln++; pos = JO[fn, ln]
          }
          continue
        }
        if (nw[i]) {
          for (ln = 1; ln <= n; ln++) {
            for (q = 1; q <= nw[i]; q++) if (index(LO[fn, ln], W[i, q])) break
            if (q <= nw[i]) { shown[i] = shown[i] ln ":" L[fn, ln] "\n"; if (++hit[i] == 3) break }
          }
          continue
        }
        on = 0
        for (ln = 1; ln <= n; ln++) {
          line = L[fn, ln]
          if (t == "i") { if (index(LO[fn, ln], lp[i])) { hit[i] = 1; break } }
          else if (t == "x") { if (LO[fn, ln] ~ lp[i]) { shown[i] = shown[i] ln ":" line "\n"; if (++hit[i] == 3) break } }
          else if (t == "c") { if (index(line, p[i])) { hit[i] = 1; break } }
          else if (t == "e") { if (line ~ p[i]) { hit[i] = 1; break } }
          else if (t == "f") { if (index(LO[fn, ln], lp[i])) { shown[i] = shown[i] ln ":" line "\n"; if (++hit[i] == 3) break } }
          else if (t == "y") { if (line ~ p[i]) { shown[i] = shown[i] ln ":" line "\n"; if (++hit[i] == 3) break } }
          else if (t == "a" || t == "X") { if (index(line, p[i]) && line ~ a[i]) { hit[i] = 1; break } }
          else if (t == "A") { if (line ~ a[i] && line ~ p[i]) { hit[i] = 1; break } }
          else if (t == "p") {
            # the paragraph opens on its heading line and closes for good at the next empty line
            if (index(line, a[i]) == 1) on = 1
            if (on) { if (line == "") break; if (index(LO[fn, ln], lp[i])) { hit[i] = 1; break } }
          }
          else if (t == "S") {
            # the section opens on its heading line and closes at the next ## heading
            if (line == a[i]) on = 1
            else if (on && index(line, "## ") == 1) break
            if (on && index(line, p[i])) { hit[i] = 1; break }
          }
          else if (t == "o") { if (index(line, "## ") == 1) break; if (index(line, p[i])) { hit[i] = 1; break } }
        }
      }
      for (i = 1; i <= NR; i++) {
        t = k[i]
        if ((t == "w" || t == "W") && nnames[i] > 0) {
          for (nj = 1; nj <= nnamed[i]; nj++) {
            shown_name = nameOrder[i, nj]
            printf "FAIL: present: %s (%s)\n%s", d[i], shown_name, nameLines[i, shown_name]
          }
        }
        else if (t == "x" || t == "f" || t == "y" || t == "w" || t == "W") { if (hit[i]) printf "FAIL: present: %s (%s)\n%s", d[i], p[i], shown[i] }
        else if (t == "X") { if (hit[i]) printf "FAIL: present: %s (%s on a line matching %s)\n", d[i], p[i], a[i] }
        else if (hit[i]) continue
        else if (t == "a" || t == "A") printf "FAIL: missing: %s (%s on a line matching %s)\n", d[i], p[i], a[i]
        else if (t == "p") printf "FAIL: missing in the %s paragraph: %s (%s)\n", a[i], d[i], p[i]
        else if (t == "S") printf "FAIL: missing in the %s section: %s (%s)\n", a[i], d[i], p[i]
        else if (t == "o") printf "FAIL: missing in the opening: %s (%s)\n", d[i], p[i]
        else printf "FAIL: missing%s: %s (%s)\n", (t == "c" ? " (case-sensitive)" : ""), d[i], p[i]
      }
    }') || bad "the check pass failed (awk exit $?)"
  queue=
  [ -z "$out" ] || { printf '%s\n' "$out"; fail=1; }
}
# section <header>: runs the previous section's checks, then opens this one
section() { checks_run; echo "== $1"; }
# doc <n> <title> <file>: opens section n on <file> (sets f), true when it exists and its section has
# something to check; a missing one is a failure naming it, never a skipped section. With <file>
# and every pin table in LINT_UNCHANGED the section's whole body is skipped: its checks would each
# skip <file> anyway, the tables are all a body reads besides, and the regression test runs the
# lint hundreds of times, those calls being most of a run with one changed doc. With LINT_UNCHANGED
# unset, or a table left out of it, every body runs and its rows are asked for
doc() { f=$3; section "$1. $2: $f"; [ -f "$f" ] || { bad "missing document: $f"; return 1; }; [ -z "$tables_unchanged" ] || ! unchanged_file; }

skills=${SKILLS_DIR:-$root/skills}
refs=${REFERENCES_DIR:-$root/references}
docs=${DOCS_DIR:-$root/docs}
docs=${docs%/}
agents=$docs/agents   # this repo's docs/agents: domain.md, triage-labels.md
rules=${RULES_DIR:-$root/.claude/rules}   # this repo's rule files
user_claude_md=${USER_CLAUDE_MD:-$root/CLAUDE.md}
glossary_md=${GLOSSARY_MD:-$root/GLOSSARY.md}
hooks=${HOOKS_DIR:-$root/hooks}
readme_md=${README_MD:-$root/README.md}
runbook=${2:-$root/docs/WORKFLOW.md}
pins_dir=${LINT_PINS_DIR:-$root/scripts}
# set when LINT_UNCHANGED lists every pin table the lint reads, which lets doc skip a listed doc's
# section; a table gone counts as not listed, so pins_from reports it, and a LINT_PIN_LIST run
# leaves it unset, since the pin list takes every check
tables_unchanged=
if [ -n "${LINT_UNCHANGED:-}" ] && [ -z "${LINT_PIN_LIST:-}" ]; then
  tables_unchanged=1
  for t in implement-spec-pins repo-plumbing-pins; do
    [ -f "$pins_dir/$t.tsv" ] || tables_unchanged=
    case $unchanged in *$'\n'"$pins_dir/$t.tsv"$'\n'*) ;; *) tables_unchanged= ;; esac
  done
fi
# ---- the phrases more than one check pins, each written once and built into every check that pins it (dev-yqpz) ----
# A whole pin phrase is written once: in this block, in a pin table row (read with row_phrase) or in its
# one check, never typed again as its own literal on another lint line or table row; every check that
# pins it is built from that one place, so rewording it is one edit and the regression test's cases
# follow. A different, longer pin that embeds or shares a run of the phrase is no repeat, and needs
# no shared variable or split row: rewording the shared run may need an edit in each pin holding it.
# the harness doc's rule names: its headings pin them, and section 5 sweeps a citation of them at the orchestration doc
rule_waiting='Waiting'
rule_idle='Idle rule'
rule_commits='Commits'
rule_cut_off='Cut-off agents'
rule_literal_paths='Literal paths'
rule_tmpdir='TMPDIR'
# paragraph and section headings several checks scope to
head_check_command='**Check command.**'
head_tier_gates='**Tier gates.**'
head_check_record='**Check record.**'
head_check_scope='**Check scope.**'
head_commits="**$rule_commits.**"
head_considered_options='## Considered options'
head_cut_off_agents="**$rule_cut_off.**"
head_delivery_authority='**Delivery authority.**'
head_epic_tier='**The epic tier.**'
head_has_database='**Has a database.**'
head_idle_rule="**$rule_idle.**"
head_literal_paths="**$rule_literal_paths.**"
head_tmpdir="**$rule_tmpdir.**"
head_waiting="**$rule_waiting.**"
head_landing_a_task='**Landing a task.**'
head_plugin_root='**Plugin root.**'
head_repo_plumbing='## Repo plumbing and Cut-off probe'
head_review_scope='**Review scope.**'
head_standards_scope='**Standards scope.**'
head_review_verdict='**Review verdict.**'
head_standalone_task='**The standalone task.**'
head_start_work_on_a_task='## When a skill says "start work on a task" (`/dev:implement-story`, `/dev:implement-task`)'
head_task_orchestrator_brief='## Task orchestrator brief'
head_branch_from_remote_ref='**Branches from a remote ref.**'
# phrases pinned by one or more checks, each typed once here so a reword is one edit
pin_120_second_default='120-second default'
pin_avoided_term_human_task='(^|[^-])human task'
pin_call_task_orchestrator_skill='Call the Skill tool with `dev:task-orchestrator`'
pin_cite_epic_bead_writes='"epic bead writes" convention'
pin_cite_gather_epic_bead='"gather the epic bead"'
pin_cite_has_a_database_rule='"Has a database" rule'
pin_cite_malformed_epic_refusal='malformed-epic refusal of the tracker doc'
pin_cite_one_test='the one test'
pin_cite_preflight='"Working-directory preflight"'
pin_conflict_resolutions='conflict resolutions'
pin_forge_decision='its Forge decision'
pin_forge_wait_script='forge-wait '
pin_frontmatter_disable_model_invocation='disable-model-invocation: true'
pin_gitignore_commit='its Gitignore commit'
pin_literal_owner_git_path='<owner>/\.git/'
pin_mktemp_template='mktemp -d <worktree>/.tmp/<name>.XXXXXX'
pin_needs_triage_wontfix='`needs-triage` or `wontfix`'
pin_no_story_bead_or_gate='no story bead and no story gate'
pin_red_log_line='`red log: <log>`'
pin_red_or_blocking_to_fresh_fix_up='A red or a blocking verdict goes to a fresh implementer by pointer brief and the loop starts over'
pin_retired_foreground_spawn='spawns in the foreground|foreground spawn returns|has no notification to wait for'
pin_retired_zero_findings_bar='not clean after three rounds|no findings at all|clean means zero findings'
pin_spawn_at_opus='at `model: opus`'
pin_notes_dir_name='.spec-notes'
pin_spec_notes_path=${pin_notes_dir_name//./\\.}
pin_story_tier_frontier_of_one='the story tier with a frontier of one'
pin_tea_api_without_repo='tea api repos/'
pin_timeout_600000='timeout: 600000'
pin_task_orchestrator_bold='**task orchestrator**'
pin_trailer_bead='Bead: <task-id>'
pin_trailer_refs='Refs: <KEY>-<n>'
pin_trailer_co_authored_by='Co-Authored-By: <model> <noreply@anthropic.com>'
pin_trailer_claude_session='Claude-Session: <session-url>'
pin_every_tree_checked_once='every tree is checked once'
pin_pr_stays_a_draft='The PR stays a draft'
cite_harness_idle_rule="harness doc's Idle rule"
pin_spawned_by='by /dev:implement-story or /dev:implement-task'
pin_run_close_story='run `/dev:close-story <story-id>`'
cmd_implement_story='/dev:implement-story <story-id>'
pin_child_not_a_story='<child-id> is not a story'
pin_code_review_name='mattpocock-skills:code-review'
# the plain phrases, each typed here once: the brief, gate and record phrases, and the cites, after the pins above
pin_not_ready_for_human_alone='other than `ready-for-human` ones|non-`ready-for-human`'
pin_refused_pr_closed_unmerged='refused: PR <url> is closed unmerged'
pin_refused_pr_already_merged='refused: PR <url> already merged'
pin_failed_red_after_conflict='failed: red after conflict resolution'
pin_add_dir_remedy='/add-dir <'
pin_add_mode='add mode'
pin_resync='re-sync'
pin_story_dag='story DAG'
pin_design_field_read='.[0].design'
pin_profile_gated_push='when the active profile permits'
pin_plugin_root_variable='CLAUDE_PLUGIN_ROOT'
pin_verdict_clean='verdict: clean'
pin_verdict_blocking='verdict: blocking (<n>)'
pin_blocking_or_minor='**blocking** or **minor**'
pin_cell_check_command='| the check command'
pin_story_tier_lands='The story tier lands'
pin_retry_at_gate_on_resolved_branch='entering at the gate on the resolved branch'
pin_landing_closes_task='A landing closes the task'
pin_checks_skipped_no_forge='checks: skipped: no forge'
pin_inbox_as_deferrals='the inbox as deferrals'
pin_spawn_two_reviewers='spawn two **reviewers**'
pin_chains_out_of_scope='chains are out of scope'
pin_implement_task_id='`/dev:implement-task <id>`'
pin_implement_task_task_id='`/dev:implement-task <task-id>`'
pin_never_through_c='never through `-C`'
pin_bd_close='bd -C <owner> close'
pin_rev_parse_head='`git -C <worktree path> rev-parse HEAD`'
pin_not_a_task_worktree='not a task worktree'
pin_its_check_target='its Check target'
pin_with_fresh_budget='with a fresh budget'
pin_one_topological_pass='one topological pass'
pin_pr_command_re='/mattpocock-skills:pr([^a-z-]|$)'
cite_delivery_authority="the orchestration doc's Delivery authority"
# the phrases every worktree brief carries, each written once (dev-yqpz)
tmpdir_line='TMPDIR line'
plain_command='plain-command line, one plain `git` or `bd` command per Bash call, every path spelled out'
# the standards every implementer and reviewer brief at the task and story tiers names: both rules
# folders, the repo's winning, a missing folder no error, a rule scoped by its own text or path
# (ADR 0018, dev-7mkq.1.6); the reviewer's adds the root standards file and the breach form
rules_folders='the coding standards in `~/.claude/rules/` and `<owner>/.claude/rules/`'
standards_terms='(the repo'"'"'s win where the two conflict; a missing or empty folder is not an error; a rule applies only where its own text or path scope says it does)'
standards_implementer="$rules_folders $standards_terms"
standards_reviewer="$rules_folders, with \`<owner>\`'s root \`CODING_STANDARDS.md\` or \`CONTRIBUTING.md\` where it has one counted with the repo's $standards_terms, plus \`GLOSSARY.md\` and \`docs/adr/\` in \`<owner>\` where they exist, each breach reported as the rule's heading, the file and line, and the reader who would be misled or broken"
# the task tier's spec reviewer reads no standards and names both folders as the standards reviewer's
standards_spec_reviewer="with $rules_folders left to the standards reviewer"
# where a reviewer or fix-up brief points for quoting a glob passed as a flag (dev-elkb)
shell_section='the Shell commands section of `<plugin root>/references/harness.md`'
pwd_step='first Bash call is `pwd` alone'
spelled='spelled literally in every later `export`'
# the three forms the implementer and fix-up briefs state beside their plain-command line, each
# pointing at its harness doc rule (dev-c5dh, INFRA-45)
forms_edit="file edits go through the Edit tool (the harness doc's Literal paths rule)"
forms_commit="a commit message with trailers is written whole to \`<worktree>/.tmp/commit-msg\` and committed with \`git commit -F\` on that file (the harness doc's Commits rule)"
forms_glob="a glob passed as a flag is quoted, as \`--include='*.md'\` (the harness doc's Shell commands section)"
# the accepted script-call shape the implementer and fix-up briefs state beside the forms, pointing at
# the harness doc's TMPDIR rule for the reason (dev-zy89)
script_shape="A script runs as the TMPDIR prefix then the script call alone, its exit code read from the tool result and its saved log read in a separate call (the harness doc's TMPDIR rule)"
# the story gate's two phrases whose order the step 7 awk check reads (below) beside their pins
gate_first='Each pass runs the checks first'
gate_same='the same SHA exits the gate'
failing_script_clause="each failing test script read off the log's FAIL lines (it runs that script green as its seam run before it reports; with no test-script FAIL line, the failing step's name and the touched modules' tests as its seam run)"
gate_entry='`gate entry: <task branch> <worktree path> <tip SHA>`'
rec_green='a tree with a green record (`exit=0`) is checked: run nothing'
rec_red='a red record is no check run, so the tree is checked again'
rec_any='a tree with a record is checked: read its exit and run nothing'
rec_fixup='After a red, a fix-up that commits nothing leaves the tree red-recorded, so the next pass checks it again'
rec_call='check > <owner>/.tmp/checks/<tree>/log'
tmpdir_export='mkdir -p <worktree>/.tmp && export TMPDIR=<worktree>/.tmp'
dep_line='one `Dependency:` line per publish blocker'
plumbing_cite="the orchestration doc's Repo plumbing and Cut-off probe"
probe_cite="the orchestration doc's Cut-off probe"
verdict_cite="the orchestration doc's Review verdict"
# phrases built from another pin, so each is still written once: each reads the pin or phrase it extends,
# and the _re forms read a backtick as any character, to sit in a pattern
pin_code_review_tool="\`$pin_code_review_name\`"
pin_conflict_resolutions_per_landing="three $pin_conflict_resolutions per landing"
pin_refused_not_a_story="refused: $pin_child_not_a_story"
pin_carries_needs_triage="carries $pin_needs_triage_wontfix"
pin_malformed_epic_refusal_line="<epic-id> $pin_refused_not_a_story"
merge_then_close="merge its PR, then $pin_run_close_story"
merge_guard_cite="$plumbing_cite, its Merge guard"
apply_probe="Apply $plumbing_cite"
plain_re=${plain_command//\`/.}
pwd_re=${pwd_step//\`/.}
spelled_re=${spelled//\`/.}
tmpdir_then_plain="$tmpdir_line.*$plain_re"   # a brief's TMPDIR line, then its plain-command line
tmpdir_pwd_spelled="$pwd_re.*$spelled_re"   # the bare pwd step, then the path spelled literally
# line anchors several checks share, each the regex a check's line must match; the last two are built
# from the phrases above
anchor_adr_status_accepted='^status: accepted$'
anchor_conflict_implementer='^3\. A conflict goes to an implementer'
anchor_first_failure_report='^   - `<id> failed: <reason>`'
anchor_git_follows_bullet='^- `git` follows'
anchor_runbook_row_4a='^[|] 4a [|] `/dev:implement-spec`'
anchor_step_3_draft_pr='^   With a forge, open a \*\*draft PR\*\*'
anchor_story_step_4_frontier='^4\. \*\*Work the frontier\.\*\*'
anchor_task_step_2_implementer='^2\. Spawn the \*\*implementer\*\*'
anchor_owner_repo_bullet="starts with the \\*\\*$tmpdir_line\\*\\*"
anchor_task_orchestrator_header="^You are the ${pin_task_orchestrator_bold//\*/\\*}"
# the dirs and the docs no section owns must exist, a default as much as an override; the
# skill ($1) and the runbook ($2) are their sections' documents
section "0. paths"
for given in "$skills" "$refs" "$docs" "$agents" "$pins_dir"; do
  [ -d "$given" ] || bad "no such directory: $given"
done
for given in "$user_claude_md" "$glossary_md"; do
  [ -f "$given" ] || bad "no such file: $given"
done
# phrases the pin tables hold, read from their rows (a missing row fails the lint)
# (each is set empty first, so a pin table or row that is gone fails its own check and not the shell)
cmd_spec_to_stories_key= cmd_spec_to_stories_epic= epic_tier_budget=
row_phrase implement-spec-pins "add-mode stall hint" && cmd_spec_to_stories_key=$row_text
row_phrase implement-spec-pins "add-mode stall hint without an external ref" && cmd_spec_to_stories_epic=$row_text

# ---- 1. /implement-spec epic orchestrator ----
if doc 1 "/implement-spec epic orchestrator" "${1:-$skills/implement-spec/SKILL.md}"; then
# owed runs reach the top-level session, which carries them out before it picks the end state (dev-hscs)
hasc "the epic session carries out every owed run before the end state" '**Owed runs.** This session is the top-level session, so it carries out every'
hasc "an owed run left or failed keeps the end state from Done" '**Done.** No owed run is left in state `owed` or `fail`'
hasc "the epic report has an owed: line" 'owed:    <task-id> <script>:<case> <branch> <tip SHA> <owed | pass | fail>'
hasc "the epic session cites the Owed run for where and how it runs" 'unsettled owed run of the stories before it picks the end state, where and how the'
hasc "the report's failed: forms name a merge conflict" 'for a conflicted PR; or step 6'"'"'s epic review line'
lacks "worktree steps" 'worktree'
line_has '\*\*Running orchestrators\.\*\*' "the epic session's Running orchestrators paragraph cites the Cut-off agents rule for a session with no ListAgents" 'In a session with no `ListAgents`, the harness doc'"'"'s Cut-off agents rule for that case governs this paragraph'
line_has '\*\*Cut off\.\*\*' "the epic session's Cut off step cites the Cut-off agents rule for a session with no ListAgents" 'In a session with no `ListAgents`, the harness doc'"'"'s Cut-off agents rule for that case governs here.'
# its home database gate is the tracker doc's rule, which section 6 checks (dev-e87)
hasc "/implement-spec cites the tracker doc's \"Has a database\" rule" "$pin_cite_has_a_database_rule"
# no merge steps; the one allowed use is the human stop naming "the PR to merge" for the user
# (chezmoi-9v4.1.6) and the orchestration doc's "Repo plumbing and Cut-off probe, its Merge guard",
# which implement-story and implement-task cite the same way), so both are blanked before the
# scan. The first blanking ignores case (any "The PR to merge"); the second is exact on purpose,
# so a variant spelling of the citation, or the phrase beside a real merge step, still fails
if ! unchanged_file; then
  merge_scan=$(sed -e 's/the PR to merge//gI' -e "s/${merge_guard_cite#"the orchestration doc's "}//g" "$f")
  if grep -qi 'merge' <<<"$merge_scan"; then
    bad "present: merge steps (merge)"; grep -ni 'merge' <<<"$merge_scan" | head -3
  fi
fi
# the phrases pinned one by one, in a table the regression test derives its pin cases from too
pins_from "$pins_dir/implement-spec-pins.tsv"
epic_fourth_failure_lines
# the glossary avoids "human task" for the human gate task ("ready-for-human task" is fine)
lacks "glossary's avoided term human task" "$pin_avoided_term_human_task"
# the epic tier reviews and marks ready, but opening a PR stays the story orchestrator's
lacks "PR-opening steps" 'draft PR|pr create|pulls create|open(s|ing)? (a|the) PR'
lacks "a budget of blocking verdicts only" 'three blocking verdicts'
lacks "a spent budget skipping the review" 'is failed and not reviewed again'
lacks "an add-mode pass with a failure line of its own" 'tip unchanged after add mode'
lacks "nothing touches a task" 'nothing below touches a task'
# the review set reads the delivered: note, not a failed: report this run (dev-47z)
lacks "review set keyed on a failed: report this run" 'did not report `failed:` this run'
lacks "the paginated tea pr list" 'tea pr list'
has "frontmatter" "$pin_frontmatter_disable_model_invocation"
has "malformed epic refusal" "$pin_cite_malformed_epic_refusal"
lacks "implement-spec restating the malformed-epic refusal" "$pin_malformed_epic_refusal_line"
has "add-dir refusal" "$pin_add_dir_remedy"
# the epic reviewer's brief points at the harness doc's Shell commands section (dev-elkb)
line_has '^   > Review story' "the epic reviewer brief points at the harness doc's Shell commands section" "Your Bash calls follow $shell_section; read it before you run a command"
# a send to an agent the harness no longer knows is not waited on (dev-o703.1)
line_has '^   [*][*]Cut off[.][*][*]' "a story whose orchestrator is gone gets a fresh one" 'a story whose orchestrator is gone gets a fresh one'
hasc "Human stop" '**Human stop.**'
hasc "Stall" '**Stall.**'
hasc "Done" '**Done.**'
has "Finished story" 'finished story'
hasc "finished story tolerates untriaged children" "$pin_needs_triage_wontfix"
lacks "finished story keyed on ready-for-human alone" "$pin_not_ready_for_human_alone"
# a story whose last delivered: note names a tip other than the branch's current tip is not finished (dev-1b5i)
hasc "implement-spec's finished test requires the delivered tip to be current" 'its last `delivered:` note names the branch'"'"'s current tip'
has "story orchestrator" 'story orchestrator'
has "implement-story" 'implement-story'
has "opus" 'opus'
has "resume command" '/dev:implement-spec <KEY>-<n>'
has "Jira step pointer" '"the spec is done"'
has "Jira already-made read" 'getJiraIssue'
has "Jira cloudId pointer" 'the opening Jira line'
lacks "implement-spec spelling the Jira site" 'micelabs.atlassian.net'
has "no-startable path" 'No startable story'
has "stopped state" 'stopped at <bead-id>'
has "orchestration pointer" 'orchestration.md'
# the epic review reads delivery from the orchestration doc's Delivery section, never from a step number
# of /dev:implement-story (dev-b8d.1.3 review 1)
row_phrase implement-spec-pins "the delivered: note's shape" && hasc "the epic review cites the Delivery section for the delivered: note" "the orchestration doc's Delivery section writes \`$row_text\`"
hasc "draft until clean cites the Delivery section's forge gate" "the orchestration doc's Delivery section's forge gate"
# (no skill cites another skill's step number: section 5 sweeps every skill, dev-0ohl)
has "preflight pointer" "$pin_cite_preflight"

fi

# ---- 2. WORKFLOW.md runbook and /workflow ----
# /workflow prints each next command with the argument filled in, so a fresh session types it as-is
if doc 2 "/workflow" "$skills/workflow/SKILL.md"; then
hasc "workflow prints the story cut's argument" 'next: `/dev:spec-to-stories <arg>`'
hasc "workflow prints the task cut's argument" 'next: `/dev:spec-to-tasks <arg>`'
hasc "workflow prints a standalone task's next line" 'next: /dev:implement-task <task-id>'
hasc "workflow offers the backlog command only where there is no repos.yaml (dev-o703.1.7)" 'Where the directory has no `repos.yaml` and `bd ready -n 0 --json` lists two or more of'
hasc "workflow offers the backlog command for ready-for-agent tasks that bd ready lists (dev-o703.1.7)" 'those tasks with the `ready-for-agent` label, end the block with the line'
hasc "workflow prints the backlog command's line" 'or /dev:implement-backlog to run them together'
hasc "workflow prints the malformed-epic line" "$pin_child_not_a_story"
hasc "workflow cites the malformed-epic refusal" "$pin_cite_malformed_epic_refusal"
fi
if doc 2 "/close-epic" "$skills/close-epic/SKILL.md"; then
hasc "close-epic refuses a non-story child as a malformed epic" "$pin_cite_malformed_epic_refusal"
lacks "close-epic restating the malformed-epic refusal" "$pin_malformed_epic_refusal_line"
has "close-epic Jira cloudId pointer" 'the opening Jira line'
lacks "close-epic spelling the Jira site" 'micelabs.atlassian.net'
fi
if doc 2 "runbook" "$runbook"; then
# the cut skills take the feature as their one argument; the runbook has a paragraph on it and
# writes it in the 3a and 3b rows below (chezmoi-nz0)
hasc "argument paragraph" '**The argument.**'
# row 4b is the standalone task: /dev:implement-task, and the small-bug route is one bd create
# then that skill, with no epic bead (INFRA-37); the retired words are section 5's sweep
line_has '^[|] 4b [|]' "4b names implement-task" "$pin_implement_task_task_id"
hasc "the small-bug route is one bd create then implement-task" "one \`bd create\`, then $pin_implement_task_task_id"
line_has "$anchor_runbook_row_4a" "4a names the task orchestrators" "$pin_task_orchestrator_bold"
# the story tier lands (ADR 0016): 4a's task orchestrator reports a reviewed branch that its
# story orchestrator lands, and 4b's session lands its one task's (dev-b8d.1 story review 1)
line_has "$anchor_runbook_row_4a" "4a: the story orchestrator lands each task" 'the story orchestrator lands each reviewed branch'
line_has '^[|] 4b [|]' "4b: the session lands the task" 'the session lands its reviewed branch'
line_has '^[|] 4b [|]' "4b: a conflicted open PR is run again (dev-o703.1.4)" 'Run it again when the forge reports the task'"'"'s open PR conflicted: it runs a branch update'
lacks "a task orchestrator landing its own task in the runbook" 'lands the task itself'
# /dev:implement-backlog is listed wherever the implement commands are, and says when to use it
# rather than /dev:implement-task; the row 4c pins under it read the runbook, docs/WORKFLOW.md
# (dev-o703.1.7)
hasc "the one-line overview lists the backlog command, a PR for each that delivers" '/dev:implement-backlog                 the repo'"'"'s standalone tasks at once, a PR for each that delivers (a branch, with no forge)'
line_has '^[|] 4c [|]' "4c names implement-backlog" '`/dev:implement-backlog [<task-id> …]`'
line_has '^[|] 4c [|]' "4c: several standalone tasks at once, in place of one implement-task per task" 'For several standalone tasks of one repo at once, in place of typing `/dev:implement-task` once per task'
line_has '^[|] 4c [|]' "4c: only a confirmation starts anything" 'Only a confirmation starts anything: an edit recomputes the plan and asks again, and a decline ends the run with nothing changed'
line_has '^[|] 4c [|]' "4c: bare, a delivered task whose open PR conflicts is planned as a branch update, a claimed one only when its id is given" 'each delivered standalone task whose open PR has come to conflict with the default branch, as a branch update; a task that is claimed is planned only when its id is given, as `/dev:implement-backlog <task-id>`, or typed as `/dev:implement-task <task-id>`, as in 4b'
line_has '^[|] 4c [|]' "4c: a task whose PR conflicted after a merge is planned as a branch update by the bare command, by the resume: line only when that line names its id" 'is planned as a branch update on the same PR by the bare command, and by the `resume:` line only when that line names its id, as a failed branch update'"'"'s does (ids typed are the candidates).'
line_has '^[|] 4c [|]' "4c: a started task that delivers has a PR, with no forge the PR: line names the branch and its tip" 'for each started task that delivers, as 4b (with no forge, the `PR:` line of the report names the branch and its tip instead)'
line_has '^[|] 4c [|]' "4c: a split task has no PR, a failed one no PR: line, and a red or conflicted PR stays open" 'a split task has none, and a failed task has no `PR:` line in the report, though a PR whose checks went red or that conflicted stays open'
line_has '^[|] 4b [|]' "4b: the delivered branch is feat/<task-id>" 'lands its reviewed branch on `feat/<task-id>`'
line_has '^[|] 4c [|]' "4c: the next run is the report's resume: line, printed while a planned task is not delivered" 'then type the `resume:` line of the report, printed while a planned task is not delivered (it names the failed and waiting tasks alike, which a bare rerun does not: it leaves out a failed task that is still claimed)'
line_has '^[|] 4c [|] opus [|]' "session model 4c: the session plans and spawns" 'The session plans and spawns'
hasc "implement-task is also invoked by implement-backlog" '`/dev:implement-task` is also invoked by `/dev:implement-backlog`'
hasc "the small-bug route names the backlog command for several tasks" '`/dev:implement-backlog` runs them from one confirmed plan, each task that delivers'
hasc "the small-bug route gives a PR of its own to each task that delivers" 'getting a PR of its own (a branch, with no forge);'
# 4a's task gate reviews medium and high tasks, and a low task whose diff changes prose describing
# behaviour; a low task whose diff touches no such prose has the checks alone (ADR 0015)
line_has "$anchor_runbook_row_4a" "4a reviews medium and high tasks and low tasks that change behaviour prose" '(the checks, then, for `medium` and `high`, and for a `low` task whose diff changes a comment, doc, skill text or test header describing behaviour, a review on the next model up'
hase "the one review tool paragraph" '^One review tool, three tiers'
# the task review is medium and high, plus a low task whose diff changes prose describing
# behaviour, every owner repo having a check command (ADR 0015)
hasc "the runbook reviews medium and high tasks and low tasks that change behaviour prose" "task's review model, for \`medium\` and \`high\`, and for a \`low\` task whose diff changes a comment, doc, skill text or test header describing behaviour, on the standards axis alone; at the story"
lacks "the runbook's task review limited to medium and high" '(`medium` and `high` only)'
line_has '^[|] 4a [|] opus [|]' "session model 4a: the epic orchestrator session" 'The epic orchestrator session'


# stale wording
for pat in 'cross-repo task' 'per-task `pr:`' 'single orchestrator' 'one orchestrator drives'; do
  lacksf "stale wording" "$pat"
done
# session mode (ADR 0008): runbook-only retired wording is absent (section 5 sweeps the walk-up list), the mode is named
for pat in 'workspace **inbox**' 'resume from the home repo' "the home repo's story is a child"; do
  lacksf "retired wording" "$pat"
done
hasc "workspace session named" 'workspace session'
hasc "cross-repo typed at the workspace root" 'typed at the workspace root'
hasc "resume from the workspace root" 'resume from the workspace root'
hasc "inbox is the home's beads" "the home's beads"

line_lacks '^\| 4a \|' "sonnet at 4a in session-model table" sonnet

# required content
hasc "one-line flow" '/mattpocock-skills:grill-with-docs → /mattpocock-skills:to-spec → /dev:spec-to-stories → /dev:spec-to-tasks → /dev:implement-spec → /dev:close-epic'
hase "4a session model is opus" '^\| 4a \| opus'
hase "3a row" "^\\| 3a \\| \`$cmd_spec_to_stories_key\`"
hase "3b row" '^\| 3b \| `/dev:spec-to-tasks <KEY>-<n>`'
hase "1-3b session model is fable" '^\| 1–3b \| fable'
hasc "exploration notes path" "\`<repo>/$pin_notes_dir_name/<epic-id>/\`"
for need in "$cmd_implement_story" '/dev:close-story' 'story bead' 'GLOSSARY.md'; do
  hasc "runbook content" "$need"
done
# the story DAG's runbook text (ADR 0011): add mode, and the human stop's merge-then-close line
# as the skills print it; the task cut's chain refusal is retired
hasc "add mode in the runbook" "$pin_add_mode"
hasc "human-stop merge line in the runbook" "$merge_then_close"
hasc_row "printed human-stop line in the runbook" implement-spec-pins "story-closure human stop line"
lacks "chain refusal in the runbook" 'refus[a-z]*[^|]{0,60}dependency chain|dependency chain \(A depends'
hase "/mattpocock-skills:pr named (Variants)" "$pin_pr_command_re"

# /pr stays off the main line: the fenced flow block and stage 5
unchanged_file || awk -v re="$pin_pr_command_re" '/^```/{fence=!fence; next} fence && $0 ~ re {n=1} END{exit n}' "$f" || bad "/mattpocock-skills:pr in the fenced flow"
lackse "/mattpocock-skills:pr in stage 5" '^\| 5 .*'"$pin_pr_command_re"

# the stage table stays one table (rows 1..8 contiguous)
unchanged_file || awk '/^\| 1 \|/{on=1} on && !/^\|/{bad=1} /^\| 8 \|/{on=0} END{exit bad}' "$f" || bad "stage table broken by a non-row line"

fi

# ---- 3. /spec-to-stories ----
if doc 3 "/spec-to-stories" "$skills/spec-to-stories/SKILL.md"; then
hasc "the finished-story forge query is run as the orchestration doc's Forge decision says, plain first (dev-aosb)" "Following the orchestration doc, run that one forge command as the Forge decision says (plain first)"
has "frontmatter" "$pin_frontmatter_disable_model_invocation"
has "preflight pointer" "$pin_cite_preflight"
has "epic gather pointer" "$pin_cite_gather_epic_bead"
# the argument is required; recovering the epic from the conversation or the open epic list
# is retired (chezmoi-nz0)
hasc "usage line" "usage: $cmd_spec_to_stories_key|<epic-id>"
lacks "no-argument epic recovery" 'bd list --type epic --json|open epic beads|reported in the conversation'
# the orientation goes to the story bead's design field; the story cut writes nothing in an owner
# repo but beads (chezmoi-cdf, ADR 0010)
hasc "design field write" 'update <story-id> --design-file -'
hasc "orientation header line" 'Orientation from the story cut; the story body is the only contract.'
hasc "beads-only writes in owner repos" 'writes no file and runs no git write in any owner repo'
lacks "step 8 gitignore line or commit" 'chore: ignore spec notes|Gitignore step commits it|'"$pin_spec_notes_path"'|>> <owner>/\.gitignore|git -C <owner> (add|commit)'
has "no Jira comment" 'No Jira comment'
has "the design field names the other repo of a pair" "the other repo's name"
# the user's bd init in <home> is checked before any bd call lands there, and refused when it
# made no <home>/.beads (dev-zyx)
hasc "the home database check after the user's init" '`bd -C <home> where` prints `<home>/.beads`'
hasc "an aborted init in the home is refused" '`refused: bd init in <home> aborted: <error>`'
hasc "an init in the home that where does not name is refused" '`refused: bd -C <home> where names <path>, not <home>/.beads`'
has "repo-session line" 'repo session in <home>: one story, in the home repo'
has "repo-session refusal" 'refused: the spec changes <what> outside <home>; start this at the workspace root'
has "one test pointer" "$pin_cite_one_test"
has "workspace-session key warnings" 'in a workspace session'
lacks "re-sync instruction" "$pin_resync"
lacks "Jira comment step" 'addCommentToJiraIssue'
has "epic bead writes pointer" "$pin_cite_epic_bead_writes"
# the stories form a DAG detected per edge, not a pair; the cut proposes a split of a repo's
# story only for a deprecate-then-remove, the user may split for any reason (ADR 0011)
has "story DAG" "$pin_story_dag"
lacks "pair-wise dependency detection" 'for each pair of stories'
hasc "split proposed only for a deprecate-then-remove" 'only when the spec describes a deprecate-then-remove'
hasc "user split for any reason" 'split a repo'"'"'s story for any reason'
# a cut whose edges close a cycle is refused with the stories named, before any bead exists
hasc "cycle refusal" 'refused: the stories form a cycle (<repo> <story title> -> <repo> <story title> -> ...)'
hasc "cycle refused before any bead exists" 'stop before any bead exists'
hasc "cycle refused before step 7's epic bead" "that this run would create, step 7's epic bead included"
# the stories are listed, published and reported in topological order, each with one
# `## Blocked by` line per edge in both forms; the quiz and end report show every publish
lacks "pair-era dependency-first order" 'numbered list, dependency first'
hasc "topological order" 'topological order'
hasc "one blocker line per edge" 'one `## Blocked by` line per edge'
hasc "story-closure line form" 'a story-closure edge as `<repo> <story-id>`'
hasc "publish placeholder line form" 'a publish edge as `<dep repo> publish <crate> <version> (not created yet)`'
hasc "end report names each publish" 'publishes: <crate> <version> (from <current version>)'
hasc "end report names a story-closure edge" 'blocked by: <repo> <story-id>'
hasc "orientation names every edge" 'every edge of the story'
# the frontmatter says one story per PR (ADR 0011)
has "frontmatter: one story per PR" 'one story per PR, usually one per repo it changes'
# the deprecate-then-remove split's full shape, so it cannot trip its own cycle refusal: the
# removing half waits on each migrating story's closure, each migrating repo gets a second
# story bumping to the removal, and an importer's edge names the half it needs
hasc "removing half waits on the migrating stories" "the removing half waits on each migrating story's closure"
hasc "second migrating story bumps to the removal" "a second story that bumps to the removal's version"
hasc "importer names the half it needs" 'names the half it needs'
# a story waiting on a skipped story's closure is skipped too, with no invented line form
hasc "closure on a skipped story is skipped" "<repo> skipped: waits on <skipped repo>'s story"
lacks "invented closure line on a skipped story" '<story title> \(not created: no beads database\)'
# the skip cascades over closure and publish edges alike; only a story skipped for no beads
# database gets step 2's epic bead note, which is false for one skipped for waiting on it
hasc "skip cascades over both edge kinds" 'nor any story with an edge on it in turn, closure or publish'
hasc "epic bead note for a no-database skip" 'Record each story skipped for no beads database on the epic bead'
hasc "a waits-on skip is reported only" 'a story skipped for waiting on one is reported only'
lacks "epic bead note for every skipped story" 'Record each skipped story on the epic bead'
# a deploy split: the earlier story's paragraph names the deploy as its last step
hasc "deploy is the earlier story's last step" 'names the deploy as its last step'
# a cycle the user introduces at the quiz is rejected there; the skill keeps iterating
hasc "quiz cycle rejected, quiz continues" 'reject that change and keep iterating'
# the out-of-scope cases match the tracker doc's dependency section
hasc "ssh URL out of scope" 'pinned by git tag or ssh URL'
hasc "several crates in one story out of scope" 'several crates in one story'
# a feature whose stories exist enters add mode; the refusal stays only when every story is
# closed (ADR 0011)
has "add mode" "$pin_add_mode"
lacks "unconditional stories-exist refusal" 'refused: stories exist'
hasc "refusal only when every story is closed" 'refused: every story is closed'
hasc "add mode shows each story's state" 'finished, open with failed tasks, waiting'
hasc "add mode reads the failed twice: notes" 'names the `failed twice:` reason it answers'
hasc "add mode quizzes the additions only" 'quizzes the additions only'
# one forge query per story with a PR an addition touches, run as the Forge decision says, as /close-story's
hasc_row "forge query, GitHub" repo-plumbing-pins "the merge guard's GitHub query"
hasc_row "forge query, Forgejo/Gitea" repo-plumbing-pins "the merge guard's Forgejo query names the repo"
lacks "Forgejo/Gitea forge query without --repo" "$pin_tea_api_without_repo"
hasc_row "forge query runs as the Forge decision says" repo-plumbing-pins "the merge guard runs the forge query as the Forge decision says"
hasc "MERGED forces a new story on the old one's closure" 'a new story blocked on its closure and on the new publish'
hasc "MERGED reminds the close" "$pin_run_close_story"
hasc "OPEN defaults to a re-cut" '`OPEN` defaults to a re-cut'
hasc "no forge or a branch-form pr: asks the user" 'a branch-form `pr:` value asks the user'
# OPEN's re-cut marks the dependent with a PR so the task cut may re-cut it past its pr: note;
# a PR closed unmerged is refused, as /implement-story's merge guard refuses it (story review 1)
hasc "OPEN marks the dependent with a PR for a re-cut" '`recut: <dep repo> publish <crate> <version>`'
# add mode splits the dependents on the pr: note, as the task cut's refusal does: a story with a pr:
# note whose delivered tip is stale is not finished but its PR is open, so it takes the forge query
# and the recut: note, not a bare Blocked by line (dev-1b5i)
hasc "add mode's new blocker line goes straight onto a dependent with no pr: note" 'on an existing dependent with no `pr:` note'
hasc "add mode names the touched story as a story with a PR" '**A story with a PR an addition touches.**'
hasc "add mode cites the task cut's Dependents with a PR" "\`/dev:spec-to-tasks\`'s **Dependents with a PR.**"
lacksf "add mode splitting dependents on 'not finished'" 'dependent that is not finished'
lacksf "add mode's touched story named 'finished'" 'A finished story an addition touches'
hasc "a PR closed unmerged is refused" "$pin_refused_pr_closed_unmerged"
lacks "a PR closed unmerged takes OPEN's path" 'closed unmerged is not sealed|closed unmerged[^.]*takes `OPEN`'
# step 7 in add mode writes the additions and the rewritten dependent bodies, beads only
hasc "add mode publishes the additions only" 'publishes the additions only'
row_phrase implement-spec-pins "fix-up description on stdin" && hasc "open dependent's body rewritten" "update <story-id> $row_text"
hasc "add mode leaves Jira untouched" 'the Jira description is untouched'

fi

# ---- 4. /spec-to-tasks ----
if doc 4 "/spec-to-tasks" "$skills/spec-to-tasks/SKILL.md"; then
has "frontmatter" "$pin_frontmatter_disable_model_invocation"
has "no-stories refusal" 'refused: no stories'
has "spec-to-tasks Jira cloudId pointer" 'the opening Jira line'
lacks "spec-to-tasks spelling the Jira site" 'micelabs.atlassian.net'
has "every-story-cut refusal" 'refused: every story already cut'
has "every-story-cut remedy" 're-cut one with /dev:story-to-tasks <story-id>'
has "preflight pointer" "$pin_cite_preflight"
has "epic gather pointer" "$pin_cite_gather_epic_bead"
# the same argument rule as /spec-to-stories (chezmoi-nz0)
hasc "usage line" 'usage: /dev:spec-to-tasks <KEY>-<n>|<epic-id>'
lacks "no-argument epic recovery" 'ended on in the conversation|ask the user for it'
has "already cut line" '<repo> <story-id> already cut'
hasc "waiting rule pointer" 'the "Waiting" rule of `harness.md`'
has "no model override" 'no `model:` override'
has "waiting line" 'waiting on <dep repo> cut'
has "closed story line" '<repo> <story-id> closed'
has "skipped dependent gets explicit crate and version" 'Dependent: <repo>, skipped: no beads database, crate <crate>, version <version>.'
lacks "crate and version deferred to the notes" 'as the design field has them'
has "skipped dependent's crate and version read from the design field" 'design field'
lacks "owner-repo notes file" "$pin_spec_notes_path"
has "already-cut block carries What to build" '`## What to build` paragraph'
has "all-closed refusal" 'refused: every story closed'
has "closed-uncut dependency line" 'dependency story closed uncut'
has "failed publish line" '<repo> <story-id> publish failed: <reason>'
has "dependent of a failed publish line" 'waiting on <dep repo> publish'
has "dependency cut without a publish task waits" 'has no `publish <crate> <version>` child'
has "closed-uncut remedy reopens the dependency" 'bd -C <repo> reopen <id>'
has "Jira comment covers every story" 'every story of the feature that has tasks'
lacks "Jira comment limited to this run" 'tasks this run published'
lacks "re-sync instruction" "$pin_resync"
has "one test pointer" "$pin_cite_one_test"
has "epic bead writes pointer" "$pin_cite_epic_bead_writes"
lacks "story-cut procedure" 'Resolve the spec to its repos|Draft the stories|Quiz the user on the stories|Write the story-cut notes'
# the task cut cuts the story DAG (ADR 0011, chezmoi-9v4.1.8): a cycle is refused naming its
# stories; cutters run in topological waves, one per DAG level, each dependent's brief carrying
# every upstream breakdown, a story-closure edge ordering no wave; an already cut dependent of a
# new publish task is re-cut inline in the same run, so the rerun hint drops that case
has "cycle refusal names the stories" 'refused: dependency cycle ('
has "topological waves" 'topological waves'
has "one wave per DAG level" 'one wave per level of the story DAG'
has "dependent brief carries every upstream breakdown" "$dep_line"
has "story-closure edge orders no wave" 'a story-closure edge orders no wave'
has "the task cut re-cuts an already cut dependent" 're-cuts that dependent itself'
has "the re-cut adds a second bump" 'second bump'
# a skipped repo's publish line has no dependency story; the inline re-cut is keyed on the
# missing bump; a dependent with a PR is excluded at step 1, and a failed re-cut of a dependency
# that has its publish task holds no dependent back (chezmoi-9v4.1.8 review 1)
has "skipped publish line is an edge with no dependency" 'an edge with no dependency in the run'
has "re-cut keyed on the missing bump" 'has no bump child titled with that crate'
has "a dependent with a PR is excluded at step 1" 'cut failed: story with a PR (pr: note present)'
# the re-cut test keys on the pr: note, as the refusal does: a story with a pr: note whose delivered
# tip is stale is refused too, so "is not finished" no longer admits one (dev-1b5i)
has "a dependent to re-cut carries no pr: note" 'carries no `pr:` note (or carries one and its notes also carry a `recut:` line'
lacksf "a dependent to re-cut admitted as 'not finished'" 'is not finished (or is finished and its notes carry a `recut:`'
lacksf "the report line naming a finished story" 'cut failed: finished story'
has "failed re-cut with a publish task holds nothing" 'already has its publish task holds nothing'
# the task cut cites add mode's renamed heading and does not promise a PR stays open past a close (dev-1b5i)
has "the task cut cites add mode's story with a PR" '**A story with a PR an addition touches.**'
lacksf "the task cut citing add mode's retired 'finished' heading" 'A finished story an addition touches'
lacksf "the task cut's PR staying open until merged, unconditioned" 'the PR stays open until merged'
hasc "re-cut dependent also waits on a dependency without its publish" 'A dependent of the run (in the set to cut or to re-cut) with such an edge'
# a re-cut dependent that is also a dependency joins the trigger until no story joins, and no
# dependent waits on a publish the run creates; the cut-failure cascade covers only the run's
# dependencies, after the closed-uncut rule, so no story gets two report lines (review 2)
has "re-cut dependent without its publish joins the trigger" 'a dependent to re-cut without its publish task'
has "trigger applied to a fixed point" 'applied until no story joins'
has "no wait on a publish the run creates" 'and is not re-cut in this run'
has "cascade narrowed to the run's dependencies" 'a dependency of the run whose cutter failed or that was itself held back'
hasc "closed-uncut rule stands on its own" 'Nor is a dependent spawned whose dependency story is `closed` with no children'
has "re-cut line is a progress line" 'a step-1 progress line'
# a dependent with a PR that add mode marked with a recut: note is re-cut for that edge; the
# all-closed refusal gives the live reason, not the retired stories-exist one (story review 1)
has "a pr:-noted dependent is re-cut on its recut: note" 'a `recut:` line for that edge'
lacks "retired stories-exist reason" 'since stories exist'
lacks "two-wave cap or chain refusal" 'two dependency waves suffice|two suffice|at most two( dependency)? waves'
lacks "rerun hint covering an already cut dependent" 'rerun this skill for the dependent'

fi

# ---- 5. reference docs, docs/agents and skills: retired phrases ----
section "5. retired phrases"
# the files a reader meets, listed once for every sweep below: every file under the reference
# docs, docs/agents and the skills, the project CLAUDE.md, the runbook, the sequence diagrams and the
# implement-spec skill passed as $1, wherever it lives (less those LINT_UNCHANGED lists). Each
# sweep reads a file as one line (lacksw), so a phrase wrapped across a line break is caught,
# and no other section repeats one: a seeded retired phrase fails here alone.
# docs/specs keeps every list, since a spec states the change it makes
swept=$({ find "$refs" "$agents" "$skills" -type f 2>/dev/null
  printf '%s\n' "$user_claude_md" "$runbook" "$docs/SEQUENCES.md" "${1:-}"; } | grep . | sort -u | drop_unchanged)
# whole words only ("shortcut one", "cut ones" pass); "re-cut one" is the spec's wording, not the retired name
retired='(^|[^-A-Za-z0-9_])cut (one|two)([^-A-Za-z0-9_]|$)|<spec-slug>|story-cut\.md|[Ss]tory [Pp]lumbing'
# Session mode (ADR 0008): the walk-up wording.
walkup='nearest ancestor|walking up|walk up|one level up|the home repo included|the workspace root included|no repos\.yaml above|workspace inbox|workspace'\''s inbox|home repo <home repo>'
# The story-DAG wording (ADR 0011): one story per repo (now one per PR), the keyed branch
# feat/<key>-<n> (now feat/<story-id>), chains out of scope and the one text blocker (now a
# DAG), and the two-wave cap (now topological waves).
retired_dag="one story per repo|feat/<key>-<n>|$pin_chains_out_of_scope|only text blocker|two waves suffice"
# the Tier gates' retired two-gate wording (dev-1xf.1.4): the Evidence run, the later
# run that reviews a fix, the third-round wording and the second-red stall
retired_loop='evidence run|a later run reviews the fix|a third round of either kind|a second red'
# the gate with no check command (ADR 0015): every owner repo has a check target, so no doc names
# a review-only gate or a repo, task or gate without a check command
retired_gate='review-only|no check command|with(out)? a check command'
# a forge command runs plainly first and is rerun with the sandbox disabled only when it fails with the
# forge CLI's config error or a sandbox denial, a rule the orchestration doc's Forge decision states once
# and the rest cite (dev-aosb): no doc tells an agent to disable the sandbox for a simple forge command up
# front, a compound or $(...) call wrapping one included: a forge call the plugin repeats lives in a
# script, such as the forge-wait script of Delivery step 4 (dev-bveq)
retired_forge_sandbox='the mode the Forge decision.s proof|run in that same mode|run each forge command with the sandbox disabled|run the one forge command with the sandbox disabled|forge command of this step run with the sandbox disabled|with the sandbox disabled as every forge command is|push runs with the sandbox disabled|with the sandbox disabled, as the push is|run with the sandbox disabled, as `/dev:close-story`|with the sandbox disabled, as forge commands do|Run that one forge command with the sandbox disabled'
# a rule that moved to harness.md (dev-9k5.1.2) cited at the orchestration doc, doc first as "the
# orchestration doc's Worktrees", "the orchestration doc's worktree fallback", "the orchestration doc's Scratch space says
# (Literal paths)" or "(`orchestration.md`, Commits)", or rule first as 'the "Waiting" rule of
# `orchestration.md`'; the worktree fallback moved too, so the orchestration doc holds no fallback (dev-zra)
moved_names="($rule_waiting|$rule_idle|$rule_commits|$rule_cut_off|worktrees|hand-rolled|fallback|$rule_literal_paths|$rule_tmpdir|diff two files|python's cache line|recursive deletes|shell commands)"
# a database gate that tests only that .beads/ exists (dev-e87): as the shell test, as a missing
# <x>/.beads, or as a repo "with `.beads/`"; the gates cite the tracker doc's "Has a database" rule
beads_gate='test -d [^ ]*/\.beads|`<[a-z ]+>/\.beads` (is )?missing|no `<[a-z ]+>/\.beads`|with (no )?`\.beads/`'
moved_rule='(orchestration doc|orchestration\.md)`?(, |'\''s (([a-z-]+ ){1,3}says \(|scratch space \(|[a-z-]+ )?)'"$moved_names"'([^a-z]|$)|'"$moved_names"'"?( rule)? (of|in) (the )?`?(orchestration doc|orchestration\.md)'
# the task tier as a skill (INFRA-37): one route per unit. No doc names a flat epic, the small-bug
# path, the two upstream skills it replaces or the rejected chore names (never the bare word
# chore, which the gitignore commit subject's `chore:` type uses)
retired_route='flat[ -](epics?|shape)|small[ -]bug path|mattpocock-skills:implement([^-a-z]|$)|(^|[^-a-z])to-tickets([^-a-z]|$)|implement-chore|chore orchestrator|chore/'
# no skill cites another skill's step number: steps renumber, so a citation like "/dev:close-story
# step 4" goes stale without a failing test; it names the rule by its section or the orchestration doc
# instead (dev-0ohl). A skill's own steps are its own to cite, so a file under the skills dir is
# swept for every skill but its own; a doc under references/ or docs/agents is no skill's, so it
# is swept for every skill (dev-90up). The name ends at a boundary (setup is not setup-repo), and the sweep
# reads "dev:<skill> step N" in that order only: a "step N of /dev:<skill>" citation is not
# caught. The match ignores case ("Step 4" fails). A "step" ending one line with "N. " opening a list item on the next is not
# caught either: the join puts two spaces at a block start, which the pattern's one space misses.
skill_names='|'
for given in "$skills"/*/; do
  given=${given%/}
  [ -d "$given" ] && skill_names+="${given##*/}|"
done
while IFS= read -r f; do
  case $f in
    "$skills"/*/*)
      own=${f#"$skills"/}; own=${own%%/*}
      others=${skill_names//|$own|/|}; others=${others#|}; others=${others%|}
      [ -z "$others" ] || lacksw "another skill's step number cited in $f (name the rule by its section or the orchestration doc)" "dev:($others)([^a-z -][^ ]*)? steps? [0-9]" ;;
    "$refs"/*|"$agents"/*)
      # a reference doc is no skill, so it cites every skill by rule name, never by step (dev-90up)
      all=${skill_names#|}; all=${all%|}
      [ -z "$all" ] || lacksw "another skill's step number cited in $f (name the rule by its section or bold name)" "dev:($all)([^a-z -][^ ]*)? steps? [0-9]" ;;
  esac
  # the Worktree command makes, removes and prunes the workflow's worktrees, so no swept doc
  # spells git's own commands for it (dev-god2)
  lacksw "git's own worktree add, remove or prune in $f" 'git( -C [^ `]+)? worktree (add|remove|prune)'
  # the Land script and the stray-commit script own the landing's merge of a task branch and the
  # stray-commit git log (ADR 0017), so no skill doc types either inline; a code span only (the
  # pattern opens on a backtick), "<task branch>" spelled with a space or a hyphen, and
  # "merge-base" or "merge --abort" is no landing merge. Only a file under the skills dir is
  # swept, the task banning the commands from skill docs alone (dev-skn5.1.5)
  case $f in
    "$skills"/*)
      lacksw "an inline landing merge in $f" '`git( -C [^ `]+)? merge [^`]*<task[ -]branch>'
      lacksw "the inline stray-commit git log in $f" '`git( -C [^ `]+)? log [^`]*<branch>\.\.<task[ -]branch>' ;;
  esac
  lacksw "retired phrase in $f" "$retired"
  # no foreground spawn instruction: an Agent call returns at once whatever run_in_background
  # says, so the skills and the reference docs point at the waiting rule instead (chezmoi-p4q)
  lacksw "foreground spawn instruction in $f" 'run_in_background: false'
  lacksw "retired walk-up wording in $f" "$walkup"
  lacksw "retired story-DAG wording in $f" "$retired_dag"
  lacksw "retired two-gate wording in $f" "$retired_loop"
  lacksw "retired forge sandbox-disable wording in $f" "$retired_forge_sandbox"
  lacksw "retired review-only gate wording in $f" "$retired_gate"
  # the retired vocabulary (dev-9k5.1.11): the epic, task and landing roles, the built-in
  # review by name, the review marker, the lint command and the test seams as checks
  retired_row_names
  lacksw "the retired review marker in $f" 'review markers?'
  lacksw "the retired lint command in $f" 'the lint command'
  lacksw "the retired test seams as checks in $f" 'test seams? as (the )?checks?'
  lacksw "a moved harness rule cited at the orchestration doc in $f" "$moved_rule"
  # bd init does take -C but lands on an ancestor's database through it, so the docs cite the
  # tracker doc's "First time in a repo" for why it runs from the repo instead (dev-zyx)
  lacksw "the retired bd init -C wording in $f" 'cannot take `-C`'
  # a .beads/ that bd where does not resolve to is no database, so a gate on the directory alone
  # lets a rerun file into the database bd climbs to (dev-e87)
  lacksw "an existence-only beads database gate in $f" "$beads_gate"
  # the story tier lands each reviewed task branch serially, one per report, so the task
  # orchestrator's wait on the owner checkout's lock and its index.lock probe are gone
  # (dev-b8d.1.4)
  lacksw "the retired lock wait in $f" 'lock wait|index\.lock|under the lock'
  # one route per unit (INFRA-37): a standalone task goes to /dev:implement-task, an epic bead
  # with a non-story child is refused as malformed, and the upstream skills are not named
  lacksw "a retired route (flat epic or shape, small-bug path, upstream skill or chore name) in $f" "$retired_route"
  # the check record's name is the orchestration doc's Check record script (dev-3c97): a skill that says
  # "Check record call", the compound command's name the script replaced, fails here
  lacksw "the retired Check record call name in $f" 'Check record call'
done <<<"$swept"
# the root glossary lists the retired vocabulary under _Avoid_ (and docs/adr/ keeps its
# historical sense as a frozen record), so only the two-gate wording is swept there
f=$glossary_md
lacksw "retired two-gate wording in $f" "$retired_loop"
lacksw "retired review-only gate wording in $f" "$retired_gate"
hasc "the glossary's finished story names the delivered-tip condition (dev-1b5i)" 'last `delivered:` note names the current tip of'
hasc "the glossary defines a story with a PR (dev-1b5i)" '**Story with a PR**:'
# each gate is named at its tier, the forge gate beside them, and a check run apart from a
# check; the retired names are only _Avoid_ phrases now (dev-p0sh)
for term in Tier Complexity Check 'Check run' Gate 'Task gate' 'Story gate' 'Epic gate' 'Forge gate'; do
  hasc "the glossary defines $term (dev-p0sh)" "**$term**:"
done
lacksf "the glossary's retired Check gate entry (dev-p0sh)" '**Check gate**:'
lacksf "the glossary's retired Forge-check wait entry (dev-p0sh)" '**Forge-check wait**:'

# the finished-story test has one definition, the glossary's entry, and every copy of it that a
# skill, reference doc or runbook keeps holds each clause of it: the settled children (closed, or
# ready-for-human, needs-triage or wontfix), the pr: note with no checks red: line after it, the
# delivered tip, a story with no delivered: note, and a delivered: line with no branch: note or an
# unresolvable branch (dev-tvki). Each row is a file and its wording of the delivered-tip clause, the
# no-delivered: clause, the closed-or-ready-for-human clause and the pr: clause; the no-branch clause
# reads the same in every copy. A row for a file that is missing fails, as hasc does for any file.
# Each phrase is pinned within one line, so a copy keeps a clause's wording on one line (a rewrap that
# splits it turns the pin red). A row's optional anchor limits the needs-triage/wontfix clause to the
# line that opens the test, for a file that says the same words elsewhere.
pin_no_branch='a `delivered:` line with no `branch:` note, or one whose branch does not resolve locally, names no current tip, so the story is not finished'
finished_story_clauses() { # <file> <settled phrase> <pr phrase> <tip phrase> <no-delivered phrase> [<anchor of the test's line>]
  f=$1
  hasc "the finished story in $f counts a child that is closed or carries ready-for-human as settled (dev-tvki)" "$2"
  if [ -n "${6:-}" ]; then
    line_has "$6" "the finished story in $f counts a child with needs-triage or wontfix as settled (dev-tvki)" "$pin_needs_triage_wontfix"
  else
    hasc "the finished story in $f counts a child with needs-triage or wontfix as settled (dev-tvki)" "$pin_needs_triage_wontfix"
  fi
  hasc "the finished story in $f has the pr: note with no checks red: line after it (dev-tvki)" "$3"
  hasc "the finished story in $f has its last delivered: note naming the current tip (dev-tvki)" "$4"
  hasc "the finished story in $f counts a story with no delivered: note (dev-tvki)" "$5"
  hasc "the finished story in $f has no current tip with no branch: note or an unresolvable branch (dev-tvki)" "$pin_no_branch"
}
finished_story_clauses "$glossary_md" 'children are all `closed` or carry `ready-for-human`,' 'whose `pr:` note exists with no `checks red:` line after it' 'names the current tip of' 'a story with no `delivered:` note counts'
finished_story_clauses "$skills/implement-spec/SKILL.md" 'is `closed` or carries `ready-for-human`,' 'a `pr:` line with no `checks red:` line after it' "names the branch's current tip" 'when they carry a `delivered:` line'
finished_story_clauses "$skills/implement-story/SKILL.md" '**finished** (`${CLAUDE_PLUGIN_ROOT}/GLOSSARY.md`) when every child is `closed` or carries `ready-for-human`,' 'a `pr:` line with no `checks red:` line after it' "names the branch's current tip" 'when it carries a `delivered:` line' 'A story is \*\*finished\*\*'
finished_story_clauses "$skills/workflow/SKILL.md" 'is `closed` or carries `ready-for-human`,' 'a `pr:` line with no `checks red:` line after it' "names the current tip of the \`branch:\` note's branch" 'when they hold a `delivered:` line'
finished_story_clauses "$refs/orchestration.md" 'is `closed` or carries `ready-for-human`,' 'its `pr:` note exists (no `checks red:` line after it)' "naming the branch's current tip" 'no `delivered:` note counts'
finished_story_clauses "$docs/WORKFLOW.md" 'is `closed` or carries `ready-for-human`,' 'its `pr:` note exists (no `checks red:` line after it)' "names the branch's current tip" 'no `delivered:` note counts'

# the docs ship in the plugin: no path into the old dotfiles deployment (~/.claude/docs,
# ~/.claude/hooks), a deployed copy of the reference docs (~/.claude/references) or the chezmoi
# source remains in any doc under docs/, references/, docs/agents, the skills, the project
# CLAUDE.md or the runbook, spelled ~/, $HOME/ or ${HOME}/ (INFRA-30)
deployed='(~|\$HOME|\$\{HOME\})/(\.claude/docs|\.claude/references|\.claude/hooks|\.local/share/chezmoi)'
# sweep_files [find args]: the docs under docs/ (docs/agents among them; the find args prune it),
# the reference docs, the skills, the project CLAUDE.md and the runbook, one path per line
sweep_files() {
  find "$docs" -type f -name '*.md' "$@" 2>/dev/null
  find "$refs" "$skills" -type f 2>/dev/null
  echo "$user_claude_md"; echo "$runbook"
}
while IFS= read -r f; do
  lacks "dotfiles deployment path in $f" "$deployed"
done < <(sweep_files | grep . | sort -u | drop_unchanged)

# the plugin assumes no dotfiles tool: no skill or reference doc runs chezmoi, so a mention reads as
# an example (dev-a6ds). The pin catches two instruction forms, any subcommand: a backticked
# `chezmoi <word>` and "run/runs/running/use chezmoi <word>". Its limit: an instruction in other
# words ("have chezmoi apply it") or a bare unbackticked `chezmoi <word>` slips past, which keeps
# descriptive prose ("chezmoi applies it", "a tool such as chezmoi") from false-failing.
chezmoi_cmd='`chezmoi [a-z]|(^|[^a-z])(run|runs|running|use|uses|using) chezmoi [a-z]'
while IFS= read -r f; do
  lacks "chezmoi command in $f (a dotfiles tool is an example, never a step)" "$chezmoi_cmd"
done < <({ find "$refs" "$skills" -type f 2>/dev/null; } | grep . | sort -u | drop_unchanged)

# the three reference docs live in references/, so no skill or doc names one under the old
# docs/agents/ folder; domain.md and triage-labels.md stay there and pass. The accepted ADRs and the
# past specs keep their old paths, so docs/adr and docs/specs are not swept. The hooks and the
# README are swept too (dev-7mkq.1.3, INFRA-45)
old_folder='docs/agents/(orchestration|harness|issue-tracker)([^-A-Za-z0-9_]|$)'
while IFS= read -r f; do
  [ -f "$f" ] || continue
  lacks "reference doc under the old folder in $f (it lives in references/)" "$old_folder"
done < <({ sweep_files ! -path "$docs/adr/*" ! -path "$docs/specs/*"
  find "$hooks" -type f 2>/dev/null; echo "$glossary_md"; echo "$readme_md"; } | grep . | sort -u | drop_unchanged)

# ---- 6. shared rules the skills point at ----
if doc 6 "orchestration rules" "$refs/orchestration.md"; then
lacks "a foreground spawn" "$pin_retired_foreground_spawn"
hasc "preflight section" '## Working-directory preflight'
# a fixture case whose brief needs agent levels below its runner is owed, not run at the task gate
# (dev-hscs, INFRA-52); the one full statement is the Owed run paragraph, which the skills cite
line_has '^At the task tier, a fixture case' "an owed case is the exception to the task gate's live run" 'is the exception: it is owed, not run (Owed run, below)'
hasc "an owed run is triggered by the need for agent levels below its runner alone" 'The trigger is that need alone, wider than'
hasc "an owed run cites the harness doc's Agent depth" 'Agent depth), so an agent it spawns may lack the levels'
hasc "a case that spawns no agent is run at the gate" 'spawns no agent passes with no Agent tool, needs no levels, and is run at the gate'
hasc "an owed run is no blocking finding" 'with no assert record, so no blocking finding (dev-hscs)'
hasc "an owed run is a task note" '`owed <script>:<case>:'
hasc "the task orchestrator's report line ends with the owed cases" 'ends its report line with'
hasc "an owed run is unsettled until an assert pass or final fail note" 'An owed run is **unsettled** while its task has no later `assert <script>:<case>: pass`'
hasc "an owed run's final fail note settles it" 'or `assert <script>:<case>: fail, final` note; the gate'"'"'s own `assert <case>:` note names'
# a branch the remote no longer has (a merge deleted it) is told from a real fetch error by ls-remote:
# the first runs at the last delivered: tip, the second leaves the run owed for the next one (dev-hscs)
hasc "an owed run's tip is told gone from a fetch error by ls-remote" 'With an `origin`, `git -C <owner> ls-remote'
hasc "an owed run's absent remote branch reads as gone" 'it exits 0 with no output when the remote has no'
hasc "an owed run's real fetch error leaves it owed for the next run" 'leaves the state `owed` for the next run'
hasc "an owed run's failed fetch after a good ls-remote leaves it owed" 'a `git fetch` that then fails'
hasc "an owed run's note may read fail, final" '`assert <script>:<case>: <pass, fail or fail, final>`'
hasc "a gone branch runs at the last delivered: tip, never a stale local or remote-tracking ref" 'never at a local or remote-tracking `<branch>` left'
hasc "an owed run's worktree is made by the Worktree command (dev-god2)" '`workflow-worktree add <owner> owed <task-id> <tip SHA>`'
hasc "an owed run's worktree is removed by the Worktree command (dev-god2)" '`workflow-worktree remove <owner> <owner>/.worktrees/owed-<task-id>`'
hasc "a fix settles a failed owed run only while the PR is open (with no forge, while its branch exists)" 'PR'"'"'s branch while the PR is open (with no forge, while the branch exists). A `fail` is'
hasc "a fail is final unless the PR is open, a PR closed unmerged included" '**final** otherwise, the Merge guard'"'"'s forge query telling the PR state'
hasc "a typed implement-task settles a fail by a fix while the PR is open (with no forge, while its branch exists)" '`fail` with a later `pass` while the PR is open (with no forge, while the branch'
hasc "a tier reads the unsettled owed runs on a rerun that finds the unit delivered" 'only from the reports, after its delivery and also when it finds the unit already'
hasc "an epic-level stage's beads-only rule excepts an owed run's worktree" 'owed run the epic orchestrator'"'"'s session carries out (Owed run): its seed'
hasc "each tier repeats an owed run on an owed: line" 'It repeats each on an `owed:` line of its report block'
hasc "the top-level session carries out each owed run" 'The top-level session carries out each one, after the delivery and before it reports the'
hasc "a spawned run leaves the state owed" 'cannot, nor can a top-level session with no Agent tool: the state stays `owed`'
hasc "an owed run runs at the delivered branch's tip as it stands" 'The run is at the tip of the delivered branch as it stands when the run starts'
hasc "an owed run is always in the detached owed-<task-id> worktree, never the owner checkout" 'The run is always in a worktree detached at that tip, in every session and never in the'
hasc "a leftover owed worktree is removed first and shared by the task's cases" 'One already there, a cut-off run'"'"'s, is removed first; the task'"'"'s owed cases share it'
hasc "a standalone task's unsettled owed run is carried out by a typed implement-task" 'A standalone task'"'"'s run left `owed` or `fail` is carried out by the typed'
hasc "a bare backlog rerun does not carry out an owed run" '`/dev:implement-backlog` rerun does not: it skips a closed task, except'
hasc "an owed run keeps its assert output" '`<owner>/.tmp/checks/<tree>/assert-<script>-<case>`, notes'
hasc "an owed run is the exception to ADR 0010 and ADR 0019" "to the epic-level stages' beads-only rule (ADR 0010) and to the backlog session's"
hasc "a failed owed run is a failed: line" 'A `fail` is also a `failed:` line, `failed: <task-id> owed <script>:<case>: assert'
hasc "the PR body's Owed runs line is not edited after the run" 'is written before the run and not edited after it: the note and'
line_has '^3\. \*\*PR body\.\*\*' "the PR body lists each unsettled owed run, so a delivery does not hide it" 'an **Owed runs** line for each unsettled owed run of the delivered tasks'
has "preflight remedy" "$pin_add_dir_remedy"
# the typed implement command is the authority to push and open the PR, so the push is a step
# of the run, with a failed: line when it is refused (ADR 0009, chezmoi-g61)
hasc "delivery authority rule" "$head_delivery_authority"
# /dev:implement-task is typed to deliver a PR too (dev-b8d.1.6 review 2)
para_has "$head_delivery_authority" "/dev:implement-task is typed to deliver a PR" 'and `/dev:implement-task` are typed to deliver a PR'
para_has "$head_delivery_authority" "a confirmed backlog plan authorises every task's PR" 'authorises the push and the PR of every task that invocation starts'
# the paragraph and the ## Delivery section are named apart, so a citation names one of them
lacksf "a paragraph named like the Delivery section" '**Delivery.**'
lacks "profile-gated push in the orchestration doc" "$pin_profile_gated_push"
# the epic-level stages reach an owner repo only through its beads database; files, .gitignore
# and commits there are the story orchestrator's (chezmoi-cdf, ADR 0010)
hasc "beads-only principle for the epic-level stages" 'only through its beads database'
lacks "the story cut commits the /.spec-notes/ line" 'The story cut commits'
# a task whose runner ended without closing it keeps its claim and bd ready omits it, so the
# story orchestrator unclaims it; a human does so only when the orchestrator could not (chezmoi-jvc)
hasc "frontier unclaim rule" '**Unclaim.**'
# the frontier admits only ready-for-agent tasks, not merely those without ready-for-human,
# so a `needs-triage` bead filed under a story never gets a runner (chezmoi-wgi)
hasc "frontier admits ready-for-agent only" 'it is labelled `ready-for-agent`'
lacks "frontier keyed on ready-for-human alone" 'it is not labelled `ready-for-human`'
hasc "finished story tolerates untriaged children" "$pin_needs_triage_wontfix"
# the orchestration doc's resume sentence names a second resumed agent, as the harness doc's Cut-off
# agents rule does; this pin reads this doc alone (dev-kp1p)
hasc "orchestration doc: the resume sentence names the backlog's implement-task agent" "only a cut-off story orchestrator it spawned (for the backlog orchestrator, an agent running"
lacks "orchestration doc: the old resume sentence is gone" 'only a cut-off story orchestrator it spawned. A child'
para_has '**Gitignore.**' "/.tmp/ among the Gitignore rule's entries" '`/.tmp/`'
# the reference docs ship in the plugin, so a brief reaches them through the plugin root: resolved
# once per session from the harness's variable and spelled as an absolute path in every brief,
# the TMPDIR rule's pattern (INFRA-30)
hasc "Plugin root rule" "$head_plugin_root"
para_has "$head_plugin_root" "the harness's plugin-root variable" "$pin_plugin_root_variable"
para_has "$head_plugin_root" "resolved once per session" 'once per session'
para_has "$head_plugin_root" "the orchestration doc path spelled literally in every brief" '<plugin root>/references/'
para_has "$head_plugin_root" "spelled out in every brief" 'every brief'
# a reviewer tags every finding blocking or minor and ends on a verdict line; a round with no
# blocking findings is clean; every fix-up, red or blocking, spends the tier gate's budget. The
# rule is stated once here; the runner brief and the story review point at it (chezmoi-49k)
hasc "Review verdict rule" "$head_review_verdict"
para_has "$head_review_verdict" "the clean verdict line" "$pin_verdict_clean"
para_has "$head_review_verdict" "the blocking verdict line" "$pin_verdict_blocking"
para_has "$head_review_verdict" "the blocking-or-minor tags" "$pin_blocking_or_minor"
para_has "$head_review_verdict" "a round with no blocking findings is clean" 'no blocking findings is **clean**'
para_has "$head_review_verdict" "the low task's standards reviewer has narrower blocking cases" "the \`low\` task's standards reviewer (Tier gates) has narrower blocking cases"
para_has "$head_review_verdict" "every fix-up, red or blocking, spends the loop's budget" "Every fix-up, red or blocking, spends the loop's budget"
# no minor is dropped (dev-a9a): a blocking round's fix-up fixes its in-scope minors and names
# what it left, and every minor still unfixed when the unit lands or fails goes to the inbox
para_has "$head_review_verdict" "a blocking round's in-scope minors go to its fix-up" "those in the unit's scope go to its fix-up"
para_has "$head_review_verdict" "a fix-up's report names each minor it fixed and left unfixed" "report names each minor it fixed and each"
para_has "$head_review_verdict" "the epic tier sends every round's minors to the inbox" "every round's minors go to the inbox at once"
para_has "$head_review_verdict" "every minor unfixed when the unit lands or fails goes to the inbox" 'every minor still unfixed when the unit lands or fails goes to the inbox'
para_has "$head_review_verdict" "a fixed claim the fix-up's diff does not bear out counts unfixed" 'whose named file and line the fix-up'"'"'s diff does not touch counts as unfixed'
para_has "$head_review_verdict" "a fanned-out reviewer reports once, after every sub-agent has" 'waits, by ending its turn, until every one of them has reported'
para_has "$head_review_verdict" "a fanned-out reviewer sends one whole-review report, and no orchestrator acts on a partial verdict" 'whose verdict covers the whole review; no orchestrator acts on a partial verdict'
# the model (dev-9k5.1.3): one loop run at three tiers, stated once as its sentence and a table
# whose rows give each tier its parameters; each row pinned on its own line, so a cell kept
# elsewhere in the doc cannot stand in
hasc "the loop sentence" 'claim a unit, have a subagent build it, check it, review it, send a failure to a fresh fix-up or land it at the tier above, and report one line'
line_has '^[|] Tier [|]' "the table's header names every parameter" '| Orchestrator | Builds | Checks | Review spec axis | Review standards axis | Reviewer and model | Fix-up | Lands by | Exits when | Budget |'
row='^[|] [*][*]Task[*][*] [|]'
line_has "$row" "task tier: the task orchestrator" '| task orchestrator |'
line_has "$row" "task tier: one implementer in a worktree" '| one implementer in a worktree |'
line_has "$row" "task tier: the task's body as spec" "| the task's body |"
line_has "$row" "task tier: the task diff as standards" '| the task diff |'
line_has "$row" "task tier: both axes at the review model, at low the standards axis alone for changed prose" "| both axes, at the task's review model; at \`low\`, the standards axis alone at \`sonnet\`, only for a diff that changes a comment, doc, skill text or test header describing behaviour (Tier gates) |"
# the task tier reports its reviewed branch and the story tier merges it, the resolution cap
# moving with the landing to the story tier (dev-b8d.1.4)
line_has "$row" "task tier: lands by reporting its reviewed branch for the story orchestrator to merge" '| reports its reviewed branch, which the story orchestrator merges |'
line_has "$row" "task tier: a fix-up by pointer brief, same worktree" '| an implementer by pointer brief, same worktree |'
line_has "$row" "task tier: three fix-ups" '| three fix-ups |'
line_lacks "$row" "task tier: a conflict resolution budget" "$pin_conflict_resolutions"
row='^[|] [*][*]Story[*][*] [|]'
line_has "$row" "story tier: the story orchestrator" '| story orchestrator |'
line_has "$row" "story tier: task orchestrators over the frontier" '| task orchestrators in parallel over the frontier |'
line_has "$row" "story tier: the story's body as spec" "| the story's body |"
line_has "$row" "story tier: what entered since as standards" "what entered since the last standards review: $pin_conflict_resolutions, cross-task coherence and the story gate's fix-up commits"
line_has "$row" "story tier: both axes at the review model of the story's max complexity" "| both axes, at the review model of the story's max complexity |"
line_has "$row" "story tier: a fix-up by pointer brief in a fix-up worktree" '| an implementer by pointer brief in a fix-up worktree |'
line_has "$row" "story tier: lands by merging each reviewed task branch, then a push, the PR a draft" '| merges each reviewed task branch after the stray-commit check; push, the PR staying a draft |'
line_has "$row" "story tier: three fix-ups and three conflict resolutions per landing" "| three fix-ups; $pin_conflict_resolutions_per_landing |"
row='^[|] [*][*]Epic[*][*] [|]'
line_has "$row" "epic tier: the epic orchestrator" '| epic orchestrator |'
line_has "$row" "epic tier: story orchestrators over the frontier" '| story orchestrators in parallel over the frontier |'
line_has "$row" "epic tier: the check command as the forge runs it" "$pin_cell_check_command as the forge runs it |"
row_phrase implement-spec-pins "epic review spec axis" && line_has "$row" "epic tier: the Jira Epic's spec" "| $row_text |"
line_has "$row" "epic tier: no standards axis" '| none, the axis is skipped |'
row_phrase implement-spec-pins "epic review model" && line_has "$row" "epic tier: the spec axis only at the review model of the epic's max complexity" "| the spec axis only, at $row_text |"
line_has "$row" "epic tier: findings filed as tasks, the story re-run in add mode" '| findings filed as `ready-for-agent` tasks under the story, that story re-run in add mode |'
line_has "$row" "epic tier: the PR marked ready, the human merges" 'the PR marked ready, the human merges'
row_phrase implement-spec-pins "fix-up budget" && line_has "$row" "epic tier: three per story" "| $row_text |" && epic_tier_budget=$row_text
for r in Task Story Epic; do
  line_has "^[|] [*][*]$r[*][*] [|]" "$r row: the check command" "$pin_cell_check_command"
  line_has "^[|] [*][*]$r[*][*] [|]" "$r row: the one exit" '| the checks green on the tip the review called clean |'
done
# the two scoping rules: what a review reads at a row, and which trees a row checks
hasc "review scoping rule" "$head_review_scope"
para_has "$head_review_scope" "the spec axis takes the tier's own unit" "The spec axis takes the tier's own unit"
para_has "$head_review_scope" "the standards axis reads what entered since" 'The standards axis reviews what entered since the last standards review'
para_has "$head_review_scope" "the review scope's why is ADR 0014" 'ADR 0014 in the plugin repo'
para_has "$head_review_scope" "the story tier's standards axis takes the gate's fix-up commits" "the story gate's own fix-up commits"
# the orchestration doc's account of the briefs names both rules folders in the briefs' words, and
# leaves the epic tier's review without standards (ADR 0018, dev-7mkq.1.6)
hasc "standards scoping rule" "$head_standards_scope"
para_has "$head_standards_scope" "every implementer brief at the task and story tiers names both rules folders" "Every implementer brief at the task tier and the story tier, a fix-up's and a conflict resolution's included, reads $standards_implementer"
para_has "$head_standards_scope" "every standards reviewer brief at the task and story tiers names both rules folders and the breach form" "The standards axis of the review at those tiers is read against $standards_reviewer"
para_has "$head_standards_scope" "the epic tier's review names no standards" "The epic tier's review names no standards"
hasc "check scoping rule" "$head_check_scope"
para_has "$head_check_scope" "every tree is checked once" "$pin_every_tree_checked_once"
# only a green record lets a later agent skip the run; a red one is checked again, so a flaky or
# environmental red never sticks to its tree (dev-6qi)
para_has "$head_check_scope" "a tree with a green check record counts as checked" 'a tree with a green check record (`exit=0`) counts as checked'
para_has "$head_check_scope" "a red check record is checked again" 'A red record skips nothing'
lacks "a red check record counted as checked" 'a tree with a check record counts as checked'
para_has "$head_tier_gates" "a pass skips the check only on a green record" 'unless its tree has a green record'
para_has "$head_check_record" "a red record's tree is checked again" 'one with a red record checks it again'
# a fix-up that commits nothing leaves its tree red-recorded, so the checks rerun on it rather
# than a flaky red's record spending the whole budget, and the fix-up still counts (dev-vnf)
para_has "$head_tier_gates" "a fix-up that commits nothing reruns the checks" 'so the checks rerun on the unchanged tree'
para_has "$head_tier_gates" "a fix-up that commits nothing still spends the budget" 'A fix-up that commits nothing still spends the budget'
para_has "$head_check_scope" "a fix-up that commits nothing has its tree checked again" 'after a red, a fix-up that commits nothing leaves it red-recorded'
para_has "$head_tier_gates" "a fix-up that commits nothing after a blocking verdict is reviewed again" 'After a blocking verdict the unchanged tree keeps its green record'
lacks "a fix-up that commits nothing re-reading the red record" 'a fix-up that commits nothing re-reads the red record'
# a landing's conflict resolutions are capped per landing, apart from the fix-up budget, the
# fourth conflict failing the task (dev-6qi)
para_has "$head_landing_a_task" "a landing takes at most three conflict resolutions" "A landing takes at most three $pin_conflict_resolutions"
para_has "$head_landing_a_task" "the resolution cap is apart from the fix-up budget" 'apart from the fix-up budget'
para_has "$head_landing_a_task" "the fourth conflict fails the task" 'the fourth conflict ends the task `failed`'
# the landing is the story tier's: the task orchestrator reports a reviewed branch and never
# touches the owner checkout, the story orchestrator merges it serially with no lock, checks a
# resolved tree, and a red there fails the landing with the retry entering at the gate (dev-b8d.1.4)
para_has "$head_landing_a_task" "the story tier lands" "$pin_story_tier_lands"
para_has "$head_landing_a_task" "the task orchestrator never touches the owner checkout" 'never touches the owner checkout'
para_has "$head_landing_a_task" "landings are serial with no lock" 'Landings are serial, one per report, so no lock is'
para_has "$head_landing_a_task" "the resolved tree is checked with the Check record script" 'checks the resolved tree'
para_has "$head_landing_a_task" "a red on a resolved tree fails the landing" "\`$pin_failed_red_after_conflict\`"
para_has "$head_landing_a_task" "the retry enters at the gate on the resolved branch" "$pin_retry_at_gate_on_resolved_branch"
para_has "$head_landing_a_task" "a landing closes the task" "$pin_landing_closes_task"
para_has "$head_landing_a_task" "the story gate's fix-ups land by the same procedure" "fix-up branches land by the same procedure"
para_has "$head_check_scope" "a changed tree is checked again" 'changes the tree, so it is checked again'
# the six trust rules, a closed list
hasc "trust rule 1: reviewer on the next model up" '1. The reviewer runs on the next model up from the implementer'
hasc "trust rule 2: a fresh fix-up, never a message back" "2. A fix-up is a fresh implementer in the unit's worktree, never a message back"
hasc "trust rule 3: an implementer's own check runs never count" "3. An implementer's own check runs never count"
hasc "trust rule 4: the stray-commit check before every merge and push" '4. The stray-commit check runs before every merge and every push'
hasc "trust rule 5: only ready-for-agent tasks are claimed" '5. Only `ready-for-agent` tasks are claimed'
hasc "trust rule 6: the typed command authorises delivery" '6. The typed command authorises delivery'
hasc "the trust rules are a closed list" 'The list is closed: a rule that wants to join needs an ADR'
# one check command, make check, every owner repo having the target and a story run failing in
# a repo without it (ADR 0015); the check record keyed by tree SHA, written only by an
# orchestrator, the delivered tip's record the PR's Evidence
hasc "Check command rule" "$head_check_command"
para_has "$head_check_command" "make check is the one check command" 'One command per owner repo, `make check`'
# the pin of the make check row, named here so a reader sees it: the row's `check` target (its own row
# check holds the orchestration doc to the row, so a reword of the row fails there)
pin_check_target='every owner repo has a `check`'
para_has "$head_check_command" "every owner repo has a check target" "$pin_check_target"
para_has "$head_check_command" "a story run with no check target fails" 'with `failed: no check target`'
# the ci extension rule (ADR 0015's amendment), stated once: the gate, the extension's shape, never
# a subset, and setup-repo writes none
para_has "$head_check_command" "make check is the gate in every repo and the forge runs it" '`make check` is the gate in every repo and the forge runs it'
para_has "$head_check_command" "a ci target extends check with forge-only steps and the workflow runs make ci" 'whose first prerequisite is `check` plus those steps, and its workflow then runs `make ci`'
para_has "$head_check_command" "ci is never a subset of check" '`ci` is never a subset of `check`'
para_has "$head_check_command" "no other repo has a ci target and setup-repo writes none" 'No other repo has a `ci` target, and `/dev:setup-repo` writes none'
hasc "Check record rule" "$head_check_record"
para_has "$head_check_record" "keyed by the tree SHA" 'keyed by the tree SHA'
para_has "$head_check_record" "only an orchestrator writes a record" 'Only an orchestrator writes a check record'
para_has "$head_check_record" "the delivered tip's record is the Evidence" "the record of the delivered tip's tree"
# the call that writes a record is the shipped script, stated once here, and no compound command is left
hasc "the Check record script is the shipped script" '`<plugin root>/scripts/check.sh <worktree path> <owner>`, one foreground Bash call with `timeout: 600000`'
hasc "a red is read from the tail the script prints" 'a red is read from the tail the script prints, never a whole log'
lacks "the compound record command in the orchestration doc" 'mkdir -p <owner>/.tmp/checks'
# the implementer brief rule, stated once: a worktree brief says seam run, with the touched-modules fallback, and never the check command or the script
para_has "$head_check_command" "the brief names the seam run" 'A worktree brief at every tier names the seam run (the Seam run term in `GLOSSARY.md`)'
para_has "$head_check_command" "the seam run fallback is the touched modules' tests" "the touched modules' tests for a standalone task that names no seams."
para_has "$head_check_command" "the brief never says the check command or the script" 'It never says the check command or the script; only an orchestrator checks a tree.'
# every other passage that cites the Check record script names the script
para_has "$head_landing_a_task" "a resolved tree is checked through the Check record script" 'new tree, with the Check record script, then lands the resolved tip through the Land script with `--ff-only` (a plain retry without it on `diverged`)'
# the Land script, introduced once under Landing a task with its usage line and outcomes
para_has "$head_landing_a_task" "the Land script is the shipped script" '`<plugin root>/scripts/land.sh <owner> <branch> <task branch> <tip> [--ff-only]`, one foreground Bash call'
para_has "$head_landing_a_task" "the Land script touches git only" 'touches git only, never `bd`'
para_has "$head_landing_a_task" "the Land script's landed outcome" '`landed <sha>` with exit 0'
para_has "$head_landing_a_task" "the Land script's conflict outcome" '`conflict` with exit 1, after the script'"'"'s own `merge --abort` left the owner checkout clean'
para_has "$head_landing_a_task" "the Land script's refusal outcome" '`refused: <reason>` with exit 2 and nothing merged (bar the dirty-merge reason below)'
para_has "$head_landing_a_task" "the Land script's refusal reasons" '`not on <branch>`, `owner checkout dirty: <files>`, `<task branch> moved past <tip>`, `stray commit <sha> <subject>`, or `diverged` (only under `--ff-only`)'
para_has "$head_landing_a_task" "a missing task branch is the moved past refusal" 'A `<task branch>` that does not exist is not at `<tip>`, so it is the `moved past` refusal'
para_has "$head_landing_a_task" "a merge that failed and left the checkout dirty is the one refusal that may change it" 'A merge that failed and left the owner checkout dirty after its `merge --abort` is the one refusal that may leave that checkout changed'
para_has "$head_landing_a_task" "a merge that failed without a conflict is a refusal" 'a merge that failed without a conflict (`merge failed`)'
para_has "$head_landing_a_task" "re-landing a landed tip merges nothing" 'Landing a tip already in `<branch>` runs the guards and reports `landed <sha>` with nothing merged'
para_has "$head_check_scope" "a check is one run of the check command through the Check record script" 'one run of the check command through the Check record script'
para_has "$head_tier_gates" "each pass runs the Check record script" 'Each pass runs the Check record script on the tip'
sec_has "## Delivery" "the delivered tip's record is the one the Check record script wrote" 'which the Check record script wrote'
hasc "the orchestrator runs the check command through the Check record script" 'run the check command through the Check record script, which writes'
# the Delivery section, parametrised by the unit: the stray-commit check, the push, the PR body
# with the check record as Evidence, the forge gate with its six-call bound, the notes order
hase "Delivery section" '^## Delivery$'
sec_has "## Delivery" "Delivery is parametrised by the unit" 'parametrised by the unit it delivers: a **story**'
sec_has "## Delivery" "Delivery names the standalone task" 'or a **standalone task** (delivered by its own skill)'
sec_has "## Delivery" "Delivery's stray-commit check precedes the push" '1. **Stray-commit check**, before any push'
sec_has "## Delivery" "Delivery's stray-commit check runs the stray-commit script" 'run the **stray-commit script**, `<plugin root>/scripts/stray-commit.sh <owner> <default branch>..<branch>`'
sec_has "## Delivery" "Delivery's stray-commit failed: line" 'failed: stray commit <sha> <subject>'
sec_has "## Delivery" "Delivery's push command" 'git -C <owner> push -u origin <branch>'
sec_has "## Delivery" "Delivery's refused push is a failed: line" 'failed: push <command>: <error>'
sec_has "## Delivery" "Delivery's push runs as every forge command does, and a plain error outside the rerun cases or one that outlasts the rerun is a refused push" 'a plain error that is not a rerun case, or one that outlasts the rerun outside the sandbox, is a refused push'
sec_has "## Delivery" "Delivery's push cites the Forge decision for the sandbox denials that rerun" 'a sandbox denial of the push (the cases the Forge decision names) reruns as that decision says, never read as a refused push'
lacks "Delivery restating the push rerun cases instead of citing the Forge decision" 'an ssh `Permission denied \(publickey\)` or a `Permission to <repo> denied to <account>` refusal inside the sandbox'
sec_has "## Delivery" "Delivery's push counts only the rerun's refusal as a failed push" 'and only a refusal that outlasts the rerun is a refused push (dev-dbhs)'
sec_has "## Repo plumbing and Cut-off probe" "the Forge decision reruns a sandboxed push refused for another identity beside the publickey denial" 'A push refused inside the sandbox with `Permission to <repo> denied to <account>` (GitHub saw another identity) is a sandbox denial like the publickey one, so that one push reruns outside the sandbox'
sec_has "## Delivery" "Delivery's PR body is written by mattpocock-skills:pr" 'the Skill tool with `mattpocock-skills:pr` to write the body'
sec_has "## Delivery" "Delivery's PR body is written with a forge" '3. **PR body.** With a forge, call the Skill tool'
row_phrase implement-spec-pins "tea fallback evidence" && sec_has "## Delivery" "Delivery's Evidence is the delivered tip's check record" "its Evidence $row_text"
sec_has "## Delivery" "Delivery waits for the forge checks" '4. **Forge gate**, before the delivery is recorded'
sec_has "## Delivery" "Delivery treats a failing forge read as an error, not a skip" 'is a forge error, never a skip'
sec_has "## Delivery" "Delivery reads the merge state on every forge PR, ahead of the workflows read" 'Read whether the PR can merge on every forge PR, ahead of the workflows read'
sec_has "## Delivery" "Delivery reads the gh merge state and head together" 'gh pr view <n> --repo <forge-slug> --json mergeable,headRefOid'
sec_has "## Delivery" "Delivery reads a gh conflict as CONFLICTING" 'a `mergeable` of `CONFLICTING`'
sec_has "## Delivery" "Delivery reads a tea conflict from git, not the forge's mergeable" 'git -C <owner> merge-tree --write-tree origin/<default branch> <branch>'
sec_has "## Delivery" "Delivery says why tea's mergeable is not read" "by Gitea's source tea's \`mergeable\` is also false for a WIP PR and while the forge is still checking"
sec_has "## Delivery" "Delivery notes a conflict so the unit is not finished" 'bd -C <owner> note <unit-id> "checks red: <tip SHA> merge conflict"'
sec_has "## Delivery" "Delivery treats an unreadable merge state as a forge error" 'A merge read that fails or returns no state is a forge error'
sec_has "## Delivery" "Delivery reads the merge state again before taking none reported" 'so read the merge state once more first, one read'
sec_has "## Delivery" "Delivery ends a conflicted PR on a failed: line" 'A PR git cannot merge ends the delivery on `failed: merge conflict <PR URL>`'
sec_has "## Delivery" "Delivery's conflicted PR records no delivery" 'with no `delivered:` or `pr:` note, so the unit stays open'
sec_has "## Delivery" "Delivery reads an unknown merge state again" 'A `gh` merge state of `UNKNOWN` is not yet known: it is read again, never read as a conflict'
sec_has "## Delivery" "Delivery tells a conflict from a repo with no checks" 'is a forge with no checks, for a repo whose workflows never run on PRs'
sec_has "## Delivery" "Delivery reads a head other than the tip like UNKNOWN" 'a head other than `<tip SHA>` (the push not yet seen) read like `UNKNOWN`'
sec_has "## Delivery" "Delivery fetches the default branch as the push runs on tea" 'git -C <owner> fetch origin <default branch>` (run as the push is)'
sec_has "## Delivery" "Delivery verifies the default branch ref before merge-tree" 'git -C <owner> rev-parse --verify origin/<default branch>'
sec_has "## Delivery" "Delivery's conflict fix is the human's" 'resolve the conflict on the branch, and a rerun pushes it again and reads the merge state again'
sec_has "## Delivery" "the human's conflict fix is a story's alone (dev-o703.1.4)" 'A story'"'"'s fix is the human'"'"'s (or a task added in add mode): resolve the conflict on the branch'
sec_has "## Delivery" "a standalone task's conflict goes to the branch update (dev-o703.1.4)" 'A standalone task'"'"'s fix is a branch update (`/dev:implement-task`'"'"'s "Branch update")'
sec_has "## Delivery" "a test picks the stray-commit range of a standalone task's branch (dev-o703.1.4)" '`git -C <owner> merge-base --is-ancestor <base> <default branch>` exits 0 or there is no `<base>`'
sec_has "## Delivery" "the stray-commit range leaves out default-branch commits the local one lacks (dev-o703.1.4)" 'Otherwise the range is `origin/<default branch>..<branch>`'
sec_has "## Delivery" "Delivery's conflict does not spend the wait's timeout" 'the wait is not entered and its `timeout` is not spent'
sec_has "## Delivery" "Delivery bounds the forge gate" 'at most six calls in all'
sec_has "## Delivery" "the forge gate is the forge-wait script, called with the pushed tip (dev-bveq)" 'wait with the **forge-wait script**, `forge-wait <owner> <gh|tea> <forge-slug> <n> <tip SHA>`'
sec_has "## Delivery" "the forge-wait script runs as one plain command in one foreground call, plain first (dev-bveq)" 'as one plain command in one foreground Bash call with `timeout: 600000`'
sec_has "## Delivery" "the forge-wait script waits for the head at the tip and the checks registered, then finished (dev-bveq)" "It waits until the PR's head is \`<tip SHA>\` and its checks have registered"
sec_has "## Delivery" "the forge-wait script's finished line and exit 0 (dev-bveq)" 'It prints `checks finished` and exits 0 once no check is pending, a red check included'
sec_has "## Delivery" "the forge-wait script stops at once on the forge CLI's config error, exit 1 (dev-bveq)" 'it prints `forge error: <text>` and exits 1 at once on the forge CLI'"'"'s config error'
sec_has "## Delivery" "the forge-wait script's config error ends the delivery on a failed line (dev-bveq)" 'failed: forge check forge-wait: <text>'
sec_has "## Delivery" "a plain forge-wait run's config error reruns once unsandboxed, only the rerun's ends the delivery (dev-bveq)" "a plain run's \`forge error\` that is the config error reruns the script once with the sandbox disabled, and only the rerun's \`forge error\` ends the delivery"
sec_has "## Delivery" "the tea checks read's config error reruns once unsandboxed (dev-bveq)" "its config error reruns that one call once with the sandbox disabled"
sec_has "## Delivery" "the forge-wait script's tea arguments are still checked (dev-6xui)" '`tea` finds its repo from `<owner>` and reads the status by `<tip SHA>`, but the script checks `<forge-slug>`, `<n>` and `<tip SHA>` on `tea` too'
sec_has "## Delivery" "the forge-wait script refuses a wrong usage or argument shape, or missing jq, with exit 2, ending the delivery (dev-6xui)" 'It prints `refused: <reason>` and exits 2 on a wrong usage, a forge other than `gh` or `tea`, a `<forge-slug>` not `owner/name`, an `<n>` not digits, a `<tip SHA>` not 7 to 64 hex digits, or `tea` without `jq` on `PATH`, which ends the delivery with `failed: forge check forge-wait: <reason>`, with no rerun.'
sec_has "## Delivery" "the gh merge read and its UNKNOWN re-reads are plain forge commands (dev-bveq)" 'The `gh` merge read and its `UNKNOWN` re-reads (below) are plain forge commands and run plain first'
sec_has "## Delivery" "the UNKNOWN re-reads are plain calls with a sleep call between (dev-bveq)" 'a `sleep 10` call between reads, at most six reads, each a plain call'
sec_has "## Delivery" "the tea checks read is one plain tea api call, not a pipe (dev-bveq)" 'on `tea`, one plain forge command, `tea api --repo <owner> repos/{owner}/{repo}/commits/<tip SHA>/status`'
sec_has "## Repo plumbing and Cut-off probe" "the Forge decision keeps each forge command plain and points to the forge-wait script (dev-bveq)" "so a forge call the plugin repeats lives in a script, as Delivery step 4's forge-wait script does"
lacks "the inline compound forge gate loop (dev-bveq)" 'until h=|until s=|gh.err|tea.err'
lacks "the compound-call sandbox exception (dev-bveq)" 'a compound call, an exception to one command per Bash call|any other compound or `\$\(\.\.\.\)` call|is a compound call run with the sandbox disabled|The one exception is a compound call'
sec_has "## Repo plumbing and Cut-off probe" "the Forge decision defines the forge CLI's config error once (dev-urom)" "the forge CLI's config error (\`unable to get or create config file\` or \`failed to read configuration\`; not a missing login)"
sec_has "## Repo plumbing and Cut-off probe" "the Merge guard decides and runs its forge query as the Forge decision says, once" 'decided and run as the Forge decision says (plain first)'
sec_has "## Repo plumbing and Cut-off probe" "the Merge guard's branch-form fetch runs as the Forge decision says" 'git -C <owner> fetch origin` (run as the Forge decision says, skipped with no `origin`)'
sec_has "## Repo plumbing and Cut-off probe" "git push and fetch are reached by sandbox.excludedCommands only when a pattern matching them is listed" 'git push` and `git fetch` are reached when a pattern matching them (the baseline'"'"'s `git push*`, `git fetch*`) is listed there, else their ssh `Permission denied (publickey)` is a sandbox denial and reruns'
sec_has "## Delivery" "Delivery says no workflows skips the checks" '`checks: skipped: no workflows`'
sec_has "## Delivery" "Delivery says no checks reported skips the checks" '`checks: skipped: none reported`'
sec_has "## Delivery" "Delivery says no forge skips the checks" "\`$pin_checks_skipped_no_forge\`"
sec_has "## Delivery" "Delivery's red forge check is a failed: line" 'one `failed: forge check <name> <run URL>` line per red check'
sec_has "## Delivery" "Delivery's red forge check leaves the unit unfinished" 'note <unit-id> "checks red: <tip SHA>"'
sec_has "## Delivery" "Delivery's red forge check records no delivery" 'no `delivered:` or `pr:` note is written;'
row_phrase implement-spec-pins "the delivered: note's shape" && sec_has "## Delivery" "Delivery records the delivered: note" "note <unit-id> \"$row_text\""
sec_has "## Delivery" "Delivery records delivered: ahead of pr:" 'The `delivered:` note goes ahead of the `pr:` note'
# the repo plumbing and Cut-off probe section, parametrised by the unit like Delivery: the check target probe, the
# forge decision, the Gitignore commit recipe and the merge guard, stated once; both skills cite it
# and the skill lints below pin only their own lines (dev-yykg)
hase "Repo plumbing and Cut-off probe section" "^$head_repo_plumbing\$"
# the phrases pinned one by one, in a table the regression test derives its drop cases from too
pins_from "$pins_dir/repo-plumbing-pins.tsv" "$head_repo_plumbing"
# the one gate semantics at every tier (INFRA-33): the exit, the fix-up and its budget, the
# minors fix-up and the conflict resolution that rerun the checks and spend nothing, the
# reviewed tip as a sentence; the two-level loop with lint before the seams and the review
# marker exit is retired
hasc "Tier gates rule" "$head_tier_gates"
para_has "$head_tier_gates" "one gate at every tier" 'At every tier the gate exits when the checks are green on the tip the review called clean'
para_has "$head_tier_gates" "a red or blocking verdict goes to a fresh implementer" "$pin_red_or_blocking_to_fresh_fix_up"
para_has "$head_tier_gates" "three fix-ups per unit" 'three such fix-ups per unit'
para_has "$head_tier_gates" "the epic tier budgets per story" "at the epic tier, $epic_tier_budget"
row_phrase implement-spec-pins "fix-up budget's fourth" && para_has "$head_tier_gates" "a fourth failure is failed" "$row_text"
# the epic tier's fourth-failure lines, the same two step 6 of /dev:implement-spec reports (dev-aeo)
row_phrase implement-spec-pins "red-check budget failure line" && para_has "$head_tier_gates" "the epic tier's red fourth-failure line" "\`$row_text\` after a red check"
row_phrase implement-spec-pins "blocking-verdict budget failure line" && para_has "$head_tier_gates" "the epic tier's blocking fourth-failure line" "\`$row_text\` after a blocking verdict"
epic_fourth_failure_lines
para_has "$head_tier_gates" "a minors fix-up and a conflict resolution rerun the checks" 'A minors fix-up and a conflict resolution move the tip, so the checks rerun'
para_has "$head_tier_gates" "and spend nothing" 'no budget is spent'
para_has "$head_tier_gates" "the reviewed tip noted on the story" 'records the reviewed tip in its notes'
para_has "$head_tier_gates" "the gate exits on the moved tip" 'the gate exits on the moved tip once its checks are green'
para_has "$head_tier_gates" "the reviewed-tip note names the moved tip" 'the reviewed-tip note on the story bead'
para_has "$head_tier_gates" "the task tier writes no reviewed-tip note" 'the task tier writes no such note'
# a low task's gate is its checks, plus one standards review when its diff changes prose describing
# behaviour, every owner repo having a check command (ADR 0015)
para_has "$head_tier_gates" "a low task is gated by the checks alone unless its diff changes behaviour prose" 'A `low` task'"'"'s gate is the checks alone, with no review, unless its diff adds or changes a comment, doc, skill text or test header describing behaviour'
# the fix-up budget is bounded per invocation at every tier (dev-gi1): a fresh orchestrator at any
# row starts its unit's budget at three whatever notes earlier invocations left, the epic
# orchestrator counts a story's spent budget from the notes after its epic round start marker,
# an agent resumed with its context keeps its own count, and the epic tier is no exception
para_has "$head_tier_gates" "a fresh orchestrator starts its unit's budget at three" "starts its unit's budget at three whatever notes earlier invocations left"
para_has "$head_tier_gates" "the fresh budget holds at any tier" 'A fresh orchestrator at any tier'
para_has "$head_tier_gates" "a resumed agent keeps its own count" 'an agent resumed with its context keeps its own count'
para_has "$head_tier_gates" "neither the task tier nor the story tier records spent fix-ups" 'neither the task tier nor the story tier records spent fix-ups'
row_phrase implement-spec-pins "spent budget is the fix-up notes after the story's epic round start marker" && para_has "$head_tier_gates" "the epic orchestrator counts from the notes after the story's epic round start marker" "$row_text"
para_has "$head_tier_gates" "an add-mode re-run of filed tasks is a round of its own that spends" 'An add-mode re-run of tasks already filed is a round of its own and spends the budget like any other'
para_has "$head_tier_gates" "each round spends once, a filing's note and its add-mode pass included" 'Each round spends once'
para_has "$head_tier_gates" "the bound is per invocation, citing dev-l4j" 'bound a person wants is per invocation (dev-l4j)'
lacks "the epic tier named as the budget's exception" 'The epic tier is the exception'
para_has "$head_epic_tier" "the epic tier's checks are the forge's status on the PR tip" "the forge reports them green on the PR's tip"
# the epic tier settles its own red check and minors (dev-bwh): a red check is filed like a
# blocking finding, a task under the story, and spends the budget; a clean verdict's minors
# take no last fix-up, which the epic orchestrator cannot run, and go to the inbox
para_has "$head_epic_tier" "a red check at the epic tier is filed like a blocking verdict" 'On a blocking verdict or a red check'
para_has "$head_epic_tier" "the red check's task carries its check, command and log" 'carries its check, its command and its log pointer'
para_has "$head_epic_tier" "a red check spends the epic tier's budget" 'three such fix-ups per story per invocation, red or blocking alike'
para_has "$head_epic_tier" "a pending check leaves the PR a draft" "$pin_pr_stays_a_draft and a later invocation reads it again"
para_has "$head_epic_tier" "the epic tier's minors take no last fix-up" 'minors take no last fix-up at this tier'
# a finding from outside the story's epic reviewer is one of the epic review's findings (dev-4pm2)
row_phrase implement-spec-pins "outside finding on a delivered tip" && para_has "$head_epic_tier" "the epic tier: outside finding on a delivered tip" "$row_text"
row_phrase implement-spec-pins "outside finding test: wrong behaviour is blocking" && para_has "$head_epic_tier" "the epic tier: outside finding test: wrong behaviour is blocking" "$row_text"
row_phrase implement-spec-pins "outside finding: a blocking one is filed at once, wherever the story stands" && para_has "$head_epic_tier" "the epic tier: outside finding is filed at once, wherever the story stands" "$row_text"
row_phrase implement-spec-pins "only a closed or landed story takes no task" && para_has "$head_epic_tier" "the epic tier: only a closed or landed story takes no task" "$row_text"
row_phrase implement-spec-pins "a story with an open fix-up task is not skipped, polled, ready or Done" && para_has "$head_epic_tier" "the epic tier: a story with an open fix-up task is not skipped, polled, ready or Done" "$row_text"
row_phrase implement-spec-pins "outside finding: task first, note after, the task is the record" && para_has "$head_epic_tier" "the epic tier: outside finding: task first, note after" "$row_text"
row_phrase implement-spec-pins "an add-mode pass on filed tasks is a fix-up round of its own" && para_has "$head_epic_tier" "the epic tier: an add-mode pass on filed tasks is a fix-up round of its own" "$row_text"
para_has "$head_epic_tier" "the epic tier: the marker is written once per invocation before any delivery or review" 'writes once per invocation, before any delivery or review'
row_phrase implement-spec-pins "the marker scope is every open story the preflight covered" && para_has "$head_epic_tier" "the epic tier: the marker's scope is every open story the preflight covered" "$row_text"
para_has "$head_epic_tier" "the epic tier: the markers are written only after the preflight passes" 'once the preflight passes'
row_phrase implement-spec-pins "an add-mode pass spends only when its round has no note yet" && para_has "$head_epic_tier" "the epic tier: an add-mode pass spends only when its round has no note yet" "$row_text"
row_phrase implement-spec-pins "a pass on a task whose filing wrote the round note writes no second note" && para_has "$head_epic_tier" "the epic tier: a pass on a task whose filing wrote the round note writes no second note" "$row_text"
row_phrase implement-spec-pins "a re-run of a task whose round had its batch spends" && para_has "$head_epic_tier" "the epic tier: a re-run of a task whose round had its batch spends" "$row_text"
row_phrase implement-spec-pins "the failing fourth-round pass writes no fourth note" && para_has "$head_epic_tier" "the epic tier: the failing fourth-round pass writes no fourth note" "$row_text"
para_has "$head_epic_tier" "the epic tier: a ready PR goes back to draft first" 'goes back to draft first'
row_phrase implement-spec-pins "a story with no marker from this invocation gets one before anything is filed on it" && para_has "$head_epic_tier" "the epic tier: a story with no marker from this invocation gets one before anything is filed on it" "$row_text"
row_phrase implement-spec-pins "the add-mode round's note kind" && para_has "$head_epic_tier" "the epic tier: the add-mode round's note kind" "$row_text"
row_phrase implement-spec-pins "the epic tier counts the budget from the epic round start marker" && para_has "$head_epic_tier" "the epic tier: the budget counts from the epic round start marker" "$row_text"
para_has "$head_epic_tier" "every epic review's minors go to the inbox, blocking or clean" "verdict, an epic review's minors take no last fix-up"
para_has "$head_epic_tier" "the epic tier's minors go to the inbox" "$pin_inbox_as_deferrals"
para_has "$head_epic_tier" "the epic tier's minors go to the inbox at once" "$pin_inbox_as_deferrals at once"
para_has "$head_review_verdict" "the Review verdict sends the epic tier's minors to the inbox" 'always to the inbox (The epic tier, above)'
lacks "the retired two-level check order" 'lint first, then the test seams'
# the seam-test blocking case, and the one review tool
para_has "$head_review_verdict" "no test at a story seam is blocking" 'no test at a story seam exercises the criteria'
# a standalone task's body may carry ## Test seams; without one the case does not apply (dev-b8d.1.6)
para_has "$head_review_verdict" "the no-seam-test case skips a standalone task without test seams" 'a standalone task whose body has no `## Test seams` names no seam, and the case does not apply to it'
hasc "the one review tool" "$pin_code_review_tool at every tier"
# /dev:implement-task in one paragraph under the table, the table keeping three rows (dev-b8d.1.6)
para_has "$head_standalone_task" "the paragraph names /dev:implement-task" "$pin_implement_task_id"
para_has "$head_standalone_task" "the paragraph: the story tier with a frontier of one" "$pin_story_tier_frontier_of_one"
para_has "$head_standalone_task" "the paragraph: no story gate" "$pin_no_story_bead_or_gate"
para_has "$head_standalone_task" "the paragraph: the PR opened ready" 'a PR opened ready'
para_has "$head_standalone_task" "the paragraph: the close at delivery" 'closes the task at delivery'
para_has "$head_standalone_task" "the paragraph: the table keeps three rows" 'the table keeps its three rows'
# a rerun's merge guard applies to an open task only, as implement-task's step 1 says (INFRA-37)
para_has "$head_standalone_task" "the paragraph: a rerun applies the merge guard on the pr: note" 'a rerun applies the merge guard on the `pr:` note only'
para_has "$head_standalone_task" "the paragraph: the merge guard is for an open task, a closed one is finished" 'to an open task; a closed task with one is finished and reported from its notes'
# the spawned form, one procedure with the owner as its parameter (dev-o703.1.3)
para_has "$head_standalone_task" "the paragraph: spawned with a brief naming its owner worktree" 'or spawned with a brief naming its owner worktree'
para_has "$head_standalone_task" "the paragraph: one procedure with the owner as its parameter" 'with the owner as its parameter'
para_has "$head_standalone_task" "the paragraph: a merge state the guard cannot decide ends a spawned run for its caller to hand to the person" 'the guard cannot decide ends it `failed:` for its caller to hand to the person'
para_has "$head_standalone_task" "the paragraph: a spawned run's brief orders the hand-rolled route" 'hand-rolled`, so the implementer'"'"'s worktree lies inside the owner'
para_has "$head_standalone_task" "the paragraph: a spawned run never removes its owner worktree" 'never removes its owner worktree'
lackse "a fourth row in the table" '^[|] [*][*](Standalone|Standalone task|Implement-task)[*][*] [|]'
fi
if doc 6 "harness rules" "$refs/harness.md"; then
# the depth limit is stated once, here, with the harness and date it was seen on and the probe (dev-hscs, INFRA-52)
hasc "the harness doc states the agent depth limit" '**Agent depth.**'
hasc "the agent depth limit names the harness and the date it was seen on" 'Claude Code in this harness, 2027-01-01'
hasc "the agent depth limit cites the run that showed it" 'ended `failed: no Agent tool`'
hasc "the agent depth limit gives the one-child probe" 'the one-child probe'
# the mechanics live in the harness doc (dev-9k5.1.2): the rules above moved out of the
# orchestration doc with it, and the doc points back at the preflight that stays there
# a runner waits on its subagent's report, never on a Bash poll loop; pgrep is dead in the sandbox (chezmoi-flq)
hasc "waiting rule" "$head_waiting"
hasc "pgrep unusable in the sandbox" '`pgrep` cannot list processes in the sandbox'
# a hand-rolled worktree when isolation is unavailable or the brief orders it (dev-o703.1.3)
hasc "the hand-rolled route is also ordered by a brief" 'only when `isolation` is unavailable or the brief says `worktree route: hand-rolled`'
# the lock wait's paths come from git rev-parse --git-path, since .git may be a file (dev-cjf)
lacks "a literal <owner>/.git/ path" "$pin_literal_owner_git_path"
# an Agent call returns at once in this harness, so an orchestrator ends its turn after spawning
# and the child's report arrives as the Agent tool's completion notification; run_in_background
# is a JSON boolean the probe found ignored or absent for a nested agent; every subagent below
# the epic orchestrator runs Bash in the foreground only, since a child that ends a turn with background
# work running counts as idle and its real report escapes to the top-level session (chezmoi-p4q)
hasc "an Agent call returns at once" 'An Agent call returns at once'
hasc "the completion notification carries the report" "the Agent tool's completion notification"
hasc "a nested orchestrator ends its turn after spawning" 'ends its turn'
hasc "run_in_background is a JSON boolean" '`run_in_background` is a JSON boolean'
hasc "idle rule" "$head_idle_rule"
hasc "Bash in the foreground only below the top-level orchestrator" 'in the foreground only'
# the Bash tool backgrounds a call that outlives its 120 s default, which is the idle state the
# rule forbids, so lint and test runs pass `timeout: 600000` (dev-7k0, INFRA-30)
hasc "the 120-second default backgrounds a longer call" "$pin_120_second_default"
hasc "lint and test runs carry the ten-minute timeout" "$pin_timeout_600000"
lacks "a foreground spawn" "$pin_retired_foreground_spawn"
# every worktree brief starts by exporting a gitignored repo-relative TMPDIR, since the macOS
# default is unwritable in the sandbox (mktemp -d, heredocs); the export is repeated per Bash
# call and mktemp -d takes a template, since macOS mktemp ignores TMPDIR (chezmoi-3eg)
hasc "TMPDIR rule" "$head_tmpdir"
# the rule's own paragraph (from its heading to the next blank line) carries the line, the two
# failures and the gitignore fact, so a word used elsewhere in the doc cannot stand in
para_has "$head_tmpdir" "TMPDIR line" "$tmpdir_export"
para_has "$head_tmpdir" "the heredoc failure" 'heredoc'
para_has "$head_tmpdir" "the directory is gitignored" '`.tmp/` is gitignored'
para_has "$head_tmpdir" "export repeated per Bash call" 'export TMPDIR=<worktree>/.tmp; <command>'
para_has "$head_tmpdir" "mktemp -d takes a template under .tmp" "$pin_mktemp_template"
# the export prefixes the calls that run mktemp, a heredoc or a script; a git call takes none and
# runs alone, each its own Bash call (dev-xvq5, INFRA-37)
para_has "$head_tmpdir" "the calls the export prefixes" 'every call that runs `mktemp`, a heredoc or a script'
para_has "$head_tmpdir" "git runs alone" 'git runs alone,'
para_has "$head_tmpdir" "a git call takes no export in front" 'each git call its own Bash call with no `export` in front'
para_has "$head_tmpdir" "a script runs as the prefix and the script call alone" 'A script runs as that prefix and the script call alone'
# file edits in a worktree go through the Edit tool, not sed -f or a python heredoc (dev-xvq5)
para_has "$head_literal_paths" "file edits go through the Edit tool" 'the Edit tool, in place of `sed -f` or a python heredoc'
para_has "$head_idle_rule" "the Idle rule names the check command" 'every run of the check command'
# the story orchestrator's forge gate is the one long shell wait the rule allows (dev-xc2),
# the task orchestrator's lock wait gone with the lock (dev-b8d.1.4), which section 5 sweeps
para_has "$head_idle_rule" "the Idle rule names the forge gate as its one long shell wait" "The one long shell wait is the story orchestrator's"
para_has "$head_idle_rule" "the Idle rule cites the Delivery section for the forge gate" "forge gate (the orchestration doc's Delivery section)"
# (no step number cited for the wait: section 5's sweep covers references/, dev-90up)
lacks "the Idle rule's second shell wait" 'two shell waits|The other is the story orchestrator'
lacks "the Idle rule's retired story's-checks clause" "these are the story's checks"
# the cut-off rule with its stop sweep, and the commits rule with its clean-tree check
hasc "cut-off rule" "$head_cut_off_agents"
para_has "$head_cut_off_agents" "the stop sweep" 'First the **stop sweep**'
para_has "$head_cut_off_agents" "a top-level orchestrator of either kind resumes" 'only a **top-level orchestrator**, epic or backlog, resumes an agent'
para_has "$head_cut_off_agents" "the resume line of a standalone task" '`resume: re-read the task from its bead and carry on`'
# a send to an id the harness no longer knows gets no reply, so a wait on one would never end (dev-o703.1)
para_has "$head_cut_off_agents" "a resume line refused for want of the agent spawns afresh" 'A send refused because no such agent exists means'
para_has "$head_cut_off_agents" "a gone agent's story or task is spawned afresh" 'the agent is gone, and its story or standalone task is spawned afresh'
para_has "$head_cut_off_agents" "any other send error spawns nothing" 'does not show that, so nothing is spawned for the story or task'
# a session with no ListAgents cannot sweep, so in the invocation a cut-off agent's error
# arrives in, it does not resume that agent and spawns nothing for its unit (dev-9z96)
para_has "$head_cut_off_agents" "a session with no ListAgents is covered" 'A session with no `ListAgents` tool'
para_has "$head_cut_off_agents" "with no ListAgents no stop sweep is possible" 'stop sweep is possible, and resuming the agent could put two agents on one task'
para_has "$head_cut_off_agents" "with no ListAgents a cut-off agent is not resumed" 'not resumed and nothing is spawned for that agent'"'"'s unit in this invocation'
para_has "$head_cut_off_agents" "with no ListAgents the unit is reported failed with the error" 'reported `failed:` with the error as the reason'
# a command typed again, in this session or a new one, must not read the old error as a new cut-off
para_has "$head_cut_off_agents" "with no ListAgents a later typed invocation spawns a fresh agent for the unit whose last agent errored earlier" 'session or a new one, spawns a fresh agent for a unit whose last agent'"'"'s error arrived in'
para_has "$head_cut_off_agents" "with no ListAgents the later invocation spawns whether or not the earlier one reported" 'an earlier invocation, whether or not that invocation reported it `failed:`'
para_has "$head_cut_off_agents" "with no ListAgents the old error is not a new cut-off" 'the session'"'"'s context does not make it cut off again'
para_has "$head_cut_off_agents" "with no ListAgents the case covers only the agents a top-level orchestrator resumes" 'would resume; a cut-off epic reviewer'
para_has "$head_cut_off_agents" "with no ListAgents a cut-off epic reviewer is respawned without the sweep" 'is respawned there without the stop sweep'
para_has "$head_cut_off_agents" "with no ListAgents an agent with no notification counts as running" 'notification is treated as still running there, and nothing is spawned in its place'
hasc "commits rule" "$head_commits"
para_has "$head_commits" "the clean-tree check" '`git status --porcelain --untracked-files=no` prints nothing'
# a message with a trailer paragraph goes through a file the Write tool wrote, since the worktree
# guard refuses a $'...' -m as too complex to verify (dev-dzc, INFRA-35)
para_has "$head_commits" "the message file written with the Write tool" '`<worktree>/.tmp/commit-msg` with the Write tool'
para_has "$head_commits" "the commit -F form" '`git -C <worktree> commit -F <worktree>/.tmp/commit-msg`'
# Write refuses a file the session has not Read, so a commit-msg an earlier agent or a cut-off
# run left in the worktree is Read first (dev-cqf)
para_has "$head_commits" "a leftover message file Read before the Write" 'a leftover `<worktree>/.tmp/commit-msg` is Read first'
# the literal example message: its four trailer lines are pinned, and none may have a blank line
# before it, since they are one last paragraph (dev-i7u0)
hasc "commit example: the Bead trailer line" "$pin_trailer_bead"
hasc "commit example: the Refs trailer line" "$pin_trailer_refs"
hasc "commit example: the Co-Authored-By trailer line" "$pin_trailer_co_authored_by"
hasc "commit example: the Claude-Session trailer line" "$pin_trailer_claude_session"
lacksw "no blank line between the commit example's trailers" "  (${pin_trailer_refs%%:*}|${pin_trailer_co_authored_by%%:*}|${pin_trailer_claude_session%%:*}):"
# the shell-commands discipline and the pointer back at the preflight kept in the orchestration doc
hasc "the -C discipline" 'This section binds every session and subagent'
# a glob passed as a flag is quoted, and guard-glob.sh refuses an unquoted --include= or --exclude= glob (dev-elkb, dev-k4ru)
sec_has "## Shell commands" "a glob passed as a flag is quoted" "**Quote a glob passed as a flag.** Write \`--include='*.md'\`"
sec_has "## Shell commands" "the quoting rule names the hook that refuses an unquoted glob" 'hooks/guard-glob.sh'
hasc "the preflight stays in the orchestration doc" 'The working-directory preflight stays in `orchestration.md`'
# a branch from a remote ref is created with --no-track, since the sandbox denies the
# .git/config write upstream tracking needs (dev-rlr)
hasc "branches from a remote ref rule" "$head_branch_from_remote_ref"
para_has "$head_branch_from_remote_ref" "the --no-track switch" '`git switch --no-track -c <branch> origin/<x>`'
para_has "$head_branch_from_remote_ref" "the sandbox denies the tracking write" 'denies the write to `.git/config`'
# the Worktree command is introduced here once; the docs that call it cite this rule, and section 5
# bans git's own worktree commands from them (dev-god2)
hasc "the Worktree command's add form" '`workflow-worktree add <owner> <kind> <id> <start>`'
hasc "the Worktree command's remove form" '`workflow-worktree remove <owner> <path>`'
hasc "the Worktree command's prune form" '`workflow-worktree prune <owner>`'
hasc "a failed Worktree command is not rerun unsandboxed" 'rerun with the sandbox disabled. Three have a next step.'
hasc "the Worktree command runs as its own plain call" 'Each call is its own plain Bash call, never part of a compound one'
para_has "$head_tmpdir" "the Worktree command takes no TMPDIR prefix" '`workflow-worktree` call: the baseline'"'"'s entries match only a call that starts with that'
fi
if doc 6 "tracker rules" "$refs/issue-tracker.md"; then
# a pr: note alone does not make a finished story: its last delivered: note must name the branch's
# current tip, or the next run delivers again (dev-1b5i); the tracker doc cites that test rather than
# restating it (dev-tvki)
hasc "the tracker doc cites the glossary's finished-story test" 'is the test in `GLOSSARY.md` in the plugin repo'
lacksf "the tracker doc restating the finished-story test" 'once its last `delivered:` note names the branch'"'"'s current tip'
lacksf "a pr: note alone making the finished story" 'in the plugin repo): a later run never touches it'
# the "Has a database" rule: .beads/ exists and bd where names it (dev-e87)
para_has "$head_has_database" "the rule checks bd where" '`bd -C <repo> where` then prints `<repo>/.beads`'
para_has "$head_has_database" "a .beads where does not name is no database" 'counts as no database'
para_has "$head_has_database" "every gate cites the rule" 'applies this rule and cites it'
# every task passes the task gate; the review is medium and high, and low only for changed prose (ADR 0014, ADR 0015)
lacks "medium and high tasks passing the task gate" '`medium` and `high` tasks pass the task gate'
hasc "every task passes the task gate" 'every task passes the task gate'
hasc "the tracker doc reviews medium and high tasks and low tasks that change behaviour prose" '`medium` and `high` tasks add the review. A `low` task adds'
# the task gate's review is two reviewers, one per axis, as /dev:task-orchestrator spawns them
sec_has "$head_start_work_on_a_task" "the task gate's review is two-axis" 'two reviewers, one per axis'
# the task's close is the story tier's at landing, never the task tier's (ADR 0016, dev-b8d.1
# story review 2)
sec_has "$head_start_work_on_a_task" "the story orchestrator closes the task at landing" 'the story orchestrator closes the task at landing'
# a routed triage item is a standalone task, the one type /dev:implement-task takes; the
# inbox bead stays a chore, a retro item and no task (dev-b8d.1 story review 1)
sec_has '## When a skill says "route a triaged item" (`/dev:triage`)' "the routed bead is a task" 'create "<title>" --type task -l complexity:<complexity>,retro'
lacks "a routed bead of type chore" '--type chore -l complexity:'
# the capture rule searches the open needs-triage beads before bd create and notes a repeat, once,
# here; no skill carries its own copy (dev-hmjc)
sec_has '## When a skill says "capture a retro item" (`/dev:retro`)' "the capture searches the open needs-triage beads first" 'bd search "<title words>" --status open -l needs-triage'
sec_has '## When a skill says "capture a retro item" (`/dev:retro`)' "a repeat is noted, not filed again" 'bd note <id> "seen again: <moment>"'
sec_has '## When a skill says "capture a retro item" (`/dev:retro`)' "the capture also searches open beads without the label" 'a routed standalone task'
sec_before '## When a skill says "capture a retro item" (`/dev:retro`)' "the capture searches the inbox before it creates the bead" 'bd search "<title words>"' 'bd create "<title>"'
# the one test of the session mode (ADR 0008), stated once, in the opening before any section
for need in '`<home>` is the session'"'"'s repo' '`<home>/repos.yaml`' '**workspace session**' '**repo session**' 'the only owner'; do
  opening_has "the tracker doc's one test" "$need"
done
hasc "epic gather section" "When a skill says $pin_cite_gather_epic_bead"
has "other-repo refusal" 'refused: epic bead lives in <repo>'
has "closed refusal" 'refused: epic bead is closed'
has "malformed epic refusal" "$pin_refused_not_a_story"
has "malformed-epic refusal named" '**malformed-epic refusal**'
has "re-cut creates a missing publish task" 'has no publish task'
lacks "Jira comment gated on every task" "When all of a run's tasks are published"
hasc "spec fetch section" 'When a skill says "fetch the spec"'
has "Spec: file fallback" 'The file a `Spec: <path>` line'
# the line's one canonical form, stated in the gather section and read by the fallback (chezmoi-dz4)
has "Spec: line canonical form" '`<path>` relative to the epic bead'"'"'s repo'
# who may write on the epic bead, stated once and cited by the three cut skills (chezmoi-f0f)
hasc "epic bead writes convention" '- Epic bead writes:'
# the close check counts a story's children the way the finished-story definition does: an
# untriaged child an earlier run left under the story holds back neither its PR nor its close
# (chezmoi-afn)
hasc "close rule tolerates untriaged children" "closed or $pin_carries_needs_triage"
# bd init runs from the repo's top level alone: from anywhere else, and through -C, BEADS_DIR,
# --db or --init-if-missing, it lands on an ancestor's database (gastownhall/beads#7985); an
# abort naming one never reinits, and every init is checked with bd where (dev-zyx)
hasc "init runs from the repo's top level" 'with the repo'"'"'s top level as the session'"'"'s current directory'
hasc "init never runs through -C, BEADS_DIR, --db or --init-if-missing" "$pin_never_through_c, \`BEADS_DIR\`, \`--db\` or \`--init-if-missing\`"
hasc "an init abort never reinits" 'never retry with `--reinit-local`, `--force` or `--destroy-token`'
hasc "init is checked with bd where" '`bd -C <repo> where` must print `<repo>/.beads`'
hasc "a failed init check names the init commit" 'the report names the init commit'"'"'s hash'
hasc "the story publish checks the user's init" '`bd -C <owner> where` prints `<owner>/.beads`'
hasc "a failed init in the story publish is a no" 'or `where` names another database), treat it as a no'
# the skip note keeps its exact text for its readers; only the report says why init failed
hasc "the report gives a failed init's reason" '`(bd init failed: <reason>, commit <hash>)`'

fi
# /setup-repo runs bd init itself by the tracker doc's rule, cited and not restated (dev-zyx)
if doc 6 "/setup-repo" "$skills/setup-repo/SKILL.md"; then
hasc "setup-repo runs init by the tracker doc's rule" 'which says where it runs from and when setup stops'
lacks "setup-repo restating the init rule" "$pin_never_through_c"
# the stop reports the init commit as init made it, before the pruning amends it
hasc "setup-repo stops before the pruning" 'A stop there comes before the pruning'
# the check target step writes no ci target: the extension is a repo owner's to add (orchestration doc, Check command)
hasc "setup-repo writes no ci target" 'It writes no `ci` target'
fi
# /setup says where the unsandboxed commands' rule pairs are not merged (dev-god2)
if doc 6 "/setup" "$skills/setup/SKILL.md"; then
hasc "setup says where not to merge the pairs" 'Do not merge the `forge-wait` and `workflow-worktree` pairs where the plugin runs from a'
hasc "setup names a checkout that agents can edit as that place" 'checkout that agents can edit, such as under `claude --plugin-dir .`'
fi
# one has-a-database rule, stated once in the tracker doc and cited by every gate: .beads/ exists
# and bd where names it (dev-e87); section 5 sweeps a gate on the directory alone, and section 1
# checks /implement-spec, whose skill may be passed as $1. A gating skill with a section of its
# own fails there when missing, not here
section "6. database gates"
for g in spec-to-stories spec-to-tasks story-to-tasks close-epic retro; do
  f=$skills/$g/SKILL.md
  [ -f "$f" ] || continue
  hasc "/$g cites the tracker doc's \"Has a database\" rule" "$pin_cite_has_a_database_rule"
done
# the capture search lives once, in the tracker doc's "capture a retro item" section (dev-hmjc);
# a skill cites that section and carries no copy of the search command
gate_f=$f
for f in "$skills"/*/SKILL.md; do
  lacks "no skill carries its own copy of the capture search (${f#"$skills"/})" '--status open -l needs-triage'
done
f=$gate_f
# /triage has no section of its own, so its document is this one's
if doc 6 "/triage" "$skills/triage/SKILL.md"; then
hasc "/triage cites the tracker doc's \"Has a database\" rule" "$pin_cite_has_a_database_rule"
hasc "/triage hands a standalone task to implement-task" "$pin_implement_task_id in the owner repo"
# two or more ready-for-agent tasks routed to one repo name the command typed in that repo, which
# refuses at a workspace root and plans every ready-for-agent standalone task bd ready shows there;
# a ready-for-human task does not count; the one-task line keeps implement-task and bd -C ready (dev-wqb5)
hasc "/triage names implement-backlog for two or more ready-for-agent tasks routed to one repo" '`ready-for-agent` tasks to the same repo, type `/dev:implement-backlog` in that repo'
hasc "/triage says implement-backlog refuses at a workspace root, and names the one-task fallback there" 'It refuses at a workspace root; there, type `/dev:implement-task <id>` once per task.'
hasc "/triage says implement-backlog plans every ready standalone task bd ready lists there" 'It plans every `ready-for-agent` standalone task that `bd ready` lists there,'
hasc "/triage says implement-backlog also plans a delivered standalone task whose open PR conflicts, from one confirmed plan" 'delivered standalone task whose open PR conflicts, from one confirmed plan.'
hasc "/triage says ready-for-human tasks do not count toward the two" '`ready-for-human` tasks do not count toward the two.'
hasc "/triage keeps the bd -C ready frontier pointer with implement-task" '`bd -C <repo> ready` to see that repo'"'"'s frontier.'
# the bead it routes is a task, and its body follows the issue template /dev:story-to-tasks
# holds, not the retired to-tickets one (dev-b8d.1 story review 1)
hasc "/triage creates a standalone task" 'a standalone task (`--type task`'
hasc "/triage writes the body in story-to-tasks' issue template" 'the issue template in `/dev:story-to-tasks`'
lacks "/triage citing the retired to-tickets template" 'to-tickets` issue template'
# the Layer test sends a judgement call to the rules folders the implementer and reviewer both read
# (INFRA-45 retro, dev-s08l), not to the reviewer's standards
hasc "/triage Layer test names both rules folders" 'a judgement call in a rule file in `~/.claude/rules/` or the repo'"'"'s `.claude/rules/`'
lacks "/triage Layer test no longer says the reviewer's standards" "the reviewer's standards"
fi
# ADR 0014 records the one loop and supersedes ADR 0001, which keeps its text and points at it
if doc 6 "ADR 0014" "$docs/adr/0014-one-loop-at-three-rows.md"; then
line_hase "$anchor_adr_status_accepted" "ADR 0014 is accepted" "$anchor_adr_status_accepted"
hasc "ADR 0014 supersedes ADR 0001" 'Supersedes ADR 0001'
hasc "ADR 0014 has considered options" "$head_considered_options"
hasc "ADR 0014 option: the two-tool review" '**The two-tool review ADR 0001 chose**'
hasc "ADR 0014 option: a per-row check list" '**A per-row check list**'
hasc "ADR 0014 option: a merger kept as a role" '**A merger kept as a role**'
hasc "ADR 0014 decides the ticket orchestrator lands its ticket" 'The ticket orchestrator lands its ticket'
hasc "ADR 0014 decides every tree is checked once" "$pin_every_tree_checked_once"
# a red record checked again and the landing's resolution cap amend the ADR (dev-6qi)
hasc "ADR 0014 amended by dev-6qi" '> Amended by dev-6qi'
# ADR 0014 is superseded in part by ADR 0016, its status line intact; ADR 0016 records that the
# story tier lands its tasks, why, the options considered, the rename and the budget's move
hasc "ADR 0014 superseded in part by ADR 0016" '> Superseded in part by ADR 0016'
fi
if doc 6 "ADR 0016" "$docs/adr/0016-the-story-row-lands-its-tasks.md"; then
line_hase "$anchor_adr_status_accepted" "ADR 0016 is accepted" "$anchor_adr_status_accepted"
hasc "ADR 0016 supersedes ADR 0014 in part" 'Supersedes in part ADR 0014'
hasc "ADR 0016 decides the story tier lands its tasks" '**The story row lands its tasks.**'
hasc "ADR 0016 has considered options" "$head_considered_options"
hasc "ADR 0016 option: the story tier sends a red tree to a fix-up" '**The story row sending a red resolved tree to a fix-up itself**'
hasc "ADR 0016 option: a typed skill that is also the spawned one" '**A typed skill that is also the spawned one**'
hasc "ADR 0016 option: a chore skill" '**A chore skill**'
hasc "ADR 0016 moves the resolution budget to the story tier" "$pin_conflict_resolutions_per_landing"
hasc "ADR 0016 rejects the red-tree fix-up for the task-row gate it would run" 'run a task-row gate'
hasc "ADR 0016 rejects the typed-and-spawned skill for its two modes" 'two modes in one skill'
hasc "ADR 0016 rejects the chore skill for the branch it would deliver" 'would deliver `fix:` commits'
fi
if doc 6 "ADR 0001" "$docs/adr/0001-two-stage-review.md"; then
hasc "ADR 0001 is superseded by 0014" 'status: superseded by ADR 0014'
hasc "ADR 0001 points at ADR 0014" 'docs/adr/0014-one-loop-at-three-rows.md'
fi

# ---- 7. /story-to-tasks ----
if doc 7 "/story-to-tasks" "$skills/story-to-tasks/SKILL.md"; then
has "spec fetch pointer" 'Fetch the spec as the tracker doc'"'"'s "fetch the spec" says'
has "story cutter trigger" '**Called, draft role ("story cutter"'
has "publish trigger" 'opens `Publish this block`'
hasc "design field read" "$pin_design_field_read"
lacks "owner-repo notes file" "$pin_spec_notes_path"
has "one test pointer" "$pin_cite_one_test"
has "home name in the Parent line template" 'home <home name>'
has "epic bead writes pointer" "$pin_cite_epic_bead_writes"
# the pair is read per edge of the story DAG (ADR 0011): a dependent for each publish
# blocker, one bump per publish blocker, a dependency when it holds a publish task
has "pair read per edge" 'Dependency pair, per edge'
has "one bump per publish blocker" 'one bump per publish blocker'
has "brief carries a Dependency line per publish blocker" "$dep_line"
has "brief carries a Dependent line per dependent" 'one `Dependent:` line per dependent'
# the two refusals: two publish tasks in one story, and a finished story pointing at add mode
has "two publish tasks refusal" 'refused: block carries two publish tasks; one PR publishes one version'
has "finished-story refusal names add mode" "add mode ($cmd_spec_to_stories_key, or the epic bead id when the story has no key)"
has "finished story marked by add mode is re-cut" 'unless its notes carry a `recut:` line'
has "the story cut cites add mode's story with a PR" '**A story with a PR an addition touches.**'
lacksf "the story cut citing add mode's retired 'finished' heading" 'A finished story an addition touches'
lacksf "the cut's refusal scoped to 'finished' stories, not the pr: note (dev-1b5i)" 'or a finished one with no such `recut:` line'
# a re-cut that gained a publish blocker adds a second bump and re-edges open tasks
has "re-cut adds a bump per new publish blocker" 'gained a publish blocker'
has "re-cut re-edges kept tasks onto the new bump" 'kept ones with `bd dep add <task id> <bump id>`'
has "re-cut matches a bump to its blocker by crate" 'a bump covers the blocker whose crate its title names'
has "publish task line shapes" 'a line names a publish task when it reads'
has "re-cut cites the tracker doc's per-edge rules" 'the tracker doc'"'"'s per-edge re-cut rules'
# a story changing what a plugin ships bumps its version first, so no task runs red on the
# version-bump rule before the bump lands (dev-b9t)
has "plugin version bump is the first task" 'the plugin version bump as its first task'
has "every other task blocked on the plugin bump" 'every other task of the story blocked natively on that bump'
has "a re-cut keeps the plugin bump first" 'A re-cut keeps the plugin version bump first'
has "shipped list is the lint's version-bump rule" 'what its lint'"'"'s version-bump rule counts as shipped'

fi

# ---- 8. /implement-story: the deliver step pushes and opens the PR on the typed command's authority ----
if doc 8 "/implement-story" "$skills/implement-story/SKILL.md"; then
# the story tier passes an owed run up on its report and carries it out when typed (dev-hscs)
hasc "the story tier reads the owed cases off the reviewed: line" 'A trailing ` owed: <script>:<case>` names cases owed to the top-level session'
hasc "the story carries out or reports the owed runs after its delivery" '**Owed runs.** After the delivery, and on step 1'"'"'s finished-story path and its'
lackse "the finished-story test takes no MERGED exception (Finished story in the glossary is its one definition)" 'unless the Merge guard reads'
hasc "the merged-and-branch-gone path holds only with no open ready-for-agent task" 'A story with no open `ready-for-agent` task whose `pr:` note reads MERGED and whose branch does not resolve locally is not finished either, but it is not delivered again: touch nothing, read and carry out its unsettled owed runs'
hasc "the MERGED read outside the Merge guard's scope is asked for its answer alone" 'the Merge guard'"'"'s forge query, asked here for its answer alone, since the guard itself covers only a story with an open `ready-for-agent` task'
hasc "a finished story carries out its unsettled owed runs" 'touch nothing, read and carry out its unsettled owed runs (step 8'"'"'s **Owed runs**)'
hasc "the story report has an owed: line" 'owed:    <task-id> <script>:<case> <branch> <tip SHA> <owed | pass | fail>'
# an epic bead with a non-story child is malformed, and the refusal points nowhere (INFRA-37)
hasc "malformed epic refusal" "$pin_cite_malformed_epic_refusal"
lacks "implement-story restating the malformed-epic refusal" "$pin_malformed_epic_refusal_line"
hasc "delivery rule pointer" "$cite_delivery_authority"
hasc "step 8 delivers as the Delivery section says with the story as its unit" "8. **Deliver**, as the orchestration doc's Delivery section says, with the story as its unit"
# the delivery records its tip and check record, which /dev:implement-spec's review set reads (dev-47z)
hasc "finished story backfills a missing delivered: note" 'a finished story with no `delivered:` line'
lacks "profile-gated push" "$pin_profile_gated_push|ask the user to run that exact command|give the user that exact command"
lacks "a gitignore hand-off from the story cut" 'the story cut appended|story cut could not commit'
# the Gitignore commit recipe is the orchestration doc's Repo plumbing and Cut-off probe (section 6 pins it, dev-yykg); the
# step cites it and repeats none of it, its trailers included (dev-ieiv)
hasc "step 3 cites the orchestration doc's Repo plumbing and Cut-off probe" "$plumbing_cite"
lacksf_row "a second copy of the Gitignore commit's user-edit failure" repo-plumbing-pins "a user edit in .gitignore is a failed: line, not absorbed"
# the commit carries trailers, so it goes through a message file, never --trailer (dev-7gu)
lacks "a --trailer commit" 'commit [^`]*--trailer'
# the sibling refresh reads a sibling PR's body with one plain forge command, saved and extracted from the
# saved output, because a pipe into jq turns a failed tea call into an empty body and the edit then
# overwrites the sibling's PR body (dev-91mt)
hasc "the sibling refresh's tea body read is one plain command saved to a file (dev-91mt)" 'one plain forge command with no pipe, then `jq -r '"'"'.body // empty'"'"' <owner>/.tmp/sibling-<repo>-<n>.json` as a call of its own'
hasc "a failed or empty sibling body read skips that sibling's edit and the report names it (dev-91mt)" 'A read that fails (after the Forge decision'"'"'s rerun), or returns an empty body (on `gh` or on `tea`), skips that sibling'"'"'s edit, so nothing is written from an empty body, and the report names the sibling on a `failed: sibling refresh <repo> <story-id>: <reason>` line'
hasc "the sibling refresh's failed: line is in step 9's report block (dev-91mt)" 'or sibling refresh <repo> <story-id>: <reason>'
hasc "the sibling refresh's tea read lands in an ignored directory it creates (dev-91mt)" '(after `mkdir -p <owner>/.tmp` as a call of its own; `<owner>/.tmp/` is ignored by the Gitignore commit)'
hasc "an empty sibling body is reported with reason empty body, one line per sibling from the last refresh (dev-91mt)" 'the `<reason>` being `empty body` for an empty read. The refresh runs at step 3 and again at step 8: the report keeps one line per sibling, from the last refresh'
hasc "the report legend covers a sibling body read empty (dev-91mt)" 'could not read, or read empty)'
lacks "the sibling refresh's piped tea body read (dev-91mt)" 'tea api [^`]*[|] *jq -r .?[.]body'
hasc "exploration subagent reads the design field" "$pin_design_field_read"
hasc "exploration subagent owns the notes directory" "\`<owner>/$pin_notes_dir_name/<epic-id>/\`"
# a failed task orchestrator's task is unclaimed at once, a second failure leaves the resume pointer on
# it, and the resume section says when a human runs the unclaim instead (chezmoi-jvc)
hasc "a failed task orchestrator's task is unclaimed" 'first `bd -C <owner> unclaim <id>`'
hasc "second failure notes the resume pointer" 'failed twice: <reason>; resume:'
hasc "hand unclaim condition in the resume section" 'by hand only when'
# the frontier keeps only ready-for-agent tasks, a deferred review finding is captured in the
# inbox through the retro capture and never as a story child, and a story counts as finished
# with an untriaged child under it (chezmoi-wgi); the Frontier rule itself is checked in 6
hasc "frontier keeps ready-for-agent tasks only" 'keeping only the tasks labelled `ready-for-agent`'
lacks "frontier minus ready-for-human alone" "minus \`ready-for-human\` tasks|$pin_not_ready_for_human_alone"
hasc "deferred findings go through the retro capture" '"capture a retro item"'
hasc "finished story tolerates untriaged children" "$pin_needs_triage_wontfix"
# step 9's worktrees live where git says, not under <owner>/.git/, which is a file in a linked
# worktree, a submodule or the stories fixture (dev-cjf); the harness doc's Worktrees finds the
# directory through git (dev-kfad)
lacks "a literal <owner>/.git/ path" "$pin_literal_owner_git_path"
lacks "a lock wait sleeping and re-checking the lock by hand" 'waits [0-9]+ seconds|checks again|re-?checks the lock|checks every [0-9]+ seconds'
# the story orchestrator ends its turn after spawning and is resumed by the completion
# notification (chezmoi-p4q); the rule itself is checked in 6
hasc "frontier spawn ends the turn" 'then end your turn: each task orchestrator'
hasc "the skill names the harness doc's Idle rule" "the $cite_harness_idle_rule"
# the story tier lands each reviewed task branch itself (dev-b8d.1.4): in the turn the reviewed:
# report resumes it, serially and with no lock; the landing is the Land script's call; a conflict
# to an implementer in the task's worktree, the resolved tree checked with the orchestration doc's call,
# then the Land script again with --ff-only; three resolutions per landing, the fourth failed; a
# red on a resolved tree a failed landing whose one retry enters at the gate; a landing closes
# the task; the story gate's fix-ups land by the same procedure (section 5 sweeps the lock wait)
hase "the Landing section" '^## Landing$'
line_has '^   - `<id> reviewed: <task branch> <worktree path> <tip SHA>`' "a reviewed: report is landed in the turn it resumes" 'land it now, in the turn this report resumes you'
sec_has "## Landing" "landings are serial" 'Landings are **serial**: one runs at a time, one per report'
sec_has "## Landing" "a landing waits on no lock" 'So there is no lock to wait on'
sec_has "## Landing" "the landing calls the Land script" 'the orchestration doc'"'"'s **Land script**, `<plugin root>/scripts/land.sh <owner> <branch> <task branch> <tip SHA>`, in one foreground Bash call, `<plugin root>` spelled as the path this session resolved'
sec_has "## Landing" "a refusal is wrapped in the failed: line shape" 'A `refused: <reason>` ends the landing unmerged with `<task-id> failed: <reason>`, the refusal'"'"'s reason wrapped in the `failed:` line shape'
sec_has "## Landing" "a conflict reported by the Land script goes to the conflict implementer" '`conflict` goes to 3'
sec_has "## Landing" "a conflict goes to an implementer in the task's worktree" "A conflict goes to an implementer in the task's worktree"
sec_has "## Landing" "the conflict implementer merges the integration tip into the task branch" "it is briefed to merge \`<branch>\`'s tip into the task branch"
line_has '^3\. A conflict goes to an implementer' "the conflict implementer brief names both rules folders" "reads $standards_implementer"
sec_has "## Landing" "the resolved tree is checked with the orchestration doc's call" "run the orchestration doc's Check record script, \`<plugin root>/scripts/check.sh <worktree path> <owner>\`, with the task's worktree as its \`<worktree path>\`, in one foreground Bash call with \`timeout: 600000\`, \`<plugin root>\` spelled as the path this session resolved; the script runs nothing on a tree with a green record"
line_lacks '^3\. A conflict goes to an implementer' "the landing reading the resolved tree's record itself" 'run nothing on a green record'
sec_has "## Landing" "no reviewer runs on the resolution" 'No reviewer runs: the story tier'"'"'s standards axis sees the resolution'
# a resolution always moves the task branch past the reviewed tip, so the Land script is called with
# the resolved tip, the tree just checked, never the reviewed one, and a refusal names that tip
sec_has "## Landing" "a moved-past refusal names the tip passed, reviewed or resolved" 'a `moved past <tip>` names the `<tip SHA>` you passed: the reviewed tip on a first call, the resolved tip after a resolution'
sec_has "## Landing" "the resolved tip is landed through the Land script with --ff-only" 'call the Land script again with the resolved tip, `git -C <worktree path> rev-parse HEAD`, the commit whose tree was just checked, as its `<tip SHA>` (the resolution moved `<task branch>` past the reviewed tip), and `--ff-only`'
sec_has "## Landing" "a refused fast-forward calls the Land script again without --ff-only" '`refused: diverged` calls the script again without `--ff-only`'
sec_has "## Landing" "a red on a resolved tree fails the landing" "\`<task-id> $pin_failed_red_after_conflict\`"
sec_has "## Landing" "the retry enters at the gate on the resolved branch" "its one retry is a fresh task orchestrator $pin_retry_at_gate_on_resolved_branch"
sec_has "## Landing" "the story orchestrator never gates a task" 'so you never gate a task yourself'
sec_has "## Landing" "a landing takes at most three conflict resolutions" "A landing takes at most **three $pin_conflict_resolutions**"
sec_has "## Landing" "the fourth conflict fails the task" '`<task-id> failed: conflict <task branch> after three resolutions`'
sec_has "## Landing" "a landing closes the task" "$pin_landing_closes_task: \`$pin_bd_close <task-id>\`"
# a story fix-up reports no tip SHA, so its tip is read from its worktree (dev-b8d.1.4 review 1)
sec_has "## Landing" "a story fix-up's tip is read from its worktree" "its \`<tip SHA>\` is $pin_rev_parse_head"
lacksf "the reviewed-tip guard repeated after a conflict resolution" "repeat 1's guards"
line_has "$anchor_conflict_implementer" "the conflict implementer's brief starts with the TMPDIR line" "$tmpdir_line"
line_has "$anchor_conflict_implementer" "the conflict implementer's brief carries the plain-command line" "$plain_command"
line_hase "$anchor_conflict_implementer" "the conflict implementer's brief puts the TMPDIR line ahead of the plain-command line" "$tmpdir_then_plain"
line_has "$anchor_conflict_implementer" "the conflict implementer's seam run timeout" 'with `timeout: 600000` on every seam run, never the check command or `<plugin root>/scripts/check.sh`'
line_has "$anchor_first_failure_report" "a first failure after a red on a resolved tree retries at the gate" 'that one enters at the gate on the resolved branch'
# any other first failure probes for the commits its attempt left, as implement-task's retry does (dev-a3c0)
line_has "$anchor_first_failure_report" "a first failure's retry runs the Cut-off probe" "step 4's Cut-off probe deciding its entry"
lacks "a closed report from the task orchestrator" '`<id> closed`'
# the short brief (dev-b8d.1.4): the task orchestrator runs /dev:task-orchestrator, spawned at
# opus, and the brief carries only what the run alone knows, a gate entry adding the branch,
# worktree, tip and the red record's log
line_has "$anchor_story_step_4_frontier" "the frontier spawn is at opus" "$pin_spawn_at_opus"
# a cut-off task the orchestration doc's Cut-off probe hits, on either worktree route, is respawned
# at the gate on the branch, worktree and tip the probe found (dev-b8d.1.4 review 1, dev-ndfi)
line_has "$anchor_story_step_4_frontier" "step 4 probes a cut-off task through the orchestration doc's Cut-off probe" "$probe_cite"
lacksf "a second copy of the cut-off probe's old hand-rolled branch test" 'log --oneline <branch>..task/<task-slug>'
lacksf_row "a second copy of the cut-off probe's trailer query" repo-plumbing-pins "the cut-off probe matches the Bead trailer on the commits its branch adds"
sec_has "$head_task_orchestrator_brief" "the gate entry covers a probe hit on either route" "a cut-off task orchestrator's replacement for which step 4's Cut-off probe hits"
lacksf "the gate entry limited to the hand-rolled route" 'whose hand-rolled `task/<task-slug>` carries commits'
sec_has "$head_task_orchestrator_brief" "the brief calls the task-orchestrator skill" "$pin_call_task_orchestrator_skill"
sec_has "$head_task_orchestrator_brief" "the brief carries only what the run alone knows" 'It carries only what this run alone knows'
sec_has "$head_task_orchestrator_brief" "the brief carries the plugin root literally" 'plugin root `<plugin root>`, spelled out as the absolute path'
sec_has "$head_task_orchestrator_brief" "the brief carries a retry's reason" '`retry: <first failure'"'"'s reason>`'
sec_has "$head_task_orchestrator_brief" "the brief's gate entry" "$gate_entry"
sec_has "$head_task_orchestrator_brief" "the gate entry's red log" "$pin_red_log_line"
lacks "the pasted task orchestrator brief" 'A task orchestrator is a subagent, not a skill'
line_has '^7\. ' "story red fix-up brief names each failing test script as its seam run" "$failing_script_clause"
line_has '^7\. ' "story fix-up brief names the seam run with its timeout" 'names the seam run, `timeout: 600000` on every seam run, and never the check command or `<plugin root>/scripts/check.sh`'
# every story-level fix-up after the first reuses the first's worktree and branch, the harness
# doc's fix-up route, where the skill had left it unstated whether up to three shared one slug,
# and reaches it with git -C on either route (dev-6da)
line_has '^7\. ' "a later story fix-up reuses the first's worktree and branch" "reuses the first's worktree and branch rather than taking a fresh one, on either route"
line_has "$anchor_git_follows_bullet" "an implementer in a worktree another reported runs git -C" 'into a worktree another reported (a later story-level fix-up, a conflict resolution) runs `git -C <worktree path> …` on either route'
line_has "$anchor_git_follows_bullet" "only the story orchestrator writes to the owner checkout" 'and you alone write there: a task orchestrator never touches it'
line_has '^7\. ' "a later story fix-up is spawned without isolation into that worktree" 'without `isolation`, into the worktree and branch the first fix-up reported'
# one story is one PR on `feat/<story-id>` (keyed or not); a finished story with an open agent
# task is guarded by one forge query; a story-closure wait says to merge and close; the
# sibling line carries the story id (chezmoi-9v4.1.5, ADR 0011)
hasc "integration branch is feat/<story-id> for keyed and keyless stories" 'named `feat/<story-id>`, keyed or not'
hasc "merge guard names the delivered story with an open agent task" 'a delivered story with an open `ready-for-agent` task'
hasc "merge guard covers a pr: line, a URL or the branch form" 'whose notes carry a `pr:` line'
hasc "merge guard's MERGED refusal says add mode" 'in add mode (or /dev:spec-to-stories'
hasc "merge guard's MERGED refusal closes the stray task" '; then close <task-id> (moved to the new story)'
hasc "step 3 defers to the forge decision of the merge guard" '(already decided in step 1 when the merge guard ran)'
# the guard's mechanism (the forge decision, the queries, the three outcomes, the local decision of a
# branch form) is the orchestration doc's Repo plumbing and Cut-off probe, pinned in section 6 (dev-yykg); the step cites it
# and keeps its trigger, its refusal lines and what it does when the state is unknown
hasc "merge guard cites the orchestration doc's Repo plumbing and Cut-off probe for its mechanism" "$merge_guard_cite"
hasc "merge guard: OPEN continues on the re-delivery path" 'the re-delivery path of steps 3 and 8'
row_phrase repo-plumbing-pins "the merge guard refuses a MERGED PR" && hasc "merge guard's MERGED refusal line" "$row_text with \`<story-id> $pin_refused_pr_already_merged;"
row_phrase repo-plumbing-pins "the merge guard refuses a PR closed unmerged" && hasc "merge guard's closed-unmerged refusal line" "$row_text with \`<story-id> $pin_refused_pr_closed_unmerged\`"
hasc "merge guard's add-mode hint covers an epic with no external ref" "(or $cmd_spec_to_stories_epic when the epic has no external ref)"
hasc "merge guard asks when the forge cannot tell" 'the forge cannot tell (no forge, or a branch-form `pr:` note)'
hasc "merge guard asks whether the PR or branch has merged" 'whether the PR, or for the branch form the branch, has merged into the default branch'
hasc "merge guard leaves the stray task until add mode carries its work over" 'until add mode has carried its work into a new story, so close it there then'
hasc "story-closure wait says to merge the PR and run /dev:close-story" 'merge its PR and run /dev:close-story <blocker-id>`'
hasc "a keyless story's branch is still feat/<story-id>" 'its branch is `feat/<story-id>`, as every story'"'"'s is (step 3)'
hasc "merge guard fires on a child that is not closed" 'while a child that is not closed (open, in_progress or blocked) is labelled `ready-for-agent`'
hasc "merge guard ends a spawned run with a failed: line" 'failed: <story-id> merge state unknown (<pr: value>): say whether it merged, then re-run'
hasc "merge guard finds the default branch as step 3 says" '`<default branch>` is found as step 3 says'
hasc "sibling line format carries the story id" '`<repo> <story-id> <url>`'
lacks "the sibling line as <repo> <url>" '`<repo> <url>`'
lacks "glossary's avoided term human task" "$pin_avoided_term_human_task"
# step 9 prunes and removes worktrees through the Worktree command (dev-god2), never with the
# sandbox disabled as a retry; it sweeps every worktree-agent-* and .worktrees/ worktree whose
# branch is merged into the integration branch, earlier runs' included, and reports a locked
# or unmerged one in the worktrees: line instead of forcing it (chezmoi-73d)
line_has '^9\. ' "step 9 prunes with the Worktree command" '`workflow-worktree prune <owner>`'
line_has '^9\. ' "step 9 removes with the Worktree command" '`workflow-worktree remove <owner> <absolute path>`'
lacks "worktree removal retried sandbox-disabled only after the denial" 'retry that one command with the sandbox disabled'
hasc "the sweep covers harness and hand-rolled worktrees" 'whose branch is `worktree-agent-*` or whose path is under `<owner>/.worktrees/`'
hasc "the sweep is keyed on the branch being merged into the integration branch" 'merged into `<branch>`'
# the sweep keeps to entries whose resolved path lies inside the owner checkout's resolved top
# level: a linked-worktree owner's list shows every checkout's worktrees, and git prints both
# paths with symlinks followed (dev-114)
line_has '^9\. ' "step 9 sweeps only worktrees inside the owner checkout" 'lies inside `<top>`'
# the pin of the owner's top level, named here so a reader sees it: the command that `<top>` is what it prints
pin_owner_top='`git -C <owner> rev-parse --show-toplevel`'
line_has '^9\. ' "step 9 resolves the owner's top level" "$pin_owner_top"
# an entry inside another listed worktree that itself lies inside <top> belongs to a linked
# worktree nested in the owner, and that worktree's own sweep is the one to remove it (dev-f61)
line_has '^9\. ' "step 9 skips worktrees of a checkout nested in the owner" 'inside another listed worktree'
# and spares that nested checkout itself: a .worktrees/ entry holding a listed worktree is
# another run's owner, whose remove would delete its children's unmerged work (dev-wcv)
line_has '^9\. ' "step 9 spares a nested owner that holds worktrees" 'holds another listed worktree'
hasc "report template names a nested owner in use" 'in use: holds <child path>'
# a nested owner that holds no listed worktree yet (before its run's first spawn) is still
# another run's checkout: under .worktrees/ only a hand-rolled task worktree, task/<slug>
# at .worktrees/<slug>, is swept, and any other entry is reported, not removed (dev-dzu)
line_has '^9\. ' "step 9 sweeps only a hand-rolled task worktree under .worktrees/" 'only a hand-rolled task worktree is swept'
line_has '^9\. ' "step 9 names a task worktree by its branch and path" '`refs/heads/task/<slug>` at `<top>/.worktrees/<slug>`'
line_has '^9\. ' "step 9 matches a task worktree's branch and path on one slug" 'the same `<slug>` in both'
line_has '^9\. ' "step 9 leaves a ticket/ worktree in place as not a task worktree" "reported as \`$pin_not_a_task_worktree\`, a \`ticket/<slug>\` worktree (the prefix before the rename) included"
hasc "report template names a .worktrees/ entry that is not a task worktree" "$pin_not_a_task_worktree"
lacks "a nested owner with no children swept by path alone" 'swept like any merged entry'
lacks "the sweep limited to this run's worktrees" 'every worktree the run made'
hasc "a locked or unmerged worktree is reported, not removed" 'reported with its path'
lacks "a locked or unmerged worktree forced" 'worktree remove[^`]* -(-force|f)'
hasc "report template shows the worktrees: line" 'worktrees: <absolute path>'
hasc "the worktrees: and stray: lines appear only with content" '`waiting:`, `worktrees:` and `stray:` lines appear only when they have content'
# step 9 names every untracked, non-ignored file left in the owner checkout on the report's
# stray: line and deletes none, so a file an agent wrote outside the scratch paths gets seen
# (dev-9ft, the .tmp-lint.sh left at the INFRA-33 run's repo root)
line_has '^9\. ' "step 9 lists the stray files" '`git -C <owner> status --porcelain --untracked-files=all`'
line_has '^9\. ' "step 9 lists them for a finished story too" "step 1's finished story included"
line_has '^9\. ' "step 9 deletes no stray file" 'none is deleted'
line_has '^9\. ' "the stray: line is absent with no stray file" 'there is no `stray:` line'
hasc "report template shows the stray: line" 'stray:   <path>'
lacks "step 9 deleting a stray file" 'git -C <owner> clean'
lacks "the resume: line printed only with content" '`resume:` lines appear only'
# the implementer, fix-up and conflict-resolving briefs start with the
# TMPDIR line, stated once in the Owner repo section with its two riders and named in the task
# orchestrator brief's steps 2, 3 and 4 (the landing) and the story review's fix-up (step 7); the
# Gitignore step counts the rule's four
# entries, /.tmp/ included (chezmoi-3eg)
hasc "TMPDIR line stated in the skill" "$tmpdir_export"
hasc "export repeated per Bash call" 'repeated at the head of every Bash call'
hasc "mktemp -d takes a template under .tmp" "$pin_mktemp_template"
line_has '^7\. ' "the story review's fix-up brief starts with the TMPDIR line" "$tmpdir_line"
# next to its TMPDIR line, every worktree brief carries the plain-command line inline: briefs that
# only cited the harness doc's Literal paths drew 14 guard refusals in INFRA-33's run (dev-ask);
# step 3 names it for both of its fix-up briefs
hasc "plain-command line stated in the skill" "$plain_command"
line_has "$anchor_owner_repo_bullet" "the Owner repo bullet states the plain-command line" "$plain_command"
line_hase "$anchor_owner_repo_bullet" "the Owner repo bullet puts the TMPDIR line ahead of the plain-command line" "$tmpdir_then_plain"
line_has '^7\. ' "the story review's fix-up brief carries the plain-command line" "$plain_command"
line_hase '^7\. ' "the story review's fix-up brief puts the TMPDIR line ahead of the plain-command line" "$tmpdir_then_plain"
# on the harness route the TMPDIR line is two steps: a bare pwd as the first Bash call, then the
# path it printed spelled literally in every later export, since agents left to fill in the path
# wrote $PWD and the guard refused it in INFRA-35's run (dev-r1p)
line_has "$anchor_owner_repo_bullet" "the Owner repo bullet states the bare pwd step" "$pwd_step"
line_has "$anchor_owner_repo_bullet" "the Owner repo bullet spells the path literally in later exports" "$spelled"
line_hase "$anchor_owner_repo_bullet" "the Owner repo bullet puts the bare pwd step ahead of the path spelled literally" "$tmpdir_pwd_spelled"
lacks "the retired fill-in-the-pwd-path wording" 'fills in the path `pwd` prints'
lacks "Gitignore step counts three entries" "the rule's three entries"
line_has '^7\. ' "the story review (step 7) points at the orchestration doc's Review verdict" "$verdict_cite"
# the story reviewers' briefs and the fix-up briefs point at the harness doc's Shell commands section (dev-elkb)
line_has '^7\. ' "the story review's sub-agent briefs point at the harness doc's Shell commands section" "each sub-agent's brief points at $shell_section"
line_has '^7\. ' "the story review's fix-up brief points at the harness doc's Shell commands section" "it points at $shell_section and cites that doc for its Commits rule"
line_has "$anchor_conflict_implementer" "the conflict implementer's brief points at the harness doc's Shell commands section" "for its Commits rule and pointing at $shell_section"
lacks "the zero-findings bar" "$pin_retired_zero_findings_bar"
# the check target probe, its refusal and the once-per-run resolution are the orchestration doc's "Repo plumbing
# and Cut-off probe" section, pinned in section 6 (dev-yykg, dev-de4, dev-b3p, ADR 0015); scripts/test-check-target.sh
# runs the pinned query on scratch repos; step 3 cites it, and the
# run's check command still goes in every brief and gates step 7
C="^   $apply_probe"
line_has "$C" "step 3 applies the orchestration doc's Repo plumbing and Cut-off probe" "$apply_probe"
line_has "$C" "step 3 resolves the check command through the repo plumbing and Cut-off probe" "$pin_its_check_target, whose \`<check command>\`"
line_has "$C" "the run's check command goes in every brief" 'every task orchestrator brief carries and step 7 gates on'
line_has "$C" "the Gitignore commit is the rule's, in the repo plumbing and Cut-off probe" "$pin_gitignore_commit"
line_has "$C" "the forge decision is the repo plumbing and Cut-off probe's" "$pin_forge_decision"
plumbing_copies
lacks "the retired grep for the check target" "grep -q .\\^check:"
lacks "the retired lint-command resolution" 'resolve the owner repo.s \*\*lint command\*\*|`make lint` when `<owner>`.s makefile has a `lint` target'
lacksf "the retired lint placeholder" '`<lint>`'
# the story gate (step 7) is the orchestration doc's Tier gates loop on the integration branch tip, the
# story tier of its table (dev-9k5.1.9): it exits when the checks are green on the tip the review
# called clean; each pass reads the checks from the check records first (a recorded tree runs
# nothing, an unrecorded one is checked once in the clean owner checkout and recorded), then
# compares the reviewed tip the story keeps in its review: note; the review's spec axis is the
# story's body and its standards axis what entered since the task reviews; a red or a blocking
# verdict goes to a fresh fix-up and the loop starts over, three per story, the fourth failed; the
# minors fix-up reruns the checks and spends nothing; the story orchestrator lands its fix-up
# itself, no separate landing agent (section 5 sweeps the merger); "Running the checks" is gone. Step 8 leaves the PR a
# draft, its Evidence the delivered tip's check record; step 9 leaves the records in place
G7='^7\. '
hase "step 7 is the story gate" '^7\. \*\*Story gate\.\*\*'
line_has "$G7" "the story gate names its tier of the orchestration doc's table" "the story tier of the orchestration doc's table"
line_has "$G7" "the story gate exits on green checks at the tip the review called clean" 'it exits when the checks are green on the tip the review called clean'
line_has "$G7" "the story gate runs the checks first in each pass" "$gate_first"
line_has "$G7" "the story gate reads the tree only of a clean owner checkout" 'confirm the owner checkout is clean, `git -C <owner> status --porcelain` prints nothing'
# the guard (dev-9k5.1.9 review 1): the owner checkout on <branch>, untracked files counted and
# why, the failed line naming the files, its exit classified as step 6 says
line_has "$G7" "the story gate confirms the owner checkout is on the integration branch" '`git -C <owner> branch --show-current` prints `<branch>`'
line_has "$G7" "the story gate's off-branch failed line" '`failed: <story-id> not on <branch>`'
line_has "$G7" "the story gate's clean-checkout guard says why untracked files count" 'untracked files count, since the check command runs on the working tree while the record keys on the committed tree'
line_has "$G7" "the dirty-checkout failed line names the files" '`failed: <story-id> owner checkout dirty: <files>`, `<files>` the paths that status call printed, classified as step 6 says'
line_has "$G7" "the story gate leaves the green-record read to the script" 'resolved. The script reads the tip'"'"'s tree record itself: on a green record it runs nothing, whichever orchestrator wrote it'
line_has "$G7" "the story gate has the script check a red-recorded tree again" 'a red record is no check run, so the script checks the tree again'
line_lacks "$G7" "the story gate reading the green record itself" "$rec_green"
line_lacks "$G7" "the story gate reading the record path itself" 'its record is `<owner>/.tmp/checks/<tree>/record`'
line_lacks "$G7" "the story gate skipping the run on a red record" "$rec_any"
line_has "$G7" "the story gate checks a red's fix-up that commits nothing again" "$rec_fixup"
line_has "$G7" "the story gate exits on a green tip its review: note still names" 'a green on a tip the `review:` note still names exits'
# the check-record call is defined once, in the orchestration doc's Check record, and step 7
# names it with <owner> for the worktree path (dev-9k5.1.9 review 1)
line_has "$G7" "the story gate runs the script with <owner> as its worktree path" "the orchestration doc's Check record script, \`<plugin root>/scripts/check.sh <owner> <owner>\`, with \`<owner>\` as its \`<worktree path>\`, in one foreground Bash call with \`timeout: 600000\`"
line_lacks "$G7" "a second copy of the check-record call" "$rec_call"
line_has "$G7" "the story keeps the reviewed tip in its notes" "The story keeps the reviewed tip in its notes: its \`review:\` note names the tip the gate exits on after a clean review, so a rerun reviews only a tip that has moved past it"
# the story review round is numbered on from the notes, not from 1 per run, and its note names
# the tip it read (dev-9k5.1.9 review 1)
hasc "step 1 reads the story review notes" '`review:` and `story review <round>` (step 7)'
line_has "$G7" "the story review round continues across runs" "\`<round>\` one more than the last \`story review\` note's round step 1 read (1 when there is none)"
line_has "$G7" "the story review note names the reviewed tip" '`bd -C <owner> note <story-id> "story review <round> <tip SHA>: <findings>; <verdict line>"`'
line_has "$G7" "a green tip the review called clean exits the gate" "$gate_same"
line_has "$G7" "the story review's spec axis is the story's body" "the spec axis is the story's body"
line_has "$G7" "the story review's standards axis is what entered since the task reviews" "the standards axis is what entered since the task reviews: the $pin_conflict_resolutions and the coherence across tasks"
# the story review and its fix-ups name both rules folders, in the task tier's words (ADR 0018,
# dev-7mkq.1.6)
line_has "$G7" "the story review brief names both rules folders and the breach form" "read against $standards_reviewer"
line_has "$G7" "the story fix-up brief names both rules folders" "reads $standards_implementer"
# the standards axis gets its inputs: the base SHA, each merge's resolution and the fix-up
# commits since the last story review (dev-9k5.1.9 review 1)
line_has "$G7" "the story review names the base SHA" '`<base>`, `git -C <owner> merge-base <default branch> <branch>`'
line_has "$G7" "the standards axis gets each merge's resolution" '`git -C <owner> show --remerge-diff <merge>`'
line_has "$G7" "the standards axis gets the fix-up commits since the last story review" "\`git -C <owner> log --no-merges --grep='^Bead: <story-id>\$' <since>..<branch>\`"
line_has "$G7" "a red or a blocking verdict goes to a fresh fix-up and starts the loop over" "$pin_red_or_blocking_to_fresh_fix_up"
line_has "$G7" "the minors fix-up reruns the checks and spends no budget" 'the minors fix-up reruns the checks and spends no budget'
line_has "$G7" "the story fix-up fixes the note's in-scope minors" "the blocking findings and the minors in the story's scope"
line_has "$G7" "what a story fix-up leaves unfixed goes to the inbox" 'you capture each one left in the inbox'
# a fixed claim the diff does not bear out leaves the minor unfixed (dev-ioa4)
line_has "$G7" "each minor reported fixed is checked against the fix-up's diff" "you check each minor it reports fixed against the fix-up's diff"
line_has "$G7" "a minor the diff does not touch counts unfixed and goes to the inbox" 'a minor whose named file and line the diff does not touch counts as unfixed'
line_has "$G7" "a failed story gate captures its unfixed minors" "Before any \`failed:\` line this step sends to step 9, a guard's or the fourth failure's, capture in the inbox every minor of this run's \`story review\` notes that no fix-up's report names as fixed"
line_has "$G7" "the story gate's budget is three fix-ups, red or blocking" 'The budget is three fix-ups per story, red or blocking alike'
line_has "$G7" "the story gate's fourth failure skips delivery" 'the fourth failure skips step 8 and goes to step 9'
line_has "$G7" "the story gate's stall line" '`failed: <check> <command>`'
line_has "$G7" "the story gate's stall line for a review" "(a review's as \`failed: review $pin_code_review_name\`)"
line_has "$G7" "the story gate lands its fix-up itself by the Landing procedure" "you land its branch by the same procedure as a task's, the Landing section below"
line_lacks "$G7" "the story gate's minors fix-up spending budget" "a minors-only review's included"
lacksf "the retired Running the checks paragraph" '**Running the checks.**'
# on the first step 7 line, the checks come before the reviewed-tip compare and the review
unchanged_file || awk -v g="$gate_first" -v m="$gate_same" -v r="$pin_code_review_name" \
  '/^7\. / { i = index($0, g); k = index($0, m); j = index($0, r); ok = (i && k && j && i < k && k < j); seen = 1; exit } END { exit !(seen && ok) }' "$f" \
  || bad "missing: the story gate (step 7) runs the checks before the reviewed-tip compare and the two-axis review"
line_has '^8\. ' "the deliver step leaves the PR a draft" "$pin_pr_stays_a_draft"
# step 3 runs the Delivery section's stray-commit check and cites the Delivery authority, never step 8
line_has "$anchor_step_3_draft_pr" "step 3 runs the Delivery section's stray-commit check" "first run the orchestration doc's Delivery section's **stray-commit check**"
# step 3 and step 8 cite the stray-commit script by name (dev-skn5.1.6)
line_has "$anchor_step_3_draft_pr" "step 3 cites the stray-commit script by name" 'stray-commit check** through its **stray-commit script**, `<plugin root>/scripts/stray-commit.sh <owner> <default branch>..<branch>`, in one foreground Bash call, `<plugin root>` spelled as the path this session resolved (a hit ends the run there, as that section says)'
line_has "$anchor_step_3_draft_pr" "step 3 pushes on the Delivery authority" "($cite_delivery_authority)"
line_lacks "$anchor_step_3_draft_pr" "step 3 pointing at step 8's stray-commit check" "step 8's **stray-commit check**"
# step 8 reuses step 3's citation by name (dev-skn5.1.6)
line_has '^8\. ' "step 8 cites the stray-commit script by name" 'run through the orchestration doc'"'"'s **stray-commit script** as step 3 does'
line_has '^8\. ' "step 8 opens the draft itself" 'open the draft after the push if step 3 could not'
line_has '^8\. ' "step 8 appends the sibling line" 'append the sibling line (rebuilt as in step 3)'
line_has '^8\. ' "step 8 runs the sibling refresh" "only then run step 3's sibling refresh"
line_lacks '^8\. ' "a second copy of the forge gate in step 8" "$pin_forge_wait_script"
line_lacks '^8\. ' "a second copy of the stray-commit check in step 8" '--no-merges --format='
row_sweep implement-spec-pins "mark ready with gh" && line_lacks '^8\. ' "the deliver step marking the PR ready" "$row_text"
row_sweep implement-spec-pins "mark ready with tea" && line_lacks '^8\. ' "the deliver step marking the PR ready with tea" "$row_text"
# a story whose last delivered: note names another tip than the branch's current one is not finished,
# so a refused push or a later fix-up gets delivered again (dev-1b5i)
line_has '^   The tasks are ' "a stale delivered: note unfinishes the story" 'its last `delivered:` note names the branch'"'"'s current tip'
line_has '^   The tasks are ' "a stale delivered: tip sends the run on through step 6 to delivery" 'a `delivered:` note naming another tip runs on through step 6 (an empty frontier) to steps 7 and 8'
# step 1 does not count a story with a later checks red: note as finished, so a re-delivery's
# red check is not hidden by the earlier delivery's pr: note (dev-xc2 review 1)
line_has '^   The tasks are ' "a checks red: note unfinishes the story" 'with no `checks red:` line after it'
# the in-flight list names the delivered-tip gap too, not only the missing pr: note (dev-1b5i)
line_has '^   - every child is ' "the story gate's finished-short-of line names the delivered tip" 'a `delivered:` note naming the current tip'
hasc "report template shows the checks: line" 'checks:  skipped: <no forge | no workflows | none reported>'
hasc "report template's failed: line names a red forge check" 'or forge check <name> <run URL>'
hasc "report template's failed: line names a merge conflict" 'or merge conflict <PR URL>'
hasc "step 8 leaves a conflicted story not finished" 'A red forge check or a PR git cannot merge leaves the story not finished'
line_has '^9\. ' "step 9 leaves the check records alone" 'Leave `<owner>/.tmp/checks/` in place: a record outlives the run and a resumed run reads it'
line_lacks '^9\. ' "step 9 removes the check records" '`rm -rf <owner>/.tmp/checks`'
# a run that ends failed on a red keeps the red tree's log in place for the human, the
# failed: line's words unchanged, and no run removes the records (dev-15s)
line_has '^9\. ' "step 9 names the red check's log on a failed: check run" 'leaves the red check'"'"'s log in place, whole rather than tailed'
line_lacks '^9\. ' "a rerun reading a red record as checked" 'reads the record as checked red'
line_lacks '^9\. ' "step 9 removing the records on any run" 'removes the records'
line_lacks '^9\. ' "step 9 tying the records to step 8's Evidence copy" 'step 8 having copied'
line_has '^7\. ' "the red fix-up brief points at the log path and the failing test scripts" 'for a red, the record'"'"'s log path, `<owner>/.tmp/checks/<tree>/log` with `<tree>` from `git -C <owner> rev-parse <branch>^{tree}`, and each failing test script'
line_has '^7\. ' "the red fix-up brief pastes no output" ', no pasted output;'
line_lacks '^7\. ' "the red fix-up brief naming the failing command" "the failing command and the record's log path"
hasc "report template's failed: line names the check" 'or <check> <command>'
# the report marks the PR a draft and always carries the resume line (dev-9k5.1.9 review 1)
hasc "report template marks the PR a draft" 'PR:      <url> (draft)'
hasc "the resume: line always appears" 'the `resume:` line always appears'
lacks "the retired Evidence phrase" 'the command and its output'

fi

# ---- 16. /task-orchestrator: the task tier as a skill, spawned only, to a reviewed branch ----
# what was /implement-story's task orchestrator brief (dev-b8d.1.4): typed bare it refuses in one
# line naming the two skills that spawn it; two entries selected by the brief; one report line,
# reviewed: with the branch, worktree and tip, needs split: or failed:; no write to the owner
# checkout and no close, the story orchestrator landing the branch and closing the task. The
# brief's pins below moved here with it, anchored on the skill's own step lines
if doc 16 "/task-orchestrator" "$skills/task-orchestrator/SKILL.md"; then
# the reviewed: line ends with the owed cases (dev-hscs)
hasc "the reviewed: line carries the owed cases" 'with ` owed: <script>:<case>` appended, several joined by commas'
hasc "the spawned-only refusal names the two skills that spawn it" "\`/dev:task-orchestrator is spawned only, $pin_spawned_by; run one of those instead.\`"
hasc "typed bare it refuses with exactly one line" 'Typed bare, or called without that brief, refuse with exactly one line'
opening_has "the frontmatter says spawned only" "Spawned only, $pin_spawned_by"
hasc "the brief carries only what the story run alone knows" 'The brief carries only what the story run alone knows'
hasc "the rest is derived from the task bead" 'Everything else you derive from the task bead'
hasc "the gate entry's brief line" "$gate_entry"
hasc "the gate entry's red log line" "$pin_red_log_line"
# two entries, no modes: claim for a fresh task, the gate when the branch carries commits
hasc "the claim entry" 'the **claim entry**, for a fresh task'
hasc "the gate entry" 'the **gate entry**, when the branch already carries commits'
hasc "the entry is selected by the brief" 'selected by the brief and never by you'
hasc "the gate entry runs no step 2 on a fresh budget" "$pin_with_fresh_budget and no step 2"
# the route is chosen where step 2 spawns: isolation only for the session's own checkout and a brief that
# does not order the hand-rolled route, which a spawned /dev:implement-task orders (dev-o703.1.3)
line_has '^2\. ' "step 2 uses isolation only when the brief does not order the hand-rolled route" 'when `<owner>` is your session'"'"'s repo and your brief does not say `worktree route: hand-rolled`'
hasc "the brief may carry the worktree route" '`worktree route: hand-rolled`, which orders step 2'"'"'s hand-rolled route'
# the one report line: reviewed:, needs split: or failed:
hasc "the reviewed: report line" '`<task-id> reviewed: <task branch> <worktree path> <tip SHA>`'
hasc "the needs split: report line" '`<task-id> needs split: <proposed cut>`'
hasc "the failed: report line" '`<task-id> failed: <reason>`'
hasc "exactly one report line" 'Report exactly one line'
lacks "a closed report line" '<task-id> closed'
# never the owner checkout, never the close
hasc "no write to the owner checkout" 'You never write to the owner checkout'
hasc "the story orchestrator lands and closes" 'The story orchestrator lands your branch there and closes the task; you never close it'
lacks "a write command on the owner checkout" 'git -C <owner> (merge|commit|switch|reset|checkout|push)'
lacks "the task closed by the task orchestrator" "$pin_bd_close"
# spawning ends the turn, Bash in the foreground only (chezmoi-p4q)
hasc "task orchestrator's spawn ends the turn" 'then end your turn: its report'
hasc "the skill names the harness doc's Idle rule" "The $cite_harness_idle_rule binds you too"
# the implementer and fix-up briefs give check and test runs an explicit ten-minute `timeout`
# (dev-7k0, INFRA-30)
for step in 2 3; do
  line_has "^$step\. " "the task orchestrator's step $step: check and test timeout" "$pin_timeout_600000"
done
# a fresh task orchestrator starts at round 1 whatever earlier attempts noted, the Tier gates'
# fresh budget; a replaced implementer's no reset holds within one task orchestrator (dev-drw)
CUT='^A subagent that returns an API error'
line_has "$CUT" "a fresh task orchestrator starts at round 1" 'so you start at round 1'
line_has "$CUT" "the fresh start ignores earlier attempts' notes" 'whatever `checks <n>:` or `review <n>:` notes earlier attempts left'
line_has "$CUT" "the fresh start points at the orchestration doc's Tier gates" "your task starts over from \`<branch>\`'s tip (the orchestration doc's Tier gates)"
line_has "$CUT" "a replaced implementer's no reset holds within one task orchestrator" 'no reset within this task orchestrator'
# the task tier's implementer, fix-up and standards reviewer briefs name both rules folders, in the
# story tier's words (dev-co6, ADR 0018, dev-7mkq.1.6)
line_has '^2\. ' "the task implementer brief names both rules folders" "reads $standards_implementer"
line_has '^3\. ' "the task fix-up brief names both rules folders" "reads $standards_implementer"
line_has '^3\. ' "the task spec reviewer brief leaves both rules folders to the standards reviewer" "$standards_spec_reviewer"
line_has '^3\. ' "the task standards reviewer brief names both rules folders and the breach form" "read against the skill's smell baseline and $standards_reviewer"
# the implementer and fix-up briefs start with the TMPDIR line, then the plain-command line
# (chezmoi-3eg, dev-ask); on the harness route the TMPDIR line is two steps (dev-r1p)
hasc "task orchestrator brief points at the harness doc's TMPDIR rule" "the harness doc's TMPDIR rule"
for step in 2 3; do
  line_has "^$step\\. " "task orchestrator step $step's brief starts with the TMPDIR line" "$tmpdir_line"
done
line_has '^2\. ' "task orchestrator step 2's brief carries the plain-command line" "$plain_command"
# the implementer and fix-up briefs say seam run and never the check command or the script
line_has '^2\. ' "the implementer brief says seam runs at the story's test seams" "does seam runs at the story's test seams"
# the implementer's reset names the command that matches no ask rule (dev-16ml, INFRA-43)
line_has '^2\. ' "the implementer brief names the reset command" 'first runs `git -C <worktree path> reset --keep <branch>`'
line_has '^2\. ' "the implementer brief's seam run fallback is the touched modules' tests" "the touched modules' tests for a standalone task that names no seams"
line_has '^2\. ' "the implementer brief says the implementer never runs the check command or the script" 'never runs the check command or `<plugin root>/scripts/check.sh`'
line_has '^3\. ' "the fix-up pointer brief says seam run and never the check command or the script" 'it says seam run and never the check command or `<plugin root>/scripts/check.sh`'
line_has '^3\. ' "the red fix-up brief names each failing test script as its seam run" "$failing_script_clause"
line_has '^3\. ' "the dirty-worktree brief names the failing step, never a failing command" 'the failing step (a name to read, never run)'
line_lacks '^3\. ' "the red fix-up brief listing a failing command" 'the failing command, the log path'
line_has '^3\. ' "the blocking fix-up brief's seam runs carry the timeout and never the check command" 'seam runs at the story'"'"'s test seams (the touched modules'"'"' tests for a standalone task that names no seams) with `timeout: 600000`, never the check command or `<plugin root>/scripts/check.sh`'
line_lacks '^[23]\. ' "every check and test run in the briefs" 'every check and test run'
line_has '^3\. ' "task orchestrator step 3's brief carries the plain-command line" "$plain_command"
line_has "$anchor_task_orchestrator_header" "the task orchestrator header carries the plain-command line" "$plain_command"
line_has '^2\. ' "task orchestrator step 2's brief names the bare pwd step" "$pwd_step"
line_has '^2\. ' "task orchestrator step 2's brief spells the path literally in later exports" "$spelled"
# the order of each brief, the TMPDIR line then the plain-command line; step 3 holds three briefs
line_hase '^2\. ' "task orchestrator step 2's brief puts the TMPDIR line ahead of the plain-command line" "$tmpdir_then_plain"
line_hase '^3\. ' "task orchestrator step 3's three briefs each put the TMPDIR line ahead of the plain-command line" "$tmpdir_then_plain.*$tmpdir_then_plain.*$tmpdir_then_plain"
line_hase "$anchor_task_orchestrator_header" "the task orchestrator header puts the TMPDIR line ahead of the plain-command line" "$tmpdir_then_plain"
line_hase '^2\. ' "task orchestrator step 2's brief puts the TMPDIR line, the bare pwd step and the spelled path in order" "$tmpdir_line.*$tmpdir_pwd_spelled"
# the reviewer brief carries the two tags and the verdict line, and step 3 points at the
# orchestration doc's Review verdict (chezmoi-49k)
for phrase in "$pin_verdict_clean" "$pin_verdict_blocking" "$pin_blocking_or_minor" 'within the budget above'; do
  line_has '^3\. ' "task orchestrator step 3's reviewer brief" "$phrase"
done
line_has '^3\. ' "task orchestrator step 3 points at the orchestration doc's Review verdict" "$verdict_cite"
# the reviewer briefs and both fix-up briefs point at the harness doc's Shell commands section (dev-elkb)
line_has '^3\. ' "the task reviewer briefs point at the harness doc's Shell commands section" "Both reviewer briefs point at $shell_section"
line_has '^3\. ' "the red fix-up brief points at the harness doc's Shell commands section" "It points at $shell_section"
line_has '^3\. ' "the blocking fix-up brief points at the harness doc's Shell commands section" "It points at $shell_section"
# the implementer and both fix-up briefs state the three forms beside their plain-command line
# (dev-c5dh, INFRA-45); the fix-ups share step 3's line, so each form is pinned there twice
line_has '^2\. ' "the implementer brief says file edits go through the Edit tool" "$forms_edit"
line_has '^2\. ' "the implementer brief says a commit message with trailers goes through a message file" "$forms_commit"
line_has '^2\. ' "the implementer brief says a glob passed as a flag is quoted" "$forms_glob"
line_has '^3\. ' "the red fix-up brief says file edits go through the Edit tool" "$forms_edit"
line_has '^3\. ' "the red fix-up brief says a commit message with trailers goes through a message file" "$forms_commit"
line_has '^3\. ' "the red fix-up brief says a glob passed as a flag is quoted" "$forms_glob"
line_has '^3\. ' "the blocking fix-up brief says file edits go through the Edit tool" "$forms_edit"
line_has '^3\. ' "the blocking fix-up brief says a commit message with trailers goes through a message file" "$forms_commit"
line_has '^3\. ' "the blocking fix-up brief says a glob passed as a flag is quoted" "$forms_glob"
line_has '^2\. ' "the implementer brief says a script runs as the TMPDIR prefix then the script call alone" "$script_shape"
line_has '^3\. ' "the red fix-up brief says a script runs as the TMPDIR prefix then the script call alone" "$script_shape"
line_has '^3\. ' "the blocking fix-up brief says a script runs as the TMPDIR prefix then the script call alone" "$script_shape"
lacks "the zero-findings bar" "$pin_retired_zero_findings_bar"
# the skill states its tier of the orchestration doc's table, the run's check command from its brief, and
# cites the harness doc in one line (dev-9k5.1.7); its tier reports a reviewed branch (dev-b8d.1.4)
H="$anchor_task_orchestrator_header"
hase "the tier opens on the task orchestrator" "$H"
for pin in "your tier is the task tier of the orchestration doc's table|the skill names its tier of the orchestration doc's table" \
  'you build with one implementer in a worktree|the tier builds with one implementer in a worktree' \
  'check with the check command|the tier checks with the check command' \
  "review the task's body as the spec axis and the task diff as the standards axis, on the next model up, at \`low\` only a standards reviewer for a diff that changes a comment, doc, skill text or test header describing behaviour, fix up|the tier reviews the task body and diff on the next model up, at low a standards review of changed prose only" \
  'fix up by pointer brief in the same worktree|the tier fixes up by pointer brief in the same worktree' \
  'report the reviewed branch for the story orchestrator to land|the tier reports its reviewed branch for the story orchestrator to land' \
  'exit when the checks are green on the tip the review called clean|the tier exits on green checks at the tip the review called clean' \
  'within three fix-ups|the tier budgets three fix-ups'; do
  line_has "$H" "${pin#*|}" "${pin%%|*}"
done
line_lacks "$H" "the tier's conflict resolutions" "$pin_conflict_resolutions"
line_has "$H" "the skill cites the harness doc in one line" 'The harness mechanics are in `<plugin root>/references/harness.md`'
line_has "$H" "every brief it sends cites the harness doc" 'every brief you send cites it in one line'
# the story orchestrator resolves the check command once per run and the brief carries it; the
# skill never resolves it itself (dev-yyu)
line_has "$H" "the tier's check command is the brief's" 'check command `<check command>`'
line_has "$H" "the skill never resolves the check command itself" 'never resolve it yourself'
row_sweep repo-plumbing-pins "the check target is read from make's database" && line_lacks "$H" "the per-task check target lookup" "$row_text"
line_lacks "$H" "the per-task check command by Makefile convention" "Makefile has a \`check\` target"
# the Tier gates (step 3): checks ahead of the reviewers, each check one record call,
# a red noted, a red and a blocking verdict both to a fresh fix-up on one budget of three, a low
# task exiting on green (dev-cq0.1.4, dev-1xf.1.2)
G3='^3\. \*\*Task gate\*\*, every complexity'
hase "task orchestrator step 3 opens with the task gate, every complexity" "$G3"
line_has "$G3" "the loop step cites the orchestration doc's loop" "as the orchestration doc's Tier gates rule says"
line_has "$G3" "a red starts the loop over from the checks" 'A red spawns a fresh implementer on the fix-up and the loop starts over from the checks'
line_has "$G3" "a blocking verdict starts the loop over from the checks, never straight to the reviewers" 'a blocking verdict spawns a fresh implementer on the fix-up and the loop starts over from the checks, never straight to the reviewers'
line_has "$G3" "a clean verdict exits the loop" '**Clean** exits the loop'
# a new or changed fixture case runs end to end at the gate, since the check skips an unrun
# one: seed, one subagent at the seed's brief, assert, the assert record kept beside the check
# record; both reviewers' blocking lists count a case with no assert record (dev-lf9v, INFRA-45)
line_has "$G3" "the gate seeds, runs a subagent on and asserts each new or changed fixture case" 'when the task'"'"'s diff adds or changes a case in one, then on the green tip, for each such case, in the task'"'"'s worktree, you run its test script'"'"'s `seed <case>`, spawn one subagent at the complexity'"'"'s implementation model to follow the brief the seed prints'
line_has "$G3" "the gate runs the assert in one foreground call with the long timeout" 'run `assert <case>` in one foreground Bash call with `timeout: 600000`'
line_has "$G3" "the fixture subagent brief starts with the TMPDIR line and the plain-command line and points at the Shell commands section" 'its own brief starting with the TMPDIR line, then the plain-command line, one plain `git` or `bd` command per Bash call, every path spelled out, and pointing at the Shell commands section of `<plugin root>/references/harness.md`'
line_has "$G3" "the gate records the assert beside the check record" 'keep the assert'"'"'s output as the case'"'"'s **assert record** beside the check record'
line_has "$G3" "the assert record sits at the owner's check-record path for the case" '`<owner>/.tmp/checks/<tree>/assert-<case>`'
line_has "$G3" "the gate notes each assert's result on the task bead" 'note <task-id> "assert <case>: <pass or fail>"'
line_has "$G3" "the spec reviewer brief names each fixture case and its assert record" "the spec reviewer's brief names each such case and the assert record's path"
line_has "$G3" "a fixture case with no assert record is a blocking finding" 'a new or changed fixture case with no assert record (a missing test, whatever the check'"'"'s green)'
# a case whose printed brief needs agent levels below its runner is owed, not run: the gate follows the
# orchestration doc's Owed run, and it is no blocking finding (dev-hscs, INFRA-52)
line_has "$G3" "a fixture case that needs agent levels below its runner is owed, not run" 'case whose printed brief needs agent levels below its runner is owed, not run'
line_has "$G3" "the gate follows the orchestration doc's Owed run" "the orchestration doc's Owed run (its note, no fix-up or retry, the report suffix)"
line_has "$G3" "an owed case is no blocking finding" 'with no assert record (a missing test, whatever the check'"'"'s green) that is not owed (Owed run)'
line_has "$G3" "the task gate's checks run before step 3's reviewer" "handled as a \`medium\` task's is (the \`review <round>:\` note, a blocking verdict to a fresh implementer on the fix-up, a clean round's minors); for \`medium\` and \`high\`, $pin_spawn_two_reviewers"
unchanged_file || ! grep -E "$G3" "$f" | sed 's/Green: .*//' | grep -qF -- "$pin_spawn_two_reviewers" || bad "present: task orchestrator step 3 spawns a reviewer ahead of the checks' green"
# one reviewer per axis, combined into one verdict line (dev-bzd)
line_has "$G3" "the task review spawns one reviewer per axis" "$pin_spawn_two_reviewers, one per axis"
line_has "$G3" "the two reviewers combine their reports into one verdict line" 'Combine the two reports into one verdict line'
line_lacks "$G3" "the reviewer told to spawn the skill's sub-agents" "the skill's two sub-agents spawned"
line_has "$G3" "a code-only low task exits the loop on green checks" 'Green: a `low` task whose diff touches no comment, doc, skill text or test header describing behaviour exits the loop, go to step 4; a `low` task whose diff does spawns one **standards reviewer** at `sonnet`'
line_has "$G3" "a low task changing such prose gets one standards reviewer at sonnet" 'a `low` task whose diff does spawns one **standards reviewer** at `sonnet`, the low complexity'"'"'s review model'
line_has "$G3" "the low standards reviewer checks Doc claims carry their conditions" 'against the personal standard "Doc claims carry their conditions" (`~/.claude/rules/doc-claims-carry-conditions.md`) and the code it describes'
line_has "$G3" "the low standards reviewer calls the code-review skill itself" "told to call the Skill tool with \`mattpocock-skills:code-review\` and do that skill's standards sub-agent brief itself, spawning no one"
line_has "$G3" "the low standards reviewer's brief says what it does without the personal rule file" 'where `~/.claude/rules/doc-claims-carry-conditions.md` is absent it checks each touched sentence'
line_has "$G3" "the low standards verdict is handled as a medium task's is" "its one \`verdict:\` line is the note's verdict, handled as a \`medium\` task's is"
line_has "$anchor_task_step_2_implementer" "task orchestrator step 2's implementer runs no gate and spawns no one" 'The implementer runs no gate and spawns no one'
# the check record keyed by the tree SHA, written only by the task orchestrator; only a green
# record skips the run (dev-9k5.1.7, dev-6qi, dev-vnf)
line_has "$G3" "the gate keys the check on the tree SHA" '`git -C <worktree path> rev-parse HEAD^{tree}`'
line_has "$G3" "the gate reads the tree only of a clean worktree" 'First confirm the worktree is clean, `git -C <worktree path> status --porcelain` prints nothing; a dirty worktree goes to a fresh implementer as a red does'
line_lacks "$G3" "the clean-worktree guard that hides untracked files" '`git -C <worktree path> status --porcelain --untracked-files=no`'
line_has "$G3" "the gate leaves the green-record read to the script" 'The script reads the tip'"'"'s tree record itself: on a green record it runs nothing, whichever orchestrator wrote it'
line_has "$G3" "the gate has the script check a red-recorded tree again" 'a red record is no check run, so the script checks the tree again and replaces the record'
line_lacks "$G3" "the gate reading the green record itself" "$rec_green"
line_lacks "$G3" "the gate reading the record path itself" 'its check record is `<owner>/.tmp/checks/<tree>/record`'
line_lacks "$G3" "the gate skipping the run on a red record" "$rec_any"
line_has "$G3" "the task gate checks a red's fix-up that commits nothing again" "$rec_fixup"
line_has "$G3" "the gate runs the shipped script in one foreground call" 'run `<plugin root>/scripts/check.sh <worktree path> <owner>` (`<worktree path>` the task'"'"'s worktree path) in one foreground Bash call with `timeout: 600000`'
line_has "$G3" "the gate cites the orchestration doc's Check record script" "the orchestration doc's Check record script"
line_lacks "$G3" "the gate running the check command itself" 'run the check command in one foreground Bash call'
line_lacks "$G3" "a second copy of the check-record call in the skill" "$rec_call"
line_has "$G3" "the gate names the orchestration doc's Check record as the writer's rule" "Only you write a record, never an implementer (the orchestration doc's Check record)"
line_has "$G3" "the gate reviews with mattpocock-skills:code-review" "$pin_code_review_tool"
line_has "$G3" "the reviewer brief names the worktree's HEAD diff on either route" 'Name the worktree path and this diff in both briefs, on either route: `git -C <worktree path> diff <branch>...HEAD`, since a gate entry'"'"'s branch can be a `worktree-agent-<id>` one'
line_lacks "$G3" "a reviewer diff naming a task/<task-slug> branch that a gate entry may not have" 'diff <branch>\.\.\.task/<task-slug>'
line_lacks "$G3" "the per-round check log" 'checks-<round>-<k>.log'
line_has "$G3" "a red gate reads the tail the script prints, never the whole output" 'Red: read the tail the script prints'
line_has "$G3" "a red gate's note form (checks <round>: red <command>)" '`bd -C <owner> note <task-id> "checks <round>: red <command>"`'
line_has "$G3" "a green gate writes no note" 'a green writes no note'
line_has "$G3" "the gate's fix-up brief points at the log path and the failing test scripts" 'the log path, each failing test script'
line_has "$G3" "the gate's fix-up brief pastes no output" ', and no pasted output, and it says seam run'
line_has "$G3" "red and blocking fix-ups share one budget of three, the fourth failure is failed" 'The budget is three fix-ups of either cause; the fourth red or blocking verdict is `failed`'
line_has "$G3" "the minors fix-up after a clean verdict spends no budget and advances no round" 'The minors fix-up spends no budget and advances no round'
line_has "$G3" "the blocking fix-up fixes the note's in-scope minors" "fixes the note's blocking findings and its minors in the task's scope"
line_has "$G3" "a minor unfixed when the task is reported reviewed or failed goes to the inbox" 'Every minor still unfixed when you report the task reviewed or failed goes to the inbox'
line_has "$G3" "a minor reported fixed whose named file and line the fix-up's diff leaves untouched counts unfixed" 'a minor a fix-up reports fixed whose named file and line its diff does not touch counts as unfixed (dev-ioa4)'
line_has "$G3" "a blocking round's out-of-scope minors go to the inbox" "the note's minors you judge out of the task's scope go to the inbox at once"
lacks "the retired run-the-gate-again wording" 'run the check gate again, and on green spawn a reviewer again'
# step 4 reports the reviewed branch and lands nothing: the landing is the story tier's
R4='^4\. \*\*Report the reviewed branch\.\*\*'
hase "step 4 reports the reviewed branch" "$R4"
line_has "$R4" "step 4 lands nothing and closes nothing" 'You land nothing and close nothing'
line_has "$R4" "step 4 reads the reviewed tip" "$pin_rev_parse_head"
# a standalone task without ## Test seams names no seam, so the no-seam-test blocking case does
# not apply to it, and its implementer's tests go where tdd agrees them (dev-b8d.1.6)
line_has "$G3" "the no-seam-test case skips a standalone task without test seams" 'a standalone task whose body has no `## Test seams` names no seam, so this case does not apply'
line_has "$anchor_task_step_2_implementer" "a standalone task's implementer tests where tdd agrees them" "where \`tdd\` agrees them when it has none"
# the spec reviewer reads a standalone task's own ## Test seams, as the implementer's brief does
# (dev-b8d.1.6 review 2)
line_has "$G3" "the spec reviewer reads a standalone task's own test seams" "and the story's test seams, or a standalone task's own body's \`## Test seams\`, where those criteria must be exercised"
fi

# ---- 17. /implement-task: a standalone task delivered as a PR opened ready ----
# the story tier with a frontier of one (dev-b8d.1.6): typed, it refuses a bead of another type, a
# story's task (naming /dev:implement-story <story-id>) and one not ready-for-agent; it reuses the
# story orchestrator's plumbing (the make probe and its refusal, the forge decision, the gitignore
# rule, task/<id> off the default branch with a branch: note), spawns one task orchestrator with
# the short brief, lands its reviewed branch through the Land script with --ff-only, and delivers
# by the orchestration doc's Delivery section: the PR opened ready, delivered: before pr:, then the close;
# with no forge the pushed branch and checks: skipped: no forge. A rerun applies the merge guard on the pr: note and
# re-enters at the gate on a failed run's commits with a fresh budget; the report ends on resume:.
# Spawned by a caller, the owner is the worktree its brief names (dev-o703.1.3).
if doc 17 "/implement-task" "$skills/implement-task/SKILL.md"; then
# the standalone task passes an owed run up on its report and carries it out when typed (dev-hscs)
hasc "implement-task reads the owed cases off the reviewed: line" 'a trailing ` owed: <script>:<case>` names cases owed to the top-level session'
hasc "implement-task carries out or reports the owed runs after its delivery" '**Owed runs.** A delivered task, and a finished one a rerun finds, may owe runs'
hasc "a finished task runs the owed runs and the stray scan only" 'run only step 5'"'"'s **Owed runs** and step 6'"'"'s stray scan'
hasc "a branch update that delivers runs the owed runs" 'A branch update that delivers runs step 5'"'"'s **Owed runs** after its'
hasc "the branch update's last step goes through the owed runs" 'Go to step 5'"'"'s **Owed runs** of'
hasc "implement-task report has an owed: line" 'owed:    <task-id> <script>:<case> <branch> <tip SHA> <owed | pass | fail>'
opening_has "the frontmatter names a standalone task" 'Implement one standalone task bead'
hasc "implement-task removes the landed task's worktree with the Worktree command (dev-god2)" '`workflow-worktree remove <owner> <worktree path>`, then `workflow-worktree prune <owner>`'
hasc "report template's failed: line names a merge conflict" 'or merge conflict <PR URL>'
# the three refusals, each one line that creates nothing
hasc "the non-task refusal" '`<id> is of type <type>, not a task; /dev:implement-task takes a standalone task bead id.`'
hasc "the story-task refusal names /dev:implement-story" "\`<id> refused: its parent <story-id> is a story; run $cmd_implement_story\`"
hasc "the not-ready refusal" '`<id> refused: not ready-for-agent'
# the story tier with a frontier of one, no story bead and no story gate
hasc "the story tier with a frontier of one" "$pin_story_tier_frontier_of_one"
hasc "no story gate" "$pin_no_story_bead_or_gate"
# the plumbing: the same make probe and refusal, the forge decision, the gitignore rule, the branch
# the make probe, its refusal, the forge decision, the Gitignore commit and the merge guard's
# mechanism are the orchestration doc's Repo plumbing and Cut-off probe (section 6 pins them, dev-yykg); the skill cites
# it and repeats none of it
hasc "the repo plumbing and Cut-off probe cited for the check target" "$plumbing_cite"
hasc "the repo plumbing and Cut-off probe's Check target" "$pin_its_check_target"
hasc "the repo plumbing and Cut-off probe's Gitignore commit" "$pin_gitignore_commit"
hasc "the repo plumbing and Cut-off probe's Forge decision" "$pin_forge_decision"
plumbing_copies
hasc "the branch feat/<id> off the default branch" 'git -C <owner> switch -c feat/<task-id> <default branch>'
hasc "the branch: note" 'bd -C <owner> note <task-id> "branch: feat/<task-id>"'
# one task orchestrator, the short brief
hasc "one task orchestrator through the skill" "$pin_call_task_orchestrator_skill"
hasc "the task orchestrator at opus" "$pin_spawn_at_opus"
hasc "the brief's gate entry" "$gate_entry"
# the landing is the orchestration doc's Land script with --ff-only, its refusal wrapped in the failed:
# line shape; a review: note's resume path re-lands the noted tip through the same call, which
# reports landed with nothing merged, so a green record never keys a tree the checkout lacks
# (dev-jv82, dev-skn5.1.4)
hasc "the landing calls the Land script with --ff-only" 'land it through the orchestration doc'"'"'s **Land script**, `<plugin root>/scripts/land.sh <owner> <branch> <task branch> <tip SHA> --ff-only`, in one foreground Bash call, `<plugin root>` spelled as the path this session resolved'
# the delivery's stray-commit check runs through the orchestration doc's stray-commit script, cited by name (dev-skn5.1.6)
hasc "the delivery cites the stray-commit script by name" 'its stray-commit check before any push (run through the orchestration doc'"'"'s **stray-commit script**, `<plugin root>/scripts/stray-commit.sh <owner> <range>`, in one foreground Bash call, `<plugin root>` spelled as the path this session resolved)'
hasc "a refusal is wrapped in the failed: line shape" 'A `refused: <reason>` ends the run with `failed: <task-id> <reason>`, the refusal'"'"'s reason wrapped in the `failed:` line shape'
hasc "a diverged refusal names both branches" 'a `diverged` is ended as `failed: <task-id> <branch> diverged from <task branch>`'
hasc "a moved-past refusal names the reviewed tip" 'a `moved past <tip>` names the reviewed `<tip SHA>`'
hasc "the resume path re-lands the noted tip through the Land script" 'it first calls the Land script as step 4 does, with `<branch>` as `<task branch>`, the note'"'"'s tip as `<tip SHA>` and `--ff-only`: that tip is already in `<branch>`, so the script runs its guards, merges nothing and reports `landed <sha>`'
hasc "the resume path's refusal is the failed: line" 'a `refused: <reason>` ends the run with `failed: <task-id> <reason>`; it then goes straight to step 5'
lacks "the resume path that goes straight to step 5" 'failed at delivery: go straight to step 5'
# a task is reopened when its last delivered: note names the same tip as its last review: note and its
# `bd history <task-id> --events` (newest first, every notes update carrying the whole notes so far)
# lists a closed or a reopened event above the lowest updated event whose New notes carry that delivered:
# line (the one whose Old notes lack it), so a later notes update above the old close does not hide it; a
# branch update writes its delivered: note after the close, so only the reopened event is above it
# (dev-o703.1.4); plain bd history
# shows no notes, so it cannot order the two. A closed event's New: line is the close reason, not the
# notes. It is built again, the unclaim and the Cut-off probe still applying, since a rebuild cut off after
# the reopen has commits the probe finds. A review: note on the branch tip with no reopen (its last
# delivered: note naming another tip, none, or that tip with no close or reopen after it: a run cut off before the
# pr: note or before the close) resumes at delivery (dev-jj4x)
hasc "a review: note resumes at delivery only for a task not reopened" 'its last `review:` note names `<branch>`'"'"'s tip (`git -C <owner> rev-parse <branch>`), and the task is not reopened (its last `delivered:` note names another tip or none, or names that tip with no close or reopen after it: a run cut off between the `delivered:` and `pr:` notes, or between the `pr:` note and the close, as when a reopened task rebuilt to tip B is cut off after `delivered: B` before the close, whose `closed` and `reopened` events predate `delivered: B`), that means an earlier run landed the reviewed tip and failed at delivery'
hasc "a reopened task is one closed after its last delivered: note on the last review: note's tip" 'A task is **reopened** when its last `delivered:` note names the same tip as its last `review:` note and `bd -C <owner> history <task-id> --events` (newest first, every notes update carrying the whole notes so far; a `closed` event'"'"'s `New:` line is the close reason, `delivered: <pr url>`, not the notes) lists a `closed` or a `reopened` event above (later than) the lowest `updated` event whose New notes carry that `delivered:` line, the one whose Old notes lack it (step 5 closes it at delivery, and a closed task'"'"'s branch update writes that line after the close, so only the `reopened` event is above it; plain `bd history` shows no notes and cannot order the two): it was delivered in full and wanted again for more work, so the run does not re-deliver the old tip and goes on to the unclaim and the Cut-off probe below, which a reopened task passes like any other'
lacks "the ambiguous first-carry wording for the updated event" 'New notes first carry'
hasc "the merge guard's open PR builds and delivers again" 'OPEN: the Merge guard'"'"'s outcome, and build and deliver again (steps 2 to 5 once more, on it)'
lacks "a reopened task skipping the Cut-off probe" 'skips the Cut-off probe'
lacks "the false reason the probe would hit old commits" 'the old commits would hit it'
hasc "a conflict landing is the failed: line" 'so it is a script fault: end the run with `failed: <task-id> conflict landing <task branch>`'
hasc "the landed tip is noted" 'bd -C <owner> note <task-id> "review: <tip SHA>"'
# delivery: the orchestration doc's Delivery section, the PR opened ready, the notes in order, the close
hasc "delivery by the orchestration doc's Delivery section" "as the orchestration doc's Delivery section says, with the standalone task as its unit"
hasc "the PR opened ready, not draft" 'opened **ready**, not draft'
# a tree with no green record is checked by the shipped script run on the owner checkout, a red
# ending on the failed: check make check line, and the check records stay after a delivery (dev-9x6c.1.7)
hasc "the delivery runs the Check record script on the owner checkout" 'Run the orchestration doc'"'"'s Check record script, `<plugin root>/scripts/check.sh <owner> <owner>`, with `<owner>` as its `<worktree path>`, in one foreground Bash call with `timeout: 600000`, `<plugin root>` spelled as the path this session resolved'
hasc "the delivery leaves the green-record read to the script" 'The script reads the tip'"'"'s tree record itself: on a green record it runs nothing, and a red or missing record is checked; a red ends the run with `failed: check make check`'
lacks "the delivery reading the green record itself" 'with no green record there (`exit=0` in `<owner>/.tmp/checks/<tree>/record`)'
lacks "the clean-up removing the check records" 'rm -rf <owner>/.tmp/checks'
lacks "a draft PR for a standalone task" 'gh pr create --draft|"WIP: '
hasc "delivered: precedes pr:" 'the `delivered:` and `pr:` notes in that order'
hasc "the task closes at delivery" "$pin_bd_close <task-id> --reason \"delivered: <pr: value>\""
hasc "no forge: the pushed branch is the deliverable" 'the pushed branch is the deliverable'
hasc "no forge: the skipped-checks line" "$pin_checks_skipped_no_forge"
# a rerun: the merge guard on the pr: note, and a gate entry on a failed run's commits
hasc "the merge guard" '**Merge guard.**'
hasc "the merge guard's merged refusal" "\`<task-id> $pin_refused_pr_already_merged"
hasc "the merge guard's closed-unmerged refusal" "\`<task-id> $pin_refused_pr_closed_unmerged\`"
hasc "the merge guard cites the orchestration doc's Repo plumbing and Cut-off probe for its mechanism" "$merge_guard_cite"
hasc "the merge guard's open PR delivers again" 'and deliver again (steps 2 to 5 once more, on it)'
hasc "the branch form's refusals name the pr: value" 'the `pr:` value stands in for `<url>` in the refusals'
# a finished task touches nothing: no worktree removed (review 2)
hasc "a failed run re-enters at the gate" 'its next spawn is a gate entry'
hasc "the probe for a failed run's commits is the orchestration doc's Cut-off probe" "$probe_cite"
lacksf_row "a second copy of the cut-off probe's trailer query" repo-plumbing-pins "the cut-off probe matches the Bead trailer on the commits its branch adds"
hasc "the gate entry starts a fresh budget" "$pin_with_fresh_budget"
# the report: the story block minus the story lines, ending on resume:
hasc "the report's task line" 'task:    <task-id> <title>'
hasc "the report's resume line" 'resume:  /dev:implement-task <task-id>'
# the spawned form (dev-o703.1.3): the owner is a worktree the brief names, the same procedure
# with the owner as its parameter; what a spawned run does with no user to ask and what it
# hands back to its caller is stated
hasc "the frontmatter names the spawned form" 'spawned by a caller whose brief names its owner worktree'
hasc "a spawned owner is a worktree of the repo already on the task branch" 'a worktree of the repo whose beads hold the task, already on `feat/<task-id>`'
hasc "a spawned brief whose path is no worktree on the task branch is refused" '`<task-id> refused: <owner> is not a worktree on feat/<task-id>`'
hasc "a spawned run's task orchestrator brief orders the hand-rolled route" 'A spawned run adds `worktree route: hand-rolled` to it'
hasc "a spawned run's implementer worktree is hand-rolled inside the owner" 'is hand-rolled inside `<owner>`'
hasc "a worktree an earlier typed or spawned invocation left outside the owner is missed by the probe" 'a worktree left outside `<owner>` by an earlier `/dev:implement-task`, typed in the repo or spawned with another owner worktree, is not found by that probe'
hasc "a leftover on a worktree-agent branch is rebuilt from a claim entry" 'If it is on a `worktree-agent-<id>` branch, the probe'"'"'s next spawn is a claim entry and the earlier commits go unused'
hasc "a leftover with the task branch checked out fails the hand-rolled add in the task orchestrator's step 2" 'if `task/<task-id>` is checked out there, the hand-rolled `workflow-worktree add` fails in the task orchestrator'"'"'s step 2, which reports `failed:`, and step 4 ends the run after its one retry'
hasc "the caller clears a leftover by removing the worktree and keeping its branch, which the probe then finds" 'with `workflow-worktree remove`, which keeps its branch, and the probe then finds that branch by its commits'"'"' `Bead:` trailer'
hasc "a spawned merge guard that cannot decide ends the run" 'ends instead with `failed: <task-id> merge state unknown (<pr: value>): say whether it merged, then re-run`'
hasc "a spawned run's merge-state-unknown is no case for the same brief" 'A `merge state unknown` line is the exception, answered as step 1 says'
hasc "a spawned run is already on the task branch, so step 2 only writes the note" 'so neither switch runs and only the `branch:` note is written'
hasc "the owner worktree is never removed by the run" '`<owner>` itself is never removed here'
hasc "a resume: naming the task, undelivered, is answered by spawning again with the same brief" 'When `resume:` names `<task-id>` and the task is not delivered, typing it in the repo would stop at step 2'"'"'s switch'
hasc "a split's resume: names a bead nothing holds, typed or spawned with an owner worktree of its own" 'After a split, `resume:` names the first new bead, which no worktree holds on `feat/<new-id>`: it is typed in the repo, or spawned with a brief naming an owner worktree of its own'
hasc "a delivered task needs no spawn" 'A delivered task needs no spawn: a rerun reports it from its notes'
hasc "a spawned merge-state-unknown is answered by the person, not by the same brief" 'Its caller does not spawn again with the same brief, which reaches the same undecided guard'
hasc "a spawned merge-state-unknown goes to the person through the caller's report" 'it hands the `failed:` line to the person, who types `/dev:implement-task <task-id>` after the caller removes the owner worktree'
lacks "a story line in the report" '^ *story: '
lacks "a human: or waiting: line in the report" '^ *(human|waiting): '
# the branch update (dev-o703.1.4): a rerun on a task whose open PR is conflicted merges the
# default branch into the task's branch and delivers the same PR again
hasc "a closed task's open PR is read for a conflict" 'OPEN and conflicted: run the **branch update**'
hasc "a closed task whose PR is not conflicted is finished" 'A closed task in any other state is finished'
hasc "an open task whose delivery ended at the forge gate enters the branch update when its PR is conflicted" 'whose last `checks red:` note names `<branch>`'"'"'s tip, with or without `merge conflict`'
update_heading="## Branch update"
sec_has "$update_heading" "a reviewed update that was never delivered resumes at the fast-forward" 'starts at step 5 on that tip'
sec_has "$update_heading" "the reviewed tip is noted before the fast-forward, so a cut-off between them resumes" 'noted before the merge below'
sec_has "$update_heading" "the merge is of the default branch, never a rebase" 'merges `origin/<default branch>` into it, never a rebase'
sec_has "$update_heading" "a change outside the conflicted paths is its own commit, or the stray-merge check refuses it" 'goes in a commit of its own after the merge'
sec_has "$update_heading" "the resolved tree is checked by the Check record script" '`<plugin root>/scripts/check.sh <worktree path> <owner>`'
sec_has "$update_heading" "the review is standards only" 'one **standards reviewer** and no spec reviewer'
sec_has "$update_heading" "the review reads what each merge resolved by hand" 'show --remerge-diff <merge>'
sec_has "$update_heading" "three fix-ups at most" 'Three fix-ups at most, red or blocking alike'
sec_has "$update_heading" "the stray-commit range is the one the Delivery section picks" "the range the Delivery section's stray-commit check picks"
hasc "the delivery's stray-commit range is the one the Delivery section picks" "\`<range>\` being the one that check picks for a standalone task's branch"
hasc "the Cut-off probe passes over an unfinished update, whose commits the Land script reads as stray" 'A branch holding default-branch commits `<branch>` lacks does not count as a hit'
sec_has "$update_heading" "the merge reuses a worktree an earlier run left" '`workflow-worktree add <owner> task <task-slug> <branch>`, which reuses a worktree'
sec_before "$update_heading" "a cut-off merge's files are staged before the stash, which git refuses over unmerged paths" '`git -C <worktree path> add -A`' '`git -C <worktree path> stash push -m "<task-id> cut-off merge"`'
sec_before "$update_heading" "a cut-off merge is stashed before it is forgotten, or a cut-off between the two leaves edits no rerun clears" '`git -C <worktree path> stash push -m "<task-id> cut-off merge"`' '`git -C <worktree path> merge --quit`'
hasc "the report names each stash a cut-off merge left" 'holding `<task-id> cut-off merge` goes on a `stash:` line'
hasc "a reported stash is found by its message, since a later stash shifts its index" 'finds the stash by that message'
sec_has "$update_heading" "a dirty worktree with no merge to clear ends the run on a failed: line" '`failed: <task-id> branch update: <worktree path> is dirty; stash or discard its edits`'
sec_has "$update_heading" "an update already pushed merges again when its PR conflicts" 'starts at step 1 when the PR is conflicted and that tip is already pushed'
sec_has "$update_heading" "a branch that holds the default branch already skips the merge" 'skip the rest of this step and go to step 2'
sec_has "$update_heading" "the landing is a fast-forward to the reviewed tip" 'git -C <owner> merge --ff-only <tip SHA>'
sec_has "$update_heading" "the push is plain, with no force" '`git -C <owner> push -u origin <branch>`, with no force of any kind'
sec_has "$update_heading" "the forge gate reads the pushed tip" "the Delivery section's forge gate"
sec_has "$update_heading" "new delivered: and pr: notes" 'a new `delivered:` note, then a new `pr:` note'
sec_has "$update_heading" "a closed task stays closed" 'A closed task stays closed'
sec_has "$update_heading" "a task its delivery left open closes at the redelivery" 'left open by a merge conflict or a red check closes here'
# each step's number and name opens its line, so the order is the order of the lines
update_prev=
for update_step in Merge Check "Standards review" Fix-ups Fast-forward Push "Forge gate" Notes; do
  [ -z "$update_prev" ] || sec_before "$update_heading" "the branch update's $update_prev comes before its $update_step" "**$update_prev.**" "**$update_step.**"
  update_prev=$update_step
done
fi

# ---- 9. /close-story: the task check counts children as the finished-story definition does ----
if doc 9 "/close-story" "$skills/close-story/SKILL.md"; then
# a child carrying needs-triage or wontfix is a note with nothing to implement, not a task
# to wait for; any other open child is named with its status and label, so the remedy is
# readable from the refusal line (chezmoi-afn)
hasc "task check skips untriaged children" "$pin_carries_needs_triage"
hasc "refusal names status and label" 'open tasks <child> <status> <label>'
lacks "refusal without the label" 'open tasks <child> <status>, \.\.\.'
# the Forgejo/Gitea query names the story's repo, as the intro promises for every forge
# command and as /implement-story's merge guard does; without --repo, a workspace session
# reads whichever repo the shell sits in (dev-hac)
hasc "Forgejo/Gitea query names the repo" 'tea api --repo <path> repos/{owner}/{repo}/pulls/<n>'
# the forge command runs as the orchestration doc's Forge decision says, rerun only on its config error or
# a sandbox denial, never on any other failure (dev-aosb)
hasc "forge command runs plainly first, rerun only on the config error or a sandbox denial" "and rerun with the sandbox disabled only on its config error or a sandbox denial."
lacks "Forgejo/Gitea query without --repo" "$pin_tea_api_without_repo"

fi

# ---- 10. the story DAG in the tracker and orchestration docs (ADR 0011) ----
# a feature's stories form a DAG of text blockers, each naming a human gate task or a story;
# the one-text-blocker and no-chains rules are retired. Section 5 sweeps "only text blocker"
# and "chains are out of scope"; the wider chains wording is scoped to these two docs.
for d in "$refs/issue-tracker.md" "$refs/orchestration.md"; do
  doc 10 "story DAG" "$d" || continue
  has "story DAG" "$pin_story_dag"
  has "human gate task" 'human gate task'
  # read as one line, so a phrase wrapped across a line break is still caught; the match stops
  # at a period, so it spans a paragraph break only where a paragraph ends without one. Section
  # 5's "chains are out of scope" is blanked first, so a seed of it fails there alone
  unchanged_file || ! tr -s '[:space:]' ' ' < "$f" | tr '[:upper:]' '[:lower:]' | sed "s/$pin_chains_out_of_scope//g" \
    | grep -qE -- 'chains[^.]{0,120}out of scope' || bad "present: retired story-DAG wording in $f (chains[^.]{0,120}out of scope)"
done
# a story held only by a story-closure blocker ends the run as a human stop naming the merge
# and the /close-story; a publish task waits on its story's tasks, not its repo's
f=$refs/orchestration.md
if [ -f "$f" ]; then
section "10. story DAG: $f"
hasc "story-closure human stop" "$merge_then_close"
has "publish task ready on its story's tasks" "as soon as its story's implementation tasks close"
lacks "publish task ready on its repo's tasks" "its repo's implementation tasks close"
fi
# the story body shows only blocker lines a step fills; a middle story of a chain is ordered
f=$refs/issue-tracker.md
if [ -f "$f" ]; then
section "10. story DAG: $f"
lacks "gate task line no step fills" '<repo> <gate task id>'
# the story cut writes a story line or a publish placeholder (step 2's skipped form too), so
# "the only lines" of step 4 would contradict step 2
has "story cut writes no gate task id" 'never a line naming a gate task id'
lacks "story cut's lines contradict step 2" 'the only lines the story cut writes'
has "middle story of a chain" 'in the middle of a chain'
# a repo session may hold several home stories, each the epic bead's child, or the stories
# gather (bd children <epic-id>) misses one; the task cut is one topological pass, since a
# dependency wave is one batch of cutters per DAG level and never splits a story
has "every repo-session story under the epic" '# repo session: every story'
lacks "one home story with a parent" 'Only the home story has a parent'
has "task cut in one topological pass" "$pin_one_topological_pass"
# the pass is per story, not per edge: a dependent with two publish blockers gets every bump
# before its other tasks (steps 4 and 5)
has "task cut ordered per story" "$pin_one_topological_pass over the stories"
lacks "task cut ordered per edge" "$pin_one_topological_pass over the edges"
lacks "middle story split across waves" 'opens its own wave'
has "deploy split waits on the earlier story's closure" 'that `/dev:close-story` requires closed'
# a re-cut blocks every open task but the bumps on every bump, so no bump blocks on itself
# or on another bump and step 5 holds
has "re-cut exempts the bumps" 'every open task of the story that is not a bump'
lacks "re-cut blocks a bump on itself" 'every open task of the story is blocked'

fi

# ---- 11. namespace rule: only dev: and mattpocock-skills: ----
# our skills are dev:<skill>, mattpocock's are mattpocock-skills:<skill>. A bare /<skill> or a
# /<other>:<skill> in a skill doc, any doc under docs/, the runbook, the project CLAUDE.md or
# the root glossary fails, and so does a namespaced one naming no skill; a path (/tmp/x) and a
# built-in command do not count as skills. The implement-spec skill passed as $1 is scanned too, wherever it
# lives. In docs/specs/ only the existence check is skipped: a spec names the skills its
# stories have yet to build.
plugin=${PLUGIN_SKILLS:-$(ls -d "$HOME"/.claude/plugins/cache/claude-plugins-official/mattpocock-skills/*/skills 2>/dev/null | sort -V | tail -1)}
# the plugin's skill names, listed once per run: a skill dir sits at the plugin's skills level,
# directly or under one category dir (engineering/tdd), and is not a subdirectory of another
# skill (tdd/scripts); listed when the first mattpocock-skills: token is checked
plugin_skills= plugin_listed=
list_plugin_skills() {
  plugin_listed=1
  [ -d "$plugin" ] || return 0
  # one listing: the SKILL.md files that make a dir a skill ("S"), then the candidate dirs ("D")
  plugin_skills=$({ find "$plugin" -maxdepth 2 -name SKILL.md | sed 's/^/S /'
    find "$plugin" -mindepth 1 -maxdepth 2 -type d | sed 's/^/D /'; } 2>/dev/null | awk '
    { path = substr($0, 3) }
    /^S / { sub(/\/SKILL\.md$/, "", path); skill[path] = 1; next }
    { parent = path; sub(/\/[^\/]*$/, "", parent); if (!(parent in skill)) { sub(/.*\//, "", path); print path } }' | sort -u)
}
builtin=" model add-dir code-review plugin sandbox clear mcp help config tmp compact init permissions hooks resume agents bug context cost doctor exit login logout memory pr-comments review status statusline terminal-setup vim ide install-github-app release-notes rewind export usage theme output-style loop schedule security-review simplify run fewer-permission-prompts keybindings-help update-config claude-api "

# the /command tokens of files $@, one "<file><tab><token>" line per distinct pair, in one awk
# run rather than one per file. A slash starts a command only at the start of a
# line or after whitespace, an opening delimiter or an opening backtick (so not a/b, ~/x, a URL,
# a closing tag, <home>/x, $(pwd)/x or a closing `x`/y). The name is [a-z-]+ with an optional
# :skill; what follows it tells a command from a path (/tmp/x, /x.sh) or a placeholder
# (/dev:<x>): a command ends at a space, the end of line or punctuation, and a ":" or "." that
# ends a sentence still counts, so adjacent commands and "/skill." or "/skill: x" are checked.
cmd_tokens() { # <file>...
  local out
  # LC_ALL=C: a multibyte char (arrow, em dash) next to a slash must not abort awk; an extractor
  # failure is the caller's to report, never swallowed by the sort
  out=$(LC_ALL=C awk -v q="'" '{
    if (!index($0, "/")) next
    line = $0; inc = 0; i = 0
    # visit the slashes and backticks in order rather than every character: the regression
    # test runs this over every doc over a thousand times
    while (1) {
      s = index(substr(line, i + 1), "/"); b = index(substr(line, i + 1), "`")
      if (!s && !b) break
      if (!s || (b && b < s)) { i += b; inc = !inc; continue }
      i += s
      p = (i > 1) ? substr(line, i - 1, 1) : ""
      ok = (p == "" || p ~ /[ \t(\[{|,;"*_=]/ || p == q || (p == "`" && inc))
      # a ">" opens a command only when it is not the end of a <placeholder>: <home>/x is a path
      if (p == ">" && substr(line, 1, i - 1) !~ /<[^ \t<>]*>$/) ok = 1
      if (!ok) continue
      rest = substr(line, i + 1)
      if (!match(rest, /^[a-z][a-z-]*(:[a-z-]+)?/)) continue
      tok = substr(rest, 1, RLENGTH); c = substr(rest, RLENGTH + 1, 1); d = substr(rest, RLENGTH + 2, 1)
      if (c ~ /[\/_A-Z0-9<]/) continue
      if (c == ":" && (tok == "dev" || tok == "mattpocock-skills")) continue   # a namespace alone
      if (c == "." && d ~ /[A-Za-z0-9_]/) continue
      if (c == ":" && d != "" && d !~ /[ \t,;.)`]/) continue
      sub(/-+$/, "", tok)
      print FILENAME "\t" tok
    }
  }' "$@") || return 1
  [ -z "$out" ] || printf '%s\n' "$out" | sort -u
}
# every namespaced /command token in $@ maps to a skill directory: dev: ones under the
# skills dir, mattpocock-skills: ones under the plugin skills dir. Bare and unknown-namespace
# tokens are the loop's below, which calls this for every doc it scans.
# A dev: name passes only when its skill dir exists, so a dropped, renamed or typo'd skill fails.
cmds() { # <token>...
  local tok name
  for tok in "$@"; do
    name=${tok##*:}
    case "$tok" in
      dev:*) [ -d "$skills/$name" ] || bad "/$tok names no skill" ;;
      mattpocock-skills:*)
        if [ ! -d "$plugin" ]; then
          bad "/$tok cannot be resolved: plugin skills dir not found (${plugin:-unset}; install mattpocock-skills or set PLUGIN_SKILLS)"
        else
          [ -n "$plugin_listed" ] || list_plugin_skills
          case $'\n'"$plugin_skills"$'\n' in
            *$'\n'"$name"$'\n'*) ;;
            *) bad "/$tok names no skill" ;;
          esac
        fi ;;
    esac
  done
}
section "11. namespace rule"
# a token's verdict reads its file and the layout of the skills and plugin dirs; with
# LINT_UNCHANGED listing both dirs, a file it lists is skipped, as the queued checks skip it
scanned=() trees_unchanged=1
for given in "$skills" "$plugin"; do
  case $unchanged in *$'\n'"$given/"$'\n'*) ;; *) trees_unchanged= ;; esac
done
while IFS= read -r f; do
  [ -f "$f" ] && scanned+=("$f")
done < <({ find "$docs" "$refs" "$skills" -type f -name '*.md' 2>/dev/null
  echo "$runbook"; echo "$user_claude_md"; echo "$glossary_md"; echo "${1:-}"; } | grep . | sort -u \
  | if [ -n "$trees_unchanged" ]; then drop_unchanged; else cat; fi)
pairs=
[ "${#scanned[@]}" -eq 0 ] || pairs=$(cmd_tokens "${scanned[@]}") || bad "token extractor failed on ${scanned[*]}"
while IFS=$'\t' read -r f tok; do
  [ -n "$tok" ] || continue
  # specs and ADRs keep the words of their day, so no existence check runs on them
  case "$f" in "$docs/specs/"*|"$docs/adr/"*) ;; *) cmds "$tok" ;; esac
  case "$tok" in dev:*|mattpocock-skills:*) continue;; esac
  case "$builtin" in *" $tok "*) continue;; esac
  bad "bare or unknown skill namespace in $f: /$tok (use dev:<skill> or mattpocock-skills:<skill>)"
done <<<"$pairs"

# ---- 12. /retro: step 2 names the transcript shape and the two mining recipes ----
# the pins are fragments, so a recipe can be reworded without a lint edit
if doc 12 "/retro" "$skills/retro/SKILL.md"; then
hasc "one JSON object per line" 'one JSON object per line'
hasc "the timestamp field named" '`.timestamp`'
hasc "the tool call object" '`.type == "tool_use"`'
hasc "the tool result object" '`tool_result`'
hasc "calls live in message.content" '`.message.content[]`'
hasc "the schema-text trap" 'tool schemas'
hasc "the jq timeline recipe selects the call objects" 'select(.type=="tool_use")'
hasc "the jq timeline recipe stamps each call" '.timestamp as $t'
hasc "the grep tally recipe" 'sort | uniq -c'
hasc "the directory-wide timeout" "$pin_timeout_600000"
hasc "the 120-second default named" "$pin_120_second_default"
lacks "the bare grep instruction" 'grep the whole slug directory'
fi

# ---- 13. the brief rule: no plugin-root variable inside a brief block ----
# a brief spells the plugin root literally (the orchestration doc's Plugin root rule): Bash never has
# CLAUDE_PLUGIN_ROOT, in the epic orchestrator's session or a subagent; the harness fills it in only in the
# skill text it loads, which a brief's subagent never sees, so a brief naming the variable sends
# it to a doc it cannot open. A brief block is a markdown quote: it opens on a line starting with
# `>`, indented or not (implement-spec's sits inside a list item), and runs to the next blank
# line, so a wrapped line that drops the `>` is still inside it. The variable outside one is the
# skill's own to resolve and passes.
section "13. brief rule"
# one awk over every skill doc, the quote state reset at each file's first line
brief_files=()
while IFS= read -r -d '' f; do
  unchanged_file || brief_files+=("$f")
done < <(find "$skills" -type f -name '*.md' -print0 2>/dev/null | sort -z)
[ "${#brief_files[@]}" -eq 0 ] || while IFS=$'\t' read -r f n line; do
  bad "plugin-root variable in a brief in $f:$n (spell the plugin root literally; the orchestration doc's Plugin root rule): $line"
done < <(awk -v name="$pin_plugin_root_variable" '
  FNR == 1 {inq=0} /^[[:space:]]*>/ {inq=1} /^[[:space:]]*$/ {inq=0}
  inq && index($0, name) {print FILENAME "\t" FNR "\t" $0}' "${brief_files[@]}")

# version-bump rule: a change to what the plugin ships (skills, references, docs, hooks, bin, the
# scripts a skill or reference calls, and the glossary, less the specs under docs, which never
# reach an installed machine) needs a version change in
# the plugin manifest. bin/ counts because it does reach an installed machine: while the plugin is
# enabled, Claude Code puts its bin/ on the Bash tool's PATH (dev-21sr). So does each script a skill
# or reference calls as <plugin root>/scripts/<name>, which runs on an installed machine; the
# called set is read from those cites under skills/ and references/ of the repo, so no list can
# drift for a script cited there, a trailing full stop dropped from the name. A script reached
# only through another called script (land.sh running stray-commit.sh) is not cited, so it is
# not counted until a skill or reference cites it. The rest of scripts/ (the lint, the test and
# fixture scripts) is not counted either (dev-tagq). The base is VERSION_BUMP_BASE (a CI job sets it to the PR base) or else
# the default branch's remote tracking ref, origin/HEAD or origin/main, so a detached HEAD
# derives it as a branch does; no local branch name picks the base. The diff runs from the
# merge-base of that base and HEAD to the working tree, untracked non-ignored files included, so
# a pre-commit run sees an uncommitted edit and an uncommitted bump alike; VERSION_BUMP_REPO
# overrides the repo (the regression test's throwaway repo). The manifest's parsed version value
# is compared at the merge-base and in the working tree: unreadable at either, or a reformat with
# the same value, is no bump. A no-op with a local main checked out (by name, the one place a
# branch name counts), and in a tree that is not a git repo.
bump_repo=${VERSION_BUMP_REPO:-$root}
shipping=(skills references docs hooks bin GLOSSARY.md ':(exclude)docs/specs')
while IFS= read -r called_script; do
  shipping+=("$called_script")
done < <(command grep -rhoE '<plugin root>/scripts/[A-Za-z0-9_.-]+' "$bump_repo/skills" "$bump_repo/references" 2>/dev/null \
  | sed -e 's#^<plugin root>/##' -e 's#[.]*$##' | sort -u)
if git -C "$bump_repo" rev-parse --git-dir >/dev/null 2>&1 \
  && [ "$(git -C "$bump_repo" rev-parse --abbrev-ref HEAD 2>/dev/null)" != main ]; then
  section "14. version bump"
  base=${VERSION_BUMP_BASE:-$(git -C "$bump_repo" merge-base origin/HEAD HEAD 2>/dev/null \
    || git -C "$bump_repo" merge-base origin/main HEAD 2>/dev/null)}
  if [ -z "$base" ]; then
    bad "version bump: no diff base (neither origin/HEAD nor origin/main to merge-base with; set VERSION_BUMP_BASE)"
  elif ! git -C "$bump_repo" rev-parse --verify --quiet "$base^{commit}" >/dev/null; then
    bad "version bump: diff base '$base' does not resolve to a commit (a shallow checkout may not have fetched it)"
  elif ! fork=$(git -C "$bump_repo" merge-base "$base" HEAD 2>/dev/null); then
    bad "version bump: diff base '$base' shares no history with HEAD (a shallow checkout may have cut it)"
  elif [ -n "$(git -C "$bump_repo" diff --name-only "$fork" -- "${shipping[@]}"
               git -C "$bump_repo" ls-files --others --exclude-standard -- "${shipping[@]}")" ]; then
    manifest=.claude-plugin/plugin.json
    version_of() { # stdin: a manifest; prints its "version" value, empty if none
      sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1
    }
    old=$(git -C "$bump_repo" show "$fork:$manifest" 2>/dev/null | version_of)
    new=$(cat "$bump_repo/$manifest" 2>/dev/null | version_of)
    { [ -n "$old" ] && [ -n "$new" ] && [ "$old" != "$new" ]; } \
      || bad "version bump: a shipping path changed since ${fork:0:9} but $manifest has no version change"
  fi
fi

# ---- 15. mermaid blocks: no semicolon ----
# mermaid ends a sequenceDiagram statement at a ";", so a line of a ```mermaid block with one does
# not render (dev-1xf.1.4). The block opens on a fence line starting ```mermaid, indented or not,
# and closes on the next fence line; every .md under references/, the skills and the docs dir,
# plus the project CLAUDE.md, the runbook and the root glossary, is read.
section "15. mermaid blocks: no semicolon"
mermaid_files=()
while IFS= read -r f; do
  [ -f "$f" ] && mermaid_files+=("$f")
done < <({ find "$refs" "$skills" "$docs" -type f -name '*.md' 2>/dev/null; echo "$user_claude_md"; echo "$runbook"; echo "$glossary_md"; } | sort -u | drop_unchanged)
# one awk pass over every file, a FAIL line per file with its first three hits under it
if [ "${#mermaid_files[@]}" -gt 0 ]; then
  hits=$(awk 'FNR == 1 { inm = 0; c = 0 }
    /^[[:space:]]*```mermaid/ { inm = 1; next } inm && /^[[:space:]]*```/ { inm = 0 }
    inm && index($0, ";") {
      if (++c == 1) printf "FAIL: present: a semicolon in a mermaid block in %s (mermaid ends the statement there)\n", FILENAME
      if (c <= 3) print FNR": "$0
    }' "${mermaid_files[@]}")
  [ -z "$hits" ] || { printf '%s\n' "$hits"; fail=1; }
fi

# ---- 18. cross-skill cites ----
# dev-q47w: the cross-skill cite rule file states how a reference doc or SKILL.md cites another skill's rule: a
# bold step name in bold, a heading in quotes, the skill named in backticks, never bare and never
# a name in backticks (dev-hcn9). A skill named in backticks and followed by a possessive and a
# bare capitalised heading ("`/dev:x`'s Two entries") is a heading cite in neither form, so it
# fails in every reference doc and SKILL.md but the cross-skill cite rule file, which shows the wrong forms as
# examples, and a SKILL.md citing its own skill. The other wrong forms fail the same way
# (dev-mnz6): a step name in quotes, a heading in bold, either one bare before "of"/"in"
# `/dev:x`, and a bare name after the possessive and an optional "step"/"section" (the quoted and
# bold checks take either word too). The quoted and bold checks also fail a skill-first cite (the
# skill, an optional comma, colon, semicolon or dash, any of the, step and section, then the
# marked name: `/dev:x` "Step name", `/dev:x`: **Heading**), and a bare name straight after the
# skill fails the same way (dev-wh65). The skill is matched backticked or bare in all of these,
# with a stray backtick at one end or around the possessive too (in the of/in order a backtick
# before the skill leaves it backticked, see below), so a bare skill beside a known
# name fails, and so does the right marking (a step in bold, a heading in quotes) beside a skill
# not in a whole pair of backticks (dev-hcn9). A name inside a pair of backticks fails in all
# three orders, with the skill backticked or bare, alone or with the bold or quotes inside the
# pair (**`Name`**) or around it (`**Name**`), with or without punctuation; a backtick that is
# part of the name (**`git` rule**) is no pair around it. Every check but the bare skill-first
# one matches the name in any case; that one matches its own case only.
# Limits: the one list of what the lint reads and what it leaves open, bar the limits kept below
# (the cross-skill cite rule in .claude/rules/cross-skill-cites.md points here, so a change to a
# regex changes this list alone, bar those limits):
#
# The lint reads the shapes below and nothing more. It reads a skill beside a step or heading
# name that skill's `SKILL.md` has, in three places: after the skill's possessive and an
# optional "step" or "section"; straight after the skill, with an optional comma, colon or
# semicolon or a spaced hyphen or em dash, and any of "the", "step" and "section"; and before
# "of" or "in" the skill, at most two words of letters between. The skill is in backticks,
# bare, or has a backtick at one end only or around its possessive; in the "of"/"in" order a
# backtick before the skill leaves it backticked (see below), and only one after it is stray.
# The marks are straight double quotes, `**` and backticks, around the name alone, with an
# optional period, comma, colon or semicolon after the name inside the marks, right after them
# or between two of them. Names match in any case, except a bare name straight after a skill,
# which matches in its own case only ("/dev:implement-story story gate" passes). In those
# places the lint fails a bare skill beside a name in the right mark; a name in the wrong mark
# (a step in quotes, a heading in bold) or a bare heading; and a name inside backticks, alone
# or with bold or quotes inside or around the pair, whatever the skill's form. Bare prose that
# spells a name in those places fails too ("the steps of /dev:implement-story",
# "/dev:task-orchestrator's report", "run bd story gate in /dev:implement-story", a lower-case
# spelling included). A capital word after a backticked possessive fails whether it is a name
# or not (`/dev:implement-story`'s Jira key). A backticked possessive with a bare heading of a
# skill with no directory (`/dev:nope`'s Name) fails like one of an existing skill (dev-ouzn);
# section 11 fails the skill as well.
#
# Every other shape is outside what the lint reads, among them: curly quotes and apostrophes,
# en dashes and an em dash with no space around it, a separator with no space, single quotes,
# italics, double backticks, a name in both bold and quotes, a skill set in bold or quotes,
# any other punctuation among the marks, a one-sided mark (a bold or quote mark that opens a
# name and is never closed, or closes one never opened in the of/in order), a stray backtick
# beside a right mark,
# a backtick straight before a name that follows the skill or its possessive (with an optional
# "step" or "section", comma, colon, semicolon or dash, and "the", "step" or "section"
# between), a stray closing backtick after a bare name in the before-"of"/"in" place with no
# space after it, a space after a name inside the backticks, or a space before one in the
# possessive and skill-first orders (in the of/in order a space before one is read, below),
# a bold lead-in with no period that opens no numbered item, a hyphenated word between a name
# and "of" or "in", a link word other than "of" or "in", a name straight before the skill with
# no link word, a parenthesis between the skill and the name or before the skill in the
# "of"/"in" order (a parenthesis around the whole cite is read), any words beside a skill
# other than those three places, and a backtick straight before the skill in the "of"/"in"
# order, whatever follows the skill (arguments, a suffix, words, punctuation or nothing, a
# closing backtick or none): it is a backticked skill, so the right mark beside it passes.
# After the possessive and skill-first, a letter, slash, colon or hyphen straight before a
# skill (a path or a prefix) leaves it no bare skill, so the right mark beside it passes; a
# wrong mark or a bare name beside it still fails, since those checks read the skill anywhere.
# In the "of"/"in" order any character but a space or a backtick straight before a skill leaves
# it unread, so any mark passes, and a bare skill followed by a suffix other than a letter or
# hyphen (a period, slash or underscore) is still bare.
#
# A bare name, a name in backticks or a name in the wrong mark before a backticked skill
# with arguments, and any of these or a right mark before a suffixed bare skill, is read
# and fails. A backtick before a name in the "of"/"in" order, or straight after a bare name
# before "of"/"in", is read and fails, except the closing backtick after a bare name with
# no space after it, which the list above leaves unread. A space before a name in backticks is
# read in the of/in order when its closing backtick is straight after the name, so the name
# fails as bare. A mark that closes a name never opened fails after the possessive and
# skill-first, where the name reads bare, and passes in the of/in order. The cite rule in
# .claude/rules/cross-skill-cites.md says which forms are wrong; the lint fails them only in the
# shapes above, and any shape it does not read is outside the lint.
#
# Names are the skill's own words (every regex character escaped, any characters but a bold
# marker). A bare skill is read only beside a known name: a bare skill with a capitalised word that is no step or heading
# ("/dev:x's Jira key"), a quoted or bold word that is no name, or no cite at all passes. A second
# cite in a list passes for every one but the first.
# The heading extractor reads ## to #### lines inside code fences and tags too, so
# story-to-tasks's template (in an <issue-template> tag) gives Parent, What to build and
# Acceptance criteria.
cite_rule=$rules/cross-skill-cites.md
# each file is read as one line (lacksw and lackswc, as section 5 does, dev-86j), so a cite
# split across a line break fails too
doc 18 "cross-skill cites" "$cite_rule" && has "the cross-skill cite rule heading" "# Another skill's rule is cited in one form"
# the cite sweep's file sets (dev-nl7c): one list, read by the sweep below and checked against the
# rule's paths: frontmatter both ways, so a set swept with no entry there and an entry no set is
# swept by both fail. A set's directory is the arm its name matches here, and a set with no arm fails
cite_sets=("skills/*/SKILL.md" "references/*.md" "docs/agents/*.md")
cite_files=()
for cs in "${cite_sets[@]}"; do
  case $cs in
    skills/*/SKILL.md) cite_files+=("$skills"/*/SKILL.md) ;;
    references/*.md) cite_files+=("$refs"/*.md) ;;
    docs/agents/*.md) cite_files+=("$agents"/*.md) ;;
    *) bad "no directory for the cite sweep's file set $cs" ;;
  esac
done
if [ -f "$cite_rule" ]; then
  # the rule's paths: entries are the lines of its frontmatter, between the first two --- lines
  cite_paths=$(awk '/^---$/ { n++; next } n == 1 && /^  - "/ { s = $0; sub(/^  - "/, "", s); sub(/"$/, "", s); print s }' "$cite_rule")
  for cs in "${cite_sets[@]}"; do
    grep -qxF -- "$cs" <<<"$cite_paths" || bad "the cite rule's paths: lacks the swept set $cs"
  done
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    printf '%s\n' "${cite_sets[@]}" | grep -qxF -- "$p" || bad "the cite rule's paths: names $p, which the cite sweep does not read"
  done <<<"$cite_paths"
fi
# the sweep reads every skill and doc, so the cite rule file being listed in LINT_UNCHANGED leaves
# it to run
if [ -f "$cite_rule" ]; then
  # the cite targets of every skill, read in one pass: "<skill> <kind> <name>" with the kind step
  # or heading (both when the skill marks the name both ways), the name's regex characters
  # escaped. A step is a bold name opening a numbered item (**Name** or **Name.**) or opening a
  # line, indented or not, after an optional list marker "- ", with its period inside
  # (**Name.**); a bold label with no period that opens no numbered item (a list item
  # "- **Owner**", a table-like "**Alone**") is a label, no step, and a bold term inside a
  # sentence is none, so neither is read. A heading is a ## to #### line, its number dropped. A
  # name opens on a letter or a backtick.
  cite_names=$(awk '
    function esc(s) { gsub(/[][\\.^$*+?(){}|]/, "\\\\&", s); return s }
    function add(kind, name) {
      if (name !~ /^[A-Za-z`]/ || index(name, "\t")) return
      name = esc(name)
      # the kind is read per name in any case (the marked checks match in any case), so a step and
      # a heading differing only in case are one name of kind both
      lk = skill SUBSEP tolower(name)
      if (!(lk in kind_of)) kind_of[lk] = kind
      else if (kind_of[lk] != kind) kind_of[lk] = "both"
      k[skill, name] = 1
    }
    FNR == 1 { skill = FILENAME; sub(/\/SKILL\.md$/, "", skill); sub(/.*\//, "", skill) }
    /^(##|###|####) / { h = $0; sub(/^#+ /, "", h); sub(/^[0-9]+\. /, "", h); sub(/[ \t]+$/, "", h); add("heading", h); next }
    {
      s = $0; sub(/^[ \t]+/, "", s)
      numbered = (s ~ /^[0-9]+\. \*\*/)
      if (numbered) sub(/^[0-9]+\. /, "", s)
      else sub(/^- /, "", s)
      if (substr(s, 1, 2) != "**") next
      s = substr(s, 3); e = index(s, "**")
      if (e == 0) next
      name = substr(s, 1, e - 1)
      if (name ~ /\.$/) { sub(/\.$/, "", name); add("step", name) }
      else if (numbered) add("step", name)
    }
    END { for (x in k) { split(x, p, SUBSEP); print p[1] "\t" kind_of[p[1] SUBSEP tolower(p[2])] "\t" p[2] } }' "$skills"/*/SKILL.md | LC_ALL=C sort)
  # the checks depend on the skills' names, so a changed SKILL.md that moves one has every
  # reference doc, agent doc and SKILL.md read again, whatever LINT_UNCHANGED vouches for; one that leaves them as
  # LINT_CITE_BASE holds them moves no verdict on a listed file
  cite_key=$skill_names$'\n'$cite_names
  [ -z "${LINT_PIN_LIST:-}" ] || printf '%s\n' "$cite_key" > "$LINT_PIN_LIST.cites"
  saved_f=$f saved_unchanged=$unchanged
  if [ ! -s "${LINT_CITE_BASE:-}" ] || [ "$cite_key" != "$(<"$LINT_CITE_BASE")" ]; then
    for f in "$skills"/*/SKILL.md; do unchanged_file || { unchanged=$'\n'; break; }; done
  fi
  f=$saved_f unchanged_f=/
  # cite_toks <form>: sets the skill's regexes for the three word orders, from $skill: poss (the
  # skill and its possessive), skfirst (the skill alone with what may
  # stand between it and a name that follows it with no possessive: a comma, colon or semicolon,
  # a dash, and the words the, step and section) and gap (up to two words, then of/in and the
  # skill). The form "any" is the skill backticked or bare, with a stray backtick at either end
  # or around its possessive too, and ends on an edge that no letter or hyphen continues, so
  # /dev:setup is no match in /dev:setup-repo. The form "bare" is the skill not set in a whole
  # pair of backticks (bare, or a backtick at one end only, or one that swallows the
  # possessive): the right marking beside it is wrong (dev-hcn9). In the "bare" of/in order a
  # backtick before the skill leaves it read as backticked, whatever follows it, so only a bare
  # skill, or one with a stray closing backtick, is read. The gap's two words are spelled out, as
  # macOS awk fails a {0,2} that follows a long pattern
  cite_toks() {
    # pre: what may stand before a bare skill (the check matches in any case, so a-z is A-Z too)
    local pre='(^|[^`/a-z:-])' sk="/dev:$skill" skill_alone
    if [ "$1" = bare ]; then
      poss="($pre$sk\`?'s\`?|\`$sk's\`?)"
      skill_alone="($pre$sk\`?|\`$sk)"
      gap="( [a-z]+)?( [a-z]+)? (of|in) $sk([^A-Za-z-]|\$)"
    else
      poss="$sk\`?'s\`?"
      skill_alone="$sk\`?"
      gap="( [a-z]+)?( [a-z]+)? (of|in) \`?$sk([^A-Za-z-]|\$)"
    fi
    skfirst="$skill_alone[,:;]?( (—|-))?( (the|step|section))*"
  }
  # three_orders <x>: sets orders to the pattern for x in the three word orders, from the poss,
  # skfirst and gap that cite_toks set, so the orders of one cite cannot drift between checks. A
  # variable, not a $(...): this runs several times per skill and file, and a pin-list run reads
  # every one of them
  three_orders() { orders="$poss( (step|section))? $1|$skfirst $1|$1$gap"; }
  # cite_marked <names> <what> <mark> <skill form>: queues a check that none of <names> (a |-list,
  # opening with a |; empty, no check) is cited in the mark ('"' or '\*\*'), in any case, in any of
  # three word orders: after the possessive and an optional step or section, straight after the
  # skill (skill-first), or ahead of the gap. The skill form is "any" (a wrong marking) or "bare"
  # (the right marking beside a skill not in backticks); reads skill and the file in f
  cite_marked() {
    [ -n "$1" ] || return 0
    local poss gap skfirst orders
    cite_toks "$4"
    three_orders "$3(${1#|})[.,;:]?$3[.,;:]?"
    lacksw "$2 of /dev:$skill in $f" "$orders" "${1#|}"
  }
  # cite_checks <skill>: queues the skill's checks in the file in f, one pattern over its names in
  # the file, from names_all and its lists by kind and mark (q_*: a quote before the name's first
  # word, b_*: bold), kind both checked only where a check lists it (dev-mnz6). One pattern a
  # skill, not one a name: the regexes are the run's cost
  cite_checks() {
    [ -n "$names_all" ] || return 0
    local skill=$1 name="(${names_all#|})"
    # the skill is matched backticked or bare, so a bare skill beside a name fails too (dev-hcn9)
    cite_toks any
    # a backtick after the name (and a punctuation mark after it) leaves the name bare too
    lacksw "a bare cite of /dev:$skill in $f" "(^|[^*\"A-Za-z])$name(\`[.,;:]?)?$gap" "${names_all#|}"
    lacksw "a bare cite after a possessive and step or section of /dev:$skill in $f" "$poss( (step|section))? $name([^A-Za-z]|$)" "${names_all#|}"
    # case-sensitive: a lower-case word straight after a skill reads as prose ("`/dev:x` re-cut adds")
    lackswc "a bare skill-first cite of /dev:$skill in $f" "$skfirst $name([^A-Za-z]|$)" "${names_all#|}"
    # a name is never set in backticks, step or heading, in any of the three orders: the name
    # inside a pair of backticks, with a bold or quote mark inside or outside the pair too
    # (dev-hcn9). A backtick that is part of the name (**`git` rule**) is not a pair around it
    in_ticks="[*\"]*\`[*\"]*$name[*\".,;:]*\`[*\".,;:]*"
    three_orders "$in_ticks"
    lacksw "a name cited in backticks of /dev:$skill in $f" "$orders" "${names_all#|}"
    cite_marked "$q_step" "a step name cited in quotes" '"' any
    cite_marked "$b_heading" "a heading cited in bold" '\*\*' any
    # a skill is named in backticks: the right marking beside a bare skill fails (dev-hcn9)
    cite_marked "$b_step$b_both" "a skill not in backticks beside a cited name" '\*\*' bare
    cite_marked "$q_heading$q_both" "a skill not in backticks beside a cited name" '"' bare
    names_all= q_step= b_step= q_heading= b_heading= q_both= b_both=
  }
  names_all= q_step= b_step= q_heading= b_heading= q_both= b_both=
  # the tail of a bare possessive cite: a backticked possessive and a capital
  poss_cap="\`'s [A-Z]"
  # every skill's SKILL.md is read too (dev-xyrl), the skills' own docs binding like a reference doc
  for f in "${cite_files[@]}"; do
    [ "$f" = "$cite_rule" ] && continue   # the rule file shows the wrong forms as examples
    # a listed file queues nothing here, and the loop below is most of a run's cost (the pin list
    # still takes its checks)
    [ -n "${LINT_PIN_LIST:-}" ] || ! unchanged_file || continue
    # the file's own skill, when it is a SKILL.md, is no cross-skill cite
    own=
    case $f in "$skills"/*/SKILL.md) own=${f%/SKILL.md}; own=${own##*/} ;; esac
    # one pattern over the other skills (skill_names, built in section 5), the file's own left out
    others=${skill_names//|$own|/|}; others=${others#|}; others=${others%|}
    # every pattern below holds /dev:<skill> (backticked or bare; the test is on the bare text) and
    # the name's first word, tokens no line break splits, so a file lacking either can match none
    # of them: most files name few skills, and the regexes are the run's cost, in gawk above all.
    # All four tests are fixed-string (/dev:<skill>, the first word, and the quote and bold marks
    # before the word, which pick the marked checks a name joins), the word's in lower case against
    # the file lowered (the checks match in any case), so they know no skill name's alphabet; a
    # first word with a regex escape in it goes unfiltered. The pin list takes every check.
    # The same awk reads the file's no-directory names (dev-ouzn): a skill with no directory is
    # missing from skill_names, so the names the file puts before a backticked possessive and a
    # capital (the file read as one line), less the skills that have a directory, come back in
    # the first row, "@gone" and a tab, then "|name" for each, which joins the pattern. The BEGIN
    # block reads the file itself, so that row comes whatever cite_names holds.
    out=$(awk -F '\t' -v f="$f" -v own="$own" -v pin="${LINT_PIN_LIST:-}" -v known="$skill_names" -v tail="$poss_cap" '
      BEGIN {
        while ((getline line < f) > 0) { text = text tolower(line) "\n"; raw = raw line " " }
        gone = ""
        while (match(raw, "`/dev:[a-z][a-z0-9-]*" tail)) {
          n = substr(raw, RSTART + 6, RLENGTH - 6); sub(/`.*/, "", n)
          if (!(n in seen) && index(known, "|" n "|") == 0) { seen[n] = 1; gone = gone "|" n }
          raw = substr(raw, RSTART + RLENGTH) }
        print "@gone\t" gone
      }
      pin != "" { print $0 "\t"; next }
      $3 != "" && $1 != own && index(text, "/dev:" $1) {
        w = tolower($3); sub(/ .*/, "", w)
        if (index(w, "\\")) print $0 "\tqb"
        else if (index(text, w)) {
          # the marked checks read the name straight after its mark, so a name with no mark
          # before its first word in the file is left out of them (dev-dso4)
          print $0 "\t" (index(text, "\"" w) ? "q" : "-") (index(text, "**" w) ? "b" : "-")
        }
      }' - <<<"$cite_names")
    gone=${out%%$'\n'*}; others+=${gone#@gone	}
    names_here=
    [[ $out != *$'\n'* ]] || names_here=${out#*$'\n'}
    others=${others#|}
    # the names list is each skill as "/dev:<skill>" (the cite's match opens on its backtick, so a bare
    # name sits past the second character, where a names list does not count it): the FAIL line names
    # the skill that matched (dev-pwbz)
    [ -z "$others" ] || lackswc "an unquoted heading cite of a skill in $f" "\`/dev:($others)$poss_cap" "/dev:${others//|/|/dev:}"
    last=
    while IFS=$'\t' read -r skill kind name marks; do
      [ -n "$name" ] || continue
      # a skill's own steps and headings are no cross-skill cite
      [ "$skill" = "$own" ] && continue
      [ "$skill" = "$last" ] || { cite_checks "$last"; last=$skill; }
      names_all+="|$name"
      # a pin-list row has an empty marks column and keeps every name in every check
      [ -n "$marks" ] || marks=qb
      case $kind in
        step)
          case $marks in q?) q_step+="|$name" ;; esac
          case $marks in ?b) b_step+="|$name" ;; esac ;;
        heading)
          case $marks in q?) q_heading+="|$name" ;; esac
          case $marks in ?b) b_heading+="|$name" ;; esac ;;
        both)
          case $marks in q?) q_both+="|$name" ;; esac
          case $marks in ?b) b_both+="|$name" ;; esac ;;
      esac
    done <<< "$names_here"
    cite_checks "$last"
  done
  unchanged=$saved_unchanged unchanged_f=/
fi

# 19. the forge CLI's config-error strings: the Forge decision's list (orchestration.md) and the
# config-error case pattern of forge-wait name the same strings, each way (dev-42ag)
section "19. forge config-error strings"
forge_doc=$refs/orchestration.md
forge_wait=${FORGE_WAIT_SCRIPT:-$root/bin/forge-wait}
if [ ! -f "$forge_doc" ]; then bad "missing document: $forge_doc"
elif [ ! -f "$forge_wait" ]; then bad "missing script: $forge_wait"
else
  doc_strings=$(grep -o 'config error (`[^;]*' "$forge_doc" | grep -o '`[^`]*`' | tr -d '`' | sort -u)
  script_strings=$(sed -n '/^cfg_err() {/,/^}/p' "$forge_wait" | grep -o "'[^']*'" | tr -d "'" | sort -u)
  [ -n "$doc_strings" ] || bad "the Forge decision names no config-error string in $forge_doc"
  [ -n "$script_strings" ] || bad "forge-wait's cfg_err names no config-error string in $forge_wait"
  while IFS= read -r s; do
    [ -z "$s" ] || grep -qxF -- "$s" <<<"$script_strings" \
      || bad "the Forge decision lists '$s', which forge-wait's config-error pattern lacks"
  done <<<"$doc_strings"
  while IFS= read -r s; do
    [ -z "$s" ] || grep -qxF -- "$s" <<<"$doc_strings" \
      || bad "forge-wait's config-error pattern matches '$s', which the Forge decision lacks"
  done <<<"$script_strings"
fi

# ---- 20. `/implement-backlog`: refusals, skipped: lines, plan, confirmation (dev-o703.1.5) and run ----
if doc 20 "/implement-backlog" "$skills/implement-backlog/SKILL.md"; then
# the backlog session carries out owed runs itself and notes the assert (dev-hscs); a run it
# leaves unsettled goes to the typed /dev:implement-task, not to a rerun
hasc "the backlog session carries out the owed runs before its report" 'Before the report, carry out the owed runs. This session is the top-level session, so it'
hasc "the backlog session carries out the unsettled owed runs of earlier invocations' tasks too" 'task an earlier invocation delivered, a task this one spawned nothing for included'
hasc "the backlog no-bead-write rule excepts the owed run" 'runs of step 7, whose worktree and `assert` note are the exception (the orchestration'
hasc "the backlog report has an owed: line" 'owed: <id> <script>:<case> <branch> <tip SHA> <owed | pass | fail>'
hasc "a failed or unsettled owed run stalls the backlog invocation" 'or an owed run it carried out failed or stayed `owed`,'
hasc "the backlog names the typed implement-task for an unsettled owed run" '`/dev:implement-task <id>` for it (the orchestration doc'"'"'s Owed'
hasc "only a person starts the backlog" "$pin_frontmatter_disable_model_invocation"
hasc "the backlog takes the session mode from the one test" "$pin_cite_one_test"
hasc "the backlog refuses a workspace session" '`refused: <home> is a workspace; type /dev:implement-backlog in the repo you want`'
hasc "the backlog cites the \"Has a database\" rule" "$pin_cite_has_a_database_rule"
hasc "the backlog refuses a repo with no database" '`refused: <owner> has no beads database; run /dev:setup-repo first`'
hasc "the backlog recommends one main orchestrator" 'Recommend one main orchestrator at a time per repo per machine'
hasc "the backlog takes no lock" 'No lock is taken'
hasc "bare, a delivered task with a conflicted open PR joins the candidates, as the Open PRs step says" 'given. A delivered task whose open PR has come to conflict joins them without its id, as'
hasc "bare, the Open PRs list adds a closed standalone task whose PR is conflicted as a branch update" 'and whose PR state is `conflicted`, is a candidate, planned as a'
hasc "bare, a closed task whose PR is open is no candidate but still orders the others" 'A closed task whose PR is `open` is no candidate'
hasc "bare, a story's task and a PR with no task bead are never added" 'a story'"'"'s task, a bead that is not `closed`'
hasc "with no ids, the skipped: lines of a conflicted closed task follow the bd ready listing's, in the open PR list's order" 'then those of the conflicted closed tasks the open PR list added, in'
hasc "with ids, the candidates are those ids alone" 'the candidates are those ids alone, as above.'
hasc "an unknown id is skipped" '`skipped: <id> no such bead in <owner>`'
hasc "an id that is no task is skipped" '`skipped: <id> is of type <type>, not a task`'
hasc "a story's task is skipped" '`skipped: <id> belongs to story <story-id>;'
hasc "a task that is not ready-for-agent is skipped" '`skipped: <id> is not ready-for-agent`'
hasc "a blocked or deferred task is skipped" '`skipped: <id> is <status>`'
hasc "a task whose PR has merged is skipped" '`skipped: <id> PR <url> already merged`'
hasc "a closed task with no open PR is skipped" '`skipped: <id> is closed with no open PR`'
hasc "a task checked out elsewhere is skipped with the path" '`skipped: <id> is checked out at <path>`'
hasc "the backlog cites the Merge guard for the PR state" 'Its state comes from the Merge guard of'
hasc "the backlog reads the Merge guard for its answer alone" 'Cut-off probe, read for its answer alone'
hasc "each native blocker is an edge record" '`edge <predecessor> <successor>` record, whether the predecessor is planned or not'
hasc "the prediction agents go out together" 'goes out in a single message, and you end your turn'
hasc "a session with no Agent tool predicts by itself" 'With no Agent tool in the session, make each prediction yourself'
hasc "a prediction agent changes nothing" '> beyond that, and change nothing: no file, bead, branch or worktree.'
hasc "the plan script computes the graph" '<plugin root>/scripts/backlog-plan.sh'
hasc "the cycle fix names the owner repo" '`bd -C <owner> dep remove <successor> <predecessor>`'
hasc "the plan shows an overlap edge with its place" '<id> → <id> (<file> <region>)'
hasc "the plan shows a native edge" '<id> → <id> (native)'
hasc "the plan words a missing url by its line" '`not delivered` there and `no PR` under `settle:`'
hasc "the plan shows a suspected duplicate" 'duplicate? <id> ~ <id>: <why>'
hasc "a suspected duplicate is left to the person" 'Close neither: which'
hasc "the plan shows a skipped id" 'skipped: <id> <reason>'
hasc "nothing starts before the confirmation" 'Nothing starts before the person confirms, and the plan is always shown'
hasc "the backlog asks to confirm, edit or decline" 'Ask the person to confirm the plan, edit it or decline it, and end the turn on the question.'
hasc "silence does not confirm the plan" 'No answer is not a yes.'
hasc "an edit can override an overlap edge" '`override <id> <id>`'
hasc "overriding a duplicate drops its real overlaps too" "all of the pair's overlap edges, so overriding a suspected duplicate also drops"
hasc "a declined plan changes nothing" '`declined: nothing was changed`. No bead, branch or worktree is changed.'
# the run after the confirmation (dev-o703.1.6)
hasc "the backlog orchestrator edits no file" '**No file or bead edits.** The backlog orchestrator edits no file and writes no bead'
hasc "the plan is never stored" 'plan is computed again by every invocation and never stored.'
hasc "the confirmed plan authorises the deliveries" "($cite_delivery_authority)"
hasc "a backlog session with no Agent tool starts nothing" '`failed: no Agent tool`'
hasc "the backlog settles its resumes by the Cut-off agents rule" "the harness doc's $rule_cut_off"
hasc "the backlog cites the Cut-off agents rule for a session with no ListAgents" 'In a session with no `ListAgents`, the harness doc'"'"'s Cut-off'
hasc "the backlog's cite covers its Cut off step too" 'that case governs this substep and **Cut off** below.'
hasc "the owner worktree has one path per task" '`<owner>/.worktrees/backlog-<id>`'
hasc "the owner worktree is made with the Worktree command (dev-god2)" '`workflow-worktree add <owner> backlog <id> <start>`'
hasc "an existing task branch is checked out as it is" '`feat/<id>` as it is.'
hasc "a task branch only on origin is what a missing local one is made from" '`origin/feat/<id>` when `origin` has it'
hasc "the stray worktree's removal is among the session's own changes" 'removes a worktree an earlier run of the task left elsewhere'
hasc "the plan says when confirming it starts nothing" 'confirming the plan will start nothing'
hasc "a cut-off agent is told from a running one" 'A cut-off agent stays listed as running'
hasc "an unlisted agent with no notification is probed before any spawn" 'missing from the list with no notification: send it that rule'"'"'s resume line before any'
hasc "an agent the probe reached is replaced only when the user stopped it" 'only a reply that the user stopped it frees the task'
hasc "a refused resume line follows the harness rule" 'a task whose agent is gone goes through substeps 2 and 3'
hasc "a task with no agent left is spawned" 'no such call, or its agent has reported: the task is spawned in substep 3'
hasc "a cut-off counts within one invocation, so typing the command again resumes" 'One cut off a second time in this invocation is'
hasc "a failed fetch ends the invocation" '`failed: fetch origin: <error>`'
hasc "an invocation that can start nothing still reports in full" "step 7's whole report"
hasc "a worktree outside the owner worktree goes before the spawn" 'Remove a worktree an earlier run of the task left outside its owner worktree'
hasc "every task starts at once" 'one agent per frontier task and per branch update, all in one message, with no cap'
hasc "a started task is spawned at opus" "$pin_spawn_at_opus"
hasc "the brief runs /dev:implement-task" '> Call the Skill tool with `dev:implement-task`'
hasc "the brief names the owner worktree" '`Owner <owner>/.worktrees/backlog-<id>`'
hasc "a failure stops no other task" 'A failure stops nothing else'
hasc "a delivered task's worktree is removed only when clean" 'removed when it is clean, and its branch is kept'
hasc "a failed task's worktree stays" 'After a failure or a cut-off the owner worktree stays'
hasc "a failed task's worktree is reported" 'goes on a `worktrees:` line'
hasc "a worktree the command does not remove is reported" 'a worktree it did not remove goes on a'
hasc "the resume ids have an order" 'in the order of the plan'"'"'s `tasks:`'
hasc "the backlog never waits for a merge" 'It never waits for a merge'
hasc "the report names a delivered PR" 'PR: <id> <PR url>'
hasc "the report names a failed task" 'failed: <id> <reason>'
sec_has '## 7. Report' "the report shows a failure of the whole invocation" 'failed: <no Agent tool | fetch origin: <error>>'
sec_has '## 7. Report' "the report shape passes on a checks: line" 'checks: <id> <content>'
sec_has '## 7. Report' "the report shape passes on a stray: line" 'stray: <id> <content>'
sec_has '## 7. Report' "the report shape passes on a stash: line" 'stash: <id> <content>'
hasc "the report names a waiting task" 'waiting: <id> after <pred-id> <PR url | not delivered>'
sec_has '## 7. Report' "the report names the merge to make next" 'merge next: <PR url> unblocks <ids>'
hasc "the report gives the command that continues" 'resume: /dev:implement-backlog <ids>'
hasc "the backlog ends as a human stop" '**Human stop**, `ended: human stop`'
hasc "the backlog ends as a stall" '**Stall**, `ended: stall`'
hasc "a stall outranks the waiting merges" 'even when other tasks wait on merges'
sec_has '## 7. Report' "the report shape shows an ending that is neither state" 'ended: <stall | human stop | what the person has to do>'
hasc "a PR closed unmerged is the person's to settle" 'A predecessor whose PR was closed unmerged is on a `settle:` line'
lacksf "a bead write in the backlog" 'bd -C <owner> update'
plumbing_copies
fi

checks_run
[ "$fail" = 0 ] && echo "PASS"
exit "$fail"
