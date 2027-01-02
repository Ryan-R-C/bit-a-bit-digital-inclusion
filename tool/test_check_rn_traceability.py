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
    (root / "docs").mkdir()
    (root / "docs" / "regras-de-negocio.md").write_text(
        "| RN | Regra |\n|---|---|\n| RN-01 | A. |\n| RN-02 | B. |\n", encoding="utf-8"
    )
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
