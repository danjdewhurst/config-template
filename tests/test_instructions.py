"""Check the template without changing installed links or reading local overrides."""
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
AI = ROOT / "ai"


class Instructions(unittest.TestCase):
    def test_empty_skill_list_skips_bun(self):
        installer = (ROOT / "install.sh").read_text()
        helper = re.search(r"(?ms)^install_external_skills\(\) \{.*?^\}", installer).group()
        with tempfile.TemporaryDirectory() as tmp:
            skills = Path(tmp) / "ai/skills.txt"
            skills.parent.mkdir()
            for data in ("", "  # example\n\n", "org/package sample\n"):
                skills.write_text(data)
                script = helper + """
find_bunx() { touch "$REPO/lookup"; echo /usr/bin/true; }
install_external_skills
"""
                subprocess.run(["bash", "-ec", script], check=True, capture_output=True,
                               env=dict(os.environ, HOME=tmp, REPO=tmp))
                self.assertEqual((Path(tmp) / "lookup").exists(), "sample" in data)

    def test_skill_metadata(self):
        for skill in (AI / "skills").glob("*/SKILL.md"):
            with self.subTest(skill=skill):
                _, header, _ = skill.read_text().split("---\n", 2)
                self.assertIn(f"name: {skill.parent.name}", header.splitlines())
                self.assertRegex(header, r"(?m)^description: +\S")
                if skill.parent.name in {"best-idea", "ship"}:
                    self.assertIn("disable-model-invocation: true", header.splitlines())
                    self.assertIn("Merge only on request.", skill.read_text())
                if "disable-model-invocation: true" in header.splitlines():
                    policy = (skill.parent / "agents/openai.yaml").read_text()
                    self.assertRegex(policy, r"(?m)^policy:\s*\n +allow_implicit_invocation: false$")

    def test_workflow_routes(self):
        routes = {
            "ship/SKILL.md": ("../pr/SKILL.md", "../file-pr/SKILL.md"),
            "best-idea/build.md": ("../pr/SKILL.md", "../file-pr/SKILL.md"),
            "catch-up/SKILL.md": ("assess.md", "../pr/publish.md"),
            "triage/SKILL.md": ("../catch-up/assess.md",),
            "performance/SKILL.md": ("../pr/SKILL.md",),
            "council/SKILL.md": ("launch.md", "../pr/snapshot.md"),
            "pr/snapshot.md": ("../best-idea/snapshot.sh",),
            "pr/SKILL.md": ("review.md", "publish.md", "findings.md",
                            "../file-pr/SKILL.md", "../leaving-pr-comments/SKILL.md"),
        }
        for source, targets in routes.items():
            body = (AI / "skills" / source).read_text()
            for target in targets:
                self.assertIn(f"]({target})", body, source)

    def test_read_only_defaults(self):
        for name in ("catch-up", "triage", "council"):
            body = (AI / "skills" / name / "SKILL.md").read_text().split("---\n", 2)[2]
            self.assertIn("read-only", body.lower().split("\n\n", 1)[0], name)
        catch_up = (AI / "skills/catch-up/SKILL.md").read_text()
        for flag in ("--update", "--drop"):
            self.assertIn(f"`$catch-up {flag}`", catch_up)
        self.assertIn("direct command", catch_up)
        self.assertIn("explicit lease", catch_up)

    def test_relative_links(self):
        docs = [ROOT / "AGENTS.md", ROOT / "README.md", AI / "README.md", AI / "AGENTS.src.md"]
        docs.extend((AI / "skills").glob("*/*.md"))
        docs.extend((AI / "hosts").glob("*.md"))
        for doc in docs:
            body = doc.read_text()
            links = re.findall(r"\]\(\s*([^\s)#]+)", body)
            if doc == AI / "skills/best-idea/SKILL.md":
                self.assertTrue({"selection.md", "build.md"}.issubset(links))
            for target in links:
                if not re.match(r"(?:[a-zA-Z][a-zA-Z0-9+.-]*:|//)", target):
                    self.assertTrue((doc.parent / target).exists(), f"{doc}: {target}")
            if doc.parent == AI / "hosts":
                for path in re.findall(r"\b((?:machines|network|scripts)/[\w./-]*\w)", body):
                    self.assertTrue((ROOT / path).is_file(), f"{doc}: {path}")


class Renders(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.tmp = Path(temp.name).resolve() / "sample repo" / "ai"
        self.tmp.mkdir(parents=True)
        for name in ("build.sh", "agents.conf", "AGENTS.src.md"):
            shutil.copy(AI / name, self.tmp)
        hostname = self.tmp / "hostname"
        hostname.write_text('#!/bin/sh\necho "$TEST_HOST"\n')
        hostname.chmod(0o755)

    def render(self, host="unlisted-test-host"):
        env = dict(os.environ, HOME=str(self.tmp), TEST_HOST=host.upper(),
                   PATH=str(self.tmp) + os.pathsep + "/usr/bin:/bin")
        subprocess.run([self.tmp / "build.sh"], env=env, check=True, capture_output=True)
        outputs = ["claude/CLAUDE.md", "agents/AGENTS.md", "codex/AGENTS.md"]
        return [(self.tmp / "build" / path).read_text() for path in outputs]

    def test_host_renders(self):
        base = self.render()
        for body in base:
            self.assertTrue(body.strip())
        if (AI / "hosts").is_dir():
            shutil.copytree(AI / "hosts", self.tmp / "hosts")
        for note in (self.tmp / "hosts").glob("*.md"):
            with self.subTest(host=note.stem):
                suffix = f"\nConfig repo: `{self.tmp.parent}`\n" + note.read_text()
                self.assertEqual(self.render(note.stem), [s + suffix for s in base])

    def test_review_boundaries(self):
        for body in self.render():
            review = body.split("## Code reviews")[1].split("## Pull requests")[0]
            for pattern in ("local unless", "parent effort"):
                self.assertIn(pattern, review.lower())
            brief = " ".join(line for line in review.splitlines() if line.startswith(">"))
            for pattern in ("read-only", "credentials", "untrusted", "comments"):
                self.assertIn(pattern, brief.lower())

    def test_pr_safeguards(self):
        for body in self.render():
            rules = body.split("## Pull requests")[1].lower()
            for pattern in ("merge only on request", "atomic match", "ci to pass",
                            "pending", "inspected commit", "read-only",
                            "file-pr", "leaving-pr-comments", "reply permission does not grant thread resolution"):
                self.assertIn(pattern, rules)

    def test_agent_blocks(self):
        (self.tmp / "AGENTS.src.md").write_text(
            "shared\n<claude>\nfirst\n</claude>\n<codex agents>\nsecond\n</codex agents>\n"
            "<codex>\nthird\n</codex>\n")
        self.assertEqual(self.render(), ["shared\nfirst\n", "shared\nsecond\n", "shared\nsecond\nthird\n"])

    def test_bad_tags(self):
        cases = {
            "<unknown>\n</unknown>": b"unknown agent",
            "<claude>\n<codex>\n</codex>\n</claude>": b"nested tag",
            "<claude>": b"unclosed <claude>",
            "</claude>": b"closing tag with nothing open",
            "<claude>\n</codex>": b"does not match",
        }
        for source, reason in cases.items():
            with self.subTest(source=source):
                (self.tmp / "AGENTS.src.md").write_text(source + "\n")
                with self.assertRaises(subprocess.CalledProcessError) as error:
                    self.render()
                self.assertIn(b"AGENTS.src.md:", error.exception.stderr)
                self.assertIn(reason, error.exception.stderr)
