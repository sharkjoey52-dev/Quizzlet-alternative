# Quizzlet Alternative (Study Cards)

A free flashcard app with no subscriptions.

- Accounts (email + password)
- Folders to organise your sets
- Flashcard sets saved to your account, so they follow you between phone and computer
- Public or private sets, with an Explore tab to find and copy other people's public sets
- A reference field on each set (a link or a note)
- Your progress on each card is saved per account

## Files

- `index.html` is the whole app.
- `supabase-setup.sql` creates the database tables and the privacy rules. Run it once in Supabase.

## Setup

1. Create a free project at supabase.com.
2. In Supabase: SQL Editor -> New query -> paste `supabase-setup.sql` -> Run.
3. In Supabase: Project Settings -> API. Copy the Project URL and the `anon` public key into the two lines at the top of the script in `index.html`.
4. In Supabase: Authentication -> Sign In / Providers -> Email. Turn off "Confirm email" if you want sign-up to work instantly.
5. Turn on GitHub Pages for this repo (Settings -> Pages -> main branch, root).

## Use on iPhone

Open the GitHub Pages link in Safari, tap Share, then "Add to Home Screen".
