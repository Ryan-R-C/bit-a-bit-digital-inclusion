#!/usr/bin/env python3
"""Checks that rules written twice, in Dart and in SQL, still agree.

Some rules live both in the app (packages/domain, packages/data,
packages/content, content/schema) and in the database
(supabase/migrations): the class code alphabet and length, the nickname
format (RN-50), the longest a class may last (RN-41) and the content id
format. The rule in docs/memoria/etapa-13.md is "change one, change the
other"; this script makes CI enforce it.

Each rule lists where it is written and a regular expression that pulls
the value out of that file. The script fails when a value cannot be found
(the code moved: update the pattern here) or when the values differ.

Usage, from anywhere: python3 tool/check_rule_parity.py [repo root]
Only the Python standard library is needed.
"""

from __future__ import annotations

import re
import sys
from dataclasses import dataclass
from pathlib import Path

# Every migration: a later one may redefine a rule, and then all copies
# must still agree.
MIGRATIONS = "supabase/migrations/*.sql"
CLASS_CODE = "packages/domain/lib/src/classroom/class_code.dart"
NICKNAME = "packages/domain/lib/src/classroom/nickname.dart"
CLASSROOM = "packages/domain/lib/src/classroom/classroom.dart"
DATA_CATALOG = "packages/data/lib/src/codecs/catalog_codec.dart"
CONTENT_JSON = "packages/content/lib/src/json_object.dart"
SCHEMA_MODULE = "content/schema/module.schema.json"
SCHEMA_LESSON = "content/schema/lesson.schema.json"
SCHEMA_CATALOG = "content/schema/catalog.schema.json"
ID_IN_SCHEMA = r'"pattern": "(\^\[a-z[^"]*)"'


@dataclass(frozen=True)
class Source:
    """One place a rule is written: a file (or a glob of files, read in
    name order) and how to read the value."""

    path: str
    pattern: str
    # How many matches there must be (all of them must agree); None for
    # one or more.
    count: int | None = 1

    def read(self, root: Path) -> tuple[list[str], str | None]:
        files = sorted(root.glob(self.path))
        if not files or not all(file.is_file() for file in files):
            return [], f"{self.path}: file not found"
        text = "\n".join(file.read_text(encoding="utf-8") for file in files)
        values = re.findall(self.pattern, text)
        if not values:
            return [], f"{self.path}: pattern not found: {self.pattern}"
        if self.count is not None and len(values) != self.count:
            return values, (
                f"{self.path}: expected {self.count} match(es), "
                f"found {len(values)}: {self.pattern}"
            )
        return values, None


@dataclass(frozen=True)
class Rule:
    name: str
    sources: tuple[Source, ...]


RULES = (
    Rule(
        "class code alphabet",
        (
            Source(CLASS_CODE, r"static const alphabet = '([^']+)';"),
            Source(MIGRATIONS, r"alphabet constant text := '([^']+)';",
                   count=None),
            Source(MIGRATIONS, r"check \(code ~ '\^\[([^\]]+)\]\{\d+\}\$'\)",
                   count=None),
        ),
    ),
    Rule(
        "class code length",
        (
            Source(CLASS_CODE, r"static const length = (\d+);"),
            Source(MIGRATIONS, r"while char_length\(code\) < (\d+) loop",
                   count=None),
            Source(MIGRATIONS, r"exit when char_length\(code\) = (\d+);",
                   count=None),
            Source(MIGRATIONS, r"check \(code ~ '\^\[[^\]]+\]\{(\d+)\}\$'\)",
                   count=None),
        ),
    ),
    Rule(
        "nickname minimum length (RN-50)",
        (
            Source(NICKNAME, r"static const minLength = (\d+);"),
            Source(MIGRATIONS, r"char_length\(value\) between (\d+) and \d+",
                   count=None),
        ),
    ),
    Rule(
        "nickname maximum length (RN-50)",
        (
            Source(NICKNAME, r"static const maxLength = (\d+);"),
            Source(MIGRATIONS, r"char_length\(value\) between \d+ and (\d+)",
                   count=None),
        ),
    ),
    Rule(
        "nickname characters (RN-50)",
        (
            Source(NICKNAME, r"_allowed = RegExp\(r'([^']+)'\);"),
            Source(MIGRATIONS, r"and value ~ '([^']+)'", count=None),
        ),
    ),
    Rule(
        "longest class, in months (RN-41)",
        (
            Source(CLASSROOM, r"static const maxMonths = (\d+);"),
            Source(MIGRATIONS, r"created_on \+ interval '(\d+) months'",
                   count=None),
        ),
    ),
    Rule(
        "content id format",
        (
            Source(DATA_CATALOG, r"_idPattern = RegExp\(r'([^']+)'\);"),
            Source(CONTENT_JSON, r"_idPattern = RegExp\(r'([^']+)'\);"),
            Source(MIGRATIONS, r"bool_and\(id ~ '([^']+)'\)", count=None),
            Source(MIGRATIONS, r"module_id ~ '([^']+)'", count=None),
            Source(MIGRATIONS, r"lesson_id ~ '([^']+)'", count=None),
            # In the JSON schemas, every pattern that starts with "^[a-z" is
            # an id; the others (non-blank text, dates, URLs, media) differ.
            Source(SCHEMA_MODULE, ID_IN_SCHEMA, count=None),
            Source(SCHEMA_LESSON, ID_IN_SCHEMA, count=None),
            Source(SCHEMA_CATALOG, ID_IN_SCHEMA, count=None),
        ),
    ),
)


def check(root: Path) -> list[str]:
    """Returns one message per problem; empty when every rule agrees."""
    problems: list[str] = []
    for rule in RULES:
        found: dict[str, list[str]] = {}
        for source in rule.sources:
            values, error = source.read(root)
            if error:
                problems.append(f"{rule.name}: {error}")
            for value in values:
                found.setdefault(value, []).append(source.path)
        if len(found) > 1:
            listing = "; ".join(
                f"{value!r} in {', '.join(sorted(set(paths)))}"
                for value, paths in found.items()
            )
            problems.append(f"{rule.name}: values differ: {listing}")
    return problems


def main(argv: list[str]) -> int:
    default_root = Path(__file__).resolve().parent.parent
    root = Path(argv[1]).resolve() if len(argv) > 1 else default_root
    problems = check(root)
    for problem in problems:
        print(f"FAIL {problem}")
    if problems:
        print("Rules written in Dart and SQL disagree; change both together.")
        return 1
    print(f"ok   {len(RULES)} rules agree in Dart, SQL and the content schema.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
