/// Limits of a module package, thinking of an entry-level phone and a
/// slow school connection. Approved by Ryan on 05/12/2026 (etapa 4).
library;

/// The only content format version this validator knows.
const supportedSchemaVersion = 1;

/// Whole module directory: 15 MB.
const maxModuleBytes = 15 * 1024 * 1024;

/// Each image: 200 KB, in WebP.
const maxImageBytes = 200 * 1024;

/// Narration: mono at 32 kbps.
const maxAudioBitsPerSecond = 32000;

/// Tolerance over the narration bitrate, for container overhead.
const audioBitrateTolerance = 0.10;

/// Fixed allowance for audio headers, which weigh a lot in short files.
const audioHeaderAllowanceBytes = 8 * 1024;

/// Teacher validation keeps only a short name or initials (no other
/// personal data).
const maxValidatorNameLength = 40;

const imageExtensions = {'.webp'};

/// Narration is Opus in an Ogg container (chosen by Ryan on 23/12/2026):
/// best quality at 32 kbps, played by Android and the browsers.
const audioExtensions = {'.opus'};
