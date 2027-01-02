#!/usr/bin/env python3
"""Tests for tool/check_rn_traceability.py, on a small fake repository."""

from __future__ import annotations

import importlib.util
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("check_rn_traceability", HERE / "check_rn_traceability.py")
assert spec is not None and spec.loader is not None
tool = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tool)


def fake_repo(root: Path, dart: str) -> None:
    rules = root / "docs" / "rules"
    rules.mkdir(parents=True)
    # Two area files; the rules are read in file-name order.
    (rules / "02-second.md").write_text(
        "# Second\n\n| RN | Rule |\n|---|---|\n| RN-01 | A. |\n", encoding="utf-8"
    )
    (rules / "01-first.md").write_text(
        "# First\n\n| RN | Rule |\n|---|---|\n| RN-02 | B. |\n", encoding="utf-8"
    )
    # The index is not an area file, even if a table in it looks like one.
    (rules / "README.md").write_text("| RN-09 | Not a rule. |\n", encoding="utf-8")
    (root / "app" / "test").mkdir(parents=True)
    (root / "app" / "test" / "a_test.dart").write_text(dart, encoding="utf-8")


class TraceabilityTest(unittest.TestCase):
    def test_current_table_passes(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            fake_repo(root, "test('RN-01 works', () {});")
            self.assertEqual(tool.main(["--write", str(root)]), 0)
            table = (root / tool.TABLE).read_text(encoding="utf-8")
            self.assertIn("| RN-01 | `app/test/a_test.dart` |", table)
            self.assertIn("1 cited by a test", table)

    def test_reads_area_files_in_name_order(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            fake_repo(root, "")
            tool.main(["--write", str(root)])
            # traceability.md now holds "| RN-01 |" rows too, and README.md an
            # "| RN-09 |" row: neither is an area file.
            self.assertEqual(tool.defined(root), ["RN-02", "RN-01"])

    def test_rule_defined_twice_fails(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            fake_repo(root, "")
            (root / "docs" / "rules" / "03-third.md").write_text("| RN-01 | Again. |\n", encoding="utf-8")
            tool.main(["--write", str(root)])
            self.assertTrue(any("RN-01 is defined more than once" in p for p in tool.check(root)))

    def test_unknown_rule_fails(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            fake_repo(root, "test('RN-09 does not exist', () {});")
            tool.main(["--write", str(root)])
            self.assertTrue(any("RN-09" in p for p in tool.check(root)))

    def test_stale_table_fails(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            fake_repo(root, "test('RN-01 works', () {});")
            tool.main(["--write", str(root)])
            (root / "app" / "test" / "a_test.dart").write_text("// RN-02", encoding="utf-8")
            self.assertTrue(any("stale" in p for p in tool.check(root)))


if __name__ == "__main__":
    sys.exit(unittest.main(verbosity=1))
