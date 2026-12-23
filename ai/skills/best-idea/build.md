# Implementation

“Snapshot” means save/check on the original absolute checkout per SKILL.md. Remove each snapshot file on every exit. Exclude secrets and private data from commits and PRs.

## Build

Apply the same approval and trust checks to both modes, including restored builds. Isolate untrusted repositories from host access and credentials before checkout, installs or tests. Stop if unavailable.

Require Git. If HEAD moved, revalidate only the winner there or stop. Verify the intended repository, owner and fork status without exposing credentials. Resolve the default branch from origin/HEAD, then the target's defaultBranchRef.

Stop for the user's decision before building if any condition below applies. Show the winner unless already seen. Always name the target repo for --ship approval.

- Large idea, new dependency or network call.
- CI/workflows, permissions, install/package/build scripts, home-linked files, Git hooks, auth, secrets, crypto, agent instructions, skills or prompts.
- Removed checks/validation, data deletion/migration or deploy on merge.
- Fork, unknown owner or owner other than the user (`gh api user -q .login`) or their organisations (`gh api --paginate user/orgs -q '.[].login'`). Builds run repo scripts.
- Uncommitted edits in named files.
- Unknown default or nondefault branch. Ask “Build from HEAD on the current branch <branch>?” Stop if declined.

Snapshot, then from root run `git worktree add -b <branch> .claude/worktrees/<name> <verified-sha>`. If .claude/ or descendants appear untracked, add `.claude/worktrees/` to the file named by `git rev-parse --git-path info/exclude`. Work only in the new worktree (Claude EnterWorktree by path, otherwise absolute paths and workdir every command). Ask if blocked.

Follow conventions. Install locked dependencies. Run relevant tests, lint and type checks. Include tests/docs and fix regressions. Never run project install/link scripts like install.sh, change other machines or deploy. Decide routine details. Stop for destructive or hard-to-undo steps, missing credentials or costly unresolved choices. Verify `git branch --show-current`. Commit only your work. For --build skip to Finish without push or PR. For --ship proceed to Ship.

## Ship existing

From the original checkout verify the built tip equals your reported commit, `git diff --stat <base>..<branch>` contains only your changes and target ownership still passes. Stop on failure. Never repeat previous questions or rebuild. Snapshot. If the worktree vanished, verify the missing path, available storage, branch, commit and unlocked state. Stop if another checkout uses the branch. Restore with `git worktree add <path> <branch>`, using a single --force only for a verified stale registration at that path. Enter as above. Verify branch or report mismatch and Finish.

## Ship

Without a remote explain and Finish. Otherwise verify every push destination and the entire range against the remote base. Stop on unrelated inherited work. Run the pre-push checks in [file-pr](../file-pr/SKILL.md). If file-pr finds a covering PR or blocks publication, go to Finish. If the remote branch already points to the inspected commit, skip only the push and continue to PR lookup. Otherwise push only the inspected commit with `git push --no-follow-tags --no-recurse-submodules origin <sha>:refs/heads/<branch>`. Use file-pr to recheck for an existing PR and file only if needed. Follow the [PR workflow](../pr/SKILL.md) in Open mode in this worktree. Honour the user's PR instructions. Merge only on request.

## Finish

In Claude use ExitWorktree with action keep. Check the snapshot. Allow only verified changes to the new branch (reported branch for Ship existing) and the verified info/exclude edit. Report changes, work, branch, base and built commits, worktree path and `git worktree remove <path>`.
