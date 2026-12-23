---
name: file-pr
description: Prepare GitHub pull request text or file a PR on request. Use before pushing for ship and best-idea --ship.
---

Follow the [PR scope](../pr/SKILL.md) and [publication safeguards](../pr/publish.md). For proposed text alone, draft locally and stop before any push or publication. An explicit request to open a draft PR publishes it on GitHub. Otherwise open requested PRs ready for review. Filing grants no permission to merge, promote a draft or post comments.

Before pushing, verify the target repository, current remote base, push destinations and full diff including inherited commits. Stop on unrelated work or unclear targets. List all open PRs in the target repository for the exact head repository and branch across all bases. Check every page. Stop on a conflicting base or ambiguous match.

Return the matching PR link if it covers the request. If commits are missing, update that branch only with permission to update the PR. Otherwise report the gap and stop. If the remote branch already points to the inspected commit, skip the push and continue to filing. Otherwise push only the inspected commit. Before creating a PR, repeat the lookup with the same conflict and permission checks. Open from the published branch without another push.

Follow the repository template and title conventions. Describe the problem and outcome. Support numbers with measurements. Include a Verification section with reproduction steps, checks, results and gaps. Include safe visual evidence for visible changes. If no permanent test was added, write `Tests kept: none` and explain how you verified the change.

End with `Created with <model> in <harness>.` Include contributing models using verified runtime names. Use the harness alone if names are unavailable. Never guess. Check text, quotes, links and attachments for secrets and private information before publishing.

If GraphQL is rate-limited, use the GitHub REST pulls endpoint for both lookup and creation. Preserve the base, head, draft choice and body. After uncertain delivery, repeat the lookup before retrying. Verify the published repository, base, head repository, branch, SHA and draft status. Report the link and any mismatch.
