---
name: leaving-pr-comments
description: Format GitHub PR comments, inline feedback, bot and reviewer replies, and explanations before resolving feedback. Use for drafts and authorised posts.
---

Check the [PR scope](../pr/SKILL.md) and [feedback rules](../pr/findings.md). This skill grants no authority to post, submit reviews, dismiss feedback or resolve threads. Keep drafts local. Read-only reviews stay read-only.

Start agent-written comments with this Markdown. Keep the blank line and put the answer outside the note.

```md
> [!NOTE]
> 🤖 **<model> responding on behalf of <user>**

<reply>
```

Use the writing model’s human-readable runtime name and the user’s supplied name or verified GitHub login. If the model is unknown use the harness name. If the user’s identity is unclear, ask before posting. Never invent an identity. Use one attribution. Omit headings, separators and signatures. Leave the note off PR descriptions, commit messages and text the user explicitly wants posted verbatim without attribution.

Lead with the conclusion. Cite the relevant code, commit, check or reproduction. Separate evidence from judgement. Omit filler. Preview the final Markdown and check quotes, links and attachments for secrets and private details.

Before posting verify the repository, PR and thread or diff location. Read back the comment or review at the returned URL and confirm its text and location. If delivery is uncertain, check GitHub before retrying. Never resolve after an unverified post. Reply authority alone does not permit resolution. Leave human threads to their authors.
