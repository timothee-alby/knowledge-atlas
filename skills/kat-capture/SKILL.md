---
name: kat-capture
description: Capture a fact into the Knowledge Atlas (kat). Route it to the correct OKF bundle, which is the repo's own .okf/, an external coworker-shared bundle or the private kat overlay. The repo's line in routing.tsv sets the choice. If the user says "add to kat" or asks to remember project knowledge, use this skill.
---

# kat capture: route a fact to the right OKF bundle

For each fact, ask one question: **where must it live?** Find the modes of the repo
and pick one. Then write the concept and check the bundle.

Paths below use `$KAT_HOME`, the kat repo (default `~/dev/kat`), and `$KAT_SRC_ROOT`,
the source root (default `~/dev`). If a variable is not set, use its default.

## 1. Find the modes and bundle paths

```bash
"${KAT_HOME:-$HOME/dev/kat}/bin/kat-resolve.sh" [dir]
```

Read the `modes` line and the three bundle paths in the output. If the output has a
`worktree of:` line, use the repo path of that main checkout.

## 2. Pick the mode

- If the repo has one mode, use it.
- If the repo has more than one mode, pick the mode by audience:
  - `repo`: coworkers see it in the code repo. Write to the repo's own `.okf/`.
  - `shared`: coworkers see it, but it stays out of the org's code repos. Write to
    the `shared (external)` path from the output. It uses the org root from
    `$KAT_HOME/shared.tsv` and the optional folder name in column 3 of
    `routing.tsv`.
  - `private`: nobody else sees it. Write to the `private (kat)` path from the output.
    It is the folder in column 5 of `routing.tsv` (private-dir, for example
    `research/my-project`), or `$KAT_HOME/.okf/<repo-path>` when column 5 is empty.
    Several repos can share a private-dir folder. Put facts about one repo in a file
    named after that repo.

  If the audience is not clear, ask the user.
- If the mode is `ignore`, do not capture. Stop.
- If `routing.tsv` has no line for the repo, ask the user which modes apply. Add the
  line (`<repo-path>\t<modes>`), then capture. If you must guess, use `private`. If
  the shared bundle already has a folder for this repo under another name, add that
  name as a third column (`<repo-path>\t<modes>\t<shared-dir>`). If the user groups
  private knowledge by kind of work, ask which folder the repo belongs in and put it
  in column 5 (`<repo-path>\t<modes>\t<shared-dir>\t<note>\t<private-dir>`). Leave
  columns 3 and 4 empty if they are not needed.

Org-level facts (relationship, rates, stakeholders) are always private. Write them to
`$KAT_HOME/.okf/<org>/`. Write facts that apply to all orgs to `$KAT_HOME/.okf/core/`.

Facts for coworkers that span several repos of an org go to the root of the shared
bundle. The root is the `.okf/` folder that holds the `shared (external)` path. Link
each such concept from the `index.md` at that root.

## 3. Write the concept

Use the `okf-skills:okf` skill in produce or maintain mode to write or extend the concept. Give
it the correct frontmatter: `type`, `title`, `description`, `tags`, `generated`
(`by` and `at`) and the `sources` you read.
Put it at the mirrored subpath in the chosen bundle. Add a link to it in the nearest
`index.md`.

## 4. Check the bundle and keep secrets out

- Before you finish, run `okf-skills:validate <bundle-root>`. Fix each **ERROR**.
- Never store secrets. Store pointers only, for example "token in the password
  manager, item X".

## 5. Commit and push (dedicated kat repos only)

After a clean check, commit and push the new or changed concepts. Do this only for
concepts in a **dedicated kat repo**:

- `private` → the kat repo `$KAT_HOME`
- `shared` → the external bundle repo, for example `$KAT_SRC_ROOT/acme-kat`

A bundle repo can also hold other work, for example a plugin marketplace. Do these
steps in that repo:

1. Find the default branch with `git symbolic-ref --quiet --short refs/remotes/origin/HEAD`.
   Remove the `origin/` prefix. If the command fails, use `main`.
2. If the current branch is not the default branch, do not commit. Tell the user.
3. Run `git add <paths>`, then `git commit -m "kat: <subject>" -- <paths>`.
   `<paths>` are the changed `.okf` files. The `-- <paths>` keeps other staged work out
   of the commit.
4. If `git rev-parse --abbrev-ref @{u}` fails, do not push. Tell the user to set a remote.
5. If `git diff --name-only @{u}..HEAD` lists a path outside `.okf/`, do not push. Tell
   the user which unpushed files are outside `.okf/`.
6. Otherwise, run `git push`. If the push fails, do not pull, rebase or force. Tell
   the user.

Do **not** commit `repo`-mode concepts. They live in the org's code repo, and the user
commits them with the code. This skill never writes to a code repo.
