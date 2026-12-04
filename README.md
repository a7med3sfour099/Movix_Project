<div align="center">

<img src="docs/movix-logo.jpg" alt="MOVIX" width="520" />

**Discover Movies. Explore Stories. Organize Your Collection.**

A Flutter mobile app for discovering movies and TV shows, exploring actors, and keeping your own watchlist, favorites and viewing history, powered by the TMDB API.

<p>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" />
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" />
  <img alt="State management" src="https://img.shields.io/badge/State-Cubit%20%2F%20Bloc-4FE4A6" />
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth-FFCA28?logo=firebase&logoColor=black" />
  <img alt="SQLite" src="https://img.shields.io/badge/Local%20DB-SQLite-003B57?logo=sqlite&logoColor=white" />
  <img alt="TMDB" src="https://img.shields.io/badge/Data-TMDB%20API-01B4E4" />
</p>

</div>

<p align="center">
  <img src="docs/infographic.jpg" alt="MOVIX project infographic" width="100%" />
</p>

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Screenshots](#screenshots)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Documentation](#documentation)
- [Getting Started](#getting-started)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [Team](#team)

---

## About

Finding what to watch usually means jumping between apps: one for searching, one for details, and a notes app for your list. **MOVIX brings discovery, search, detailed information and personal organization into one app.**

Browse trending and popular titles, filter by genre, rating and year, open full details with cast and trailer, explore actor profiles, and build your own library. Everything you save stays on your device and is tied to your account.

> MOVIX is for discovery and organization only. It does not stream or download movies.

**Who it is for**

| User | What they can do |
| --- | --- |
| **Guest** | Browse, search and read movie details without signing in |
| **Registered user** | Everything above, plus Favorites, Watchlist, Watched history, profile statistics and reminders |

---

## Features

| | Feature | What it does |
| --- | --- | --- |
| 🔐 | **Authentication** | Email and password, social sign-in options, and guest mode. Powered by Firebase Auth |
| 🎬 | **Discover** | Hero highlight, "Trending Today / This Week", Discover, Top and Popular rows, Now Playing and Upcoming, each with a "See More" page |
| 🎞️ | **Movies and TV Shows** | Genre picker with an **Apply** button, multi-genre selection, an **Arabic** filter, and Sort by Most popular, Top rated or Newest |
| 🔎 | **Search** | Movies, TV shows and actors in one place. Filter by type, genres, rating (0 to 5) and release year, with search history and recently viewed |
| 🧭 | **Category pages** | Every "See More" list has its own search bar and Sort |
| 📄 | **Details** | Overview, genres, runtime, rating, cast, official trailer, and your own star rating |
| 🧑‍🎤 | **Actors** | Actor profiles with biography and filmography |
| 📚 | **Library** | Favorites, Watchlist and History, with one-tap moves between them |
| 👤 | **Profile and stats** | Watched movies and shows, watchlist and favorite counters, editable profile |
| 🔔 | **Calendar and reminders** | Schedule a movie for a date and time and get a local notification with its poster |
| 🌐 | **Resilience** | Offline and error screens, request retry, and skeleton loading |
| ⭐ | **Rating scale** | TMDB's 0 to 10 rating is shown as 0 to 5 stars everywhere |

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-home.jpg" width="200" alt="Home" /><br /><sub><b>Home</b></sub></td>
    <td align="center"><img src="docs/screenshots/02-movies.jpg" width="200" alt="Movies" /><br /><sub><b>Movies</b></sub></td>
    <td align="center"><img src="docs/screenshots/03-search.jpg" width="200" alt="Search" /><br /><sub><b>Search</b></sub></td>
    <td align="center"><img src="docs/screenshots/04-details.jpg" width="200" alt="Details" /><br /><sub><b>Details</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/05-actors.jpg" width="200" alt="Actors" /><br /><sub><b>Actors</b></sub></td>
    <td align="center"><img src="docs/screenshots/06-library.jpg" width="200" alt="Library" /><br /><sub><b>Library</b></sub></td>
    <td align="center"><img src="docs/screenshots/07-profile.jpg" width="200" alt="Profile" /><br /><sub><b>Profile</b></sub></td>
    <td align="center"><img src="docs/screenshots/08-calendar.jpg" width="200" alt="Calendar" /><br /><sub><b>Calendar</b></sub></td>
  </tr>
</table>

---

## Architecture

MOVIX follows a layered, feature-first structure. The UI never talks to the network directly: every screen listens to a Cubit, and the Cubit asks a repository for data.

```mermaid
flowchart LR
    UI["Flutter UI<br/>screens and widgets"] --> Cubit["Cubit / Bloc<br/>state management"]
    Cubit --> Repo["Repositories"]
    Repo --> Dio["Dio client<br/>retry and logging interceptors"]
    Dio --> TMDB[("TMDB API")]
    Cubit --> Auth["Firebase Auth"]
    Cubit --> DB[("SQLite<br/>library, history, ratings, reminders")]
```

**Project structure**

```text
lib/
├── main.dart                  # App entry point and providers
├── firebase_options.dart
├── core/
│   ├── constants/             # API endpoints, colors
│   ├── data/                  # Media repository
│   ├── network/               # Dio client, interceptors, errors, Result type, env config
│   ├── routes/                # Routing and navigator key
│   ├── services/              # Auth, deep links, notifications, navigation
│   └── theme/ , utils/
├── Widgets/                   # Shared widgets (buttons, text fields, posters)
└── features/
    ├── auth/  onboarding/  splash/
    ├── home/  movies/  search/  actors/
    ├── details/  library/  history/
    ├── profile/  calendar/  settings/
    └── Errors/                # Offline and guest-mode screens
```

Each feature is split into `cubit/` (state), `data/` (models and local storage) and `views/` or `screens/` plus `widgets/` (UI).

---

## Tech Stack

| Area | Technology |
| --- | --- |
| Framework | Flutter and Dart |
| State management | `flutter_bloc` (Cubit) |
| Networking | `dio`, with retry and logging interceptors |
| Remote data | [TMDB API](https://www.themoviedb.org/documentation/api) |
| Authentication | `firebase_auth`, `google_sign_in`, `flutter_facebook_auth` |
| Local storage | `sqflite`, `shared_preferences`, `flutter_secure_storage` |
| Notifications | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Media | `youtube_player_iframe` for trailers |
| UI | `responsive_sizer`, `skeletonizer`, `lottie`, `flutter_svg`, `material_symbols_icons` |
| Testing | `flutter_test`, `mocktail` |
| Tooling | Git and GitHub, Figma, Android Studio / VS Code |

---

## Documentation

Full project documentation, system design specifications, and quality assurance reports are available in the [MOVIX Documentation Google Drive Folder](https://drive.google.com/drive/folders/1ebS9kV6_e_lc2F8qct9Ir6sA66jvxqKv):

| Document | Format | Description |
| --- | --- | --- |
| 📄 **[System Analysis & Design](https://drive.google.com/drive/folders/1ebS9kV6_e_lc2F8qct9Ir6sA66jvxqKv)** | PDF (`11.8 MB`) | Complete system architecture, design diagrams, data flow, and entity relationships |
| 📝 **[Project Documentation](https://drive.google.com/drive/folders/1ebS9kV6_e_lc2F8qct9Ir6sA66jvxqKv)** | DOCX (`1.8 MB`) | Software Requirements Specification (SRS), feature breakdown, and technical overview |
| 🧪 **[Quality Assurance & Testing](https://drive.google.com/drive/folders/1ebS9kV6_e_lc2F8qct9Ir6sA66jvxqKv)** | DOCX (`28 KB`) | Comprehensive QA test plan, test cases, test results, and validation reports |
| 📊 **[Project Infographic](https://drive.google.com/drive/folders/1ebS9kV6_e_lc2F8qct9Ir6sA66jvxqKv)** | JPEG (`156 KB`) | Visual overview of MOVIX architecture, tech stack, and user flows |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.12.2`)
- Android Studio or VS Code with the Flutter plugin
- An Android device or emulator (iOS is configured too)
- A free TMDB account for the API token

### Setup

**1. Clone the repository**

```bash
git clone https://github.com/nhahub/NHA-5-040.git
cd NHA-5-040
```

**2. Create your `env.json`**

```bash
# macOS / Linux
cp env.example.json env.json

# Windows (PowerShell)
copy env.example.json env.json
```

**3. Add your TMDB token**

Get your **API Read Access Token** from <https://www.themoviedb.org/settings/api> and paste it into `env.json`:

```json
{
  "TMDB_ACCESS_TOKEN": "YOUR_TMDB_READ_ACCESS_TOKEN"
}
```

> `env.json` is listed in `.gitignore`, so your token is never committed. The file must exist because it is bundled with the app.

**4. Install packages and run**

```bash
flutter pub get
flutter run
```

Firebase is already configured in the repository (`google-services.json` and `firebase_options.dart`), so no extra Firebase setup is needed.

### Alternative: pass the token on the command line

```bash
flutter run --dart-define=TMDB_ACCESS_TOKEN=your_token_here
```

A token passed with `--dart-define` takes priority over `env.json`.

### Build and test

```bash
flutter build apk --release   # release APK
flutter test                  # unit and widget tests
flutter analyze               # static analysis
```

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Every section shows **"An unexpected error occurred"** | The TMDB token is missing or wrong. Check that `env.json` exists and the key is exactly `TMDB_ACCESS_TOKEN` |
| Changes to `env.json` are not picked up | It is bundled at build time. Stop the app and run again (hot reload is not enough), or run `flutter clean` |
| Build fails with *unable to find asset env.json* | Create the file with `cp env.example.json env.json` |
| No notification at the scheduled time | Allow notifications for MOVIX in the phone settings |
| Images or lists do not load | Check the internet connection. The app shows an offline screen and retries |

---

## Roadmap

- [ ] Advanced search and filtering
- [ ] Personalized recommendations
- [ ] Enhanced user profiles
- [ ] Improved offline experience
- [ ] Social sharing
- [ ] Performance optimization
- [ ] Accessibility improvements
- [ ] Notification enhancements (open a title straight from its reminder)

---

## Team

**Group code:** `ALX5_SWD8_S1` &nbsp;|&nbsp; **Team code:** `NHA-5-040`

| Member |
| --- |
| Mazen Ashraf Aly Moustafa |
| Ahmed Asfour Alsayed Ebrahim |
| Ali Eldeen Maher Abd Elmoniem Mohamed |
| Shahd Ahmed Farghaly Ahmed |
| Shahd Mohamed Farouk Mohamed |

---

<div align="center">

Made with Flutter · Movie data provided by [TMDB](https://www.themoviedb.org/)

<sub>This product uses the TMDB API but is not endorsed or certified by TMDB.</sub>

</div>
