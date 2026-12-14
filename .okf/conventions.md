---
type: reference
title: kat conventions
description: Structure, storage modes and concept types for the Knowledge Atlas.
tags: [meta, conventions]
generated:
  by: claude-code/claude-opus-5-5
  at: "2026-12-14T11:31:53Z"
---

# Conventions

## Structure

This bundle mirrors the source root (`~/dev` by default). Each org folder is a node,
and each repo maps to `<org>/<repo>/`. A repo with a private-dir in column 5 of
`routing.tsv` maps to that folder instead, for example `research/<project>/`.

```text
.okf/
  <org>/              org-level concepts (contacts, billing, stack)
    <repo>/           repo overlay, mirrors ~/dev/<org>/<repo>
  core/               knowledge that applies to all orgs
```

Org-level concepts (relationship, stakeholders, rates, overall stack) are always
private. An org folder is not a repo that you commit into.

## Storage modes

For each fact, ask one question: **where must it live?** The `routing.tsv` file at the
kat root lists the modes of each repo:

- `repo`: the repo's own `.okf/`. Coworkers see it in the code repo.
- `shared`: an external bundle in its own git repo. Coworkers see it, but it stays out
  of the code repos.
- `private`: this bundle. Only you see it.
- `ignore`: kat keeps no knowledge for the repo.

If a repo has more than one mode, decide each fact by audience. If the audience is not
clear, ask. If a repo has no line, ask on the first capture and record the answer. If
you must guess, use `private`, because you cannot undo over-sharing.

## Types

```text
org | project | repo | service | api | schema | decision | runbook |
playbook | pattern | contact | reference | metric | glossary | note
```

If a fact does not fit a type, add a new type.

## Rules

- Never store secrets. Store pointers only, for example "token in the password
  manager, item X".
