# App, content and sync

How Bit a Bit fits together, drawn from the code. The rules are in `docs/rules/` (RN-xx, one file per area, in Portuguese); when a diagram and a rule disagree, the rule wins. Fix the diagram in the same PR.

## Components

Source: `app/lib/`, `packages/` (`domain`, `data`, `design_system`, `content`), `content/`, `supabase/migrations/`. This replaces the architecture diagram that `docs/questoes-de-produto.md` describes but that was never exported (it still showed a FastAPI backend, replaced by Supabase in decision 4).

```mermaid
flowchart LR
    subgraph Repo [Versioned in the repository]
        CNT[content/<br/>modules as JSON + media] --> VAL[content:validate in CI]
    end
    VAL --> SRV[Content server<br/>catalog.json · rules.json · modules/]
    subgraph App [One Flutter app: Android and web, student and teacher]
        FEAT[features<br/>lessons · challenges · classroom] --> DOM[domain<br/>pure Dart rules]
        FEAT --> DS[design_system]
        FEAT --> DATA[data<br/>local sembast store · sync queue]
        DATA --> DOM
    end
    SRV -->|per-module download,<br/>size and SHA-256 checked| DATA
    DATA <-->|progress, both ways| SB[(Supabase PostgreSQL<br/>teachers · classrooms · students · lesson_progress<br/>access by class, RLS)]
    FEAT -->|student entry with class code and nickname,<br/>teacher sign-in| SB
```

A module works offline once downloaded (RN-33). The app loads nothing from third parties at run time (RN-44).

## Progress sync

Source: `packages/domain/lib/src/progress/progress_sync.dart`, `app/lib/features/lessons/data/progress_sync_runner.dart`, `app/lib/features/lessons/data/supabase_progress_remote.dart`, and the trigger in `supabase/migrations/20261224120000_lesson_progress_keeps_greatest.sql`.

```mermaid
sequenceDiagram
    actor S as Student
    participant App as App (device)
    participant Q as Local store and sync queue
    participant R as ProgressSyncRunner
    participant SB as Supabase (lesson_progress)

    S->>App: finishes a lesson or an attempt
    App->>Q: save on the device first, add to the queue (RN-34)
    Note over R: a trigger starts a run; a call during a run asks for one more run
    R->>SB: push what is waiting (times out after 1 minute)
    alt push fails or no network
        SB--xR: error
        R->>Q: everything stays queued for the next trigger
    else push accepted
        SB->>SB: trigger keep_greatest_progress: per lesson, completed if completed on either side, best attempt kept (RN-35)
        SB-->>R: merged progress
        R->>Q: save the server progress on the device
        App->>App: points, level and medals recomputed from it; nothing goes back
    end
    opt fetch at start or on a new phone (RN-51)
        R->>SB: ask even when nothing is waiting
        SB-->>R: progress from other devices
    end
    opt the student was removed by the teacher
        SB-->>R: no student for this device
        R->>App: back to the entry screen
    end
```
