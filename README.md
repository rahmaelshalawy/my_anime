# MyAnime

A Flutter anime browser built on the Kitsu API (JSON:API). Log in, search, filter by status, pull to refresh, and keep a per-account list of favourites.

## Run it

```bash
flutter pub get
flutter run
flutter build apk --release   # then install build/app/outputs/flutter-apk/app-release.apk
```

Allowed packages: `dio`, `go_router`, `shared_preferences`. No state management package.

## Structure (one job per file)

- `lib/main.dart`: starts the app and loads the saved login before the first screen.
- `lib/router.dart`: GoRouter routes and the login redirect.
- `lib/core/api_client.dart`: the single Dio instance (base URL, timeouts, headers).
- `lib/core/api_exception.dart`: turns Dio errors into messages for the user.
- `lib/models/anime.dart`: the `Anime` model. Every field is null-safe, with fallbacks.
- `lib/models/anime_page.dart`: one page of results plus the `links.next` check.
- `lib/services/anime_service.dart`: Kitsu requests (paged list, search, filter, fetch by IDs).
- `lib/services/auth_service.dart`: sign up, log in, log out.
- `lib/services/favourites_service.dart`: favourites stored as anime IDs, per account.
- `lib/pages/`: `login_page.dart`, `home_page.dart`, `fav_page.dart`.
- `lib/widgets/`: `anime_card.dart`, `app_drawer.dart`, `status_view.dart`.

## Features

- **Null-safe data.** Upcoming anime with `averageRating: null`, a null poster, or an empty synopsis show "N/A", a placeholder image, or "No description". One broken item is skipped instead of breaking the page.
- **Clear errors.** When the response has an `errors` array, the app shows `errors[0].detail`. Status codes 400 and 406 have their own messages. No internet shows a message with a Retry button.
- **Sparse fields.** Every request sends `fields[anime]` with only the fields the screens use.
- **Pagination.** 20 per page. While a page loads, scrolling sends nothing new. It stops when `links.next` is missing. A failed page 2+ shows a SnackBar, and scrolling down again retries. Pull to refresh reloads from page 1.
- **Search and filter.** Search uses `filter[text]` and shows every matching page. The status menu uses `filter[status]`.
- **Accounts.** Sign up and log in with validation. Several accounts can exist on one device. The app opens straight to Home when someone is logged in.
- **Favourites.** The heart saves the anime's ID. Each account has its own list. The Favourites page loads everything in one request: `GET /anime?filter[id]=1,5,11`.

## A6: why the release build needed a fix

The debug build loaded data, but the release APK did not. The cause is in the manifests. `android/app/src/debug/AndroidManifest.xml` and `android/app/src/profile/AndroidManifest.xml` both declare `android.permission.INTERNET`. Flutter's tools need it while developing, so debug and profile builds always get the permission. The main manifest, `android/app/src/main/AndroidManifest.xml`, did not declare it. The release build therefore could not open any network connection. Dio reported a connection error, and the app showed "No internet connection."

The fix is one line in the main manifest:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Screenshot of the release build loading data: `docs/a6_release_loads.png` (TODO: add after you test on a device).

## Part C: the favourite that goes stale

The Home page keeps its own copy of the favourite IDs in `_favouriteIds`. It loads that copy once, in `initState`. The Favourites page reads storage fresh each time. When the two screens disagree, the Home copy is what shows.

Left on purpose for the lab. Do not fix it before answering the questions below.

**1. In Test 1, why was the heart on Home updated? What did the console show?**
TODO: answer after running Test 1 (3 to 5 lines).

**2. In Test 2, why is the heart still filled? What did the console show?**
TODO: answer after running Test 2 (3 to 5 lines).

**3. In Test 2, which screen has the correct favourites, and which shows an old copy?**
TODO.

**4. How can you fix Test 2 with only setState, callbacks, or reloading? What was hard or ugly?**
TODO: write what you tried.

**5. With 10 screens showing favourites, would your fix still work? Why or why not?**
TODO.

## Known limitations

- Passwords are stored in plain text in `shared_preferences`. This is for practice only. Real authentication (hashed passwords on a server, tokens in secure storage) comes later in the course.
- The Favourites page loads favourites in one request, and Kitsu returns at most 20 items per request. An account with more than 20 favourites sees only the first 20 in its list. Fixing this needs several requests, or a different approach, and is a good next step.
- Part C's stale copy is intentional, as described above.

## Screenshots and recording

- `docs/login.png`, `docs/home.png`, `docs/search_no_results.png`, `docs/favourites.png`, `docs/drawer.png` (TODO)
- `docs/demo.mp4`: 1 to 2 minutes covering no internet with Retry, upcoming anime with fallbacks, a search with no results, and two accounts with different favourites (TODO)
