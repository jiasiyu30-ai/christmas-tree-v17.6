# Christmas Tree v17.6 · Cloud gallery setup

The site is hosted on GitHub Pages. Supabase provides shared photo storage and owner authentication.

## Security model

- The christmas-photos bucket is public so visitors can see the photos from the shared page.
- Gallery metadata is readable by visitors.
- Only one Supabase Auth user UUID is allowed to upload, replace, or delete photos.
- RLS policies enforce write permissions in Supabase; hiding buttons in the page is not the security boundary.
- The browser uses only the Supabase publishable key. Never put a Supabase secret or legacy service_role key in this repository.
- The gallery is public: anyone who can reach the page or an image URL may view/download those photos. Do not upload sensitive images.

## Setup steps

1. Create a Supabase project at https://supabase.com/dashboard. Choose a region near most viewers.
2. In Authentication > Settings, disable public sign-ups (new user registration). Then in Authentication > Users, create the single gallery owner user with an email and a strong password.
3. Copy that user's UUID from the Users list.
4. Open SQL Editor, paste supabase-setup.sql, replace every YOUR_ADMIN_USER_UUID with the owner UUID, and run it.
5. Open Project Settings > API Keys (or the project's Connect dialog). Copy the Project URL and the Publishable key (starts with sb_publishable_). Older projects may show an anon key; it is also a browser-safe key when RLS is correctly configured.
6. Edit supabase-config.js:
   - replace https://YOUR_PROJECT_REF.supabase.co with your Project URL;
   - replace sb_publishable_REPLACE_ME with the publishable key.
7. Commit the config file to the GitHub repository. The main branch automatically redeploys the site.
8. Open the GitHub Pages URL. Visitors can view the shared gallery. Click Admin sign in to manage photos.

## Important

- Never send or commit a secret key / service_role key.
- Do not share the gallery owner's password.
- Images are compressed in the browser to WebP (or JPEG fallback), resized to a maximum 1800 px edge, and limited to 5 MB per uploaded file.
- The site uses eight photo slots. Replacing or deleting a photo updates the shared gallery.
- Public bucket URLs are publicly accessible by design. If you later need private photos, use a private bucket plus signed URLs and change the sharing model.
