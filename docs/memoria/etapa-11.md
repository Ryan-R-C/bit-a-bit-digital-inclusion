# Memory — Etapa 11: Gamification and narration (in progress)

Started on 23/12/2026 in a cloud session, in small PRs. Plan in `docs/plano/etapa-11-gamificacao-e-narracao.md`. This file is written in English (rule 7 since PR #28); when the etapa closes, the decisions and findings that hold for the whole project move to `docs/memoria/README.md`.

## Where each item is

- **Simplified reading:** swarm PR #36 (merged), saved on the phone by #42. **"Do not use" test and "Próxima lição":** swarm PRs #34 and #35.
- **Points, levels and the Trail:** from stage 10; PR #45 (merged) pins the level boundaries at 49, 50 and 120 points and fixed "Faltam 1 pontos" to "Falta 1 ponto" (issue #25).
- **Class goal placeholder** (RN-32): PR #39 (merged), in the Medals tab.
- **Narration format:** PR #40 (merged) made it Opus only; PR #44 (merged) switched to MP3 only (`.mp3`), mono at 32 kbps, at Ryan's request the same day.
- **Narration player:** PR #41 (merged). `NarrationBar` sits under the lesson title when the lesson has narration.
- **Narration production process for authors:** PR #46 (merged), steps in `docs/narration.md`.
  - Tool: `tool/content/narrate.py` reads the lesson title and body paragraphs and pipes them to a text-to-speech command.
  - Default voice: Piper 1.9.2 (GPL-3.0, offline, no account; an external tool, not shipped in the app) with `pt_BR-cadu-medium`, whose model card gives the dataset and the base model as CC0. Any command that reads stdin and writes a WAV can replace it (`--tts`).
  - Format: ffmpeg encodes to MP3, mono, 32 kbps (`libmp3lame`). The script encodes in a temporary folder and moves the file into `media/` only at the end, so a failed run never replaces a reviewed narration.
  - Review (RN-12): the script prints the `audio` block with `aiAssistance.tool`. `reviewedBy` and `reviewedOn` are filled only after a person listens to the whole file; until then the validator warns `aiNotReviewed` and the lesson cannot be `ready`.
  - The 91-second ENIAC lesson takes about 8 seconds in a cloud container and comes out at about 365 KB.

## Decisions

| Date | Decision | Why | Who |
|---|---|---|---|
| 23/12/2026 | Narration in Opus only | Best quality at 32 kbps; Android and the browsers play it | Ryan (replaced the same day) |
| 23/12/2026 | Narration in MP3 only, mono at 32 kbps | Compatibility with old phones and every browser, including older Safari; costs some quality at 32 kbps compared with Opus | Ryan, through the tech-lead plan |
| 23/12/2026 | `just_audio` (0.10.6) plays the narration | Plays MP3 (and Opus) on Android and the web, has speed control; approved as a new dependency | Ryan (approval), Claude (proposal) |
| 23/12/2026 | Narration made with Piper and the `pt_BR-cadu-medium` voice, through `tool/content/narrate.py` | Free, open source and offline, no paid service or account (tech-lead direction); CC0 voice data; the tool can be swapped | Ryan (direction), Claude (choice of tool and voice) |
| 23/12/2026 | Speeds 1x, 1,25x, 1,5x and 0,75x, in that order on one button | Not in the RN; a proposal for Ryan's review on the PR | Claude |
| 23/12/2026 | The narration medal counts when playback reaches the end; pausing is allowed and there is no seek bar | RN-30 says "a lesson's narration, whole" | Claude, from RN-30 |

## Findings and traps

- `just_audio`'s `StreamAudioSource` uses a local HTTP proxy on Android, which needs cleartext traffic to `127.0.0.1`, and the API is marked experimental. The app avoids it:
  - On Android the narration plays from the module file (`IoBlobStore.fileOf`, `narrationFilePath`).
  - On the web the bytes from IndexedDB go in a `data:audio/mpeg` URI (it was `data:audio/ogg` while the format was Opus), which is what just_audio does on the web anyway.
- Chromium (Playwright) played 2-second files from `data:` URIs to the end at 1.5x speed, both Opus (`audio/ogg`) and MP3 (`audio/mpeg`). On Android, ExoPlayer plays both; it is checked on a device in the beta.
- `just_audio`'s `play()` completes only when playback stops, so `JustAudioNarrationPlayer.play` does not await it.
- `NarrationRepository` is separate from `ModuleContentRepository` on purpose: several test fakes implement the latter, some in files of open swarm PRs, and a new method would break them.

## Pending

- Check the narration in airplane mode on a device (no Android SDK in the cloud), once a module with narration is in the catalog.
- Ryan: listen to each narration and fill `reviewedBy` and `reviewedOn` in its `audio.aiAssistance` (RN-12). After any text fix in a lesson, run the script again for that lesson.
