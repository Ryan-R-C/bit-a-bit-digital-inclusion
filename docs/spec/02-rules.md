# Rules (index for Trama)

Bit a Bit's rules existed before Trama and stay in their own files: the business rules in `docs/rules/`, one file per area, and the product decisions in `docs/questoes-de-produto.md`. This file is what the owner approves at the spec gate (`/trama-agent:approve spec docs/spec/02-rules.md`).

| Source | Contents | sha256 at approval |
| --- | --- | --- |
| `docs/rules/README.md` | how to read the rules; index of the area files | `8f8dc98a430ee755b6ac003ce061d96601d4ac6ad583cb9e6f27b799d057a8f6` |
| `docs/rules/01-student-entry.md` | business rules (RN-xx): student entry | `179a8115cb24d8a4dca52ca9b3ecf08d06271e89f48e7047fbccd17d10284e70` |
| `docs/rules/02-content.md` | business rules (RN-xx): content | `17a2704500ecd8838c2705f8b012b43c90de39c333ae6b7df161d6041d4581da` |
| `docs/rules/03-questions-and-grading.md` | business rules (RN-xx): questions and grading | `b5e9c627364bdc32312db381353626e1ef4aa74ab6bd66000b5ae95c46252cab` |
| `docs/rules/04-attempts-and-lesson-completion.md` | business rules (RN-xx): attempts and lesson completion | `0b1c85b75afbaaa1144d5d73847c040e7d08b773ece59b689012aea3e641c308` |
| `docs/rules/05-points-levels-and-medals.md` | business rules (RN-xx): points, levels and medals | `259c37d94151ca1eca3fa3756b05b22e75050d6f0e873334b0b0d8724c2bc657` |
| `docs/rules/06-class-and-group-goal.md` | business rules (RN-xx): class and group goal | `d978e56d4ce3d3f5a59836d024a501ac9b44030626c6bd4e025c19562238a64e` |
| `docs/rules/07-offline-and-sync.md` | business rules (RN-xx): offline and sync | `4b80d2a5995f9fea311e50c0230b63cde4edc1c0dbbef04a4493895963787ed9` |
| `docs/rules/08-teacher.md` | business rules (RN-xx): teacher | `b3b6e61378364aef5f0ea18a0b8493c94f9acecae3b3379ffe6aca6e57fd02e3` |
| `docs/rules/09-data-retention-and-deletion.md` | business rules (RN-xx): data retention and deletion | `af7c08b050f2949078d2b2c50179f40c4b134f5b9b273f4b92d44c0896b4fd83` |
| `docs/rules/10-prohibitions.md` | business rules (RN-xx): prohibitions | `3206dbf1d409a71496c06799286fdf35597342307220800f1306d73202148c31` |
| `docs/rules/11-platforms-stores-and-documentation.md` | business rules (RN-xx): platforms, stores and documentation | `4dd933ffda511036776ecc45feaecb4f6d749df543d800c043c3b926eff349e0` |
| `docs/rules/12-questions.md` | answered questions P-01 to P-08 | `d0a0209654d1ab419a3176f41dac88abd467eb3c14d2fc319ae02123667d01e9` |
| `docs/questoes-de-produto.md` | product decisions, open and closed | `9bd75ff66cf3e2a0ffd7168773953de97815394850d86ca9194b708b5606c64e` |

Changed a source? Update its hash here in the same commit (`sha256sum <file>`). The spec approval stops being valid until the owner approves again, which is the point: no new rule gets in without the gate.
