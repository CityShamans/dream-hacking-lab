# Dream Hacking Lab

Personal dream journal and lucid-dreaming practice tracker.

## Private mode setup (one owner)

The GitHub Pages site is only the static frontend. Private records are stored in Supabase and protected by PostgreSQL Row Level Security (RLS). The browser uses only the Supabase publishable/anon key; **never place a Supabase secret or service-role key in this repository**.

### 1. Create a Supabase project

Create a project at https://supabase.com/dashboard. The Free plan can be used for a personal prototype. Supabase Free projects may pause after a week of inactivity, so check the current plan limits before relying on it as the only copy of important records.

### 2. Create your one allowed account

In Supabase Dashboard, open **Authentication → Users → Add user** and invite only your own email address. Complete the invitation/verification from your mailbox.

In **Authentication → Settings / Sign In**, disable **Allow new users to sign up**. The app also calls `signInWithOtp` with `shouldCreateUser: false`.

### 3. Create the private database and access rules

Open **SQL Editor → New query**. Copy the contents of [supabase-schema.sql](./supabase-schema.sql), replace `REPLACE_WITH_YOUR_EMAIL` in the final INSERT with your own confirmed Supabase Auth email, and run the SQL.

The script creates:
- `dream_app_access`: an allowlist that contains only the approved user.
- `dream_journal`: the private JSON backup for that user's dreams and progress.
- RLS policies that allow only the approved authenticated user to read or update their own row. Anonymous access is revoked.

Check the query result: both tables should show `rowsecurity = true`. The app checks `dream_app_access` at sign-in and the database independently enforces the same rule.

### 4. Configure one-time email codes

In **Authentication → Email Templates → Magic link or OTP**, use a six-digit code template such as:

```html
<h2>Your Dream Hacking Lab sign-in code</h2>
<p>Enter this one-time code to access your private journal:</p>
<h1>{{ .Token }}</h1>
<p>If you did not request this code, you can ignore this email.</p>
```

Supabase sends a numeric OTP when the template uses `{{ .Token }}` instead of `{{ .ConfirmationURL }}`.

For production email delivery, configure your own SMTP provider if the built-in email service cannot deliver to your address or its test limits are too restrictive.

### 5. Add the public project settings to the frontend

In Supabase **Project Settings → API** (or the API keys page), copy:
- Project URL
- Publishable key (preferred) or legacy anon key

In `index.html`, replace only these two placeholders near the top of the main script:

```js
const SUPABASE_URL = 'PASTE_SUPABASE_PROJECT_URL_HERE';
const SUPABASE_ANON_KEY = 'PASTE_SUPABASE_PUBLISHABLE_OR_ANON_KEY_HERE';
```

These are browser-safe public client values. Do not copy a secret key or service-role key here. Commit the change to the `main` branch.

Set the Supabase Auth **Site URL** to:

`https://cityshamans.github.io/dream-hacking-lab/`

### 6. First login and import

Open https://cityshamans.github.io/dream-hacking-lab/. Enter the email you invited, request the code and enter the six digits. On the first login, the app detects the old browser-only diary and asks to move it to your private Supabase row. Confirm the move. After a successful upload, the old local diary copy is removed from this browser.

Subsequent saves are synchronized to the private row. Use **Данные → Экспорт JSON** periodically to keep your own backup.

## Privacy and security notes

- The static HTML and public client key are visible to website visitors. This is expected; the database RLS policies are the actual access control.
- No Supabase service-role/secret key belongs in frontend code or GitHub.
- The allowlist must contain only your own Supabase user ID. Do not add other users unless you intentionally want to share access.
- The current app stores the journal as one JSON payload per owner. The AI Dream Analyst is not connected yet; its API key must be handled on a server-side function, never in the browser.

## Local development

The app is a single static `index.html` file. No build step is required.
