#!/usr/bin/env python3
"""Generates the narration of one lesson as MP3, mono at 32 kbps (RN-13).

The text read is the lesson title and the paragraphs of its body, in order.
A text-to-speech command turns it into a WAV file, and ffmpeg encodes it into
`media/<lesson-id>.mp3` of the module; a failed run leaves any narration
already there untouched. The lesson file is not changed: the
script prints the `audio` block, which the author pastes into the lesson only
after listening to the whole narration (RN-12). Steps in docs/narration.md.

Usage, from the repository root (standard library, plus ffmpeg and ffprobe):

    python3 tool/content/narrate.py LESSON_JSON --voice VOICE.onnx \\
        --tool "Piper 1.9.2, voz pt_BR-cadu-medium"

The default TTS is Piper. Any other works if it reads the text on stdin and
writes a WAV file to the path in `{wav}`:

    python3 tool/content/narrate.py LESSON_JSON --tts "OTHER_TTS --out {wav}" \\
        --tool "Other TTS 2.0"
"""

from __future__ import annotations

import argparse
import json
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

# The content format: MP3, mono, 32 kbps (content/README.md).
BITRATE = "32k"
EXTENSION = ".mp3"

# How the TTS should say written forms it would misread, such as "MC 500"
# (a computer, not the Roman numeral 1100). Only the TTS input changes; the
# lesson text stays as written.
PRONUNCIATIONS = Path(__file__).resolve().parent / "pronunciations.json"


def lesson_text(lesson: dict) -> str:
    """The title, as a sentence, then each paragraph of the body."""
    title = str(lesson.get("title", "")).strip()
    if not title:
        sys.exit("The lesson has no title.")
    if title[-1] not in ".?!":
        title += "."
    paragraphs = [
        block["text"].strip()
        for block in lesson.get("body", [])
        if block.get("type") == "paragraph"
    ]
    return "\n\n".join([title, *paragraphs])


def load_pronunciations(path: Path) -> dict[str, str]:
    """The written form -> spoken form pairs in [path]."""
    sayings = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(sayings, dict) or not all(
        isinstance(k, str) and isinstance(v, str) and k.strip() and v.strip()
        for k, v in sayings.items()
    ):
        sys.exit(f"{path} must map each written form to how it is said.")
    return sayings


def spoken(text: str, sayings: dict[str, str]) -> str:
    """[text] with each written form, as a whole word, replaced by its saying."""
    if not sayings:
        return text
    forms = sorted(sayings, key=len, reverse=True)
    pattern = re.compile(
        r"(?<!\w)(" + "|".join(re.escape(f) for f in forms) + r")(?!\w)"
    )
    return pattern.sub(lambda match: sayings[match.group(1)], text)


def tts_command(template: str | None, voice: str | None, wav: str) -> list[str]:
    """The TTS command line. Without a template, Piper with `voice`."""
    if template is None:
        if voice is None:
            sys.exit("Give --voice (a Piper .onnx voice) or --tts.")
        return ["piper", "--model", voice, "--output-file", wav]
    if "{wav}" not in template:
        sys.exit("The --tts command must write the WAV file to {wav}.")
    return [part.replace("{wav}", wav) for part in shlex.split(template)]


def _run(command: list[str], **kwargs) -> subprocess.CompletedProcess:
    """Runs [command]; a missing program or a failure ends with a message."""
    try:
        return subprocess.run(command, check=True, **kwargs)
    except FileNotFoundError:
        sys.exit(f"{command[0]} was not found. See docs/narration.md.")
    except subprocess.CalledProcessError as error:
        sys.exit(f"{command[0]} failed (exit code {error.returncode}).")


def _duration_seconds(path: Path) -> int:
    seconds = float(
        _run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration",
             "-of", "default=noprint_wrappers=1:nokey=1", str(path)],
            capture_output=True, text=True,
        ).stdout
    )
    return max(1, round(seconds))


def narrate(
    lesson_file: Path,
    template: str | None,
    voice: str | None,
    tool: str,
    sayings: dict[str, str] | None = None,
) -> dict:
    """Writes the narration next to the lesson and returns its `audio`."""
    if not tool.strip():
        sys.exit("--tool must name the tool and the voice (RN-12).")
    lesson = json.loads(lesson_file.read_text(encoding="utf-8"))
    module_dir = lesson_file.resolve().parent.parent
    relative = f"media/{lesson['id']}{EXTENSION}"
    with tempfile.TemporaryDirectory() as tmp:
        wav = Path(tmp, "narration.wav")
        encoded = Path(tmp, f"narration{EXTENSION}")
        _run(
            tts_command(template, voice, str(wav)),
            input=spoken(lesson_text(lesson), sayings or {}),
            text=True, encoding="utf-8",
        )
        if not wav.is_file() or wav.stat().st_size == 0:
            sys.exit("The TTS wrote no audio.")
        _run(
            ["ffmpeg", "-loglevel", "error", "-y", "-i", str(wav), "-ac", "1",
             "-c:a", "libmp3lame", "-b:a", BITRATE, "-map_metadata", "-1",
             str(encoded)],
        )
        duration = _duration_seconds(encoded)
        target = module_dir / relative
        target.parent.mkdir(exist_ok=True)
        shutil.move(encoded, target)
    return {
        "file": relative,
        "durationSeconds": duration,
        "aiAssistance": {"tool": tool.strip()},
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("lesson", type=Path, help="the lesson JSON file")
    parser.add_argument("--voice", help="Piper voice (.onnx), for the default")
    parser.add_argument("--tts", help="another TTS command, with {wav}")
    parser.add_argument(
        "--tool", required=True,
        help='tool and voice, for aiAssistance (e.g. "Piper 1.9.2, voz ...")',
    )
    parser.add_argument(
        "--pronunciations", type=Path, default=PRONUNCIATIONS,
        help="JSON of written form -> how the TTS should say it",
    )
    args = parser.parse_args()
    block = narrate(
        args.lesson, args.tts, args.voice, args.tool,
        load_pronunciations(args.pronunciations),
    )
    print(json.dumps({"audio": block}, ensure_ascii=False, indent=2))
    print(
        "\nListen to the whole narration before pasting this block into the "
        "lesson. Add reviewedBy and reviewedOn only after that review "
        "(RN-12).",
        file=sys.stderr,
    )


if __name__ == "__main__":
    main()
