# My infrastructure

<!-- Replace these examples. Keep the details in machines/ and network/. -->

Read before infrastructure work. No public ports. SSH only over Tailscale (`<tailnet>.ts.net`). Example laptop aliases appear in [ssh/config](ssh/config).

| Device | Access and notes |
|---|---|
| my-laptop | Main laptop, [notes](machines/my-laptop.md) |
| my-phone | Tailnet client |
| my-server | Ubuntu host, `ssh my-server`, [notes](machines/my-server.md) |
| my-vm | Optional VM on my-server, `ssh my-vm` after subnet route setup |

See [network/tailscale.md](network/tailscale.md) for devices, DNS and routes. README.md covers install.sh and install.conf.

## Rules for agents

- Verify facts live. Compare notes with the read-only [refresh script](scripts/refresh.sh) output. Ask before **any** server change, even restarts, firewall edits or installs.
- Never write secrets or .env files here. Check symlinks first. Installed links are live (shell/, git/, ghostty/, ssh/, clipboard/, ai/skills/). Rebuild instructions from source with ai/build.sh.
- Check the branch, upstream and local edits before a fast-forward update. Preserve local work. On change tasks commit only task edits to a task branch. For read-only requests report stale facts without edits or pushes. Use brief Markdown, fact tables and a last-updated footer.
- After ai/ changes (AGENTS.src.md, hosts/, skills/) run `git pull && ai/build.sh` on other clones. Ask first on servers. For skill additions/removals use `git pull && ./install.sh` instead.
