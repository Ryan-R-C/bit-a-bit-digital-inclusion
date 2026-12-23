#!/usr/bin/env python3
"""Tests for tool/content/narrate.py.

Usage: python3 -I tool/content/test_narrate.py (standard library only; the
end-to-end test also needs ffmpeg and ffprobe and is skipped without them).
"""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

import narrate  # noqa: E402

# A stand-in for the TTS: reads the text on stdin and writes 2 s of a tone
# as WAV, with the standard library only.
FAKE_TTS = (
    f"{sys.executable} -I -c \"import math,struct,sys,wave;"
    "sys.stdin.read();"
    "w=wave.open(sys.argv[1],'wb');w.setnchannels(1);w.setsampwidth(2);"
    "w.setframerate(22050);"
    "w.writeframes(b''.join(struct.pack('<h',int(8000*math.sin(i/8)))"
    " for i in range(44100)));w.close()\" {wav}"
)

LESSON = {
    "id": "eniac",
    "title": "O ENIAC",
    "body": [
        {"type": "paragraph", "text": "Primeiro parágrafo."},
        {"type": "image", "imageId": "foto"},
        {"type": "paragraph", "text": "Segundo parágrafo."},
    ],
    "simplifiedBody": [{"type": "paragraph", "text": "Texto curto."}],
}


class LessonTextTest(unittest.TestCase):
    def test_title_then_the_paragraphs_of_the_body_in_order(self):
        self.assertEqual(
            narrate.lesson_text(LESSON),
            "O ENIAC.\n\nPrimeiro parágrafo.\n\nSegundo parágrafo.",
        )

    def test_a_title_that_ends_a_sentence_gets_no_extra_period(self):
        lesson = dict(LESSON, title="Quem programou o ENIAC?", body=[])
        self.assertEqual(narrate.lesson_text(lesson), "Quem programou o ENIAC?")

    def test_a_lesson_without_a_title_is_refused(self):
        with self.assertRaises(SystemExit):
            narrate.lesson_text(dict(LESSON, title="  "))


class TtsCommandTest(unittest.TestCase):
    def test_the_default_runs_piper_with_the_voice(self):
        self.assertEqual(
            narrate.tts_command(None, "voz.onnx", "out.wav"),
            ["piper", "--model", "voz.onnx", "--output-file", "out.wav"],
        )

    def test_any_command_with_a_wav_placeholder_can_replace_it(self):
        self.assertEqual(
            narrate.tts_command("espeak-ng -v pt-br -w {wav}", None, "a b.wav"),
            ["espeak-ng", "-v", "pt-br", "-w", "a b.wav"],
        )

    def test_the_default_needs_a_voice(self):
        with self.assertRaises(SystemExit):
            narrate.tts_command(None, None, "out.wav")

    def test_a_command_without_the_placeholder_is_refused(self):
        with self.assertRaises(SystemExit):
            narrate.tts_command("say -o out.wav", None, "out.wav")


@unittest.skipUnless(
    shutil.which("ffmpeg") and shutil.which("ffprobe"), "needs ffmpeg"
)
class NarrateTest(unittest.TestCase):
    def _lesson_file(self, tmp: str) -> Path:
        lessons = Path(tmp, "modulo", "lessons")
        lessons.mkdir(parents=True)
        lesson_file = lessons / "eniac.json"
        lesson_file.write_text(json.dumps(LESSON), encoding="utf-8")
        return lesson_file

    def test_a_failed_run_keeps_the_narration_already_there(self):
        with tempfile.TemporaryDirectory() as tmp:
            lesson_file = self._lesson_file(tmp)
            mp3 = Path(tmp, "modulo", "media", "eniac.mp3")
            mp3.parent.mkdir()
            mp3.write_bytes(b"reviewed narration")
            silent_tts = f"{sys.executable} -I -c pass {{wav}}"

            with self.assertRaises(SystemExit):
                narrate.narrate(lesson_file, silent_tts, None, "Teste 1.0")

            self.assertEqual(mp3.read_bytes(), b"reviewed narration")

    def test_a_blank_tool_name_is_refused(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(SystemExit):
                narrate.narrate(self._lesson_file(tmp), FAKE_TTS, None, " ")

    def test_writes_mono_mp3_at_32_kbps_and_prints_the_audio_block(self):
        with tempfile.TemporaryDirectory() as tmp:
            lesson_file = self._lesson_file(tmp)

            block = narrate.narrate(lesson_file, FAKE_TTS, None, "Teste 1.0")

            mp3 = Path(tmp, "modulo", "media", "eniac.mp3")
            self.assertEqual(
                block,
                {
                    "file": "media/eniac.mp3",
                    "durationSeconds": 2,
                    "aiAssistance": {"tool": "Teste 1.0"},
                },
            )
            probe = json.loads(
                subprocess.run(
                    ["ffprobe", "-v", "error", "-show_streams", "-of",
                     "json", str(mp3)],
                    check=True, capture_output=True, text=True,
                ).stdout
            )["streams"][0]
            self.assertEqual(probe["codec_name"], "mp3")
            self.assertEqual(probe["channels"], 1)
            self.assertEqual(probe["bit_rate"], "32000")
            # The lesson file is left as it was: the author pastes the block
            # after listening to the whole narration (RN-12).
            self.assertEqual(json.loads(lesson_file.read_text()), LESSON)


if __name__ == "__main__":
    unittest.main()
