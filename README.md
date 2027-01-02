# claude-dev-plugin

The `dev` plugin for Claude Code: a Jira + beads feature workflow. One Jira Epic per
feature for people; beads for the agent's stories and tasks; skills that cut a spec
into stories and tasks, implement them AFK through story orchestrators and task
orchestrators, review, open the PR, and close the loop with retro and triage.

Skills are addressed as `/dev:<skill>`. Start with `/dev:workflow` for the runbook.
The reference docs the skills share live in `references/` at the plugin root (the
orchestration doc, the harness doc and the tracker doc).

## Install

Two forms. Pick one.

**Marketplace install**, from inside Claude Code:

```
/plugin marketplace add kai-matsuda/claude-dev-plugin
/plugin install dev@claude-dev-plugin
```

or declare the marketplace and plugin in `~/.claude/settings.json` (example: the
registration below is an example only, merge it with your own entries):

```json
{
  "extraKnownMarketplaces": {
    "claude-dev-plugin": { "source": { "source": "github", "repo": "kai-matsuda/claude-dev-plugin" } }
  },
  "enabledPlugins": { "dev@claude-dev-plugin": true }
}
```

**Plugin-directory install**, from a checkout of this repo, for development or to run an
unreleased version:

```
claude --plugin-dir .
```

Run it from the repo root; the flag loads that checkout in place of the installed copy.

## Prerequisites

- [`bd`](https://github.com/gastownhall/beads), the beads issue tracker
- `gh` (GitHub) or `tea` (Gitea) for pull requests
- the `mattpocock-skills` plugin from the official marketplace (`code-review`, `pr`, `tdd`)
- the Atlassian MCP connector, for the Jira Epic
- `jq`, which `/dev:setup` reads the plugin and MCP config with

## Setup

- `/dev:setup` once per machine: checks the prerequisites and hands you the user-level
  `CLAUDE.md` stub and the baseline settings snippet to paste.
- `/dev:setup-repo` once per repo: records the Jira project key in the repo's
  `CLAUDE.md`, initialises beads, and lays out `GLOSSARY.md` and `docs/adr/`.

The baseline settings are org-neutral, apart from the sandbox exclusions and permission
allows of two plugin commands. The first pair lets the plugin's own `forge-wait` command
(shipped in the plugin's `bin/`, called by its bare name where `skills/setup/SKILL.md` says
it resolves; the rules name it bare, with five `*` for its arguments, and are pasted once,
valid across plugin updates) run unsandboxed and without a prompt; `forge-wait` refuses
arguments of the wrong shape, and `skills/setup/SKILL.md` states what the rule does and does
not match. Three more pairs do the same for `workflow-worktree`, which makes, removes and
prunes the workflow's worktrees and refuses any other path or branch. Leave the pairs of
both commands out where the plugin runs from a checkout agents can edit, such as under
`claude --plugin-dir .`: an agent could rewrite the script that then runs unsandboxed.
Toolchain, registry and forge-CLI entries are yours to add; the lines below are examples
only, not part of the plugin, so replace them with the ones your machine uses:

```json
{
  "permissions": {
    "allow": [
      "Bash(cargo *)",
      "Bash(npm *)",
      "Bash(gh *)"
    ]
  }
}
```

## Implementing standalone tasks

`/dev:implement-task <task-id>` implements one standalone task, a task with no story, and
delivers its PR. `/dev:implement-backlog` is for several at once: typed in the repo, it
shows one plan of which standalone tasks can start now and which wait for another's PR to
merge, and after you confirm it starts each task that waits for no merge; each task that
delivers gets a PR of its own, or a branch with no forge. A task under a story goes through
`/dev:implement-story` or `/dev:implement-spec`. `docs/WORKFLOW.md` has the full runbook.

## Coding standards

Coding standards are yours; the plugin ships none. They live in two layers, `~/.claude/rules/`
and a repo's `.claude/rules/`, and the repo's win. The runbook's "Where things live"
(`docs/WORKFLOW.md`) says how implementers and reviewers read them.

## Developing

Run Claude Code in this repo with `claude --plugin-dir .` to load the checkout next to
the installed copy. Check your changes with `make check`, which runs the skill-doc lint and
its tests (it needs `bd` and `cargo` for the fixture tests). Bump the version in
`.claude-plugin/plugin.json` on every merge to main. Decisions are in `docs/adr/`,
vocabulary in `GLOSSARY.md`, the loop every tier runs drawn as one sequence diagram in
`docs/SEQUENCES.md`.
