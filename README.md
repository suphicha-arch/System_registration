# NEON LIVE — Event Registration

Static HTML/CSS/JavaScript event registration website. No Node.js build step is required; open `index.html` with Live Server or deploy the folder to GitHub Pages.

## Supabase connection

This copy is configured to the existing Supabase project `RegisterX` using its project URL and a publishable browser key. The app is adapted to the existing `public.activities`, `public.event_registrations`, and `public.user_roles` schema. It does not create duplicate tables.

The publishable key is intended for browser use; never place a `service_role` or secret key in frontend code.

## Use

1. Publish the folder to GitHub Pages or open with VS Code Live Server.
2. Sign up or sign in with Supabase Auth.
3. Admin access requires the signed-in account to have a row in `public.user_roles` with `role = 'admin'`.
4. Admins can create activities, open/close registration, review attendees, update status, and export CSV.
5. Public visitors can view open activities; registration requires login.

## Important

The existing Supabase RLS policies control access. Admin account setup must be done by a trusted project owner in Supabase. Do not share service-role or secret keys.

The project schema was inspected and the frontend fields were mapped to it. A full browser-based end-to-end test still needs to be performed after deployment with a real user account.
