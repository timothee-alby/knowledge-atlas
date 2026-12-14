---
name: kat-recall
description: Search and read the Knowledge Atlas (kat) OKF bundles that apply to the current repo. These are the repo's own .okf/, any external coworker-shared bundle and the private kat overlay. If the user says "see in kat" or "check kat", use this skill. Also use it before you answer or code, to get captured knowledge about the repo, its org or a cross-cutting topic.
---

# kat recall: read the OKF bundles that apply

Knowledge for a repo can live in up to three OKF bundles. The org overlay and the core
folder can also apply (see `$KAT_HOME/README.md`). Find the bundles that apply, then
read them. Prefer captured knowledge over training data.

Paths below use `$KAT_HOME`, the kat repo (default `~/dev/kat`), and `$KAT_SRC_ROOT`,
the source root (default `~/dev`). If a variable is not set, use its default.

## 1. Find the bundles

```bash
"${KAT_HOME:-$HOME/dev/kat}/bin/kat-resolve.sh" [dir]     # dir defaults to $PWD
```

The output gives these lines for the repo:

- `repo (in-repo)`: the repo's own `.okf/`.
- `shared (external)`: the external bundle for coworkers. It applies only to repos
  with the `shared` mode.
- `private (kat)`: the repo's folder in the kat overlay. It is column 5 of
  `routing.tsv` (private-dir) if set, else `$KAT_HOME/.okf/<repo-path>`.
- `modes`: the modes from `$KAT_HOME/routing.tsv`.
- `worktree of`: the main checkout. This line is there only in a linked worktree.
  Routing then uses the main checkout.

If they are relevant, also read these folders:

- the org overlay `$KAT_HOME/.okf/<org>/`
- the core folder `$KAT_HOME/.okf/core/`
- the shared bundle root: the `.okf/` folder that holds the `shared (external)` path.
  It has the concepts for coworkers that span several repos of the org.

## 2. Read in steps

For each bundle path that exists, read its `index.md` first. Then follow links or grep
the concepts. Do not open all files.

```bash
grep -rin "<term>" <bundle-path>
```

Use the `okf` skill in consume mode for structured reading. You can also grep and read
the files, because bundles are plain markdown.

## 3. Answer from the bundles

Cite the path of each concept that you use. A broken cross-link is knowledge that
nobody captured yet. It is not an error (OKF §5.3). If nothing relevant exists, say so.
Do not guess.
