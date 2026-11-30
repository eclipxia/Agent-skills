---
name: jujutsu
description: >-
  The user's workflow for Jujutsu (jj, https://github.com/jj-vcs/jj), a
  Git-compatible version control system: one jj workspace per branch,
  short-lived feat/* bookmarks, small conventional commits, rebase-only
  merges, and gh for pull requests. Use whenever a repo has a .jj directory,
  or the user mentions jj, jujutsu, a change ID, bookmarks, `jj new`,
  `jj describe`, `jj squash`, or asks to commit, branch, push, rebase or open
  a PR in a jj repo. Prefer it over git commands in any repo that has .jj.
---

# Jujutsu (jj) workflow

> **Git:** this is the jj version of the `git-workflow` skill. Same rules,
> different commands. In a repo with `.jj/`, use `jj`, not `git`, for anything
> that changes history; plain `git` can confuse jj's view of the repo.
> Read-only `git` (`git log`, `git diff`) is fine in a colocated repo.

Check first: `ls -d .jj` (jj repo) and `jj --version`. No `.jj` but a `.git`
and the user wants jj: `jj git init --colocate` keeps both working.

## Rules (same as git-workflow)

1. **One workspace per branch** (`jj workspace`), next to the project checkout.
2. **Bookmarks are `feat/<short-name>`** (`fix/`, `docs/`, `chore/`,
   `refactor/` when not a feature). A bookmark is jj's branch.
3. **Short-lived.** One focused change, merge soon, delete it.
4. **Conventional commits, small ones.** One logical change per commit.
5. **Rebase-merge only**, never squash, never merge commits. jj history is
   linear by default; keep it that way.
6. **Use `gh`** (`command -v gh`) for PRs and merging.
7. **Remove a workspace only after its content is merged.**
8. **No `Co-Authored-By` or other attribution line** in commits or PR bodies.

## How jj differs from git (read this once)

- **No staging area.** The working copy is itself a commit (`@`) that jj
  snapshots automatically on every command. Everything not ignored is tracked,
  so check `.gitignore` and `jj st` before anything is pushed (secrets,
  build output).
- **Commits have stable change IDs** that survive rewrites; use them instead
  of hashes.
- **Bookmarks do not follow new commits.** After committing, move the
  bookmark yourself.
- Rewriting is cheap and safe: descendants auto-rebase, and `jj undo` /
  `jj op log` recover almost anything.
- **Never open an interactive editor.** Always pass `-m`. `jj describe`,
  `jj commit`, `jj squash` and `jj split` open an editor or diff UI without
  it, which hangs an agent. Use `--no-pager` when output would page.

## Starting work

```bash
jj git fetch
jj workspace add ../<name> -r main@origin    # new workspace on latest main
cd ../<name>
jj bookmark create feat/<name> -r @
```

- Base on the up-to-date default branch (`main@origin`, or `main` with no
  remote). Workspace dirs are named after the bookmark without its prefix.
- `jj workspace list` shows what exists. A workspace shares the repo, so
  commits made in one are visible in all.

## Committing

```bash
jj st                                  # check what is in the working copy
jj commit -m "<type>(<scope>): <summary>"   # commits @, starts a new empty @
jj bookmark set feat/<name> -r @-            # move bookmark to the commit
```

- Same message format as git-workflow: `<type>(<scope>): <imperative
  summary>`, under about 72 chars, body only to explain why.
- `jj commit <paths> -m "..."` commits only those files (jj's replacement for
  `git add <path>`), leaving the rest in `@`. Use it to keep commits small.
- Already committed to the wrong place? `jj describe -m "..." -r <rev>` to
  reword; `jj squash` folds `@` into its parent; `jj split -m "..." <paths>`
  carves paths out of `@` into their own commit.
- Starting from scratch on top of a commit: `jj new <rev>`.

## Publishing and merging

Pushing, opening a PR, and merging are visible to others, so do them when the
user asks (or has said to).

```bash
jj git push --bookmark feat/<name>
gh pr create --fill --head feat/<name>
gh pr merge feat/<name> --rebase --delete-branch    # never --squash/--merge
```

- Update from the base by **rebasing**, never merging:
  `jj git fetch && jj rebase -b feat/<name> -d main@origin` (newer jj spells
  `-d` as `-o`; check `jj rebase --help`). Conflicts are stored in commits, so
  the rebase succeeds; resolve with `jj resolve` or by editing the files, then
  check `jj st`.
- After rewriting a pushed commit, `jj git push --bookmark feat/<name>` again;
  jj force-pushes safely (like `--force-with-lease`) and refuses if the remote
  moved.
- If the repo disallows rebase merges, say so instead of falling back.

## Cleaning up (only after the merge)

Verify first: `gh pr view feat/<name> --json state -q .state` (expect MERGED).

```bash
jj git fetch                       # remote-deleted bookmarks go away
cd <main workspace>
jj workspace forget <name>         # then delete ../<name> from disk
jj bookmark delete feat/<name>
```

If the workspace has uncommitted work or the PR is not merged, stop and tell
the user instead of forgetting it.

## Useful commands

- `jj st`, `jj log -n 10`, `jj diff`, `jj show <rev>`
- `jj git fetch`, `jj git push --bookmark <name>`
- `jj bookmark list`, `jj bookmark create|set|delete <name>`
- `jj describe -m`, `jj commit -m`, `jj squash`, `jj split -m <paths>`
- `jj rebase`, `jj abandon <rev>`, `jj edit <rev>`
- `jj undo`, `jj op log`, `jj op restore <id>`: recovery
