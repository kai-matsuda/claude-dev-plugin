---
name: setup
description: Machine setup for the dev plugin. Checks the prerequisites and prints the user-level CLAUDE.md stub and the baseline settings snippet to paste. Use once per machine.
disable-model-invocation: true
---

# Setup

Machine setup, run once per machine from any directory. It reports and prints; it never
edits `~/.claude` or any file outside the repo it runs in, and the check itself writes no file. The owner pastes what it prints.

1. Run `bash ${CLAUDE_PLUGIN_ROOT}/skills/setup/check-prereqs.sh`. It lists `bd`, `gh` or
   `tea`, `jq` (the check reads the plugin and MCP config with it), the
   `mattpocock-skills` plugin and the Atlassian MCP, each as `present:`,
   `missing:` or `confirm:`, then prints the `CLAUDE.md` stub, the baseline settings
   snippet and the `git config --global` lines that wire the trailer hook as the
   commit-msg hook, on every machine. It also prints the trailer hook's state as `trailer hook: current`,
   `trailer hook: stale` or `trailer hook: missing`, comparing the machine's global
   `hook.committrailers.command` with the command those lines set; stale and missing leave the exit
   code alone, and the owner pastes the lines again to clear them. It also reads
   `~/.claude/settings.json` and prints one `missing:` line per baseline `sandbox.excludedCommands`
   entry and per baseline `forge-wait` or `workflow-worktree` allow entry the file lacks
   (exact match), so an owner whose sandboxed push fails sees which exclusion is not merged;
   an absent or unreadable file is a `confirm:` line (also when `jq` is absent), and neither
   leaves the exit code changed; an empty file or one holding `null` is readable with no
   entries, so every compared entry is `missing:`. When any such line is printed and no
   prerequisite is missing, the output's last line says how many entries are not merged (a
   missing prerequisite exits 1 before that line). The Atlassian MCP is `present:` only when
   `~/.claude.json` (top level or this project) or the project's `.mcp.json` lists it under
   `mcpServers`; otherwise it is `confirm:`, never `missing:`, because a claude.ai connector
   is in no file.
2. Show the owner the output. Tell them the stub goes into `~/.claude/CLAUDE.md` and the
   snippet is merged into `~/.claude/settings.json` (merge the arrays; do not replace
   existing entries), and that they run the hook lines as printed: they set git's global
   `hook.committrailers` entry and the provenance keys `dev.trailer.provenance` (`Bead` and `Refs`),
   generated from `skills/setup/commit-trailers.gitconfig`. The hook command names the bare
   `commit-trailers`, which Claude Code puts on the Bash tool's `PATH` from the plugin's `bin/`
   while the plugin is enabled. When the name is not on `PATH`, the command only joins a split
   Bead/Refs and attribution paragraph pair and exits 0, checking nothing else, so a plugin
   version from before `bin/commit-trailers` shipped still yields one trailer paragraph (dev-i023);
   that holds once the owner has pasted these lines, with the provenance keys set and git, awk,
   sed, paste, mv and rm on `PATH` (a join that cannot run leaves the message and warns on
   stderr). The command changed in plugin version 0.4.33, so an owner who pasted the lines
   before that version pastes them again: pasting leaves each key once and replaces the command.
   The lines name no path or plugin version, so they stay valid across later plugin updates
   until a change to the join changes the snippet, which needs a re-paste. A repo opts out with
   `git config hook.committrailers.enabled false`; a single commit with
   `git commit --no-verify`. A commit made outside that Bash tool is not checked.
   When no prerequisite is missing, the output ends with `all prerequisites present` or, while
   Atlassian is unconfirmed or `~/.claude/settings.json` is unread,
   `all checked prerequisites present; confirm Atlassian in /mcp`, the same ending
   `confirm baseline settings` or both joined by `and`, or, when baseline settings
   entries are not merged, `prerequisites present; baseline settings entries not merged: <n>`
   (with `; confirm Atlassian in /mcp` appended while Atlassian is unconfirmed); the owner may already
   hold the stub, snippet and hook, so they compare rather than paste.
3. For each prerequisite `missing:` line, tell the owner how to install it (the line names the source).
   For a `confirm:` line, ask the owner to check `/mcp` for the Atlassian server. For a
   `missing: sandbox.excludedCommands` or `missing: permissions.allow` line, tell the owner to
   merge that entry from the snippet into `~/.claude/settings.json`; for the settings `confirm:`
   line, to compare the file with the snippet.
4. Finish with `/dev:setup-repo` as the next step, per repo.

