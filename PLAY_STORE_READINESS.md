# Recipe Bhai — Google Play readiness

Project-specific status snapshot: **2026-11-17**. This is a developer handoff checklist, not a Play Console submission. The instructor/account owner must make the account, policy, pricing, distribution, and contact decisions. Verify Play Console's current requirements again at submission time.

> **Update 2026-12-07:** Privacy Policy, Terms & Conditions and Account Deletion are now available in the app and as public web pages (`web/privacy.html`, `web/terms.html`, `web/account-deletion.html`), and the Android release signing config plus a signed-AAB GitHub workflow have been added. See the `RecipeBhai-Final-Build` package for the current submission pack.

## Project facts seen in this repository

- Store-facing app name: **Recipe Bhai**. Android label and iOS display name use this name.
- Android application ID: `com.threebhai.app`. It is set in `android/app/build.gradle.kts`; confirm it is available and approved in the instructor's Play Console before the first upload. It cannot be changed for an existing Play listing.
- Current source version: `0.1.0+1` in `pubspec.yaml` (version name `0.1.0`, version code `1`). Choose the public first-release version and increment the code as needed.
- The app supports sign-up/login, searches recipes from selected ingredients, shows recipes and missing ingredients, keeps per-user search history, and offers the Chef Bhai cooking chat.
- Supabase Auth, database, and Edge Functions are used in the configured build. Recipe requests use TheMealDB, optionally Spoonacular, then Groq as an AI fallback; Chef Bhai chat is also sent to Groq. Supabase stores account, search-history, and chat data. Brevo is used for Auth email delivery when configured. Confirm the actual providers and their retention settings for the release project.
- The Android manifest currently requests only `INTERNET`; no ads or billing SDKs/features were found in the current source. Recheck the final merged manifest and dependencies before declaration.
- The existing chef logo is retained. A Play-listing-size icon has been exported from the existing artwork to `play_store_assets/app_icon_512.png` (512 × 512 PNG, about 108 KB).

## Listing metadata

| Play item | Project status | Next action / owner |
|---|---|---|
| App name (max 30 characters) | **Ready:** `Recipe Bhai` (11 characters). | Instructor confirms final store name. |
| Short description (max 80 characters) | **Draft below:** 71 characters. | Instructor approves wording. |
| Full description (max 4,000 characters) | **Draft below:** 840 characters. | Instructor approves and checks against the final release. |
| App/game and category | **Suggested:** Application → Food & Drink. | Instructor selects/confirm options in Play Console. |
| Free/paid | **Not configured.** No in-app purchases or monetization were found in the current code. | Instructor chooses free or paid and confirms monetization plans before creating the listing. |
| Tags | **Not selected.** | Choose only relevant options offered in Play Console (for example cooking/recipes if available). |
| Default language | **Suggested:** English (United States), since the UI/store copy is English. | Instructor confirms; the chat can respond in English, Urdu, and Roman Urdu. |
| Developer contact email | **Missing.** | Instructor supplies a public support email that will be monitored. |
| Website / support phone | **Missing / optional.** | Supply an official support site and phone only if available; do not use a temporary preview URL as the long-term support site. |

### Store-copy draft (review before use)

**Short description (71/80):**

> Find recipes from your ingredients and get cooking tips from Chef Bhai.

**Full description (840/4,000):**

> Turn the ingredients you already have into ideas for your next meal. Recipe Bhai helps you search for recipes based on selected ingredients, compare matched and missing ingredients, and revisit your private search history when you sign in.
>
> Explore recipes from connected recipe sources, review ingredient lists and cooking instructions, and ask Chef Bhai for practical cooking tips, substitutions, and recipe guidance.
>
> FEATURES
> • Find recipe ideas using ingredients in your kitchen.
> • See which ingredients match and which may be missing.
> • Review recipe ingredients and cooking instructions.
> • Save and revisit your search history with an account.
> • Chat with Chef Bhai about cooking and food.
>
> Recipe availability depends on connected services and may vary. Chef Bhai provides general cooking information, not medical or allergy advice.

## Graphics

