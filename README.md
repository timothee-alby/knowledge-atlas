# Knowledge Atlas (kat)

kat is a private knowledge hub for Claude Code. It keeps project knowledge for all
your repos and decides where each fact lives.

kat stores knowledge in Open Knowledge Format (OKF) bundles. People and agents can
both read them. kat's own bundle is in [`.okf/`](.okf/index.md).

## Terms

| Term            | Meaning                                                                 |
| --------------- | ----------------------------------------------------------------------- |
| source root     | The folder that holds all your code. The default is `~/dev`.            |
| kat home        | Your copy of this repo. The default is `~/dev/kat`.                     |
| org             | A folder directly below the source root. It groups repos.               |
| repo path       | The path of a repo below the source root, for example `acme/webapp`.    |
| bundle          | A `.okf/` folder of markdown files with YAML frontmatter.               |
| concept         | One markdown file in a bundle. It holds one fact or topic.              |
| overlay         | A folder in kat's own bundle with your private notes for an org or repo. |
| external bundle | A bundle in its own git repo, outside the code repos.                   |

An org can be a client, an employer or an open-source project. To use a different
source root, set `KAT_SRC_ROOT`. To keep kat somewhere else, set `KAT_HOME`.

## What goes where

For each fact, kat asks one question: **where must it live?** The answer is a
**storage mode**:

| Mode      | Location                                               | Who sees it                      |
| --------- | ------------------------------------------------------ | -------------------------------- |
| `repo`    | the repo's own `.okf/`                                 | everyone with access to the repo |
| `shared`  | an external bundle, for example `~/dev/acme-kat/.okf/` | coworkers, outside the code repo |
| `private` | the kat overlay, `~/dev/kat/.okf/<repo-path>`          | only you                         |

[`routing.tsv`](routing.tsv) lists the modes of each repo, as a comma-separated list:

- If a repo has one mode, that mode is the default. There is no decision for each fact.
- If a repo has more than one mode, the agent picks a mode for each fact by audience.
  If the audience is not clear, the agent asks you.
- If a repo has the `ignore` mode, kat keeps no knowledge for it.

For the `shared` mode, [`shared.tsv`](shared.tsv) gives the external bundle of each
org (`<org>` → `<bundle-path>`). The concepts of a repo mirror its subpath below the
org. For example, `acme/mobile` maps to `~/dev/acme-kat/.okf/mobile`. If coworkers
use another folder name, put it in the optional third column of `routing.tsv`. For
example, with `acme-mobile-app` in that column, `acme/mobile` maps to
`~/dev/acme-kat/.okf/acme-mobile-app`.

For the `private` mode, the overlay mirrors the repo path by default. To group your
private knowledge another way, for example by kind of work, put a folder in the
optional fifth column of `routing.tsv`. It is relative to kat's `.okf/`. For example,
with `research/paper` in that column, `acme/paper-analysis` maps to
`~/dev/kat/.okf/research/paper`. Several repos can share one folder. Column 4 is a
free-text note that the resolver shows next to the modes.

Concepts for coworkers that span several repos of the org go at the root of the
external bundle. A bundle repo can also hold other work, for example a plugin
marketplace. The kat-capture skill commits only `.okf` files, and only on the default
branch. It does not push other unpushed work.

If a repo has no line in `routing.tsv`, the agent asks you on the first capture. Then
it adds the line. If the agent must guess, it uses `private`, because you cannot undo
over-sharing.

## Layout

By default, kat's bundle mirrors the source root:

```text
.okf/
  <org>/           org-level concepts (contacts, stack, decisions)
    <repo>/        repo overlay, mirrors ~/dev/<org>/<repo>
  core/            knowledge that applies to all orgs
```

Org-level facts (relationship, rates, stakeholders) are always private. An org folder
is not a repo that you commit into.

## The bridge

The bridge connects kat to the repo that you work in. In any repo below the source
root, the agent reads **all** bundles that apply. These are the repo's own `.okf/`,
the external bundle of the org and the kat overlay of the repo.

`bin/kat-resolve.sh [dir]` prints the bundles that apply to a directory. The default
directory is the current one. This example is for a linked worktree:

