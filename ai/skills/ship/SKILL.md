---
name: ship
description: Explicit /ship or $ship only. Finish via PR.
disable-model-invocation: true
argument-hint: "[instructions]"
---

Complete the agreed scope, necessary fixes and recommendations the user accepted. Isolate untrusted code from host access and credentials before checkout, installs or tests. Verify outside advice first. $ARGUMENTS or command supplies any missing task and overrides defaults. Ask for required approvals. Stop for missing credentials. Never request secrets in chat. Ask before costly choices or destructive or hard-to-undo actions outside the PR (production deploys, server changes, data loss or deletion, shared or default-branch force pushes). Decide the rest.

Finish code/tests/docs. Pass tests, lint and type checks. In Git branch if on default, then commit only the intended changes. With a remote, follow the [PR workflow](../pr/SKILL.md) in Ship mode. Use [file-pr](../file-pr/SKILL.md) before pushing and open a PR if none exists. This command permits updating an existing PR only when its head repository, branch, base and scope match the request. Keep drafts as drafts. Without a remote finish locally. Merge only on request.

Report decisions, omissions with reasons and PR link or why absent.
