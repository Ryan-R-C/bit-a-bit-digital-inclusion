# Features

One folder per feature, following Clean Architecture:

- `lessons`: modules, lessons and reading.
- `challenges`: questions and attempts.
- `classroom`: class code, nickname, goal and teacher views.

Each feature has:

- `data/`: repositories and data sources (local database, Supabase, content packages);
- `presentation/`: widgets, pages and Riverpod providers.

Entities and rules live in `packages/domain` (pure Dart). Dependencies point to the domain: `presentation` → `data` → `domain`, never the other way around.
