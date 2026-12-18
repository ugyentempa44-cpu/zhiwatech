# ZhiwaTech Complete Final
Responsive dynamic marketplace matching the supplied reference: hero search, category cards, latest listings, trust strip, mobile navigation and footer. Visitors can read/search only. Active administrators alone can create, upload, edit and delete listings, content, team profiles and media.

## Setup
1. Run `sql/setup_complete_database.sql` in Supabase SQL Editor.
2. Create Auth user with Auto Confirm. Promote: `update public.profiles set role='admin',is_active=true where id=(select id from auth.users where email='YOUR_EMAIL');`
3. Copy `.env.example` to `.env`, add keys, `npm install`, `npm run check`, `npm start`.
4. Render: build `npm install`, start `npm start`, health `/health`; add environment variables and NODE_ENV=production.

## Homepage video slideshow
The headline area is replaced by a black-bordered 16:9 video/image slider. Only administrators can upload or delete slides from Dashboard. Videos autoplay muted and rotate every 8 seconds; images also rotate. Run the updated `sql/setup_complete_database.sql` to create `hero_slides`.

## Upload field compatibility fix
Homepage slide upload uses `media` and the backend safely accepts legacy field names `video`, `image`, and `file` during transition. This prevents Multer `Unexpected file field` errors after cached or older form deployments. Refresh with Ctrl+F5 after deployment.

## Database v7 complete
Run `sql/setup_all_database.sql`, then `sql/verify_all_database.sql`. Every object must show PRESENT. Run `sql/promote_admin.sql` after creating the administrator in Supabase Authentication. This installer covers every table referenced by the application, the hero slider, inquiries, site settings, Storage, RLS and grants.

## Final complete database and locations
Run `sql/setup_all_database.sql`, `sql/verify_all_database.sql`, and `sql/promote_admin.sql`. Then run `npm run import:locations` to import all 20 Dzongkhags and 205 Gewogs. Homepage uploads are fixed for `media`, `video`, `image`, and `file` field names.
