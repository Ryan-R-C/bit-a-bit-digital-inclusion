#!/usr/bin/env python3
"""Tests for tool/check_rule_parity.py: it passes on the repository and
fails when either side of a rule changes alone.

Usage: python3 tool/test_check_rule_parity.py (standard library only).
"""

from __future__ import annotations

import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_rule_parity as parity  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
FIRST_MIGRATION = "supabase/migrations/20261209120000_classrooms.sql"

# One edit per rule, on one side only: (file, text, replacement, rule).
DRIFTS = (
    (parity.CLASS_CODE, "23456789ABCDEFGHJKMNPQRSTUVWXYZ'",
     "023456789ABCDEFGHJKMNPQRSTUVWXYZ'", "class code alphabet"),
    (parity.CLASS_CODE, "static const length = 6;",
     "static const length = 7;", "class code length"),
    (parity.NICKNAME, "static const minLength = 2;",
     "static const minLength = 3;", "nickname minimum length"),
    (FIRST_MIGRATION, "between 2 and 20", "between 2 and 24",
     "nickname maximum length"),
    (FIRST_MIGRATION, "'^[A-Za-z0-9À-ÖØ-öø-ÿ ]+$'",
     "'^[A-Za-z0-9À-ÖØ-öø-ÿ _]+$'", "nickname characters"),
    (parity.CLASSROOM, "static const maxMonths = 13;",
     "static const maxMonths = 12;", "longest class"),
    (parity.DATA_CATALOG, "r'^[a-z0-9]+(-[a-z0-9]+)*$'",
     "r'^[a-z0-9_]+(-[a-z0-9]+)*$'", "content id format"),
    (parity.SCHEMA_CATALOG, '"^[a-z0-9]+(-[a-z0-9]+)*$"',
     '"^[a-z0-9]+(_[a-z0-9]+)*$"', "content id format"),
)


def copy_rule_files() -> Path:
    """A temporary tree with only the files the rules read."""
    tmp = Path(tempfile.mkdtemp())
    patterns = {source.path for rule in parity.RULES for source in rule.sources}
    for file in {f for pattern in patterns for f in ROOT.glob(pattern)}:
        target = tmp / file.relative_to(ROOT)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(file, target)
    return tmp


def edit(root: Path, path: str, old: str, new: str) -> None:
    file = root / path
    text = file.read_text(encoding="utf-8")
    if old not in text:
        raise AssertionError(f"{path} no longer has {old!r}; update the test")
    file.write_text(text.replace(old, new, 1), encoding="utf-8")


class RuleParityTest(unittest.TestCase):
    def fresh_copy(self) -> Path:
        tmp = copy_rule_files()
        self.addCleanup(shutil.rmtree, tmp)
        return tmp

    def test_the_repository_agrees(self) -> None:
        self.assertEqual(parity.check(ROOT), [])

    def test_a_copy_agrees(self) -> None:
        self.assertEqual(parity.check(self.fresh_copy()), [])

    def test_a_change_on_one_side_fails(self) -> None:
        for path, old, new, rule in DRIFTS:
            with self.subTest(rule=rule, path=path):
                tmp = self.fresh_copy()
                edit(tmp, path, old, new)
                problems = parity.check(tmp)
                self.assertTrue(
                    any(p.startswith(rule) and "differ" in p for p in problems),
                    problems,
                )

    def test_a_later_migration_must_agree_too(self) -> None:
        tmp = self.fresh_copy()
        later = tmp / "supabase/migrations/29990101000000_later.sql"
        later.write_text(
            "create or replace function private.is_valid_nickname(value text)\n"
            "returns boolean language sql immutable as $$\n"
            "  select char_length(value) between 2 and 30\n"
            "    and value ~ '^[A-Za-z0-9À-ÖØ-öø-ÿ ]+$'\n$$;\n",
            encoding="utf-8",
        )
        problems = parity.check(tmp)
        self.assertTrue(
            any(p.startswith("nickname maximum length") and "differ" in p
                for p in problems),
            problems,
        )
        self.assertFalse(
            any(p.startswith("nickname characters") for p in problems),
            problems,
        )

    def test_a_moved_value_fails(self) -> None:
        tmp = self.fresh_copy()
        edit(tmp, parity.NICKNAME, "static const maxLength = 20;",
             "static const maxLen = 20;")
        problems = parity.check(tmp)
        self.assertTrue(any("pattern not found" in p for p in problems),
                        problems)

    def test_a_missing_file_fails(self) -> None:
        tmp = self.fresh_copy()
        (tmp / parity.CLASSROOM).unlink()
        problems = parity.check(tmp)
        self.assertTrue(any("file not found" in p for p in problems),
                        problems)


if __name__ == "__main__":
    unittest.main()
