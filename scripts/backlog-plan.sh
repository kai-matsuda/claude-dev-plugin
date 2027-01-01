#!/usr/bin/env bash
# The plan for a repo's standalone tasks (glossary: Task graph, Write set, Overlap edge, Frontier) as
# one call: records on stdin, the plan on stdout. It reads no beads, git or forge, and the same
# records in any order give the same plan.
#
# Input, one record per line, fields separated by blanks, blank lines skipped:
#   task <id> <priority> <status> <pr state> [<PR url>]    a candidate of the plan
#   other <id> <priority> <status> <pr state> [<PR url>]   a task that is not a candidate: a native
#                                     predecessor, or a delivered task whose PR is open
#   pr <PR url> <pr state>            an open PR of no listed task; state open or conflicted
#   edge <predecessor id> <successor id>   a native blocking edge between two listed tasks
#   write <id or PR url> <write set line>  one line of its write set; for an open PR, of its diff. The
#                                     PR of a listed task goes by the task id; only a pr record by its url
#   override <id or PR url> <id or PR url>   the person's word that these two, in either order, get no
#                                     overlap edge; a native edge between them stays
# <priority> is 0 (highest) to 4; <status> is open, in_progress or closed; <pr state> is none, open,
# conflicted, merged or closed (closed unmerged). The url is given for open, conflicted and closed,
# optional for merged, absent for none. merged is the caller's reading of the merge guard, so a repo
# with no forge can pass it with no url.
# A write set line is one of
#   <file> <region>                   a change or delete
#   <file> after <region>, <file> after end, <file> new    an addition
#   <file> *                          a whole-file delete, or an unknown place in the file
#   * *                               an unknown place in the repo
# and a rename is two lines, <old> * and <new> new. A file holds no blank (write each as %20); a
# region may, and its runs of blanks read as one. Every open PR and every candidate with work left
# to start needs at least one line; the lines of any other task are not used.
#
# Two lines overlap when they name the same region or insertion point, or one is "after <region>" and
# the other that region. "new" overlaps every line of its file, and * everything in its scope. The
# records do not say which region follows which, so an insertion is compared only with the region
# it names, not with the one after it.
# An overlap edge runs from the higher priority to the lower, ties from the lower id (runs of digits
# compared as numbers), and from an open PR to a candidate whatever their priorities; there is none
# between two open PRs or an overridden pair. It is turned round when it would close a cycle with the
# native edges and the overlap edges placed before it (the PRs' first, then by priority). A conflicted
# PR has no predecessors: native edges into it are dropped. Only a predecessor whose pr state is merged
# is done.
#
# Output, in this order, each kind by priority then id unless it says otherwise:
#   edge: <id> -> <id> native
#   edge: <id> -> <id> overlap <file> <region>   one line per overlapping place, as the write set
#                                     line that explains it (the insertion, "new" or * when there is one);
#                                     edges from or to a merged task are not printed
#   frontier: <id>                    a candidate to start or resume, every predecessor merged and its own
#                                     PR not closed unmerged; or
#   branch update: <id>               a candidate whose PR is conflicted. Any other conflicted PR that
#                                     holds a candidate needs one too, but shows only in waiting: lines,
#                                     which do not say it is conflicted
#   waiting: <id> after <predecessor> <PR url>   one line per unmerged predecessor; url - when it has none
#   settle: <id> <PR url> holds <id>...   a task for the person to settle, since no merge will: a
#                                     predecessor whose PR was closed unmerged or that is closed with no PR
#                                     (url -), or a candidate not closed whose own PR was closed unmerged,
#                                     also when it holds none
#   merge next: <PR url> unblocks <id>...   an open PR that holds a waiting task, or precedes one that does.
#                                     The ids are the tasks that merging it alone puts on the frontier, none
#                                     when there are none: PRs that free a task only together each leave it
#                                     out, and its waiting: lines name them all. Most ids first, then most
#                                     tasks held, but never ahead of a listed predecessor. A conflicted PR
#                                     is left out
# A PR of no listed task stands as its url wherever <id> or <predecessor> is a graph node.
# Exit 0 with the plan; exit 1 with only
#   cycle: <id> -> ... -> <id>        native edges that form a cycle, every task on one named
# or exit 2 with only
#   refused: <reason>                 malformed input (the first fault, "line <n>: " ahead of it when
#                                     one line is at fault) or wrong usage
# Usage: `scripts/backlog-plan.sh < <records>`
set -uo pipefail
[ "$#" = 0 ] || { echo "refused: usage: backlog-plan.sh < <records>"; exit 2; }

