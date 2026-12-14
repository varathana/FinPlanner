# FinPlanner: sign-in and cloud-saved scenarios

FinPlanner (`varathana/FinPlanner`, live at https://varathana.github.io/FinPlanner/) now **requires sign-in** (Google or email/password). A full-screen sign-in page covers the calculator until you are signed in; **Saved Scenarios** are then stored in your Supabase account and follow you across devices. JSON export/import still works.

> The sign-in page controls access to the app screen and to saved data. It is a static GitHub Pages site, so the calculator's source code is still publicly readable; sign-in cannot hide that. If you want only certain people to use it, turn off open sign-ups (see Notes).

It reuses the **same Supabase project and Google setup as LendLedger**, so there is nothing new to create in Google Cloud. One account signs in to both apps, and each app keeps its data in its own table.

| Item | Value |
|---|---|
| Live page | https://varathana.github.io/FinPlanner/ |
| Repo | `varathana/FinPlanner` (branch `master`) |
| Supabase project | `LendLedger` project, `https://vgifppurhfjbpzzkgcou.supabase.co` |
| Table | `finplanner_scenarios` |
| Files here | `index.html` (updated page), `supabase-finplanner.sql` |

## What changed in `index.html`
- Added the supabase-js script (jsDelivr) at the end of `<head>`.
- Added a full-screen sign-in gate (`#authGate`): Continue with Google, email/password, Create account, Forgot password, and a "Set new password" form for reset links. The page behind it is disabled until you sign in, and it reappears on sign-out or session expiry.
- The **scenario bar** at the top of every tab has the saved-scenario list, Load, Delete, a name field and one **Save** button (also Ctrl/Cmd+S). It shows "Signed in as ..." with the sync status and a Sign out button.
- **Save stores every input field from all five tabs** (Retirement, Budget, Invest, Tax, Global), and **Load restores all of them** and recalculates every tab. Scenarios saved by the older retirement-only version still load.
- Scenario storage (`loadStore` / `saveStore`) uses your account. Export/Import still work.
- After sign-in (including a page reload while signed in), the most recently saved scenario is loaded into the calculator automatically.
- If the sign-in library can't load (blocked or offline on first visit), the gate shows "Sign-in is unavailable" and the app stays closed.
- Changes sync in the background with a status line ("Saved to your account", "Not saved yet. Will retry."). Unsynced changes are kept and retried when you are back online.
- On first sign-in, you are asked whether to upload scenarios already saved in this browser.
- The `CLOUD` block (search for "Cloud sync (Supabase)") already holds the project URL and the publishable key. Leave both empty to switch the feature off.

## Steps to publish

### 1. Create the table (Supabase)
1. Supabase → **SQL Editor → New query**.
2. Paste all of `supabase-finplanner.sql` and click **Run** (Success. No rows returned).
   - The script creates the table, turns on row-level security with an owner-only policy, and grants table access to the `authenticated` role (required on newer projects, otherwise saves fail with "permission denied").
3. **Table Editor** should show `finplanner_scenarios`.

### 2. Allow the FinPlanner address (Supabase)
**Authentication → URL Configuration → Redirect URLs → Add URL**:
`https://varathana.github.io/FinPlanner/`

Keep the LendLedger entry and leave **Site URL** unchanged. Without this entry, Google sign-in and reset-password emails from FinPlanner would land on the Site URL (LendLedger) instead of FinPlanner.

### 3. Publish the page (GitHub)
1. Open https://github.com/varathana/FinPlanner (branch `master`) → `index.html` → pencil icon (**Edit**), or **Add file → Upload files**.
2. Replace the contents with the new `index.html` from this folder.
   - Uploading: drag in `index.html`, same name, to overwrite it.
   - Don't upload `supabase-finplanner.sql` unless you want it in the repo; it is only needed in Supabase.
3. **Commit changes**. GitHub Pages redeploys in about a minute. (The repo already has Pages enabled.)

### 4. Google
Nothing to do. The Google OAuth client already redirects to Supabase, and Supabase redirects back to the address allowed in step 2. Your Gmail is already a test user (or the app is published).

### 5. Test
1. Open https://varathana.github.io/FinPlanner/ (do a hard refresh, Ctrl+F5).
2. You should see the sign-in page first. Click **Continue with Google**. You should come back to FinPlanner with the calculator open; the scenario bar shows "Signed in as ...".
3. Type a scenario name and click **Save**. The line next to your email should say "Saved to your account".
4. Supabase → **Table Editor → finplanner_scenarios**: a row with your `user_id` and the scenario name.
5. Open the page on another device and sign in: the scenario appears in **Saved Scenarios**.

## Troubleshooting
| Symptom | Cause / fix |
|---|---|
| Sign-in returns to LendLedger or `localhost:3000` | FinPlanner address missing from Supabase **Redirect URLs** (step 2). |
| "Not saved yet. Will retry." in red | Table missing, or grant not run (step 1), or no connection. Open the browser console for the Supabase error. Changes stay in the browser and upload when it works. |
| Gate says "Sign-in is unavailable" | `CLOUD` values empty, or the supabase-js script from `cdn.jsdelivr.net` was blocked. Check the connection/ad-blocker and reload. |
| Scenarios saved in the browser before sign-in was required | On first sign-in you are asked once whether to upload them to your account. If you declined, use Export / Import. |
| Password-reset link opens FinPlanner but nothing happens | Open the link in the same browser you requested it from. |

## Notes
- The publishable key is safe to publish. Row-level security makes each user see only their own rows. Never put a `service_role` / secret key or the Google client secret in the page.
- Anyone with a Google account or an email can create an account by default. To limit it to yourself, after creating your account go to Supabase → Authentication → Sign In / Providers (User Signups) and turn off **Allow new users to sign up**. Note this setting applies to the whole project, including LendLedger.
- Conflict handling is last write wins per scenario name.
- Sign-in addresses containing `#access_token=...` are live credentials. Never share them.
