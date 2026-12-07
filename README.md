# Recipe Bhai

Three brothers. One kitchen. Zero food waste.
Flutter (Android + iOS), Clean Architecture, Supabase backend.

The app's visible name is Recipe Bhai. The internal Dart package name and
Android/iOS application identifiers stay unchanged so existing builds and
installations remain compatible.

> Build locally or download a CI-built Android APK: see **HOW_TO_RUN.md**.
> Supabase + Groq setup and a map of every file: see **SETUP_SUPABASE_GROQ.md**.
> Configure authentication email through Brevo: see **SUPABASE_BREVO_SMTP.md**.
> Play Store readiness and handoff checklist: see **PLAY_STORE_READINESS.md**.
> Database scripts to paste into Supabase: see **supabase/sql/**.
> Privacy Policy, Terms & Conditions and Account Deletion are available in
> the app (login screen and Settings) and as public pages at `/privacy`,
> `/terms` and `/account-deletion` when the web build is deployed.

## Deploy the web app to Vercel

This repository is a Flutter app, so Vercel needs a Flutter SDK before it can
build the site. `vercel.json` and the scripts in `scripts/` configure that
build automatically: Vercel downloads the pinned Flutter SDK, resolves Dart
packages, builds the web app, and serves `build/web` with SPA route fallback.
No manual framework override or separate build output setting is needed when
you import the repository from its root.

For a real Supabase deployment, add these environment variables in Vercel
(Project Settings > Environment Variables), selecting the environments you
use, then redeploy:

- `SUPABASE_URL` — your Supabase project URL
- `SUPABASE_ANON_KEY` — your Supabase anon/public key (never use a `service_role` key here)

Set both variables or neither. If neither is present, the site intentionally
builds in demo mode. For email confirmation, add your production domain (and
any preview domains you use) to Supabase Authentication > URL Configuration >
Redirect URLs. Web signup redirects to the current site origin; native signup
and password recovery use explicit app callbacks, not the Site URL:
`com.threebhai.app://auth/confirm-email` and
`com.threebhai.app://auth/reset-password`. Web password recovery opens the
dedicated `/reset-password` page. Add each exact destination to Supabase
Authentication > URL Configuration > Redirect URLs and keep the Confirm signup
and Reset Password templates based on `{{ .ConfirmationURL }}`. See
`SETUP_SUPABASE_GROQ.md` for the complete list and `SUPABASE_BREVO_SMTP.md` for
SMTP setup and sender verification.

The web build uses Flutter `3.44.0` by default (the minimum version required by the locked packages). Vercel runs the Flutter test suite before building. The build generates a versioned service worker that precaches the web app shell and refreshes its cache when the built files change. Recipe searches are cached for 24 hours in local app/browser storage; a pull-down refresh bypasses that cache, and a recent cached result is available as a fallback during a temporary network/service failure.

To test the same output locally after installing Flutter:

```bash
flutter pub get
flutter build web --release
node scripts/prepare_web_cache.mjs
```

## Quick start (demo mode, no accounts needed)

Requires Flutter 3.44 or newer (the locked dependencies require Dart 3.12).

```bash
flutter pub get
flutter test
flutter run
```

Without Supabase keys the app runs in demo mode: any valid email + password
works, recipes come from the free TheMealDB API, and history is kept on the
phone separately for each email.

## Go live: one key, works for everyone, private history per user

### 1. Create a Supabase project, then run the database script once
In the Supabase dashboard open SQL Editor and run, in order,
`supabase/sql/01_search_history.sql` then `supabase/sql/02_storage_recipe_images.sql`
(optionally `03_verify.sql` to check). They create:
- `search_history` with Row Level Security: a user can only read, add or
  delete **their own** rows.
- the `recipe-images` Storage bucket (users may only write inside a folder
  named after their own user id).

In Authentication > Providers > Email, turn off "Confirm email" while testing.

### 2. Put your secret API keys in ONE place (the developer does this once)
```bash
cp supabase/.env.example supabase/.env     # fill in the keys you have
supabase link --project-ref YOUR-PROJECT-REF
supabase secrets set --env-file supabase/.env
supabase functions deploy find-recipes
supabase functions deploy chef-chat
supabase functions deploy delete-account
```
The account-deletion function keeps the service-role key on Supabase and removes
files in the user's `recipe-images/<user-id>/` folder before deleting their
account. Deploy it with JWT verification enabled. The app embeds the public
Supabase URL and publishable/anon key; Row Level Security protects user data.
Groq and Spoonacular provider keys stay in Edge Function secrets, never in the
APK, so users do not need to enter them.

What the function does (`supabase/functions/find-recipes/index.ts`):
Spoonacular (if configured) -> TheMealDB -> Groq AI fallback.
It also rejects anonymous callers and limits each user to 10 searches a minute.

### 3. Give the app your PUBLIC project URL and anon key
```bash
cp env/dev.example.json env/dev.json       # fill in URL + anon key
flutter run --dart-define-from-file=env/dev.json
```
The URL and anon key are public by design; the data is protected by RLS.
`env/dev.json` is git-ignored.

## Chef Bhai chat
Every user has a private chat thread with an AI cooking assistant. It is limited to cooking, food and Recipe Bhai topics (two-stage check on the server), see SETUP_SUPABASE_GROQ.md section 8.

## How privacy works

| Thing | Where | Protection |
|---|---|---|
| Spoonacular / Groq keys | Edge Function secrets | Never in the app |
| Who can call the function | Supabase JWT check | Logged-in users only, rate limited |
| Search history | `search_history` table | RLS: `auth.uid() = user_id` |
| Chat messages | `chat_messages` table | RLS read/delete own only; only the function can insert |
| Recipe image links | stored as public https URLs | No image bytes in the database |
| Sessions | supabase_flutter | Restored on restart; Android backup disabled |

## Structure

```
lib/
  core/        config, theme, failures, validators, shared widgets
  features/
    auth/      domain / data (Supabase + demo) / presentation
    recipe/    domain / data (Edge Function, TheMealDB, history) / presentation
    chat/      domain / data (Supabase, demo) / presentation (ChatCubit, ChatPage)
supabase/      migrations, config, find-recipes Edge Function, .env.example
assets/        logo (images/ for the app, branding/ for SVG + icon sources)
test/          validators, cubits, ranking, history isolation, catalog
```
