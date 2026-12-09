"""Basic checks that the project is ready for Studio Rojo-style syncing."""

import json
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


class RepositorySmokeTest(unittest.TestCase):
    def test_readme_identifies_project(self):
        readme = ROOT / "README.md"
        self.assertTrue(readme.is_file())
        self.assertIn("# Cubebound", readme.read_text(encoding="utf-8"))

    def test_project_json_maps_roact_and_client_gui(self):
        project = json.loads((ROOT / "default.project.json").read_text(encoding="utf-8"))
        tree = project["tree"]
        roact_path = tree["ReplicatedStorage"]["Packages"]["Roact"]["$path"]
        client_path = tree["StarterPlayer"]["StarterPlayerScripts"]["ByteboundClient"]["$path"]

        self.assertTrue((ROOT / roact_path / "init.lua").is_file())
        self.assertTrue((ROOT / client_path / "init.client.lua").is_file())
        self.assertTrue((ROOT / client_path / "App.lua").is_file())

    def test_roact_license_is_present(self):
        self.assertTrue((ROOT / "Packages" / "Roact" / "LICENSE.txt").is_file())


if __name__ == "__main__":
    unittest.main()
