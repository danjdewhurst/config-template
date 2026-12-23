# Contributing to config-template

Fork the public template and work from a clean clone of your fork. Keep personal dotfiles, hostnames, network details and credentials out of examples, logs and screenshots.

## Test a change

Run [the shared checks](scripts/check.sh) from the repo root with Bash, Git, Python 3 and ShellCheck.

| Command | Checks |
| --- | --- |
| `scripts/check.sh --quick` | ShellCheck, Python syntax, skill metadata and instruction rendering |
| `scripts/check.sh` | Static checks, Git snapshot tests and all Python unit tests |
| `scripts/check.sh --integration` | Full checks plus Linux installer tests. Requires Linux, Bash 4+ and jq. |

[Linux CI](.github/workflows/check.yml) runs the integration command. It runs the installer twice per case with temporary homes, synthetic settings and simulated optional tools. It checks backups, local overrides, Claude permissions and repeat runs without installing packages. Gitleaks scans history separately. Pull requests also run the snapshot and Python tests on macOS.

- **Instructions** — Edit [the source](ai/AGENTS.src.md), run `./ai/build.sh` in the clean clone and inspect the output for each agent. Generated files stay out of Git.
- **Installer** — Use a disposable VM. The script changes packages, user settings and links. Test a fresh install, an existing dotfile and a second run. Check that the original file survives.
- **Documentation** — Try the commands from a fresh clone. Check relative links and narrow screens.

## Send a pull request

Describe the problem, the change and the platforms you tested. Include the checks you ran and any gaps. For a bug fix, add a regression test where practical. Keep unrelated personal preferences in your private copy.
