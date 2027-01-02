# Rules (index for Trama)

Bit a Bit's rules existed before Trama and stay in their own files: the business rules in `docs/rules/`, one file per area, and the product decisions in `docs/questoes-de-produto.md`. This file is what the owner approves at the spec gate (`/trama-agent:approve spec docs/spec/02-rules.md`).

| Source | Contents | sha256 at approval |
| --- | --- | --- |
| `docs/rules/README.md` | how to read the rules; index of the area files | `0e21cc674585fdd481727a16b76502fdd1314497637a829b87ab63c76d87a564` |
| `docs/rules/01-student-entry.md` | business rules (RN-xx): student entry | `d83c71f8c496f3ac96de623c0c971aec7aeda997e3b7283d37878c6401d70730` |
| `docs/rules/02-content.md` | business rules (RN-xx): content | `6e06a4724cbee00d8379ed875dd93bedaecac284b6b1e0635af1dd8552513151` |
| `docs/rules/03-questions-and-grading.md` | business rules (RN-xx): questions and grading | `fb0cb36892ef03036017e8b96e367ffc0e2f0cb282245708d1e448399503a1ae` |
| `docs/rules/04-attempts-and-lesson-completion.md` | business rules (RN-xx): attempts and lesson completion | `fd4d7b73169539071e83b83ac7fa958876f80b0d037ea82f8e10a3fabe200222` |
| `docs/rules/05-points-levels-and-medals.md` | business rules (RN-xx): points, levels and medals | `7aaac4a23fa64194961dcefeffc3a34138875a3bb666636b3d3db038f78d0780` |
| `docs/rules/06-class-and-group-goal.md` | business rules (RN-xx): class and group goal | `f1615e3c9c58b09076317529b92dd563a20f54128e54e830309bc3466b5faae6` |
| `docs/rules/07-offline-and-sync.md` | business rules (RN-xx): offline and sync | `20770d5451c10938fa0ccae7c45a8fded5409d9b5d239fd25f8f9dd8bf6cb912` |
| `docs/rules/08-teacher.md` | business rules (RN-xx): teacher | `5e8686a699421dd4732c7bc00e6f9a67b749bd6a054ebcf16110b8afe9ae7452` |
| `docs/rules/09-data-retention-and-deletion.md` | business rules (RN-xx): data retention and deletion | `17756c784e567abe9ab10546a21687fbe479b3e3951436237fde73423c29accf` |
| `docs/rules/10-prohibitions.md` | business rules (RN-xx): prohibitions | `c620095d862d7c75f53baf4670ab60f1ce023d99d01373ed1b611a6ac4d2cca2` |
| `docs/rules/11-platforms-stores-and-documentation.md` | business rules (RN-xx): platforms, stores and documentation | `c586010b60e97cf2e9471712f0e08c8bfafff9957f297a5653b5df71166c6746` |
| `docs/rules/12-questions.md` | answered questions P-01 to P-08 | `15831d6834c879e79ee02ac95b65e7272fd4c98dc9bf78e753f4eb372cbeb1c8` |
| `docs/questoes-de-produto.md` | product decisions, open and closed | `9bd75ff66cf3e2a0ffd7168773953de97815394850d86ca9194b708b5606c64e` |

Changed a source? Update its hash here in the same commit (`sha256sum <file>`). The spec approval stops being valid until the owner approves again, which is the point: no new rule gets in without the gate.
