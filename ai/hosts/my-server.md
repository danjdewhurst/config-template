
# This machine
Headless Linux over SSH/tmux. Use curl or a headless browser. Never send localhost or private-IP URLs.

Get approval for setup, lifetime and cleanup. Choose an unused dedicated port. Share apps via `tailscale serve --bg --https=<port> http://127.0.0.1:<port>`. Send `https://my-server.<tailnet>.ts.net:<port>/`. At the agreed end, verify you still own the route before cleanup with `tailscale serve --https=<port> off`.

Ask before restarts, firewall edits or installs. See machines/my-server.md in the config repo.
