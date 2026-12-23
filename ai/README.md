# AI agent config

Global instructions and skills for Claude Code, Codex and the shared `~/.agents` directory. `../install.sh` links them into place.

```text
~/Projects/config/ai/                   ~/
├── AGENTS.src.md ──▶ build/claude/CLAUDE.md ──▶ .claude/CLAUDE.md
│                     build/agents/AGENTS.md ──▶ .agents/AGENTS.md
│                     build/codex/AGENTS.md ───▶ .codex/AGENTS.md
├── hosts/<hostname>.md   appended to the renders on that machine
├── skills/
│   └── <skill>/ ──────────────────────▶ {.claude,.agents}/skills/<skill>
├── agents.conf
├── skills.txt
└── build.sh
```

| File | What it is |
|---|---|
| `AGENTS.src.md` | The global instructions, one source for every agent |
| `build.sh` | Renders `AGENTS.src.md` into `build/<agent>/<filename>`, which is what gets linked. `build/` is gitignored |
| `agents.conf` | Which agents get the instructions, and which skill directories get the skills |
| `hosts/` | Notes for one machine each, added to the end of the instructions on that machine |
| `skills/` | Skills kept in this repo |
| `skills.txt` | Skills installed from their own repos with the [skills CLI](https://skills.sh) |

## Change the instructions

Edit `ai/AGENTS.src.md`, not `~/.claude/CLAUDE.md`, which links to the rendered copy. Then:

```sh
~/Projects/config/ai/build.sh
git -C ~/Projects/config commit -am "Update agent instructions"
git -C ~/Projects/config push
```

On the other machines, run `git pull && ai/build.sh`. Without `build.sh`, agents keep reading the old render.

## Send a block to some agents only

A block between a tag and its closing tag, each on its own line, only goes to the agents the tag names:

```markdown
<claude>
- Only Claude reads this.
</claude>
<codex agents>
- Codex and ~/.agents read this.
</codex agents>
```

A tag name is the agent's directory without the dot: `~/.claude` is `claude`. An unknown name, a nested tag or an unclosed tag fails the build with the file and line, so a typo can't silently drop a block.

## Tell agents which machine they're on

`hosts/<hostname>.md` is added to the end of every render on the machine with that short hostname, in lowercase (`hostname -s | tr A-Z a-z`). Put in it what changes how an agent should behave there: headless or not, which URLs you can open, and what the machine can reach. The full notes stay in `../machines/`.

The template ships two examples, `hosts/my-laptop.md` and `hosts/my-server.md`. Rename them to your hostnames and update the URLs and paths inside. The build adds the absolute config repo path before the host note so its paths work from other projects. A machine with no file gets only `AGENTS.src.md`, and `build.sh` prints the file name it looked for. After you edit a host file, run `build.sh` on that machine.

## Skills

| Skill | What it does |
|---|---|
| `infra` | Points agents at this repo's notes when a task touches your machines or network. Edit its `description` to list your machine names |
| `best-idea` | Slash command only (`/best-idea`, or `$best-idea` in Codex): one independent judge compares all credible ideas. Shows the winner and stops, unless you add `--build` (build and commit in a new worktree) or `--ship` (also a PR) |
| [file-pr](skills/file-pr/SKILL.md) | Check for existing PRs before pushing. Include verification and model attribution. Adapted from [tstack file-pr](https://github.com/t3dotgg/tstack/blob/main/skills/file-pr/SKILL.md). |
| [leaving-pr-comments](skills/leaving-pr-comments/SKILL.md) | Attribute replies and verify delivery. Posting and resolving require separate permissions. Adapted from [tstack leaving-pr-comments](https://github.com/t3dotgg/tstack/blob/main/skills/leaving-pr-comments/SKILL.md). |
| [performance](skills/performance/SKILL.md) | Reproduce bottlenecks and compare performance under matching conditions. Changes need a fix request. |
| [pr](skills/pr/SKILL.md) | Scope reviews, fixes, publication and merges separately. Check CI and the reviewed commit before merging. |
| [catch-up](skills/catch-up/SKILL.md) | Assess the current task. Use `--update` to rebase and update an open PR or `--drop` to close obsolete work owned by the thread. |
| [council](skills/council/SKILL.md) | Request independent opinions from available agents. Other providers require opt-in. |
| [triage](skills/triage/SKILL.md) | Find decisions and unfinished work across accessible threads without changing them. |
| `ship` | Slash command only (`/ship`, or `$ship` in Codex): complete the agreed scope, respect approval rules and open a PR. Merge only on request |

`install.sh` installs anything in `skills.txt` that's missing, with `bunx skills add -g`. The CLI keeps one copy in `~/.agents/skills`, which Codex reads directly, and links it into `~/.claude/skills`. The default list is empty. If you add a skill and bun is missing, it installs it with the official installer from bun.sh. To update those skills, run `bunx skills update -g`. `install.sh` doesn't remove skills: to drop one, delete its line and run `bunx skills remove -g <skill> -y` on each machine.

To add a skill kept in this repo, add a directory under `skills/` and re-run `install.sh`. Then run `git pull && ./install.sh` on each other machine. `git pull` updates skills that are already linked, but only `install.sh` links a new one. To make a skill run only when you name it, set `disable-model-invocation: true` in its `SKILL.md` front matter for Claude, and add `agents/openai.yaml` with `policy.allow_implicit_invocation: false` for Codex. `skills/ship` and `skills/best-idea` have both. To remove a skill, delete the directory and re-run. The links go with it. Skills an agent installed for itself aren't touched.

## How best-idea, PR reviews and councils check a checkout

New ideas use [selection.md](skills/best-idea/selection.md). Skip selection to implement a previous winner. Only `--build` and `--ship` need [build.md](skills/best-idea/build.md). The first commits locally. The second also opens a PR. Merge requires a separate request.

Before agents inspect a shared checkout, `snapshot.sh <root> save` prints HEAD, a temporary file path and a digest on separate lines. Each `snapshot.sh <root> check "<file>" <digest>` reuses that baseline and prints only the differences or `unchanged`. Both results exit 0. A failed check exits nonzero. Stop if the file or digest is lost. Remove the file after the final check or on early exit.

If save cannot use temporary storage outside the checkout, it prints the full snapshot. Omit the mode to compare manually. Snapshots detect local changes at the time of each check. They cannot detect pushes or identify the author. See [snapshot.sh](skills/best-idea/snapshot.sh) for other limits.

From the repo root on Linux or macOS, run `bash tests/snapshot.sh` for checkout safety and `python3 -m unittest discover -s tests` for instruction files and renders.

## Add an agent

`agents.conf` lists the agents as `<dir>:<filename>`:

```bash
AGENT_DIRS=(
  "$HOME/.claude:CLAUDE.md"
  "$HOME/.agents:AGENTS.md"
  "$HOME/.codex:AGENTS.md"
)
```

Skills are linked into the directories in `SKILL_DIRS`, also in `agents.conf`: `~/.claude/skills` and `~/.agents/skills`. Codex reads `~/.agents/skills`, so skills aren't linked into `~/.codex/skills`. A link in both would show Codex each skill twice.

To change either list on one machine only, put the same syntax in `~/.ai-config.local`, which isn't committed. `install.sh` and `build.sh` both read it. For example, `AGENT_DIRS+=("$HOME/.gemini:GEMINI.md")`.

## settings.json stays per machine

`~/.claude/settings.json` isn't in this repo, because most of it is machine-specific: MCP servers, notifications, effort level. `install.sh` only merges in two keys, `env.CLAUDE_CODE_SHELL` and `autoMemoryEnabled: false`, and keeps a `settings.json.ai-config.bak` the first time it changes an existing file. Auto memory is off so that what agents should know lives in this repo, where you can read and review it.
