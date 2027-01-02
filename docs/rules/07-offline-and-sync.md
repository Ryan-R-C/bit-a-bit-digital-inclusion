# Offline and sync

| RN | Rule | Origin | Validate |
|---|---|---|---|
| RN-33 | The student downloads the whole module at once (lessons, images, glossary and audio). After the download, the module works without internet. | D9; Product (offline) | — |
| RN-34 | Progress is saved on the device first and goes into a sync queue that survives the app being closed. The queue is sent when the network comes back. | D9; Product (architecture) | — |
| RN-35 | In a conflict between the device and the server, the greater progress wins, lesson by lesson: the lesson is completed if it is completed on either side, and the stored result is the best attempt of the two. Points, level and medals are recalculated from that result, and nothing goes backwards. | Product ("the greater progress wins"); RN-24 | — |
