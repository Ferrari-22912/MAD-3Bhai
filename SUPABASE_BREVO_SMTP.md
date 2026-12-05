# Use Brevo SMTP for Recipe Bhai authentication email

Supabase Auth sends signup confirmations and other account emails. Brevo is
configured as Supabase's SMTP provider in the dashboards; **no Brevo SMTP
credential belongs in Flutter, the APK, Vercel, or this repository**.

## Requirements

- A Brevo account with transactional email/SMTP enabled.
- A domain you own and can edit DNS for, plus a sender address on that domain
  (for example, `no-reply@yourdomain.com`).
- A verified/authenticated sender domain in Brevo. Add the exact DNS records
  Brevo supplies (Brevo verification code, DKIM, and DMARC). Do not create a
  second SPF record; update/merge an existing SPF record only if Brevo's
  instructions require it.
- Your Supabase project and access to **Authentication > SMTP Settings**.

## Configure Brevo

1. In Brevo, open **Settings > Senders, Domains, IPs > Domains** and authenticate
   your sending domain. Copy the DNS values from Brevo exactly into your DNS
   provider and wait until Brevo verifies them.
2. Add and verify a sender address using that domain.
3. Open Brevo **Settings > SMTP & API > SMTP** (the SMTP settings page), enable
   transactional SMTP if prompted, and create an **SMTP key**.
4. Copy the SMTP login displayed on that page. It may be your account email or
   a generated `...@smtp-brevo.com` login. Do not substitute the SMTP host for
   this username.

## Configure Supabase

In the Supabase project dashboard, open **Authentication > SMTP Settings**,
enable custom SMTP, and enter:

| Supabase field | Value |
| --- | --- |
| Sender email | Your verified Brevo sender, e.g. `no-reply@yourdomain.com` |
| Sender name | `Recipe Bhai` |
| Host | `smtp-relay.brevo.com` |
| Port | `587` |
| Username | The SMTP login shown by Brevo |
| Password | The Brevo **SMTP key** (not your Brevo account password or API key) |

Port 587 uses TLS via STARTTLS. Save the settings. Keep Supabase email
confirmation enabled in production, then test a new signup and password reset
with an address outside your Supabase organization. Check Brevo transactional
logs and Supabase Auth logs if delivery fails. Add your deployed site origin to
Supabase **Authentication > URL Configuration > Redirect URLs** so confirmation
links return to Recipe Bhai. Add every recovery callback below to the project's
**Authentication > URL Configuration > Redirect URLs** allowlist:

- Web: `https://YOUR_WEB_DOMAIN/reset-password` (and the corresponding local
  development URL when testing).
- Android/iOS: `com.threebhai.app://auth/reset-password`.

The app opens a dedicated new-password screen after Supabase processes the
recovery link. Keep the Supabase **Reset Password** email template's action URL
based on `{{ .ConfirmationURL }}` so the per-request redirect is honored; do not
hard-code the production website into the template if the app's native callback
must also work.

## Security notes

- Store SMTP credentials only in Supabase's SMTP settings. Never put them in
  `env/dev.json`, Vercel environment variables, Dart defines, Git, or an APK.
- The app's Supabase URL and anon/public key are still client-side settings;
  they are unrelated to SMTP credentials and remain protected by your existing
  Supabase Auth policies and Row Level Security.
- Use a separate authenticated sender/domain for transactional authentication
  messages rather than mixing them with marketing mail.

## Official references

- [Brevo: send transactional email using SMTP](https://help.brevo.com/hc/en-us/articles/7924908994450-Send-transactional-emails-using-Brevo-SMTP)
- [Supabase: configure custom SMTP](https://supabase.com/docs/guides/auth/auth-smtp)