| Asset | Status | Required next step |
|---|---|---|
| 512 × 512 app icon | **Prepared:** `play_store_assets/app_icon_512.png`, using the existing logo. | Instructor/designer approves it against Play's current asset rules. |
| 1024 × 500 feature graphic | **Missing.** | Have the instructor/designer provide or approve a branded feature graphic; no misleading claims or UI. |
| Phone screenshots (at least 2; 4–8 recommended) | **Missing.** | Capture actual screens from the release-like build (ingredients, results/detail, history, chat/login as appropriate); use real UI and supported device dimensions. |
| 7-inch / 10-inch tablet screenshots | **Not prepared.** Tablet distribution/support has not been decided or validated. | Decide whether tablets are supported; if so, test the layouts and capture the required tablet assets. |
| TV / Wear OS assets | **Not applicable to the current Android-only phone/tablet app** unless the product scope changes. | No action for current scope. |
| Promo video | **Optional; none prepared.** | Only add if the instructor wants one; host it on YouTube. |

## Privacy, account deletion, and policy declarations — release blockers

| Item | Project status | What is still required |
|---|---|---|
| Public privacy policy URL | **Missing.** No policy document or URL is in the repo. | Publish an accessible policy on a permanent public URL. It must accurately name Supabase, email delivery, recipe providers, and Groq/AI processing as actually configured, and explain data types, purposes, sharing, retention, security, and contact/deletion methods. The instructor/legal owner must approve it. |
| Account deletion inside app | **Implemented in source; production readiness is pending deployment and verification.** Settings offers a typed `DELETE` confirmation and calls a JWT-verified Edge Function; the service-role key stays server-side. Deleting the Auth user cascades to history/chat rows, and the function removes files under that user's `recipe-images/<user-id>/` folder first. | Deploy `delete-account` with `supabase functions deploy delete-account`, verify `SUPABASE_SERVICE_ROLE_KEY` is available to the function, then test successful deletion and failure handling against the production-like project. Confirm no other user-owned tables or storage paths exist. |
| Web account-deletion request URL | **Missing.** | Publish a public page/form that lets a user request account and associated-data deletion without installing the app, and reference it in the privacy policy and Play Console. Define a monitored process and completion timeframe. |
| Data Safety | **Not completed.** | Complete from the final production configuration, not assumptions. Known app data includes email, optional display name, account ID, selected ingredients/search history, and chat messages. Ingredient queries and chat content leave the app to recipe/AI services; email goes through Supabase Auth/Brevo. Confirm categories, purposes, optional/required status, encryption, retention, deletion, and vendor practices with the instructor and providers. |
| Ads declaration | **Likely No** in current source; no ads found. | Recheck the release dependencies/configuration and answer truthfully in Play Console. |
| App access for reviewers | **Not prepared.** | Create a stable Supabase reviewer account using the production-like setup. Provide credentials and concise steps privately in App access; ensure email confirmation works and no unavailable OTP/manual approval blocks review. Never put the password in Git. |
| Target audience | **Unselected.** | Instructor selects intended age groups. The app is a general cooking utility; do not declare it child-directed unless that is intended and all child/family policy obligations are met. |
| Content rating | **Not completed.** | Instructor completes the Play/ IARC questionnaire for the exact shipped features and AI chat. |
| Sensitive permissions / special declarations | **None indicated by current manifest.** | Confirm against the final merged manifest and Play Console's generated questionnaire. News, finance, government, and health-app declarations do not appear applicable to current scope. |
| Terms of use | **No terms found; usually optional but recommended.** | Instructor decides whether to publish terms covering user content, AI/recipe limitations, and service availability. |

### Data Safety fact-finding notes

Use these as investigation prompts, not pre-filled legal answers:

