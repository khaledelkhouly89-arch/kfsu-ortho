# KFSU Ortho Registry — Setup Guide
**قسم جراحة العظام والكسور — مستشفى جامعة كفر الشيخ**

Total time: about 15 minutes. Cost: free (Supabase free tier + Netlify free tier).

You can try the site first without any setup: copy `config.example.js` to `config.js` and open `index.html`. With no Supabase details it runs in **Demo mode**: records stay only in that browser. Use **Load sample patients** to explore.

---

## Step 1 — Create the database (Supabase, ~5 min)

1. Go to **https://supabase.com** → *Start your project* → sign in (GitHub or email).
2. **New project**
   - Name: `kfsu-ortho-registry`
   - Database password: generate a strong one and keep it safe
   - Region: **Central EU (Frankfurt)** — the closest to Egypt
3. Wait ~2 minutes for the project to start.
4. Left menu → **SQL Editor** → **New query** → open `supabase-setup.sql` from this folder, copy everything, paste, click **Run**. You should see "Success. No rows returned".

## Step 2 — Lock sign-ups and create staff accounts (~3 min)

1. **Authentication → Sign In / Providers** (older dashboards: *Authentication → Providers → Email*):
   - Turn **OFF** “Allow new users to sign up”. (Only you can create accounts.)
   - Keep the Email provider enabled.
2. **Authentication → Users → Add user → Create new user**
   - Enter the colleague's email + a temporary password
   - Tick **Auto Confirm User**
   - Repeat for each doctor / nurse / reception staff member.
3. To remove someone's access later: *Authentication → Users → … → Delete user* (their past entries stay in the registry).

## Step 3 — Connect the website to the database (~2 min)

1. Supabase → **Project Settings → API** (or *Data API*).
2. Copy **Project URL** and the **anon / public** key.
3. Open `config.js` (copy it from `config.example.js` if it is missing) in any text editor and paste them:

```js
SUPABASE_URL: "https://abcdefgh.supabase.co",
SUPABASE_ANON_KEY: "eyJhbGciOi...",
```

4. Optional: edit `THEATRES` (your operating rooms) and `SURGEONS` (names for quick selection) in the same file.

> The anon key is meant to be public. Patient data is protected by the staff login plus the database security rules in `supabase-setup.sql` — anyone without an account gets nothing.
> Never put the **service_role** key in `config.js`.

## Step 4 — Put it online (~2 min)

The site is plain static files, so any of these works:

- **GitHub Pages (from this repository):** repository *Settings → Pages → Deploy from a branch → main / (root)*. The site appears at `https://<github-user>.github.io/kfsu-ortho/`. On a free GitHub account this needs the repository to be **public**.
- **Netlify:** *Add new site → Import an existing project → GitHub* and pick this repository (works with private repositories). `netlify.toml` is already set up. Rename the site to `kfsu-ortho` under *Site configuration → Change site name* to get `https://kfsu-ortho.netlify.app`. Every push to `main` then redeploys automatically.
- **Netlify Drop:** drag the folder onto https://app.netlify.com/drop (no GitHub link; re-drag after each change).
- Any hospital web server.

## Step 5 — Daily use

| Tab | What it does |
|---|---|
| **+ Register** | Tap the region on the skeleton, enter the National ID (birth date, age and sex fill in automatically), mechanism, diagnosis. The unit, AO code and triage are suggested automatically. The site warns if the National ID or phone already exists. |
| **Patients** | Search by name, MRN, National ID, phone or diagnosis; filter by unit / status / triage / date. Click a patient to open the file: update status, add follow-up entries, book an operation, print a slip, edit. |
| **Operative list** | Day-by-day theatre list grouped by OR; reorder cases with ↑ ↓; mark *Done / Postponed / Cancelled*; print the list. Shows patients *Awaiting surgery* who are not yet booked. Marking a case *Done* sets the patient to *Operated* and writes it to the timeline. |
| **Reports** | Monthly registrations and operations, breakdown by unit, status, mechanism and district; **Full backup (Excel)** downloads patients, operations and the timeline. |

Staff are signed out automatically after 30 minutes without activity (useful on shared ward computers).

## Backups & safety

- Download **Reports → Full backup (Excel)** regularly (e.g. weekly) and store it on a hospital computer.
- Supabase free projects **pause after 7 days with no activity**; normal daily use keeps it awake. If paused, open the Supabase dashboard and click *Restore*.
- Patient records are personal health data. Get approval from the hospital administration / data-protection officer before entering real patients (Egypt's Personal Data Protection Law No. 151 of 2020 covers health data), give each person their own account, and never share passwords.
