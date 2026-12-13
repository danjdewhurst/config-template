---
name: ship
description: Explicit /ship or $ship only. Finish via PR.
disable-model-invocation: true
argument-hint: "[instructions]"
---

Apply your latest recommendations and those the user endorses. Verify outside advice first. $ARGUMENTS or command supplies any missing task and overrides defaults. Ask for required approvals. Stop for missing credentials. Never request secrets in chat. Ask before costly choices or destructive or hard-to-undo actions outside the PR (production deploys, server changes, data loss or deletion, shared or default-branch force pushes). Decide the rest.

Finish code/tests/docs. Pass tests, lint and type checks. In Git branch if on default, then commit. With a remote follow global “Pull requests” rules to open a PR. Otherwise finish locally. Merge only on request.

Report decisions, omissions with reasons and PR link or why absent.
