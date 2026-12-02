# Bubble Pop

Bubble Pop is a static browser game with responsive touch controls for mobile and optional original arcade music synthesized in the browser. The global leaderboard uses Supabase; the game can still be played without it, but scores will not be shared.

After every shot, a full row of bubbles drops in from the top. The game ends only when there is no room for another row or no legal place to land a shot. Use **Submit current score** to post your run to the leaderboard.

Click or tap the playfield to aim without firing, then press **Shoot** to launch the bubble. You can also press **Space** to shoot.

Toggle **Music: Off** to play the original synthesized loop. It uses the browser's Web Audio API and does not load an external music track.

## Set up the global leaderboard

1. Create a Supabase project.
2. In the Supabase SQL Editor, run [`supabase-schema.sql`](./supabase-schema.sql).
3. Open `config.js` and set `supabaseUrl` to the project URL and `supabaseAnonKey` to the project's publishable key (or legacy anon key).
   - These values are used by the browser and are public.
   - Never put a `service_role` or secret key in this project.
4. Open `index.html` from a local web server or deploy it to GitHub Pages. Refresh the game to load the leaderboard.

Names and scores are public. This is a casual leaderboard, not a cheat-proof competition: anyone with the public app configuration can submit a fabricated score. The database policy restricts field lengths and score range, but does not verify gameplay.

## Admin score panel

The private admin panel is available at `/admin.html`. It uses a Supabase email sign-in link and database-side row-level security; knowing the URL alone does not grant access. Run `supabase-schema.sql`, add the deployed admin URL to Supabase Auth's allowed redirect URLs, then add the admin email privately in the SQL Editor:

```sql
insert into private.bubble_admin_emails (email)
values (lower('YOUR_ADMIN_EMAIL'))
on conflict (email) do nothing;
```

Do not put the admin email in public site code. The panel edits individual submitted score records.

## Publish with GitHub Pages

1. Create a **public** GitHub repository named `bubble-pop`.
2. Upload the contents of this folder (`index.html`, `config.js`, and the other project files) to the repository root.
3. In the repository, open **Settings → Pages**. Select **Deploy from a branch**, choose `main` and `/(root)`, then save.
4. Wait for the Pages deployment to finish. The site URL will be `https://YOUR-USERNAME.github.io/bubble-pop/`.

The Supabase URL and public anon key in `config.js` are included in the published site by design. Do not add any private credentials.
