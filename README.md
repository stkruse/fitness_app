# SKai Fit

A cross-platform fitness app for managing set-based and circuit training plans,
running guided workouts and tracking progress. Built with Flutter and Supabase.

| Path | Content |
| --- | --- |
| [`app/`](app) | Flutter app (Android and iOS first, web later) |
| [`supabase/`](supabase) | Database migrations, RLS policies, pgTAP tests, Edge Functions |
| [`docs/adr/`](docs/adr) | Architecture decision records |
| [`.github/workflows/`](.github/workflows) | CI pipeline |

## Prerequisites

- Flutter 3.50 (stable) with Dart 3.14
- [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started) and Docker, for the local backend

## Getting started

```sh
# 1. Start the local backend (Postgres, Auth, API) and apply all migrations.
supabase start

# 2. Create the app configuration from the example and paste the
#    publishable key printed by `supabase start` (or `supabase status`).
cp app/config/example.json app/config/dev.json

# 3. Run the app.
cd app
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

On an Android emulator, use `http://10.0.2.2:54321` as `SUPABASE_URL`.

To run against the cloud project (EU), use `--dart-define-from-file=config/cloud.json`.
It only contains public values: the project URL and the publishable key. Secret
keys and the database password never go into the repository.

## Development workflow

| Task | Command (in `app/`) |
| --- | --- |
| Generate code (Riverpod, freezed, l10n) | `flutter gen-l10n && dart run build_runner build` |
| Format | `dart format lib test` |
| Analyze | `flutter analyze` |
| Test | `flutter test` |
| Database tests (repo root) | `supabase test db` |
| New migration (repo root) | `supabase migration new <name>` |

Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/generated/`) are committed.
CI fails if they are out of date.

## Conventions

- All code, comments, commits and docs are in English. UI strings live in
  `app/lib/l10n/*.arb` (English and German).
- [Conventional Commits](https://www.conventionalcommits.org/) for commit messages.
- Every change goes through a pull request with a green CI.
- The app is organised by feature, each feature in layers. See
  [ADR 0001](docs/adr/0001-app-architecture.md).
- Every table with user data has row level security and a pgTAP test for it.

## Connecting the cloud project

The cloud project lives in an EU region. After creating it in the Supabase dashboard:

```sh
supabase login
supabase link --project-ref <project-ref>
supabase db push   # applies supabase/migrations to the cloud database
```

Auth settings in `supabase/config.jsonc` only apply locally. Mirror them in the
dashboard:

- Authentication > Sign In / Providers > Email: minimum password length 10,
  confirm email on, leaked password protection on
- Authentication > URL Configuration > Redirect URLs: `skaifit://auth-callback`
- Authentication > Emails: use `supabase/templates/confirmation.html` for
  "Confirm signup" and `supabase/templates/recovery.html` for "Reset password"

The custom templates need a custom SMTP server or the Pro plan. With the default
templates, emails contain only the link: users confirm sign-up via the link and
then sign in; the code field in the app is optional.

With the custom templates, auth emails contain a code and a link. The code is entered in the app and works
on every platform. The link opens the app on Android and iOS only; on desktop
and the web the app does not request a deep link.
