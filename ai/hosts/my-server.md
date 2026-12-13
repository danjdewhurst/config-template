
# This machine: my-server
Headless Linux over SSH/tmux. Use curl or a headless browser. Never send localhost or private-IP URLs.

Share apps via `tailscale serve --bg --https=<port> http://127.0.0.1:<port>`. Send `https://my-server.<tailnet>.ts.net:<port>/`. Finish with `tailscale serve --https=<port> off`.

Ask before restarts, firewall edits or installs. See ~/Projects/config/machines/my-server.md.
