# Sweet Treats

A baking and dessert recipe app for iOS, built with Flutter and Supabase. Browse a catalog of 180+ recipes, save them into your own collections, and publish your own.

<!-- TODO: replace with the demo video/GIF recorded on iPhone -->
<p align="center">
  <img src="docs/demo.gif" alt="Sweet Treats demo" width="300">
</p>

> **Demo video coming soon.** _Placeholder: add `docs/demo.gif` (or link an MP4/YouTube video here)._

> **About this project:** Sweet Treats started as my first app, built in the first semester of my full stack diploma. I've since rebuilt it from the ground up to reflect how I build software today: a real backend, per-user data, and a lot of attention to how the app feels on an actual phone.

---

## Screenshots

<!-- TODO: capture on iPhone and drop the files into docs/screenshots/ -->

| Home | Recipe details | Search |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="220"> | <img src="docs/screenshots/recipe_details.png" width="220"> | <img src="docs/screenshots/search.png" width="220"> |
| **Saved & collections** | **Add recipe** | **Profile** |
| <img src="docs/screenshots/saved.png" width="220"> | <img src="docs/screenshots/add_recipe.png" width="220"> | <img src="docs/screenshots/profile.png" width="220"> |

<details>
<summary>Screens to capture</summary>

| File | What to show |
|---|---|
| `docs/screenshots/home.png` | Home: Surprise Me, Recently Added and Categories |
| `docs/screenshots/recipe_details.png` | A recipe with photo, difficulty badge and time/servings pills |
| `docs/screenshots/search.png` | Search with results and the clear button visible |
| `docs/screenshots/saved.png` | Saved tab: Favorites, All Saved and a few collections |
| `docs/screenshots/add_recipe.png` | The Add Recipe form, partly filled in |
| `docs/screenshots/profile.png` | Profile card with avatar, bio and the Public/Private tabs |
| `docs/screenshots/category.png` _(optional)_ | A category page grid |
| `docs/screenshots/login.png` _(optional)_ | Landing or login screen |

</details>

---

## Features

**Discover**
- 180+ public recipes organized into categories, loaded from the database
- Home sections: **Surprise Me** (random picks), **Recently Added**, **Categories**, **My Recipes** and **All Recipes** (a grid that loads 30 at a time)
- Recipe pages with ingredients, step-by-step instructions, notes, oven temperature, prep/bake time, servings and a difficulty badge

**Search**
- Dedicated Search tab with live results as you type
- Clear button, and the keyboard dismisses when you scroll or tap away
- "Last searched" history, saved per account

**Save & organize**
- Favorites with a heart on every card (asks for confirmation before un-favoriting)
- Saved recipes and personal **collections**: create, rename, delete, and move or remove recipes between them

**Create your own**
- Add, edit and delete your own recipes, with photo upload
- Fields for description, oven temp, prep/bake time, servings, difficulty, notes and a no-bake switch. Times and servings accept ranges (e.g. "20–25 min")
- **Public or private** per recipe. Public recipes require a photo
- Next/Done bar above the keyboard to move between form fields

**Profile**
- Avatar upload (scaled down before upload) and an editable name and bio
- Public and private recipe counts, with Public / Private / All tabs over a lazily loaded grid

**Feel & polish**
- Pull-to-refresh that keeps the last data on screen and shows a message if you're offline
- Tap the active tab to scroll back to the top
- Full-width swipe-back gesture and crossfade page transitions
- Email/password sign-up and login, and a splash screen

---

## Tech stack

| | |
|---|---|
| **App** | Flutter, Dart 3 |
| **State management** | Riverpod (`flutter_riverpod`, `riverpod_annotation`, `riverpod_lint`) |
| **Backend** | Supabase: Auth (email/password), Postgres with row-level security, Storage (avatars and recipe photos) |
| **Packages** | `supabase_flutter`, `image_picker`, `google_fonts`, `iconsax_plus`, `shared_preferences` |
| **Platform** | iOS (tested on a physical iPhone). Web runs for development |

---

## Architecture

The code is organized **by feature**. Each feature folder holds its own screens, widgets and Riverpod providers. Shared building blocks live in `shared/`.

```
lib/
├── main.dart                  # Supabase init, theme, app entry
├── home_page.dart             # Home tab
├── bottom_navigation_bar.dart # Tab shell: Home / Search / Saved / Profile
├── features/
│   ├── auth/                  # Landing, login/sign-up, auth gate
│   ├── home_page_widgets/     # Home sections
│   ├── recipes_pages/         # Categories, recipe details, save sheet
│   ├── recipe_ingredients/    # Recipe model + catalog provider
│   ├── search/
│   ├── saved/                 # Favorites, All Saved, collections
│   ├── favorites/
│   ├── profile_page/          # Profile card, recipe form, user recipe grid
│   └── widgets/               # Recipe card, detail sections
└── shared/                    # Theme, buttons, dialogs, swipe-back, upload services
supabase/                      # SQL migration scripts, run in the Supabase SQL editor
```