- **Account information:** email, optional display name, and Supabase user ID are used for authentication and associating private history/chat.
- **User-generated/app activity:** selected ingredient names, recipe-search history/results, and chat messages are stored or processed to provide the app features.
- **Sharing/processing:** Supabase hosts Auth/database/functions; Brevo may deliver Auth emails; the recipe function can send ingredient terms to TheMealDB, Spoonacular, or Groq depending on configuration; Chef Bhai chat text/context is processed by Groq. A demo build can call TheMealDB directly.
- **Transport:** app requests use HTTPS. Verify the production endpoints, provider terms, retention, and data-at-rest assurances before claiming a specific security or retention answer.
- **Deletion:** user-level history/chat rows are associated with the Supabase Auth user and cascade on account deletion. The app now offers typed-confirmation deletion through a server-side function; it removes files under the user's `recipe-images/<user-id>/` folder before deleting the Auth user. Deploy and verify the function, and audit production for any other user-owned data before release.

## Android build and release

| Requirement | Project status | Remaining action |
|---|---|---|
| Package name | `com.threebhai.app` is configured. | Instructor checks uniqueness in their Play Console and approves it before first upload. |
| Version name/code | Source is `0.1.0+1`. | Set the intended production version (for example `1.0.0+1`) and increase the integer version code for every upload. |
| Target API | Gradle uses Flutter's `flutter.targetSdkVersion`; no fixed API is declared in this repository. | Build with the chosen Flutter SDK and verify the resulting target SDK against Play's policy in force on upload day. |
| Signed release AAB | **Not prepared.** `android/app/build.gradle.kts` currently signs release builds with the **debug** signing config. | Configure a proper upload keystore/signing setup, keep the private key and passwords securely with the instructor, then build and test a signed `.aab`. Never commit signing files/secrets. |
| Play App Signing | **Not configured.** | Instructor enables/accepts Play App Signing during the first Play Console release flow and safely stores the upload-key backup. |
| Release/debug status | App hides the Flutter debug banner, but no production AAB has been verified. | Build release, inspect it, test install/update, and confirm it is non-debuggable and has no dev endpoints/secrets. |
| 64-bit / 16 KB page size | **Not verified on an AAB.** | Inspect the final bundle/native libraries and validate current Play requirements using Play Console or Android tooling. |
| Permissions | Current manifest declares `INTERNET` only. | Recheck merged manifest and ensure each permission is necessary. |
| Release notes | **Not written.** | Draft after final release scope is frozen; only describe features present in that build. |
| Countries, price, device support, track | **Not configured.** | Instructor chooses countries/regions, price, supported devices, and internal/closed/open/production track. |
| Testing / production access | **Not done in Play Console.** | Complete internal/closed testing and follow the instructor account's production-access requirements. The 12-testers/14-day condition depends on account eligibility and current Play Console rules; confirm in that account. |

Suggested initial release notes, to use only if accurate at release:

> Initial release of Recipe Bhai. Find recipes from selected ingredients, revisit private search history, and get cooking help from Chef Bhai.

## What is ready vs. what blocks submission

**Already present/prepared:** store-facing name, functioning account registration/login, recipe and chat feature scope for accurate listing copy, existing logo artwork, 512 × 512 Play icon export, internet-only declared Android permission, stable configured Android package ID, and a source version field.

**Must be done before a production submission:** deploy and verify the implemented account-deletion function and publish a public deletion-request URL; publish/approve the privacy policy; finish Data Safety/App content declarations; provide public support contact; create feature graphic and real-device screenshots; confirm package ID, category, price, countries, target audience, and reviewer access; replace debug signing with instructor-controlled upload signing; verify current target API/64-bit/16 KB requirements; produce and test the signed AAB; and complete any required Play testing.

## Information needed from the instructor/account owner

1. Public support email, official website/phone if any, and who approves the privacy policy/terms.
2. Final app name, category/tags, free/paid choice, default language, target age groups, countries, device support, and release track.
3. Production web domain and confirmed Supabase/SMTP/AI/recipe provider configuration and data-retention terms.
4. Whether tablet support and a promotional video are wanted; designer/branding approval for feature graphic and screenshots.
5. Confirmation that `com.threebhai.app` is available and should remain the permanent listing ID.
6. Secure plan for upload-key custody, Play App Signing, and reviewer test-account credentials.
7. Which Supabase project/domain will be production, and who can configure the email redirect allowlist, Reset Password template, and reviewer account.
