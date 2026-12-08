<!--
Canonical copy of the "Knowledge Atlas (kat)" section for your global user
instructions in ~/.claude/CLAUDE.md. Paste everything from the
`## Knowledge Atlas (kat)` heading down into that file. Then every session, in every
repo, knows that kat exists and how to route knowledge. The kat-capture and
kat-recall skills hold the detailed steps (see README.md, "Setup").
If your source root is not ~/dev or kat is not at ~/dev/kat, change the paths below.
Keep this file and the copy in ~/.claude/CLAUDE.md in sync.
-->

## Knowledge Atlas (kat)

Private OKF knowledge hub at `~/dev/kat/`, short name **kat**. Knowledge for a repo under `~/dev/` can live in three OKF bundles: the repo's own `.okf/` (`repo` mode), an external coworker-shared bundle (`shared`), or the private kat overlay `~/dev/kat/.okf/<repo-path>` (`private`). Per-repo modes are in `~/dev/kat/routing.tsv`. Shared-bundle roots are in `~/dev/kat/shared.tsv`.

When you work in any repo under `~/dev/` (except `~/dev/kat` itself), **consult the OKF bundles that apply** before you answer or code. The SessionStart hook surfaces them. You can also run `~/dev/kat/bin/kat-resolve.sh [dir]`. Prefer captured knowledge over training data.

**Trigger phrases** map to skills:
- "add to kat" → the **kat-capture** skill. It routes the fact to the correct bundle, checks it, and commits and pushes concepts that land in a dedicated kat repo.
- "see in kat" / "check kat" → the **kat-recall** skill. It reads the bundles that apply.

A dedicated kat repo is `~/dev/kat` or an external `*-kat` bundle. The kat-capture skill commits only there. It never commits to a code repo, including a `repo`-mode `.okf/` inside a code repo.

Never store secrets in kat. Store pointers only.
