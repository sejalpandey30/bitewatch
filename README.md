# BiteWatch India

BiteWatch India is a lightweight, installable web app for recording and mapping animal bites and stings. It is designed for quick reporting from a phone, works offline, and includes a protected admin queue for verifying reports.

The project uses plain HTML, CSS, and JavaScript with no build step. Supabase provides authentication, database storage, and private photo storage.

## Features

- Report bites or stings by animal, severity, location, and optional victim details
- Capture a photo and resize it before upload
- Capture GPS coordinates or choose a location on the map
- Use the app offline and automatically sync queued reports when connectivity returns
- View recent reports on an interactive map
- Filter reports by animal, date, district, or state
- Export filtered reports as CSV or JSON
- Sign in as an administrator to verify species and report status
- Install on a mobile device as a Progressive Web App (PWA)
- Support English and Hindi labels

> For a severe bite or sting, medical professionals and emergency services should be contacted immediately. The app is a reporting tool and does not replace medical advice. In India, emergency numbers shown by the app are 108 and 112.

## Project structure

| File | Purpose |
| --- | --- |
| `index.html` | App UI, styles, reporting, map, offline queue, and admin functionality |
| `config.js` | Supabase project URL and public anonymous key |
| `schema.sql` | Supabase table, indexes, RLS policies, and photo bucket setup |
| `manifest.json` | PWA name, colors, start URL, and icons |
| `sw.js` | Service worker for caching and offline app loading |
| `icon-192.png`, `icon-512.png` | PWA icons |

## Requirements

- A modern browser
- A [Supabase](https://supabase.com/) project
- Node.js with `npx` for the recommended local server, or another static file server
- HTTPS or `localhost` for geolocation and PWA features

## Supabase setup

1. Create a new project at [supabase.com](https://supabase.com/).
2. Open **SQL Editor**, create a new query, and run the contents of [`schema.sql`](schema.sql).
   - This creates the `reports` table and indexes.
   - It enables Row Level Security (RLS).
   - It creates the private `bite-photos` storage bucket and policies.
3. Open **Authentication > Providers** and enable **Email**.
4. Under **Authentication > Sign In / Providers**, disable **Allow new users to sign up**.
5. Open **Authentication > Users**, add the administrator's email and a password, and confirm the account.
6. Open **Project Settings > API** and copy the project URL and anonymous public key.

Update `config.js` with those values:

```javascript
window.BW_CONFIG = {
  SUPABASE_URL: "https://your-project.supabase.co",
  SUPABASE_ANON_KEY: "your-anon-public-key"
};
```

The Supabase anonymous key is public and is not a service-role key. Do not place the service-role key in this file or any browser-side code.

## Run locally

From the project directory:

```bash
npx serve .
```

Open `http://localhost:3000` unless the server prints a different URL. A mobile browser must be able to reach the local server over the network to test on a physical device.

`GPS`, photo capture, installation, and the service worker work best over HTTPS or `localhost`. The app may also be served with other static file servers, for example:

```bash
python3 -m http.server 3000
```

## Verify the app

1. Open the app and submit a report.
2. Confirm that location is captured through GPS or selected on the map.
3. Submit once while offline or with network disabled.
4. Confirm the report is queued and that the sync status shows the number of pending uploads.
5. Reconnect and verify that the report appears on the hotspot map.
6. Sign in to the **Admin** view.
7. Confirm that the queued report can be changed to verified or invalid and that species can be corrected.

The map is limited to the latest 5,000 matching database rows and public map reads exclude reports marked `invalid`.

## Offline behavior

Reports are stored in IndexedDB in the browser before upload. If a photo or database insert fails, the record remains in the queue and the app retries automatically when it is online and every 30 seconds while the page is open.

The service worker caches the app shell. Network requests for Supabase and OpenStreetMap tiles are not intercepted as cache-first app assets.

## Deploy

BiteWatch is a static app, so it can be deployed on any HTTPS static host.

For a one-off Netlify deployment, drag the project folder onto [Netlify Drop](https://app.netlify.com/drop).

For Vercel:

```bash
npx vercel --prod
```

After deployment, open the URL on a phone and use the browser's **Add to Home Screen** or install option.

## Data and privacy

- Report inserts are restricted through Supabase RLS to pending reports with no verified-species value.
- The public map and anonymous data exports do not expose report authorship.
- Photos are stored in a private storage bucket and require administrator authentication to view.
- Location and victim information are optional where the UI permits it, but contributors should avoid intentionally submitting identifying or sensitive personal information.
- Administrators can review, verify, edit, or invalidate reports.

## Contributing

Contributions are welcome. Please open an issue for a substantial feature or behavior change before starting work so the proposed approach can be discussed.

For a small fix or documentation update:

1. Fork or clone the repository.
2. Create a focused branch:
   ```bash
   git switch -c fix/short-description
   ```
3. Make the smallest complete change and keep the app free of a build step unless the change explicitly requires tooling.
4. Test relevant browser flows locally, including mobile layout and offline behavior where applicable.
5. Commit and push the branch.
6. Open a pull request that includes:
   - The problem or feature being addressed
   - What changed
   - How it was tested
   - Screenshots for visible UI changes
   - Supabase setup or migration changes, if any

Keep code accessible: preserve keyboard navigation, visible focus styles, clear labels, meaningful status text, and reduced-motion support.
