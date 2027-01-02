---
status: accepted
---

# Row plumbing ships as scripts

Amended (dev-bveq, INFRA-44): the rule covers forge plumbing too, not only git. The Forge-check
wait was an inline compound shell call run with the sandbox disabled, which no narrow exemption
could match; as `scripts/forge-wait.sh` it is one plain command.

Amended (dev-21sr, INFRA-44): a script the sandbox exemption must match ships in the plugin's
`bin/` and is called by its bare name, not under `scripts/` by its exact installed path. The
exact path contained the plugin version, so the owner re-pasted the rule pair after every
plugin update, and old version directories are deleted 14 days after one. The script is now
`bin/forge-wait`, which resolves by its bare name where `skills/setup/SKILL.md` says it does
(Claude Code puts an enabled plugin's `bin/` on the Bash tool's `PATH`), and the setup pair is the
bare `forge-wait * * * * *`. What pinned the file moves from the exact
path to a condition: no sandbox-writable directory is on `PATH`, which a baseline that already
excludes `git push*` needs as well. Other scripts stay under `scripts/`.

Amended 2026-11-16 (dev-ekcl.1.2, INFRA-47): `bin/` holds a second script, `commit-trailers`, the trailer
hook, called by its bare name from a commit-msg hook in the owner's gitconfig; the setup snippet
`skills/setup/commit-trailers.gitconfig` ships that hook command (dev-ekcl.1.3). The hook command
skips the check when the name is not on `PATH`, so a machine without the plugin's `bin/` on `PATH`
commits as before, except that the skip path joins a split Bead/Refs and attribution paragraph
pair itself, inline in the command (dev-i023), so a plugin version without `bin/commit-trailers`
still yields one trailer paragraph; that needs git, awk, sed, paste, mv and rm on `PATH` and the lines
pasted from this version, and a join that cannot run warns on stderr and commits as written.
A commit made outside Claude Code's Bash tool is not checked, because `commit-trailers` is on
`PATH` only in that tool and only while the plugin is enabled.

Amended 2027-01-02 (dev-god2): `bin/` holds a third script, `workflow-worktree`, which
makes, removes and prunes the workflow's worktrees. The sandbox denies writes under the git
common directory's `worktrees/`, so the skills told agents to run git's own commands with
the sandbox disabled, one prompt or classifier call each. Exempting `git worktree` itself
was rejected: it checks files out to any path and runs the repo's hooks, filters and config
commands outside the sandbox. So was sandbox write access to `.git/worktrees`, with which a
sandboxed agent could point a later git call at a config of its own. The script is safe by
what it refuses, and it runs git on a private common directory in the home directory, with a
config it writes itself, so no command the repo's config names runs. Git also writes only
there: an index or ref write by path in the repo follows a symlink planted by an agent,
so the script makes the branch, the entry and its index itself, by bare name in directories
it has entered and checked. The paths it writes come from the private index, where git has
checked them, and it checks them again itself, since an agent can swap a tree's objects
between two reads. Git still reads the repo's refs and objects by path, so a redirected git
directory can get another repo's files read, not written. Its guarantees hold
while sandboxed commands cannot write the home directory or the script; under
`claude --plugin-dir .` they can write the script, and the setup docs say to leave its
entries out there. It has three subcommands because all three share the same checks on the
owner repo; the landing and check scripts stay separate.

The orchestrators' plumbing was prose: each skill spelled out the git commands an agent
types, and the lint pinned their wording. A pin proves a phrase is there, not that the
commands work, and a step two skills share was written out in each. The landing's
owner-checkout guard was written four times across `/dev:implement-story` and
`/dev:implement-task`; its untracked-files fix landed once per skill (43264dc, 790de9b),
and the two skills' failure lines drifted apart.

## Decision

- **A step of row plumbing that runs git or a forge CLI (`gh`, `tea`) and decides from what
  it reads ships as a script** under `scripts/`, with a usage line, one-line outcomes and exit
  codes, and a test in `make check`: a git script's test runs it on a throwaway git repo; a
  forge script's test runs it against stub `gh` and `tea` on `PATH`, since no test may reach
  a live forge. The rules doc introduces each script once; the
  skills cite it by name and keep only what they do with each outcome.
- **What needs an agent stays in the skills**: spawning, briefing, counting retries, bead
  notes and closes. A script touches only git, the forge CLI and its own records.
- **The lint pins that the skills cite each script and bans inline copies of its
  commands**; what the script does is proven by its test.

Examples: `scripts/check.sh`, the Check record script (881626a), and `scripts/land.sh`, the
Land script, with `scripts/stray-commit.sh`, the stray-commit check that the landing and
Delivery share, and `bin/forge-wait`, the forge-check wait of Delivery step 4, the
first forge script, tested with stub CLIs.

## Considered options

- **Keep the prose and pin it.** Rejected: every fix lands once per skill, and a pin cannot
  catch a command that reads well and does the wrong thing.
- **One plumbing script with subcommands.** Rejected for now: each script has its own
  callers and its own test, and nothing yet varies across them that a shared interface would
  hide.

## Consequences

- An agent finds a script through the rules doc's Plugin root rule, as it finds `check.sh`.
- Plumbing that is still prose (the Cut-off probe, the Clean up sweep) is a candidate for a
  script under this rule, not a precedent against it.