# LC_ALL=C: ids compare by byte, so the order does not depend on the caller's locale
LC_ALL=C awk '
function refuse(why) { print "refused: " why; refused = 1; exit 2 }
function bad(why) { refuse("line " NR ": " why) }

function id_before(a, b,   x, y, da, db) {
  x = a; y = b
  while (x != "" && y != "") {
    da = match(x, /^[0-9]+/) ? RLENGTH : 0
    db = match(y, /^[0-9]+/) ? RLENGTH : 0
    if (!da || !db) da = db = 1
    else if (substr(x, 1, da) + 0 != substr(y, 1, db) + 0) return substr(x, 1, da) + 0 < substr(y, 1, db) + 0
    if (da == 1 && db == 1 && substr(x, 1, 1) "" != substr(y, 1, 1) "") return substr(x, 1, 1) "" < substr(y, 1, 1) ""
    x = substr(x, da + 1); y = substr(y, db + 1)
  }
  return x "" == y "" ? a "" < b "" : x == ""
}
function before(a, b) { return prio[a] != prio[b] ? prio[a] < prio[b] : id_before(a, b) }

function add_node(id, k, p, st, pr, u) {
  if (id in kind) bad(id " is given twice")
  if (u != "") { if (u in urls) bad(u " is given twice"); urls[u] = 1 }
  # "": awk would compare two ids that look like numbers, 10 and 1e1, as equal
  node[++n] = id ""; kind[id] = k; prio[id] = p; status[id] = st; prstate[id] = pr; url[id] = u
}
function is_task(id) { return (id in kind) && kind[id] != "pr" }
function in_review(id) { return prstate[id] == "open" || prstate[id] == "conflicted" }
function merged(id) { return prstate[id] == "merged" }
function to_start(id) {
  return kind[id] == "task" && !merged(id) && (status[id] != "closed" || prstate[id] == "conflicted")
}
# abandoned: a candidate not closed whose own PR was closed unmerged; /dev:implement-task refuses it
function abandoned(id) { return to_start(id) && prstate[id] == "closed" }
function shown_url(id) { return url[id] == "" ? "-" : url[id] }

