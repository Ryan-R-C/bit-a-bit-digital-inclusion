import pathlib
import tempfile
import unittest

from version_service_worker import version_service_worker

WORKER = "const BUILD = null; // build-manifest\n"


class VersionServiceWorkerTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.build = pathlib.Path(folder.name)
        self.write("service_worker.js", WORKER)
        self.write("index.html", "one")
        self.write("assets/a.bin", "asset")

    def write(self, name, text):
        path = self.build / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def test_lists_requested_files_with_their_hash(self):
        for name in ("flutter.js", "flutter.js.map", "canvaskit/x.js.symbols",
                     ".last_build_id", "flutter_service_worker.js"):
            self.write(name, "unused")

        files = version_service_worker(self.build)["files"]

        self.assertEqual(sorted(files), ["assets/a.bin", "index.html"])
        self.assertEqual(
            files["index.html"],
            "sha256-dpLDrTVAu4A8Ags67mbNiIcSMjTqDG5xQ8Ct1z/0Me0=",
        )

    def test_writes_the_manifest_into_the_worker(self):
        version = version_service_worker(self.build)["version"]

        worker = (self.build / "service_worker.js").read_text(encoding="utf-8")
        self.assertIn(f'"version": "{version}"', worker)
        self.assertNotIn("BUILD = null", worker)

    def test_running_twice_changes_nothing(self):
        first = version_service_worker(self.build)
        self.assertEqual(version_service_worker(self.build), first)

    def test_a_changed_file_changes_the_version(self):
        first = version_service_worker(self.build)["version"]
        self.write("index.html", "two")
        self.assertNotEqual(version_service_worker(self.build)["version"], first)

    def test_a_changed_worker_changes_the_version(self):
        first = version_service_worker(self.build)["version"]
        self.write("service_worker.js", "// new\n" + WORKER)
        self.assertNotEqual(version_service_worker(self.build)["version"], first)

    def test_fails_without_the_manifest_line(self):
        self.write("service_worker.js", "// nothing to replace\n")
        with self.assertRaises(ValueError):
            version_service_worker(self.build)


if __name__ == "__main__":
    unittest.main()
