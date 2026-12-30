#!/usr/bin/env python3
"""Versions the service worker of a web build.

Run after `flutter build web`:  tool/web/version_service_worker.py app/build/web

Writes into <build>/service_worker.js the SHA-256 of every file the app can ask
for and a version derived from them, so each build gets its own offline cache.
"""

import base64
import hashlib
import json
import pathlib
import re
import sys

WORKER = "service_worker.js"

# Never requested by the running app: debug files, and flutter.js, which is
# inlined into flutter_bootstrap.js.
UNUSED = re.compile(
    r"(\.map|\.symbols)$|^(\.last_build_id|flutter\.js|flutter_service_worker\.js)$"
)

LINE = re.compile(r"^const BUILD = .*; // build-manifest$", re.MULTILINE)


def build_manifest(build_dir):
    files = {}
    for path in sorted(build_dir.rglob("*")):
        name = path.relative_to(build_dir).as_posix()
        if path.is_file() and name != WORKER and not UNUSED.search(name):
            digest = hashlib.sha256(path.read_bytes()).digest()
            files[name] = "sha256-" + base64.b64encode(digest).decode()
    return files


def version_service_worker(build_dir):
    worker = build_dir / WORKER
    source = worker.read_text(encoding="utf-8")
    files = build_manifest(build_dir)
    # The worker itself is part of the version: a change to it alone must not
    # reuse the previous cache.
    template = LINE.sub("const BUILD = null; // build-manifest", source)
    version = hashlib.sha256((json.dumps(files) + template).encode()).hexdigest()
    manifest = {"version": version[:16], "files": files}
    line = f"const BUILD = {json.dumps(manifest)}; // build-manifest"
    result, count = LINE.subn(lambda _: line, source)
    if count != 1:
        raise ValueError(f"build-manifest line not found in {worker}")
    worker.write_text(result, encoding="utf-8")
    return manifest


def main(argv):
    if len(argv) != 2 or not (pathlib.Path(argv[1]) / WORKER).is_file():
        print(f"usage: {argv[0]} <web build folder with {WORKER}>", file=sys.stderr)
        return 1
    manifest = version_service_worker(pathlib.Path(argv[1]))
    print(f"Service worker: {len(manifest['files'])} files, version {manifest['version']}.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
