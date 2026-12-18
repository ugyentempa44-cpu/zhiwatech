READY-MADE FIX: Both Add and Edit Listing now receive Dzongkhags from Supabase. Dzongkhag and Gewog are dropdowns; selecting a Dzongkhag loads its related Gewogs from /api/gewogs.

Copy the four updated files into your existing website, preserving your .env and .git. No database re-import needed if counts are 20/205.

Updated: server.js, views/admin/listing-form.ejs, views/partials/header.ejs, public/js/location-fields.js.

Run node --check server.js and npm.cmd start. Refresh /admin/listings/new with Ctrl+F5.
