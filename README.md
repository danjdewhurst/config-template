# ![config-template — One repo for your dotfiles and agent instructions](assets/banner.png)

<div align="center">

[**Use this template ↗**](https://github.com/danjdewhurst/config-template/generate) · [Try it](#try-it-without-installing) · [Set up](#set-up-your-machines) · [Agent guide](ai/README.md)

[![Check](https://github.com/danjdewhurst/config-template/actions/workflows/check.yml/badge.svg)](https://github.com/danjdewhurst/config-template/actions/workflows/check.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-196b61)](LICENSE)

</div>

**Keep your shell familiar and give Claude Code and Codex the right instructions for each machine.** Use one private Git repo for your macOS desktop and Linux servers.

Say you SSH from your Mac into a headless Linux box. You want the same Git identity and tmux shortcuts, but your agent needs to know that the browser is on your Mac. Write that detail in the server’s [host note](ai/hosts/my-server.md). Both agents get it on the server. Your laptop keeps its own instructions.

| Write it once | What changes |
| --- | --- |
| [Dotfiles](shell/README.md) | Edit a linked file like `~/.tmux.conf` and review the change with `git diff`. |
| [Agent instructions](ai/AGENTS.src.md) | Share working rules across agents. Use `<claude>` or `<codex>` blocks for exceptions. |
| [Skills](ai/skills/) | Reuse workflows for [PR reviews](ai/skills/pr/SKILL.md), [triage](ai/skills/triage/SKILL.md) and [performance checks](ai/skills/performance/SKILL.md). |
| [Machine map](AGENTS.md) | Give agents a place to look up SSH aliases, network routes and which changes need approval. |

## Try it without installing

With Git and Bash, preview the instructions in a fresh clone. This builds files under `ai/build/` without linking dotfiles or installing packages.

```sh
git clone https://github.com/danjdewhurst/config-template.git
cd config-template
./ai/build.sh
head -20 ai/build/codex/AGENTS.md
```

Add this example to [`ai/AGENTS.src.md`](ai/AGENTS.src.md) in the clone.

```markdown
Ask before restarting a service.

<codex>
Run the snapshot tests with Bash.
</codex>
```

Run `./ai/build.sh` again. Both agents get the restart rule. Only Codex gets the test instruction. The command below prints that difference. An exit status of 1 means the files differ.

```sh
diff -u ai/build/claude/CLAUDE.md ai/build/codex/AGENTS.md
```

The build rejects unknown, nested or unclosed agent tags. See the [agent guide](ai/README.md) for more targets and local overrides.

## Set up your machines

### 1. Create your private copy

[Use this template](https://github.com/danjdewhurst/config-template/generate), name the repo `config` and choose **Private**. Keep keys, tokens and passwords out of Git. Clone your copy with an authenticated GitHub CLI or use the clone URL from GitHub.

```sh
gh repo clone config ~/Projects/config
cd ~/Projects/config
```

### 2. Replace the examples

- **Identity and packages** — Set your name and email in [git/gitconfig](git/gitconfig). Review [install.conf](install.conf), the [Brewfile](macos/Brewfile) and [SSH config](ssh/config).
- **Working rules** — Adapt [ai/AGENTS.src.md](ai/AGENTS.src.md). Name each [host note](ai/hosts/) after the lowercase output of `hostname -s`, with a `.md` extension.
- **Infrastructure** — Update [AGENTS.md](AGENTS.md), [machines/](machines/), [network/](network/) and the [infra skill](ai/skills/infra/SKILL.md). Set `HOSTS` and `DOMAINS` in [scripts/refresh.sh](scripts/refresh.sh) before using it.

**Working with an agent?** Open your private copy and give it this first task.

> Read AGENTS.md, install.conf and install.sh. List the example values I need to replace. Explain which files and settings would change on this machine. Flag anything you can’t verify. Do not edit files, install packages or connect to other hosts.

### 3. Review the installer and run it

You need Bash and Git. On macOS, install [Homebrew](https://brew.sh/). On Linux, have `curl`, `sudo` and one of `apt`, `dnf` or `pacman` available.

> [!IMPORTANT]
> [install.sh](install.sh) replaces existing dotfiles, including `~/.bashrc` and the Mac’s `~/.ssh/config`, with symlinks. It moves conflicting files to `.bak` paths first. Review the SSH aliases and keep the clone in place. Edits to linked files are live.

| Where | What the installer does |
| --- | --- |
| Both | Links Bash, tmux and Git config. Installs CLI tools. Links agent instructions and skills. Configures Claude Code to use Bash 4+ and disables auto memory. |
| macOS desktop | Sets up zsh with Prezto, Ghostty, SSH and Brewfile packages. Loads the [clipboard image service](clipboard/README.md) for pasting screenshots over SSH. Set `CLIPBOARD_LABEL=""` to skip the service. |
| Linux server | Keeps the machine’s SSH config. Links the `xclip` helper. Uses mise for `ast-grep` and `yq`. NextDNS is opt-in. |

<details>
<summary>Installed paths and external downloads</summary>

| Source | Destination |
| --- | --- |
| `shell/bashrc`, `shell/tmux.conf` | `~/.bashrc`, `~/.tmux.conf` |
| `git/gitconfig`, `git/ignore` | `~/.gitconfig`, `~/.config/git/ignore` |
| `ai/build/` | `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.agents/AGENTS.md` |
| `ai/skills/*/` | Individual links in `~/.claude/skills/` and `~/.agents/skills/` |
| `shell/zsh/*` on macOS | `~/.zshrc`, `~/.zshenv`, `~/.zprofile`, `~/.zpreztorc` |
| Ghostty and SSH on macOS | Config and theme under `~/.config/ghostty/`, plus `~/.ssh/config` |
| `clipboard/xclip` on Linux | `~/.local/bin/xclip` |

The installer updates `~/.claude/settings.json`. When it finds Bash 4+, it adds a `claude` alias to your Bash login file and, if present, your zsh startup file. For the linked zsh config it uses `~/.zshrc.local`. Set the alias flags with `CLAUDE_FLAGS` in [install.conf](install.conf).

The installer enables expiring credentials for GitHub CLI. It can run downloaded shell scripts from `mise.run` for mise and `bun.sh` for Bun. Bun is needed for external skills in [ai/skills.txt](ai/skills.txt), which starts empty. Review those sources before enabling them.

</details>

From the root of your private copy, run the installer. For HTTPS remotes, the linked Git config uses GitHub CLI for credentials. Run `gh auth login` before pushing if needed. Commit and push your customizations, then clone your private repo and repeat the install on each machine.

```sh
./install.sh
```

Start a new agent session. Ask which machine it’s on and which actions need approval. Check the answer against your host note. Instructions guide the agent. Enforce access limits with system permissions.

### Optional Claude Code safeguards

Set `CLAUDE_SAFEGUARDS=true` in [install.conf](install.conf) for all machines or in `~/.ai-config.local` for one machine. The local setting takes precedence. Run `./install.sh` again and check `/permissions` in Claude Code. The default is off. This setting leaves `CLAUDE_FLAGS` and your existing permission rules intact.

The installer appends missing deny rules to `~/.claude/settings.json`. They apply across projects. Review [the exact patterns](install.sh) before enabling them.

- Limit direct reads of common SSH key filenames (including matching public keys), GitHub CLI and Git credentials, `.env` and `.env.local`.
- Block common forms of hard resets, forced cleans, clearing the stash and unconditional force pushes. Explicit `--force-with-lease` remains available.

Patterns can miss indirect commands or custom paths and can match harmless commands. They do not isolate processes. To undo the change, set the option to `false` and remove only the rules you added from `permissions.deny`. The installer never removes existing rules.

## Keep everything in sync

You can run the installer again after changing settings. Removing an external skill from `ai/skills.txt` also requires [manual removal](ai/README.md#skills) on each machine.

| Change | How to apply it |
| --- | --- |
| Dotfile or existing linked skill | Commit and push. Pull on the other machines. Reload the affected app or shell. |
| Instructions or host note | Run `./ai/build.sh` locally. After pushing, run `git pull --ff-only && ./ai/build.sh` on each other machine. |
| Local skill additions or removals, `ai/skills.txt`, `ai/agents.conf`, `install.conf`, Brewfile or clipboard service plist | Re-run `./install.sh`. After pushing, run `git pull --ff-only && ./install.sh` on each other machine. |
| Machine-only setting | Use `~/.ai-config.local`, `~/.bashrc.local`, `~/.zshrc.local` or `~/.gitconfig.local`. |
| Machine or network details | Compare the notes with the read-only output of `scripts/refresh.sh` on your Mac. |

## Contributing

Found a setup step that surprised you? [Open an issue](https://github.com/danjdewhurst/config-template/issues/new) with your OS, expected result and a redacted example. See [Contributing](CONTRIBUTING.md) for local checks and test guidance.

[MIT](LICENSE) © 2026 Dan Dewhurst · Zsh runcoms based on [Prezto](https://github.com/sorin-ionescu/prezto) by Sorin Ionescu · Ghostty theme by [Catppuccin](https://github.com/catppuccin/ghostty)
