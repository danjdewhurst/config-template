"""Check instruction files without touching installed links or local overrides."""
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
    def test_skill_metadata(self):
        for skill in (AI / "skills").glob("*/SKILL.md"):
            with self.subTest(skill=skill):
                _, header, _ = skill.read_text().split("---\n", 2)
                self.assertIn(f"name: {skill.parent.name}", header.splitlines())
                self.assertRegex(header, r"(?m)^description: +\S")

    def test_relative_links(self):
        docs = [ROOT / "AGENTS.md", AI / "README.md", AI / "AGENTS.src.md"]
        docs.extend((AI / "skills").glob("*/*.md"))
        for doc in docs:
            for target in re.findall(r"\]\(([^)#]+)", doc.read_text()):
                if "://" not in target:
                    self.assertTrue((doc.parent / target).exists(), f"{doc}: {target}")

    def test_host_renders(self):
        with tempfile.TemporaryDirectory() as directory:
            tmp = Path(directory)
            for name in ("build.sh", "agents.conf", "AGENTS.src.md"):
                shutil.copy(AI / name, tmp)
            shutil.copytree(AI / "hosts", tmp / "hosts")
            hostname = tmp / "hostname"
            hostname.write_text('#!/bin/sh\necho "$TEST_HOST"\n')
            hostname.chmod(0o755)
            env = dict(os.environ, HOME=directory, PATH=directory + os.pathsep + os.environ["PATH"])
            outputs = ["claude/CLAUDE.md", "agents/AGENTS.md", "codex/AGENTS.md"]

            def render(host):
                subprocess.run([tmp / "build.sh"], env=dict(env, TEST_HOST=host.upper()),
                               check=True, stdout=subprocess.DEVNULL)
                return [(tmp / "build" / path).read_text() for path in outputs]

            base = render("unlisted-test-host")
            for body in base:
                self.assertTrue(body.strip())
            for note in (tmp / "hosts").glob("*.md"):
                with self.subTest(host=note.stem):
                    self.assertEqual(render(note.stem), [s + note.read_text() for s in base])

    def test_agent_blocks(self):
        # Claude and Codex have different guidance. The shared render gets neither.
        with tempfile.TemporaryDirectory() as directory:
            tmp = Path(directory)
            for name in ("build.sh", "agents.conf"):
                shutil.copy(AI / name, tmp)
            (tmp / "AGENTS.src.md").write_text(
                "shared\n<claude>\nfirst\n</claude>\n<codex>\nsecond\n</codex>\n")
            subprocess.run([tmp / "build.sh"], env=dict(os.environ, HOME=directory),
                           check=True, stdout=subprocess.DEVNULL)
            self.assertEqual((tmp / "build/claude/CLAUDE.md").read_text(), "shared\nfirst\n")
            self.assertEqual((tmp / "build/codex/AGENTS.md").read_text(), "shared\nsecond\n")
            self.assertEqual((tmp / "build/agents/AGENTS.md").read_text(), "shared\n")
