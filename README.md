# Study Cards (Quizzlet Alternative)

A free flashcard app with no subscriptions.

## Features

- **Accounts** (email + password). Your sets follow you between phone and computer.
- **Folders** to organise your sets.
- **Three ways to study:** Flashcards, Write (type the answer, with a "check the accents" hint for French and other languages), and multiple choice.
- **Answer first** toggle to flip the direction (answer to term).
- **Progress** saved per card, with a progress bar on every set in your library.
- **Public or private sets.** Share a public set with a link, or find other people's sets on the Explore tab and copy them.
- **References** on each set (a link or a note).
- **Quizlet import:** paste a Quizlet export (term and answer separated by a tab) straight into the card box.
- Dark mode, keyboard shortcuts (Space = flip, right arrow = got it, left arrow = not yet), and a home-screen icon for iPhone.

## Files

- `index.html` is the whole app.
- `supabase-setup.sql` creates the database tables and the privacy rules.
- `manifest.json` and `icon-*.png` give it an app icon on your home screen.

## Setup (already done for this project)

1. Create a free project at supabase.com.
2. Run `supabase-setup.sql` in the SQL Editor.
3. Put the Project URL and the `anon` public key into the two lines at the top of the script in `index.html`.
4. In Supabase: Authentication -> Sign In / Providers -> Email. Turn off "Confirm email" so sign-up works instantly.
5. Turn on GitHub Pages for this repo (Settings -> Pages -> main branch, root).

## Use on iPhone

Open the GitHub Pages link in Safari, tap Share, then "Add to Home Screen".

## Importing from Quizlet

On a Quizlet set, open the menu, choose Export, copy the text, then paste it into the Cards box when making a new set here.