# overlap: the place behind the overlap of write set line i of a and line j of b, or ""
function overlap(a, i, b, j,   f, r, s) {
  f = wfile[a, i]; r = wregion[a, i]; s = wregion[b, j]
  if (f == "*" || wfile[b, j] == "*") return "* *"
  if (f "" != wfile[b, j] "") return ""
  if (r == "*" || s == "*") return f " *"
  if (r == "new" || s == "new") return f " new"
  if (r "" == s "" || r == "after " s) return f " " r
  return s == "after " r ? f " " s : ""
}
# find_places: the distinct places where a and b overlap, sorted, into found[1..the result]
function find_places(a, b,   i, j, k, p, count, seen) {
  for (i = 1; i <= writes[a]; i++) for (j = 1; j <= writes[b]; j++) {
    p = overlap(a, i, b, j)
    if (p == "" || (p in seen)) continue
    seen[p] = 1
    for (k = ++count; k > 1 && p < found[k - 1]; k--) found[k] = found[k - 1]
    found[k] = p
  }
  return count + 0
}
function reaches(a, b) { split("", visited); return walk(a, b) }
function walk(a, b,   i) {
  if (a == b) return 1
  visited[a] = 1
  for (i = 1; i <= n; i++)
    if (((a, node[i]) in graph) && !(node[i] in visited) && walk(node[i], b)) return 1
  return 0
}
# link: the overlap edge a -> b, turned round when b already goes before a
function link(a, b,   k, count, swap) {
  if (((a, b) in overridden) || ((b, a) in overridden)) return
  count = find_places(a, b)
  if (!count) return
  if (reaches(b, a)) { swap = a; a = b; b = swap }
  graph[a, b] = 1; places[a, b] = count
  for (k = 1; k <= count; k++) place[a, b, k] = found[k]
}
# cycle_through: the shortest cycle of native edges through id, its tasks marked in on_cycle, or ""
function cycle_through(id,   queue, head, tail, parent, a, i, path) {
  queue[tail = 1] = id
  for (head = 1; head <= tail; head++) {
    a = queue[head]
    for (i = 1; i <= n; i++) {
      if (!((a, node[i]) in native)) continue
      if (node[i] == id) {
        path = id
        for (; a != id; a = parent[a]) { path = a " -> " path; on_cycle[a] = 1 }
        return id " -> " path
      }
      if (!(node[i] in parent)) { parent[node[i]] = a; queue[++tail] = node[i] }
    }
  }
  return ""
}
function merges_before(a, b) {
  return released[a] != released[b] ? released[a] > released[b] : held_by[a] > held_by[b]
}

NF == 0 { next }
$1 == "task" || $1 == "other" {
  if (NF < 5 || NF > 6) bad("usage: " $1 " <id> <priority> <status> <pr state> [<PR url>]")
  if ($2 !~ /^[A-Za-z0-9][A-Za-z0-9._-]*$/) bad("bad id \047" $2 "\047")
  if ($3 !~ /^[0-4]$/) bad("bad priority \047" $3 "\047")
  if ($4 !~ /^(open|in_progress|closed)$/) bad("bad status \047" $4 "\047")
  if ($5 !~ /^(none|open|conflicted|merged|closed)$/) bad("bad pr state \047" $5 "\047")
  if ($5 == "none" && NF == 6) bad("pr state \047none\047 takes no PR url")
  if ($5 ~ /^(open|conflicted|closed)$/ && NF == 5) bad("pr state \047" $5 "\047 needs a PR url")
  add_node($2, $1, $3 + 0, $4, $5, $6)
  if ($1 == "task") candidates++
  next
}
$1 == "pr" {
  if (NF != 3) bad("usage: pr <PR url> <pr state>")
  if ($3 !~ /^(open|conflicted)$/) bad("bad pr state \047" $3 "\047")
  add_node($2, "pr", -1, "", $3, $2)
  next
}
$1 == "edge" {
  if (NF != 3) bad("usage: edge <predecessor id> <successor id>")
  from[++edges] = $2; to[edges] = $3; edge_line[edges] = NR
  next
}
$1 == "write" {
  if (NF < 4) bad("usage: write <id or PR url> <file> <region>")
  if ($3 == "*" && !($4 == "*" && NF == 4)) bad("file \047*\047 takes only region \047*\047")
  if ($4 == "after" && NF == 4) bad("\047after\047 names no region")
  region = $4; for (i = 5; i <= NF; i++) region = region " " $i
  w = ++writes[$2]; wfile[$2, w] = $3; wregion[$2, w] = region
  if (w == 1) { referenced[++references] = $2; reference_line[references] = NR }
  next
}
$1 == "override" {
  if (NF != 3) bad("usage: override <id or PR url> <id or PR url>")
  overridden[$2, $3] = 1
  for (i = 2; i <= 3; i++) { referenced[++references] = $i; reference_line[references] = NR }
  next
}
{ bad("unknown record \047" $1 "\047") }

