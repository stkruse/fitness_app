# SKai Fit app

The Flutter client. See the [repository README](../README.md) for setup and
[ADR 0001](../docs/adr/0001-app-architecture.md) for the architecture.

```
lib/
├─ main.dart        # Bootstrap: config, Supabase, ProviderScope
├─ app/             # Root widget, router, theme and design tokens
├─ core/            # Shared code: config, Result/Failure, Supabase client, widgets
├─ features/        # One folder per feature, layered (domain/data/application/presentation)
└─ l10n/            # ARB translation files (en, de) and generated localizations
test/               # Mirrors lib/
```
