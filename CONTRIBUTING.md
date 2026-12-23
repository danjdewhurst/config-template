# Contributing to config-template

Fork the public template and work from a clean clone of your fork. Keep personal dotfiles, hostnames, network details and credentials out of examples, logs and screenshots.

## Test a change

Run the relevant [CI checks](.github/workflows/check.yml) from the repo root with Bash, Python 3 and ShellCheck.

```sh
shellcheck -S warning install.sh install.conf ai/build.sh scripts/refresh.sh shell/bashrc clipboard/xclip ai/skills/*/*.sh tests/*.sh
python3 -m compileall -q ai/skills
bash tests/snapshot.sh
python3 -m unittest discover -s tests
```

- **Instructions** — Edit [the source](ai/AGENTS.src.md), run `./ai/build.sh` in the clean clone and inspect the output for each agent. Generated files stay out of Git.
- **Installer** — Use a disposable VM. The script changes packages, user settings and links. Test a fresh install, an existing dotfile and a second run. Check that the original file survives.
- **Documentation** — Try the commands from a fresh clone. Check relative links and narrow screens.

## Send a pull request

Describe the problem, the change and the platforms you tested. Include the checks you ran and any gaps. For a bug fix, add a regression test where practical. Keep unrelated personal preferences in your private copy.
