"""Basic repository smoke test."""

from pathlib import Path
import unittest


class RepositorySmokeTest(unittest.TestCase):
    def test_readme_identifies_repository(self):
        readme = Path(__file__).resolve().parents[1] / "README.md"
        self.assertTrue(readme.is_file())
        self.assertIn("# ARENA-RBX-GAME", readme.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
