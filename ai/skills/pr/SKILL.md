---
name: pr
description: Review, diagnose, fix, open, ship or merge a pull request within the user's requested scope. For standalone code review use review.md only.
---

# Authority

Use the requested actions only. A link or another skill's reference grants no additional authority.

| Request | Scope |
|---|---|
| Review, explain or diagnose CI | Read and report only. For code review follow [review.md](review.md). |
| Update title or description | Change only the requested metadata. |
| Fix | Test authorized fixes. Push only when the request includes publishing the fixes to this PR. |
| Open | Publish the agreed changes and create a ready PR unless the user requests a draft. Stop before merge. |
| Ship | Complete the agreed work, review, fix and publish. Merge only on explicit request. |
| Merge | Verify readiness and merge the reviewed head. Report blockers unless fixes are also authorized. |

Respect narrower instructions. Never merge a draft. Require explicit permission to mark one ready. Before any checkout, install or execution of untrusted PR code (including fork tests), require isolation without credentials or host access. Stop if unavailable. Follow [publish.md](publish.md) for every push and merge.

For new PRs, including ship, follow [file-pr](../file-pr/SKILL.md) before pushing. For comments and replies follow [leaving-pr-comments](../leaving-pr-comments/SKILL.md).

# Completion

For ship or merge, use [review.md](review.md) and [findings.md](findings.md). Apply the same findings rules to fix requests within their scope. Reuse valid reviews of the current changes. Require all applicable CI checks to pass on the current head, even without branch protection. Treat missing expected checks as pending. Exclude only explicitly optional bots and post-merge jobs. Require all mandatory reviews, with no waivers, outstanding defects or human change requests. Use the repository's merge convention.

If a requested action depends on pending checks or reviews, use a supported watch and recheck on notification. Without a watch, report what remains pending. Never claim to be monitoring without a working subscription. Stop if fixes no longer make progress.

Report the outcome, PR link, material findings, omitted coverage and blockers.
