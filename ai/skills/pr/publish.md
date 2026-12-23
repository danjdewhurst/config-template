# Publication checks

Before each push, verify the target repository, branch, base and all effective push destinations. Compare URLs privately against the intended destination. Never print raw URLs, credentials or query parameters. Report only the verified host and repository. Inspect the entire commit range and diff against the current remote base, including inherited changes. Stop on unrelated work, unexpected changes or uncertain targets.

Publish only the inspected commit. For example, use `git push --no-follow-tags --no-recurse-submodules origin <sha>:refs/heads/<branch>` with verified values. Verify the remote SHA. Create the PR from the published branch without another push. Check repository, base, head branch, SHA and draft status.

For an authorized rebase of an open PR, including [catch-up](../catch-up/SKILL.md) updates, record and inspect the remote head before rebasing. Require the previously reviewed head for conflict fixes. Use an explicit lease on that exact SHA (`--force-with-lease=refs/heads/<branch>:<old-sha>`). Stop if the head moved. Never force push the default branch. Treat a branch as shared if another person or thread has contributed to it since divergence or is known to use it. Require separate approval before a shared force push. Stop if ownership is unclear.

Before a requested merge verify the target, checks, reviews and unresolved threads against the reviewed head. Require an atomic match on that SHA, such as `gh pr merge --match-head-commit <sha>` when available. Stop if the tool cannot enforce it. Never enable auto-merge that could accept another commit. If the head changes, review the delta and repeat relevant checks. Confirm the merged state and resulting commit.
