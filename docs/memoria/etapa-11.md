# Memory — Etapa 11: Gamification and narration (in progress)

Started on 23/12/2026 in a cloud session, in small PRs. Plan in `docs/plano/etapa-11-gamificacao-e-narracao.md`. This file is written in English (rule 7 since PR #28); when the etapa closes, the decisions and findings that hold for the whole project move to `docs/memoria/README.md`.

## Where each item is

- **Simplified reading:** swarm PR #36 (merged). **"Do not use" test and "Próxima lição":** swarm PRs #34 and #35.
- **Class goal placeholder** (RN-32): PR #39 (merged), in the Medals tab.
- **Narration format:** PR #40 (merged) made it Opus only; branch `etapa-11/narracao-em-mp3` switches to MP3 only (`.mp3`), mono at 32 kbps, at Ryan's request the same day.
- **Narration player:** PR #41. `NarrationBar` sits under the lesson title when the lesson has narration (added after #36 merged).
- **Narration production process for authors** (tool, voice): not started. RN-12 allows AI voices only with human review; the tool and the voice are Ryan's call.

## Decisions

| Date | Decision | Why | Who |
|---|---|---|---|
| 23/12/2026 | Narration in Opus only | Best quality at 32 kbps; Android and the browsers play it | Ryan (replaced the same day) |
| 23/12/2026 | Narration in MP3 only, mono at 32 kbps | Compatibility with old phones and every browser, including older Safari; costs some quality at 32 kbps compared with Opus | Ryan, through the tech-lead plan |
| 23/12/2026 | `just_audio` (0.10.6) plays the narration | Plays Opus on Android and the web, has speed control; approved as a new dependency | Ryan (approval), Claude (proposal) |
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

- Check the narration in airplane mode on a device (no Android SDK in the cloud), once a module has narration.
- Ryan: narration tool and voice (RN-12), then narrate the five modules after the text review.
