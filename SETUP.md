# Add projects without touching code (one-time setup, about 10 minutes)

Your site works now without any of this. Do these steps only when you want the admin page.

1. Go to supabase.com and create a new project (free plan is fine). Use a NEW project, not the Aurelle one.
2. Open **SQL Editor > New query**, paste everything from `supabase-setup.sql`, press **Run**.
3. Open **Authentication > Users > Add user > Create new user**. Use the email okonkwosamuelchiemerie@gmail.com and a strong password. Tick "Auto Confirm User".
4. Open **Project Settings > API**. Copy the **Project URL** and the **anon public** key.
5. Open `config.js` and paste them between the quotes. Save, then push the update to GitHub.
6. After Vercel redeploys, open `your-site/admin.html`, log in, and add projects.

Only the email in step 3 can add, edit or delete projects. Everyone else can only read them.
Never paste the `service_role` key anywhere in this folder.

If something goes wrong, the site keeps showing the projects written in `index.html`.
