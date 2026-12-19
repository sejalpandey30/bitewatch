# BiteWatch India (v1)
Static PWA + Supabase. No build step.

1. supabase.com -> New project. SQL Editor -> paste `schema.sql` -> Run (creates table, RLS, private `bite-photos` bucket).
2. Authentication -> Providers -> Email on; Sign In/Providers settings -> turn OFF "Allow new users to sign up". Authentication -> Users -> Add user (your admin email + password, tick auto-confirm).
3. Project Settings -> API: copy Project URL + anon public key into `config.js`.
4. Test locally: `npx serve .` (open on localhost; GPS and PWA need HTTPS or localhost).
5. Deploy: Netlify (drag this folder onto app.netlify.com/drop) or Vercel (`npx vercel --prod`).
6. Open the URL on a phone -> Add to Home Screen. Submit a report in airplane mode, then go online: it syncs.
