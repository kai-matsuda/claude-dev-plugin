---
name: glossary-lint
description: "Sweep a repo's prose for the terms a rename retires, and reword each leftover use. Run by hand during a rename; no gate runs it."
disable-model-invocation: true
---

`glossary-lint.sh` in this skill's directory is the sweep. Given the terms a rename retires,
it lists every prose use of them (Markdown, Rust doc comments and shell `#` comments, minus
code) with its file and line, also when a hyphen or a line break inside one paragraph or
comment block splits the term. It skips `GLOSSARY.md`, which lists the retired terms under
*Avoid*, and `docs/adr/` and `docs/specs/`, which keep the words of their day. A shell line
counts as a comment when it starts with `#`, so a heredoc body line starting with `#` is
searched and a trailing `cmd # note` is not (`doc_prefix` in the script is the knob). A Markdown blockquote's lines join like any
paragraph; a Rust `///` line starting with `#` is not read as a heading, so it does not end
a join. The script's header comment is the reference for scope and exit codes.

The `_Avoid_` lists in a repo's `GLOSSARY.md` are guidance for writers and reviewers. The
script does not read them and no gate runs it, so a repo does not wire it into its checks.

## 1. Run it

From the repo, with the retired terms as arguments, a multi-word term as one argument:

```
sh ${CLAUDE_PLUGIN_ROOT}/skills/glossary-lint/glossary-lint.sh "rules doc" sub-orchestrator
```

No usable term (none, or only empty or hyphen-only ones) → it prints its usage and exits 2.
No use left → it exits 0.

## 2. Triage every hit

Read each listed line in context and fix it with the first of these that fits:

1. **Code span**: the word is a library or API name (tokio's `abort()`, axum's
   `with_graceful_shutdown`). Put it in backticks; the sweep skips code, and the docs
   read better for it.
2. **Reword**: everything else, whether a slip into the old name (use the new term) or
   an unrelated sense (an OS process being killed, a person "reading" the docs, an English
   "maps"). Pick a phrasing without the word.
3. **Leave it**: a record that keeps the words of its day in a file the sweep does not
   skip. Say so in the PR.

Done when the script exits 0, or every hit left is one the PR names.
