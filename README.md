<p align="center">
  <img src="assets/images/mark.png" alt="Bookly open book and star" width="108">
</p>
<h1 align="center">Bookly</h1>
<p align="center">
  A Flutter reader with six offline classics, a personal bookshelf and Google Books search.
</p>
<p align="center">
  <a href="https://github.com/Esraa3122/Bookly-App/actions/workflows/flutter.yml"><img alt="Flutter build and tests" src="https://github.com/Esraa3122/Bookly-App/actions/workflows/flutter.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/Esraa3122/Bookly-App/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Esraa3122/Bookly-App?label=release&color=ed855d"></a>
</p>
<p align="center">
  <a href="https://github.com/Esraa3122/Bookly-App/releases/latest"><strong>Download the Android APK and web demo</strong></a> · <a href="https://github.com/Esraa3122/Bookly-App/releases">All releases</a>
</p>
<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#run-locally">Run locally</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#testing">Testing</a>
</p>

Open *Pride and Prejudice*, switch to warm paper and stop halfway through a chapter. The next time you open Bookly, **Resume** takes you back to the same section and approximate scroll position. The six bundled books work without an account or an API key.

## Screenshots

| Welcome | Discover | Book details |
| :---: | :---: | :---: |
| <img src="docs/screenshots/welcome.jpg" width="245" alt="Onboarding with three illustrated book covers"> | <img src="docs/screenshots/discover.jpg" width="245" alt="Resume Pride and Prejudice above the offline shelf"> | <img src="docs/screenshots/details.jpg" width="245" alt="The Time Machine with synopsis and Read offline button"> |

| My library | Reading settings | Light paper |
| :---: | :---: | :---: |
| <img src="docs/screenshots/library.jpg" width="245" alt="Reading history and three saved books"> | <img src="docs/screenshots/settings.jpg" width="245" alt="Text size controls and paper switch in the reader"> | <img src="docs/screenshots/paper.jpg" width="245" alt="Chapter one of Pride and Prejudice on warm paper"> |

<details>
<summary>More screens · Search, empty library and dark mode</summary>

| Search | First bookmark | Dark reader |
| :---: | :---: | :---: |
| <img src="docs/screenshots/browse.jpg" width="245" alt="Search by title, author or genre with offline titles below"> | <img src="docs/screenshots/empty.jpg" width="245" alt="Animated books and an invitation to start a shelf"> | <img src="docs/screenshots/reading.jpg" width="245" alt="Dark reader with chapter navigation and progress bar"> |

</details>

## What you can do

- **Browse and search.** Find a local book by title, author or genre as you type. Google Books adds online results and lets you switch between featured and newest titles.
- **Build a shelf.** Save books, undo a removal and revisit reading history. Online bookmarks keep the book details and open Google Books in your browser.
- **Read offline.** Jump between chapters, adjust the type size and switch between dark and light paper. Bookly keeps a separate reading position for each classic.
- **Keep reading during outages.** Cached catalog entries stay visible when a refresh fails. Local Lottie animations explain empty shelves, missing results and errors.

## Downloads and releases

Open the [latest release](https://github.com/Esraa3122/Bookly-App/releases/latest) and expand **Assets**.

- **Android** — Install the `.apk` to try Bookly. The demo uses a temporary development signature. A new build may require uninstalling the previous one, which removes local data. Six classics are available offline.
- **Web** — Extract the `-web.zip` file. Run `python start.py` with Python 3.9+ or double-click `Start-Web.bat` on Windows.
- **Checksums** — Download both packages and `SHA256SUMS.txt` into the same directory and run `sha256sum -c SHA256SUMS.txt`.

The [Flutter workflow](.github/workflows/flutter.yml) analyzes and tests pull requests. Pushes to `main` also build both packages. To publish a new release, increase the version before `+` in `pubspec.yaml`. The workflow skips versions that already have a release.

## Run locally

Tested with Flutter 3.41.9 and Dart 3.11.5. Start with Chrome to try the reader without Android setup.

```sh
git clone https://github.com/Esraa3122/Bookly-App.git
cd Bookly-App
flutter pub get
flutter run -d chrome --web-port=8771
```

On web, reopen the app in the same browser at the same address to keep your library. Clearing site data removes local bookmarks, preferences and reading history.

**Android** requires JDK 17 and the Android SDK and NDK requested by Flutter. Run `flutter doctor -v` to check your setup, then select a device with `flutter run -d <device-id>`. This project uses Gradle 8.14, AGP 8.11.1 and Kotlin 2.2.20. Configure your own application ID and signing credentials before a store release.

### Optional Google Books setup

Enable the Books API for your Google Cloud project and supply a restricted [Google Books API key](https://developers.google.com/books/docs/v1/using#APIKey) at launch.

```sh
flutter run -d chrome --web-port=8771 --dart-define=GOOGLE_BOOKS_API_KEY=YOUR_RESTRICTED_KEY
```

Keep real keys out of version control. Client builds can expose embedded values, so restrict the key to the intended clients and API.

An HTTP 429 response pauses catalog requests. Bookly uses the numeric `Retry-After` interval when available, up to one day, or waits 60 seconds by default. The countdown shows when you can **retry**. Google controls when quota becomes available again.

## Architecture

Bookly groups code by feature. The catalog separates presentation, domain logic and data access so tests can exercise the UI without a live Google Books connection.

| Area | Responsibility |
| --- | --- |
| [Discover](lib/features/home) | `DiscoverCubit` loads cached results first. The repository shares identical in-flight requests and handles quota errors across search and discovery. |
| [Search](lib/features/search) | `SearchCubit` filters local books immediately, delays online calls while typing and ignores stale responses. |
| [Library](lib/features/library) | `LibraryCubit` manages bookmarks, preferences and progress. `ReadingStore` persists them in Hive on the current device. |
| [Reader](lib/features/reader) | Loads chapter text from bundled JSON and restores the saved section and scroll fraction. |
| [Core](lib/core) | GoRouter handles navigation, GetIt wires dependencies and Dio calls the Books API. Shared widgets handle covers, feedback and empty states. |

## Testing

```sh
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

The [test suite](test/widget_test.dart) uses temporary Hive storage and simulated HTTP responses. It checks all six books, restoration after restart, rapid bookmark changes, search ordering, rate limits, animation assets and first launch at two screen sizes.

## Books and credits

The offline collection contains 158 sections across six English classics. Follow the links to the source editions on Project Gutenberg.

| Title | Author |
| --- | --- |
| [Pride and Prejudice](https://www.gutenberg.org/ebooks/1342) | Jane Austen |
| [The Time Machine](https://www.gutenberg.org/ebooks/35) | H. G. Wells |
| [The Secret Garden](https://www.gutenberg.org/ebooks/113) | Frances Hodgson Burnett |
| [The Adventures of Sherlock Holmes](https://www.gutenberg.org/ebooks/1661) | Arthur Conan Doyle |
| [Frankenstein](https://www.gutenberg.org/ebooks/84) | Mary Shelley |
| [Alice’s Adventures in Wonderland](https://www.gutenberg.org/ebooks/11) | Lewis Carroll |

The texts were reformatted for the reader, omitting source front matter and illustrations. Bookly is independent of Project Gutenberg. The covers and brand mark were generated for the app. See the [Roboto license](assets/fonts/Roboto_LICENSE.txt) and check local distribution rights for the texts and GT Sectra Fine before publication.

---

Built by [Esraa Mosad](https://github.com/Esraa3122)
