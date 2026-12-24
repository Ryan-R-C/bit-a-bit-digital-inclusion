# Narration: how authors make a lesson's audio

Each lesson has a narration (RN-05, RN-13): an audio file inside the module package, so it plays without network and without a per-use cost. The format is MP3 (`.mp3`), mono at 32 kbps (decided by Ryan on 23/12/2026; `content/README.md`). The validator rejects any other format.

The narration is made with a free, open-source text-to-speech (TTS) tool, offline, with no paid service and no account anywhere. Generated audio is AI output, so a person listens to all of it before it goes into a lesson (RN-12).

## Default tool: Piper with a Brazilian Portuguese voice

- **Piper** (`piper-tts` on PyPI, GPL-3.0). It runs on the author's computer and is not shipped in the app, so its license does not reach the app code.
- **Voice:** `pt_BR-cadu-medium` from `rhasspy/piper-voices` on Hugging Face. The model card gives the training dataset as CC0, and the base model it was fine-tuned from is also CC0. `pt_BR-jeff-medium` has the same licenses. `pt_BR-faber-medium` is fine-tuned from an English base model; check its license before using it.
- Tested on 23/12/2026 with Piper 1.9.2: the 91-second ENIAC lesson came out in about 8 seconds in a cloud container, as a 32 kbps mono MP3 (365 KB), with no validator error.

### One-time setup

Needs Python 3.9 or later and ffmpeg (with ffprobe).

```bash
python3 -m venv ~/.venvs/piper
```

```bash
~/.venvs/piper/bin/pip install piper-tts
```

```bash
mkdir -p ~/piper-voices && cd ~/piper-voices && for f in onnx onnx.json; do curl -fLO "https://huggingface.co/rhasspy/piper-voices/resolve/main/pt/pt_BR/cadu/medium/pt_BR-cadu-medium.$f"; done
```

### For each lesson

From the repository root, with Piper on the `PATH`:

```bash
PATH="$HOME/.venvs/piper/bin:$PATH" python3 tool/content/narrate.py content/modules/MODULE/lessons/LESSON.json --voice ~/piper-voices/pt_BR-cadu-medium.onnx --tool "Piper 1.9.2, voz pt_BR-cadu-medium"
```

The script reads the lesson title and the paragraphs of its body, in order, and writes `media/LESSON.mp3` in the module. It prints an `audio` block and does not change the lesson file. If any step fails, a narration already in `media/` stays as it was.

1. Listen to the whole file. Check pronunciation, especially names, acronyms and numbers. If a word comes out wrong, add it to `tool/content/pronunciations.json` (see below) or rewrite it in the lesson's text, or ask Ryan; never change the meaning just to suit the voice.
2. Paste the printed `audio` block into the lesson. Add `reviewedBy` and `reviewedOn` to its `aiAssistance` only after listening to all of it (RN-12).
3. Run the validator: `dart run content:validate ../../content` in `packages/content`.

### Pronunciation list

`tool/content/pronunciations.json` maps a written form to how the voice should say it, for example `"MC 500": "eme cê quinhentos"`: Piper reads "MC" as the Roman numeral 1100, and "GHz" letter by letter. The script swaps each form, as a whole word, only in the text it sends to the voice; the lesson text stays as written. The longest form wins, so `"MC 500"` is used before a shorter `"MC"`. Another list can be given with `--pronunciations`.

To hear how Piper will read a word before recording, in the Piper venv:

```bash
python -c "from piper import PiperVoice; v = PiperVoice.load('$HOME/piper-voices/pt_BR-cadu-medium.onnx'); print(v.phonemize('MC 500'))"
```

Narrate a lesson only after its text has been reviewed. Each text change means generating the audio again, and the old binary stays in the git history.

## Using another tool

The tool can be swapped. Any TTS works if it reads the text on stdin and writes a WAV file. Pass it with `--tts`, with `{wav}` where the output path goes, and name it in `--tool`:

```bash
python3 tool/content/narrate.py content/modules/MODULE/lessons/LESSON.json --tts "OTHER_TTS --output {wav}" --tool "Other TTS 2.0, voice X"
```

The encoding to MP3 at 32 kbps mono stays the same. Record the tool and the voice in `aiAssistance.tool`, and if the new tool becomes the default, update this file.

## Tests

`python3 -I tool/content/test_narrate.py` tests the script with a stand-in TTS (standard library only). The end-to-end tests need ffmpeg and are skipped without it; CI installs ffmpeg, so they run there.
