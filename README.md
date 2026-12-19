# Cloud Feed (Task 3)
A Flutter app backed by Supabase for creating, reading, updating, and deleting cloud-synced posts. Built as Task 3 for the Progree Mobile App Development Internship.
## Features
- **Cloud CRUD:** Create, edit, and delete posts stored in a remote Supabase `posts` table
- **Latest-first feed:** Fetches posts ordered by `created_at` descending
- **Pull-to-refresh:** Swipe down to reload posts from Supabase
- **Error handling:** 12-second request timeout, inline error state with **Retry**, and SnackBar feedback for write/delete failures
- **Dark Material 3 UI:** Clean feed layout with a bottom-sheet editor for publishing and updating posts
## Tech Stack
- Flutter (Dart)
- `supabase_flutter`
- Supabase PostgreSQL + PostgREST Data API
## Supabase Setup
Run this SQL in the Supabase **SQL Editor** for your project:
```sql
create table posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  created_at timestamptz default now()
);
alter table posts enable row level security;
create policy "public_all" on posts
  for all using (true) with check (true);
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.posts TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
```
> Note: This demo uses an open `public_all` policy for testing without login. Restrict RLS policies and privileges before storing real user data.
## Configuration
In `lib/main.dart`, set your own Supabase project URL and publishable key:
- `supabaseUrl`
- `supabaseKey` (passed to `Supabase.initialize(..., publishableKey: supabaseKey)`)
## Run Locally
```powershell
flutter pub get
flutter run
```
## Verification
- Tested on a physical Samsung Galaxy S22 (`SM S901U`)
- Confirmed create, read, pull-to-refresh, and persistent storage against Supabase
