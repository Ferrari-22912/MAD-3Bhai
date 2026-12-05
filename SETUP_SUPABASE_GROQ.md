# Supabase + Groq setup for Recipe Bhai

Do this once as the developer. After it, every user can sign up, search recipes
and chat with Chef Bhai, each with their own private data, and nobody ever
types an API key.

## 1. Where everything is in the project

| What | File / folder |
|---|---|
| Database scripts (paste into Supabase) | `supabase/sql/01_search_history.sql`, `02_storage_recipe_images.sql`, `03_chat_messages.sql`, `04_verify.sql` |
| Same scripts as one CLI migration | `supabase/migrations/20260101000000_init.sql` |
| Recipe engine (Spoonacular, TheMealDB, Groq fallback) | `supabase/functions/find-recipes/index.ts` |
| Chef Bhai chat (Groq model, cooking topics only) | `supabase/functions/chef-chat/index.ts` |
| Permanent account deletion (authenticated user only) | `supabase/functions/delete-account/index.ts` |
| Where secret keys go | `supabase/.env.example` (copy to `supabase/.env`) |
| Function settings | `supabase/config.toml` |
| App's public Supabase URL + anon key | `env/dev.example.json` (copy to `env/dev.json`) |
| Flutter: reads those two values | `lib/core/config/app_config.dart` |
| Flutter: starts Supabase | `lib/main.dart` |
| Flutter: login / sign up / logout | `lib/features/auth/data/repositories/supabase_auth_repository.dart` |
| Flutter: private recipe history | `lib/features/recipe/data/repositories/supabase_history_repository.dart` |
| Flutter: calls the recipe function | `lib/features/recipe/data/datasources/edge_function_recipe_data_source.dart` |
| Flutter: private chat + calls chat function | `lib/features/chat/data/repositories/supabase_chat_repository.dart` |
| Flutter: switch between demo and Supabase | `lib/app.dart` (the `useSupabase` checks) |

## 2. Create the Supabase project
1. Go to supabase.com, sign in, **New project**. Save the database password.
2. **Authentication > Providers > Email**: keep Email on. Enable **Confirm email** to require users to verify their address; when it is disabled, Supabase skips the confirmation-email flow, so do not use that setting to test email links.
3. **Project Settings > API** (or the "Connect" button): copy the **Project URL** and the **publishable key** (or legacy anon public key). Both are public client values; never use the service-role key in the app.

## 3. Create the tables
Dashboard > **SQL Editor** > **New query**. Paste each file's whole content and click **Run**, in this order:
1. `supabase/sql/01_search_history.sql`
2. `supabase/sql/02_storage_recipe_images.sql`
3. `supabase/sql/03_chat_messages.sql`
4. `supabase/sql/04_verify.sql` (optional; both tables should show `rowsecurity = true`)

### Configure password recovery and email redirects
In **Authentication > URL Configuration**, set your real website as the Site URL
(it is a fallback, not the native callback) and add each exact destination below
to **Redirect URLs**. Replace `YOUR_WEB_DOMAIN` with the deployed web origin;
add the corresponding local web origins while developing.

- `https://YOUR_WEB_DOMAIN` — web sign-up confirmation.
- `https://YOUR_WEB_DOMAIN/reset-password` — web password recovery.
- `com.threebhai.app://auth/confirm-email` — Android/iOS sign-up confirmation.
- `com.threebhai.app://auth/reset-password` — Android/iOS password recovery.

The mobile app passes the appropriate native callback explicitly to Supabase
for both sign-up and password recovery. On email confirmation, the app's
Supabase Flutter SDK exchanges the same-device PKCE code for a session and the
app routes the verified user into Recipe Bhai. On password recovery, it opens
the branded new-password screen. Keep the **Confirm signup** and **Reset
Password** email templates' action links based on `{{ .ConfirmationURL }}` so
Supabase validates the token and honors the redirect requested by the app; do
not replace it with a hard-coded web login URL. Test with the app installed on
the same device where sign-up or password reset was requested. SMTP setup and
sender verification are documented in `SUPABASE_BREVO_SMTP.md`.