```text
OKF sources for: /home/you/dev/acme/webapp-2
  repo:               /home/you/dev/acme/webapp-2
  worktree of:        /home/you/dev/acme/webapp
  repo (in-repo):     /home/you/dev/acme/webapp-2/.okf
  shared (external):  /home/you/dev/acme-kat/.okf/webapp
  private (kat):      /home/you/dev/kat/.okf/acme/webapp
  modes:              private,shared
```

A linked git worktree (an extra checkout made with `git worktree add`) uses the
routing of its main checkout. In the example, `webapp-2` gets the modes, overlay and
external bundle of `webapp`. The in-repo `.okf/` still comes from the worktree itself.
The `worktree of:` line names the main checkout.

## Setup

These steps use the default paths. The source root is `~/dev` and kat is at
`~/dev/kat`. The skills, the CLAUDE.md section and the hook read two variables
instead of fixed paths, so a different layout needs no edits to them:

- `KAT_SRC_ROOT`: the source root (default `~/dev`).
- `KAT_HOME`: your kat repo (default `~/dev/kat`).

If your paths are different, change them in the commands below. Then export both
variables in your shell profile, and add them to the `env` object of
`~/.claude/settings.json` so the hook and Claude Code see them however it starts.

### 1. Make your own copy

kat holds private knowledge, so your copy must be a private repo. Clone this repo to
`~/dev/kat`, then push it to a new private remote:

```sh
git clone <this-repo-url> ~/dev/kat
git -C ~/dev/kat remote set-url origin <your-private-repo-url>
git -C ~/dev/kat push -u origin main
```

### 2. Install the OKF plugin

The kat skills use the `okf-skills:okf` and `okf-skills:validate` skills from the
`okf-skills` plugin. In
Claude Code, run these commands:

```text
/plugin marketplace add ekar-is/okf-skills
/plugin install okf-skills@ekar-is
```

### 3. Add the CLAUDE.md section

Paste the kat section from [`claude-md-section.md`](claude-md-section.md) into your
global `~/.claude/CLAUDE.md`. This section tells each session that kat exists. It also
gives the storage modes and the trigger phrases. If you change one copy, change the
other copy too.

### 4. Link the skills

The `kat-capture` and `kat-recall` skills hold the capture and recall steps. The
CLAUDE.md section only points to them. Link them into `~/.claude/skills/`:

```sh
ln -s ~/dev/kat/skills/kat-capture ~/.claude/skills/kat-capture
ln -s ~/dev/kat/skills/kat-recall  ~/.claude/skills/kat-recall
```

### 5. Add the SessionStart hook

The hook adds the bundles of the current repo to the context at session start. Merge
this into the `hooks` object of `~/.claude/settings.json`:

```json
"hooks": {
  "SessionStart": [
    {
      "hooks": [
        {
          "type": "command",
          "command": "/bin/sh -c 'H=\"${KAT_HOME:-$HOME/dev/kat}\"; S=\"${KAT_SRC_ROOT:-$HOME/dev}\"; case \"$PWD\" in \"$H\"|\"$H\"/*) : ;; \"$S\"/*) \"$H/bin/kat-resolve.sh\" ;; esac; exit 0'",
          "timeout": 10
        }
      ]
    }
  ]
}
```

If the start directory is below the source root and is not kat, the hook runs
`kat-resolve.sh`. Claude Code adds the output of the hook to the context.

**Limits:** the hook runs only at session start, for the start directory. If you move
to another repo during a session, run `bin/kat-resolve.sh <dir>` yourself.

### 6. Create the external bundles

Each external bundle in [`shared.tsv`](shared.tsv) is a separate git repo. Create each
bundle that you use, for example:

```sh
mkdir -p ~/dev/acme-kat/.okf && git -C ~/dev/acme-kat init
```

## Trigger phrases

- **"add to kat"**: the `kat-capture` skill captures a fact. It writes the fact to the
  correct bundle: the repo `.okf/`, the external bundle or the kat overlay.
- **"see in kat"** or **"check kat"**: the `kat-recall` skill reads the bundles of the
  current repo. Then it answers from them.