END {
  if (refused) exit 2
  if (!candidates) refuse("no task record")
  for (e = 1; e <= edges; e++) {
    if (!is_task(from[e])) refuse("line " edge_line[e] ": unknown task \047" from[e] "\047")
    if (!is_task(to[e])) refuse("line " edge_line[e] ": unknown task \047" to[e] "\047")
    native[from[e], to[e]] = 1
  }
  for (i = 1; i <= references; i++)
    if (!(referenced[i] in kind)) refuse("line " reference_line[i] ": unknown task or PR \047" referenced[i] "\047")
  for (i = 1; i <= n; i++)
    if ((to_start(node[i]) || in_review(node[i])) && !writes[node[i]]) refuse(node[i] " has no write set")

  for (i = 2; i <= n; i++) {
    id = node[i]
    for (j = i - 1; j >= 1 && before(id, node[j]); j--) node[j + 1] = node[j]
    node[j + 1] = id
  }

  for (i = 1; i <= n; i++) {
    if (node[i] in on_cycle) continue
    path = cycle_through(node[i])
    if (path != "") { print "cycle: " path; cyclic = 1 }
  }
  if (cyclic) exit 1

  for (e = 1; e <= edges; e++) if (prstate[to[e]] != "conflicted") graph[from[e], to[e]] = 1
  for (i = 1; i <= n; i++) for (j = 1; j <= n; j++)
    if (in_review(node[i]) && to_start(node[j]) && !in_review(node[j])) link(node[i], node[j])
  for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++)
    if (to_start(node[i]) && to_start(node[j]) && !in_review(node[i]) && !in_review(node[j])) link(node[i], node[j])

  for (i = 1; i <= n; i++) for (j = 1; j <= n; j++) {
    a = node[i]; b = node[j]
    if (!((a, b) in graph) || merged(a) || merged(b)) continue
    if ((a, b) in native) print "edge: " a " -> " b " native"
    for (k = 1; k <= places[a, b]; k++) print "edge: " a " -> " b " overlap " place[a, b, k]
  }

  for (i = 1; i <= n; i++) {
    b = node[i]
    if (!to_start(b)) continue
    unmerged = 0
    for (j = 1; j <= n; j++) {
      a = node[j]
      if (!((a, b) in graph) || merged(a)) continue
      unmerged++; last = a
      held_by[a]++; holds[a] = holds[a] " " b
      waiting[++waits] = "waiting: " b " after " a " " shown_url(a)
    }
    if (abandoned(b)) continue
    if (unmerged == 1) { released[last]++; releases[last] = releases[last] " " b }
    if (!unmerged) print (prstate[b] == "conflicted" ? "branch update: " : "frontier: ") b
  }
  for (i = 1; i <= waits; i++) print waiting[i]
  for (i = 1; i <= n; i++) {
    a = node[i]
    if (abandoned(a) || (held_by[a] && (prstate[a] == "closed" || (status[a] == "closed" && prstate[a] == "none"))))
      print "settle: " a " " shown_url(a) " holds" (held_by[a] ? holds[a] : " none")
  }

  do {
    grew = 0
    for (i = 1; i <= n; i++) {
      a = node[i]
      if (prstate[a] != "open" || (a in listed)) continue
      wanted = held_by[a]
      for (j = 1; j <= n; j++) if (((a, node[j]) in graph) && (node[j] in listed)) wanted = 1
      if (wanted) { listed[a] = 1; grew = 1 }
    }
  } while (grew)
  while (1) {
    best = ""
    for (i = 1; i <= n; i++) {
      a = node[i]
      if (!(a in listed)) continue
      free = 1
      for (j = 1; j <= n; j++) if (((node[j], a) in graph) && (node[j] in listed)) free = 0
      if (free && (best == "" || merges_before(a, best))) best = a
    }
    if (best == "") break
    print "merge next: " url[best] " unblocks" (released[best] ? releases[best] : " none")
    delete listed[best]
  }
}'
