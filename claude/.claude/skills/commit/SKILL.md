---
name: commit
description: Write git commits the way the user does, one short conventional subject line and never a description. Use every time you are about to run git commit, in any repo, whether the user asked for a commit or it is part of a larger task.
---

# Commit

## Message

One subject line and nothing else: no body, no description, no `Co-Authored-By`, no
session link, no "Generated with" line. This is the user's own instruction and
overrides any default attribution.

    type: what the commit does
    type(scope): what the commit does

- `type`: `feat`, `fix`, `chore`, `docs`, `ref`, `test`; `initial` for a repo's first
  commit.
- `scope`: only where the repo's history uses scopes, with the names used there.
- English, imperative, lower case after the colon, no full stop, about 72 characters
  at most. Names keep their own case; code goes in `backticks`.

From the user's repos:

    fix: align waybar calendar tooltip
    feat: add project chips list used for filtering todos
    ref: replace modal with drawer component
    chore: stop tracking generated ui files
    feat(traefik): scope routers to SERVER_NAME host

Use this format even where the repo's history looks different. Only a written rule
(CLAUDE.md, CONTRIBUTING) or a check that rejects the message (commitlint, a hook)
comes before it, still without a description unless the rule requires one.

## Author

Name and email are whatever git is set to in that repo. Check them first:

    git config user.name; git config user.email

Never pass `--author` or `-c user.*`, never set `GIT_AUTHOR_*` or `GIT_COMMITTER_*`,
and never change the git config. If either is empty, stop and ask.

## Steps

1. `git status`, `git diff` and `git log -10 --format=%s`.
2. One concern per commit: split unrelated changes. Stage explicit paths, never
   `git add -A`. Leave out changes that are not part of the work, and secrets.
3. `git commit -m "<subject>"`, with a single `-m`.
4. Push only if the user asked for it.
