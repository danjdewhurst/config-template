# My infrastructure

<!-- Replace these examples. Keep the details in machines/ and network/. -->

Read before infrastructure work. No public ports. SSH only over Tailscale (`<tailnet>.ts.net`). From my-laptop use aliases in `ssh/config`.

| Device | Access and notes |
|---|---|
| my-laptop | Main laptop, machines/my-laptop.md |
| my-phone | Tailnet client |
| my-server | Ubuntu host, `ssh my-server`, machines/my-server.md |
| my-vm | VM on my-server, `ssh my-vm` via subnet route |

See network/tailscale.md for devices, DNS and routes. README.md covers install.sh and install.conf.

## Rules for agents

- Verify facts live. Compare notes with the read-only scripts/refresh.sh output. Ask before **any** server change, even restarts, firewall edits or installs.
- Never write secrets or .env files here. Check symlinks first. Installed links are live.
- Pull before work. Commit corrections and new facts, then push. Use brief Markdown, fact tables and a last-updated footer.
- After ai/ changes (AGENTS.src.md, hosts/, skills/) run `git pull && ai/build.sh` on other clones with server approval. For skill additions/removals use `git pull && ./install.sh` instead.