The baseline is org-neutral apart from the rule pairs of two plugin commands, `forge-wait`
and `workflow-worktree`: it denies reads of secret files, asks before destructive git and
`bd dolt push`, allows `bd`, and enables the sandbox with the beads and Dolt directories
writable and push, fetch and pull excluded. `~/.config/bd` is writable too, because `bd`
writes its user-level config there. The `forge-wait` pair: the plugin's own
`forge-wait`, the script the plugin ships in its `bin/` directory, run with its five arguments,
is both excluded from the sandbox (`sandbox.excludedCommands`) and allowed
(`permissions.allow`). Claude Code puts a plugin's `bin/` on the Bash tool's `PATH` while the
plugin is enabled (a `--plugin-dir` copy included); outside that, with the plugin disabled or
removed, the bare call fails with `command not found`, and an unsandboxed rerun does not help,
since the command is missing. The agent calls it by its bare name and both rules name the bare
command, ending in five `*` words: `forge-wait * * * * *`. Neither rule holds a path or a plugin version,
so the owner (or a setup tool such as chezmoi) pastes the pair once and it stays valid across
plugin updates; the printed snippet is the file's text as it is.
Without the pair the delivery's forge gate fails on the forge CLI's config error inside
the sandbox and, in a permission mode that prompts for an unlisted command (the default; ADR
0009), needs an unsandboxed rerun with a permission prompt, which an unattended story
orchestrator cannot answer (dev-tt2l, INFRA-44). The pattern is the bare command name, so a
`forge-wait2`, a path-qualified `forge-wait`, a `PATH=… forge-wait …` call (its text starts with
`PATH=`) and a `gh` or `tea` command carrying `forge-wait` as an argument do not match, and the
five `*` words stand for the command's five arguments, so a call with fewer than five words does
not match (a free trailing `*` would have matched it). A bare name pins no file, so what keeps
another `forge-wait` from riding the exclusion is that no sandbox-writable directory is on `PATH`
(dev-21sr): an agent that could write to a `PATH` directory could already plant a `git` that rides
the baseline's `git push*` exclusion, so the bare name adds no new class of risk, and a machine
that puts a writable directory on `PATH` ahead of the plugin's `bin/` loses that protection for the
baseline's git exclusions as for this pair and for `commit-trailers`, which the hook runs by its
bare name: a script planted ahead of it on `PATH` runs as the commit-msg hook.
What a glob cannot pin: a `*` matches any text, spaces included, so read as one whole string
`forge-wait * * * * *` also matches `forge-wait a b c d e && other`. A compound command stays out
of the rule only where the matcher splits it into its parts and tests each, as permission rules
are documented to do, and a matcher that does not split would let such a command ride the
exclusion. On Claude Code 2.1.308 neither rule took a compound command (dev-re7g): the plain
five-argument run went through outside the sandbox, while the command with its five arguments
`&& touch` a file outside the sandbox raised a permission prompt and, once approved, ran wholly in
the sandbox, the script itself failing on the forge CLI's config error. Both findings were probed
with the exact-path form of the rules; the bare-name pair is unprobed on 2.1.308 and on any other
version, and the probe is run again with it before the pair is trusted.
`forge-wait` itself refuses (exit 2) a forge other than `gh` or `tea`, a repo not
`owner/name`, a PR number that is not digits and a tip that is not 7 to 64 hex digits, which
bounds what the script does with its own five arguments but not what follows an `&&` after them.
Before the owner pastes the printed pair no machine has it, so the plain run is still rerun with
the sandbox disabled. After it is pasted it holds across plugin updates, and a fork installed
under another marketplace name is covered while it is the enabled plugin whose `bin/` is on
`PATH`.

`workflow-worktree` makes, removes and prunes the workflow's worktrees (dev-god2). Its three
pairs are `workflow-worktree add * * * *`, `workflow-worktree remove * *` and
`workflow-worktree prune *`, one `*` per argument, and what is said above of the
`forge-wait` pair's bare name, `PATH` and missing words holds for them. It has to run
outside the sandbox because the sandbox denies writes under the git common directory's
`worktrees/`. Without the pairs it refuses (exit 2) and names this setup, since in the
sandbox it cannot write its private directory in the home directory; merging the pairs is
the fix, not an unsandboxed rerun. The baseline exempts neither `git worktree` itself, which
checks files out to any path and runs the repo's hooks and filters, nor writes to
`.git/worktrees`, with which a sandboxed command could redirect a later git call.
The command is safe by what it refuses, listed in its header: any path or branch but the
workflow's, any extra option, and an owner whose git directory it cannot trust. It runs
nothing the repo's git config names, so no hook, filter or fsmonitor runs, and a file kept
in Git LFS is left as its pointer. From that config it takes, as data, only the repository
extensions and four `core` booleans (`ignorecase`, `precomposeunicode`, `filemode` and
`symlinks`). Nor does a symlink planted in the git directory make it write elsewhere: git
writes only in that private directory, and the script writes and deletes in the repo itself,
by bare name in directories it has entered and checked. Reads have no such guard: an
agent that redirects the git directory's objects can get the files of a commit in another of
the person's repos written into the new worktree. The script's header lists what else is
left. Its guarantees rest on the home directory staying closed to sandboxed writes: do not
add `~` itself to `sandbox.filesystem.allowWrite`.
A compound command carrying it is open in the same way as for `forge-wait`, and sooner: to a
matcher that does not split, `workflow-worktree prune *` matches
`workflow-worktree prune x && other`, and `other` would then run outside the sandbox with no
prompt. The command's own refusals do not reach what follows an `&&`, `;` or `|`. These
pairs are unprobed on any Claude Code version: before trusting them, run
`workflow-worktree prune <owner> && touch ~/probe` from a session and check that it prompts
or that the `touch` is denied. The workflow calls the command alone, never in a compound
command, since a matcher that does split would leave such a call in the sandbox.

Do not merge the `forge-wait` and `workflow-worktree` pairs where the plugin runs from a
checkout that agents can edit, such as under `claude --plugin-dir .`, and take them out for
such a session when they are merged. The rules name a command, not a file: there the `bin/`
on `PATH` is the checkout's own, a sandboxed agent can rewrite the script, and its next call
runs the rewritten one outside the sandbox with no prompt. An installed plugin's copy lies
in `~/.claude/plugins`, which the sandbox keeps agents from writing. In a session without
the pairs, the person runs the worktree command from a terminal, by its path under the
plugin's `bin/` since a terminal's `PATH` does not hold the bare name, or approves each call
with the sandbox disabled.

Toolchain, registry and forge-CLI entries are the owner's own to add.