**Data flow:** widgets read Riverpod providers. Providers (mostly `Notifier`s) call the Supabase client directly and hold the results in memory, updating the UI as data changes.

```mermaid
flowchart LR
    UI[Flutter widgets] -->|watch / read| P[Riverpod providers]
    P -->|supabase_flutter| SB[(Supabase)]
    SB --- A[Auth<br/>email + password]
    SB --- DB[Postgres + RLS<br/>recipes, favorites,<br/>saved, collections, profiles]
    SB --- S[Storage<br/>avatars, recipe-images]
```

Row-level security policies ensure users can only modify their own recipes, collections and uploads. Public recipes and images are readable by everyone.

---

## Engineering highlights

### 1. A swipe-back glitch that only happened on a real iPhone
**Problem:** Swiping back sometimes made the page snap into place and crossfade instead of sliding away.

**Investigation:** Web and the iOS simulator gave misleading results, including a false positive that suggested the bug was gone. So I screen-recorded the real device, AirDropped the videos to my Mac and stepped through them frame by frame with `ffmpeg`. The pattern was clear: the glitch only happened when a swipe-back landed on a **tab's root screen**.

**Fix:** The swipe wrapper checked `Navigator.canPop()` to decide whether to apply the slide. Mid-swipe, the popping route stops counting, so on a root screen the answer flipped to `false` halfway through and the slide was dropped. Checking whether *this* route is the first page instead (`ModalRoute.of(context).isFirst`) fixed it in one line ([`eb1632f`](../../commit/eb1632f)).

### 2. Scroll stutter on category pages
**Problem:** Opening a category page dropped frames, and photos popped in one after another.

**Investigation:** Each recipe card decoded its photo at full resolution, even though it was displayed at a fraction of that size, and a spinner swapped out for the image once it loaded.

**Fix:** Decode each image at roughly its on-screen size (layout width × device pixel ratio, via `cacheWidth`) and fade it in over a pink placeholder. Category pages now open smoothly ([`5362ce8`](../../commit/5362ce8)).

### 3. A crash when editing your profile name
**Problem:** Saving or cancelling the Edit name dialog crashed with `'_dependents.isEmpty': is not true`.

**Investigation:** The Flutter error alone pointed nowhere useful, so I streamed the iPhone's logs to get a full stack trace. It showed a `TextEditingController` being used after it was disposed. The controller was disposed as soon as `showDialog` returned, but that future completes when the dialog is *popped*, before its closing animation finishes, while the text field is still on screen.

**Fix:** Moved the controller into the dialog's own `StatefulWidget`, so it is disposed with the dialog itself and not before ([`175b51d`](../../commit/175b51d)).

---

## Getting started

> **Heads-up:** the app is currently only installed on my own iPhone through a free Apple ID build, so there is no public download. The steps below are for developers who want to run it themselves.

**Prerequisites**
- Flutter (stable channel; developed on Flutter 3.47 / Dart 3.7+)
- A [Supabase](https://supabase.com) project
- For iOS: Xcode and your own Apple developer signing (set your team under *Signing & Capabilities* in `ios/Runner.xcworkspace`)

**Setup**
```bash
git clone https://github.com/oddnyhalldora21/sweet-treats.git
cd sweet-treats
flutter pub get
```

1. **Add your Supabase config.** Keys are not stored in the code. They are passed in at build time from a git-ignored file:
   ```bash
   cp dart_defines.example.json dart_defines.json
   ```
   Fill in `SUPABASE_URL` and `SUPABASE_ANON_KEY` from your Supabase dashboard (*Project Settings → API*). Only use the public anon/publishable key. Never put a service-role key in the app.
2. **Set up the database.** Run the scripts in `supabase/` in the Supabase SQL editor. They create the storage buckets and add the later columns and policies.
   _Note: the base tables (`recipes_sweettreats`, `favorites_sweettreats`, `saved_recipes_sweettreats`, `collections_sweettreats`, `profiles_sweettreats`) were originally created in the Supabase dashboard and are not yet scripted in this repo._
3. **Run it:**
   ```bash
   flutter run --dart-define-from-file=dart_defines.json            # device or simulator
   flutter run -d chrome --dart-define-from-file=dart_defines.json  # quick look on web
   ```
   The app stops at startup with a clear error if the config is missing.

---

## Known limitations

- No automated tests yet. Testing so far has been manual, on a physical iPhone.
- The first-run "choose a username" step is turned off behind a flag while I investigate why it reported every username as taken (suspected row-level security issue on the profiles table).
- The base database schema isn't checked in yet (see Getting started).

---

## Roadmap

- [ ] Follow other users
- [ ] Notifications
- [ ] Comments on recipes
- [ ] Multiple photos per recipe
- [ ] A feed of recipes from people you follow

---

## About me

<!-- TODO: fill in name and LinkedIn URL -->
**[Your Name]**: full stack developer.

- LinkedIn: [linkedin.com/in/your-profile](https://www.linkedin.com/in/your-profile)
- GitHub: [github.com/oddnyhalldora21](https://github.com/oddnyhalldora21)