## 4. Get a Groq API key
1. Open https://console.groq.com/keys and create a Groq API key.
2. Keep the key private and store it only in Supabase Edge Function secrets.
3. The project defaults to the Groq model `openai/gpt-oss-20b`. If you change it, set `GROQ_MODEL` in the same secrets configuration.
4. This one key powers Chef Bhai chat and the AI recipe fallback. Spoonacular and TheMealDB remain the primary recipe sources.

## 5. Store the keys on the server (one time)
**Option A: Supabase CLI** (install from supabase.com/docs/guides/cli)

    copy supabase\.env.example supabase\.env        (Mac/Linux: cp)
    # edit supabase/.env and set GROQ_API_KEY (SPOONACULAR_API_KEY is optional)
    supabase login
    supabase link --project-ref YOUR-PROJECT-REF
    supabase secrets set --env-file supabase/.env
    supabase functions deploy find-recipes
    supabase functions deploy chef-chat
    supabase functions deploy delete-account

Your project ref is the part of the URL before `.supabase.co`.

**Option B: dashboard only**
- **Edge Functions > Secrets**: add `GROQ_API_KEY` and optionally `GROQ_MODEL` for Chef Bhai chat and the AI recipe fallback. Add `SPOONACULAR_API_KEY` if you want Spoonacular as the first recipe provider; TheMealDB remains available without it.
- **Edge Functions > Deploy a new function > Via Editor**: deploy `find-recipes` and `chef-chat` with their matching files. Also deploy `delete-account` from `supabase/functions/delete-account/index.ts` (keep JWT verification enabled); the Settings screen needs it for permanent account deletion.

## 6. Give the app the public values
    copy env\dev.example.json env\dev.json
Edit `env/dev.json` with your Project URL and anon key, then:

    flutter run --dart-define-from-file=env/dev.json
    flutter build apk --release --dart-define-from-file=env/dev.json

Without `env/dev.json` the app runs in demo mode (a banner says so).

## 7. How privacy works
- Every user has one private chat thread and their own recipe history, stored with their user id.
- Row Level Security lets a user read and delete only their own rows.
- Users cannot insert chat rows at all; only the `chef-chat` function (service role) writes them, so replies cannot be forged.
- Recipe ingredients are sent to Spoonacular when configured, then TheMealDB; if neither returns recipes and `GROQ_API_KEY` is configured, the ingredient list is sent to Groq for recipe suggestions.
- Chat history sent to Groq is loaded from the database by user id, never taken from the phone.
- Keys live only in Edge Function secrets, never in the app.

## 8. How Chef Bhai stays on topic
1. A small classifier call to Groq decides if the message is about cooking, food or Recipe Bhai. If not, the answering model is not called and a fixed polite refusal is returned.
2. The answer call has a locked system instruction and must also confirm `onTopic`; otherwise its text is discarded.
3. Off-topic turns are never reused as context, so users cannot "train" the chat off course.
4. Limits: 500 characters per message, 10 messages a minute, 150 a day per user.

No AI filter is perfect, but unclear cases are treated as off-topic. To tighten further, edit `SYSTEM_INSTRUCTION` and the classifier prompt in `supabase/functions/chef-chat/index.ts` and redeploy.

## 9. Troubleshooting
| Message in the app | Cause and fix |
|---|---|
| Chef chat unavailable | `GROQ_API_KEY` secret missing, provider quota exhausted, or `chef-chat` not deployed |
| "Your session expired" | Log out and in again |
| "Confirm your email" | Turn off Confirm email (step 2) or click the email link |
| Recipes always from TheMealDB | No Spoonacular key set; that is fine |
| Chat shows "Demo mode" | App started without `--dart-define-from-file=env/dev.json` |
