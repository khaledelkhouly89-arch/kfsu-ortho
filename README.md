# KFSU Ortho Registry

**Patient registry for the Orthopedic & Trauma Surgery Department, Kafr El-Sheikh University Hospital**
قسم جراحة العظام والكسور - مستشفى جامعة كفر الشيخ

A staff-only website for registering orthopedic patients and following them through the department:

- **Register:** tap the injured region on a skeleton map, enter the Egyptian National ID (birth date, age and sex fill in automatically), mechanism and diagnosis. Unit, AO code and triage are suggested. Duplicate National IDs and phone numbers are flagged.
- **Patients:** search by name, MRN, National ID, phone or diagnosis; filter by unit, status, triage and date; open a patient file to update status, add follow-up visits, book an operation or print a slip.
- **Operative list:** day-by-day theatre list grouped by OR, with ordering, Done / Postponed / Cancelled, printing, and a list of patients awaiting surgery.
- **Reports:** monthly registrations and operations, breakdowns by unit, status, mechanism and district, and a full Excel backup.

Staff are signed out after 30 minutes without activity.

## How it works

Plain HTML, CSS and JavaScript with no build step. Data is stored in a [Supabase](https://supabase.com) (PostgreSQL) database protected by staff login and row-level security. If `config.js` has no Supabase details, the site runs in **demo mode** and keeps records only in that browser.

| File | Purpose |
|---|---|
| `index.html`, `app.js`, `styles.css` | The website |
| `config.js` | Supabase project URL and **anon (public)** key, hospital names, theatres, surgeons |
| `config.example.js` | Blank copy of `config.js`, for a new installation |
| `supabase.js` | Supabase JavaScript client (bundled, v2) |
| `supabase-setup.sql` | Creates the tables, MRN numbering and security rules. Run once in the Supabase SQL Editor |
| `netlify.toml` | Netlify settings: no search-engine indexing, security headers |
| `robots.txt`, `manifest.json`, `hero.jpg` | No indexing, phone home-screen install, sign-in image |
| `SETUP-GUIDE.md` | Step-by-step setup and daily use |

## Data protection

- **No patient data is ever stored in this repository.** Patient records live only in the Supabase database.
- The Supabase **anon** key in `config.js` is designed to be public: without a staff login, the security rules in `supabase-setup.sql` give access to nothing. Those rules must be applied in Supabase.
- **Never commit** the Supabase `service_role` key, the database password, staff passwords, or any Excel backup or patient export. `.gitignore` blocks the usual file types, but check before every commit.
- Sign-ups are switched off in Supabase; staff accounts are created by the administrator.
- Real patients should only be entered with approval from the hospital administration (Egypt's Personal Data Protection Law No. 151 of 2020 covers health data).

## Hosting

The site is static files, so it can be served by GitHub Pages, Netlify or any web server. See `SETUP-GUIDE.md`.
