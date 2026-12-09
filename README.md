# Notice 101

A single-screen notice board for 10 Minute School students, built for the Junior
Product Engineer assessment.

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <a href="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/00.png"><img src="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/00.png" width="260" alt="All notices"></a><br>
      <sub><b>All notices</b></sub>
    </td>
    <td align="center" width="50%">
      <a href="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/01.png"><img src="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/01.png" width="260" alt="Unread filter with count"></a><br>
      <sub><b>Unread filter with count</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/03.png"><img src="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/03.png" width="260" alt="Notice opened in place"></a><br>
      <sub><b>Notice opened in place</b></sub>
    </td>
    <td align="center" width="50%">
      <a href="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/04.png"><img src="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/04.png" width="260" alt="Loading skeleton"></a><br>
      <sub><b>Loading skeleton</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <a href="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/05.png"><img src="https://raw.githubusercontent.com/anjumArnab/notice_101/main/screenshots/05.png" width="260" alt="Unread empty state"></a><br>
      <sub><b>Unread empty state</b></sub>
    </td>
  </tr>
</table>

The error state and save-failure rollback are reproducible with the debug
switches below; add those captures to the same folder if needed.

## Screen recording

[Watch the 30-second walkthrough on Google Drive](https://drive.google.com/drive/folders/11of0SR7VoftOdsKXEXekk_7dROyavGZe?usp=drive_link)

## How to run

Requirements: Flutter stable (built and verified with Flutter 3.47.9 / Dart
3.13.7), and an Android or iOS device/emulator.

```bash
flutter pub get

# Only needed if the generated .g.dart / .freezed.dart files are missing.
dart run build_runner build --delete-conflicting-outputs

flutter run
```

Quality gates used while building:

```bash
dart format lib test
flutter analyze
flutter test
```

A debug APK can be produced with `flutter build apk --debug`.

### Demo controls

The mock API lives inside the app, so the error state is triggered by a debug
switch rather than by disconnecting the network. Every switch is one-shot: it
affects the next matching request and then clears.

| `--dart-define` | Effect |
| --- | --- |
| `FAST_MOCK_API=true` | Answers in 300 ms instead of 5 s |
| `MOCK_FAIL_LOAD=true` | The first `GET /notices` fails once (error state) |
| `MOCK_EMPTY_LOAD=true` | The first `GET /notices` returns an empty list |
| `MOCK_FAIL_SAVE=true` | The next read/unread/mark-all write fails once |

Examples:

```bash
flutter run --dart-define=MOCK_FAIL_LOAD=true
flutter run --dart-define=MOCK_EMPTY_LOAD=true
flutter run --dart-define=MOCK_FAIL_SAVE=true
flutter run --dart-define=FAST_MOCK_API=true
```

To see the save rollback, launch with `MOCK_FAIL_SAVE=true`, expand a card and
tap **Mark read** (or swipe). The card returns to unread and a snackbar offers
**Retry**; the retry succeeds because the switch has been consumed.

## What it does

- Fetches 12 bilingual notices from a bundled JSON file through a Dio mock
  adapter with a deliberate 5-second delay.
- All / Unread filter chips, category chips, and an unread count badge.
- Pull-to-refresh, with the skeleton shown while the request is in flight.
- Optimistic mark-read and mark-all-read with rollback, snackbar Retry, and
  double-tap protection.
- In-place card expansion (no detail route), animated chevron, full body text.
- Swipe to mark read or unread, with Undo. Bonus.
- Attachment chip on notices that have a link. Bonus.
- Read state survives an app restart through `SharedPreferences`.
- English / Bangla UI and light / dark themes, with all strings and colours
  coming from localization files and the theme.

## Architecture

```text
lib/
  app/                     composition root, MaterialApp/router wiring
  core/                    theme tokens, router, failures, debug switches
  features/notices/
    data/                  mock API, models, mappers, data sources, repository
    domain/                entities, repository contract, use cases, filters
    presentation/          controllers, screen, widgets, time formatter
assets/
  data/notices.json        12 bilingual notices
  translations/            en.json / bn.json
test/                      domain, data, controller and widget tests
```

The dependency rule is enforced by imports: `presentation` never imports
`data`, `domain` has no Flutter imports, and the only place that knows both
sides is `lib/app/di.dart`. `noticeRepositoryProvider` throws unless the
composition root overrides it, which also keeps widget tests honest.

Reads flow:

```text
NoticesScreen -> NoticesController -> GetNotices -> NoticeRepository
                                                     |-> NoticeRemoteDataSource (Dio + mock adapter)
                                                     |-> NoticeLocalDataSource  (SharedPreferences)
```

## Key decisions

**The mock delay is 5 seconds.** The brief asks for a 5-second delay in the
States section, then mentions "about half a second" in the Mock API section. I
followed the explicit 5-second requirement so the skeleton is visible exactly
as the expected result describes. `--dart-define=FAST_MOCK_API=true` provides a
300 ms mode for everyday development.

**Typed failures instead of a `Result` wrapper.** The domain throws a small
sealed `Failure` hierarchy (`NetworkFailure`, `StorageFailure`,
`UnexpectedFailure`). Riverpod's `AsyncValue` already models loading, data and
error, so a second success/error wrapper would be redundant. The repository
translates Dio/storage errors into domain failures, and the UI only ever shows
localized copy.

**Optimistic writes live in the controller.** `NoticesController` keeps a
snapshot, applies the new read flag immediately, calls the use case, and
restores the snapshot if the write fails. In-flight notice ids are tracked so a
second tap cannot start a second request. Mark-all has its own guard.

**Local read flags override the server in both directions.** The mock server
reseeds from JSON on every launch, so a persisted `true` or `false` for an id is
merged over the fetched notice. That means "read" survives a restart and a
deliberately un-read notice stays unread. Flags are stored as one versioned JSON
map (`notice_read_flags_v1`) in `SharedPreferences`.

**Filtering happens in memory in the presentation layer.** The API returns the
full list once; All/Unread and category filters are derived providers. Tab and
chip changes are instant even while the 5-second mock call is running, and the
unread count is always computed from the full list, independent of the category
filter.

**The data model is date-free.** The supplied wire format is
`published_at: "09:45:00"` with no date, so `NoticeTime` stores hour/minute and
cards derive short relative labels (`2 h ago`, `Yesterday`) from the device
clock. A time later than the clock is treated as yesterday. Supporting real
weekday labels needs a date in the payload; the formatter is isolated in
`notice_time_label.dart` for that change.

**Twelve notices, not five.** The brief supplies five sample notices but requires
twelve. I kept the five samples and authored seven more in the same bilingual
schema, across Classes, General, Exams and Events, with two attachment links.

**Read state is explicit, not on open.** Tapping a card expands it without
changing its read flag; read/unread is actioned from the expanded card footer or
by swiping. This differs from the brief's "tap marks read instantly" and is the
main known deviation — see below.

## Deliberate deviations and known limitations

- **Mark-on-open is not implemented.** The brief expects a tap to mark a notice
  read and drop the unread count immediately. This build keeps the card visible
  in the Unread list while it is being read; the user marks it read from the
  card footer or by swiping. This was a deliberate UX call, but it is a
  deviation from a core requirement and would be the first thing I address.
- **Relative times are approximate.** With a time-only payload, "Yesterday" is
  inferred for anything later than the current clock. There is no weekday or
  timezone handling.
- **The attachment chip is decorative.** It shows that a notice has a link but
  does not open it (no `url_launcher` dependency).
- **Error testing uses a debug switch.** The API is local, so there is no real
  network to disconnect. `MOCK_FAIL_LOAD` is the honest equivalent.
- **No pagination, search or caching of the notice bodies.** Twelve items do not
  need it; only read flags are persisted.
- **The category set includes Events** in addition to the brief's Classes /
  General / Exams examples.
- **No dedicated error-state screenshot** in the current capture set; the state
  is implemented and covered by a widget test.

## What I would do with more time

1. Align the read interaction with the brief: mark on open, keep the rollback
   snackbar, and add a test for the count dropping in the same frame.
2. Put a real date/time in the payload and format true relative dates, including
   weekday labels and timezone changes.
3. Make attachment chips open their links and show a confirmation/snackbar when
   no handler is available.
4. Move the mock's failure switches into a small in-app debug menu so the states
   are demonstrable without `--dart-define`.
5. Add golden tests for the card, skeleton, error and empty states, plus
   accessibility and large-text-scale checks.
6. Cache the notice list (not just read flags) for offline launch, then add
   pagination when the list grows.
7. Map Dio errors more granularly (timeout, bad response, cancelled) and add a
   connectivity-aware retry banner.
8. Add CI (`format`, `analyze`, `test`) and a release build job.

## Testing

`flutter test` runs 60 tests:

- Domain: entity invariants, filter matching, each use case, failure typing.
- Data: JSON asset shape, delay default, Dio adapter routes, mapping/sorting,
  read persistence, bidirectional override merge, mark-all.
- Presentation: controller load, optimistic update, rollback, double-tap guard,
  mark-all retry, refresh failure retention, combined filters, category toggle.
- Widgets: boot/localization/theme, list, skeleton (cold start and refresh),
  All/Unread, category chip, expansion, mark read, mark all (failure + retry),
  error/retry, empty (all and unread), swipe read/unread + undo, pull-to-refresh,
  narrow-phone overflow.

`flutter analyze` is clean and `dart format lib test` is applied.

## AI usage log

This project was built with an AI coding agent (OpenCode; model DeepSeek V4.1
Flash Free) in a human-in-the-loop workflow: the agent wrote code and tests, the
candidate reviewed behaviour, supplied the screenshots/recording, and directed
the UI corrections. Entries 1–5 summarise the phased planning flow and are
paraphrased from the session record; entries 6–12 are verbatim, including typos.

1. Read `Assessment Brief.pdf`. Propose and execute a phased clean-architecture
   plan for Notice 101: `features/notices/{data,domain,presentation}`, Flutter
   with Riverpod codegen, go_router, Dio, Freezed, easy_localization and
   shared_preferences. Do not run git commands; wait for approval between
   phases.
2. Phase 1: build the theme system, English/Bangla localization, routing,
   Riverpod setup, a placeholder notices screen and boot tests.
3. Phase 2: build the domain layer — `Notice`, `NoticeTime`, `NoticeCategory`,
   filters, repository contract, typed failures, three use cases, a fake
   repository and tests.
4. Phase 3: build the data layer — 12-notice bilingual JSON asset, Dio mock
   adapter/server with a 5-second delay and one-shot debug switches, models,
   mappers, remote/local data sources, repository implementation, DI and tests.
5. Phase 4: build the notices screen with filters, unread badge,
   pull-to-refresh, skeleton, empty/error states, optimistic read actions with
   rollback and Retry, swipe with Undo, and widget/controller tests.
6. "Add skeleton loading while pull to refresh"
7. "We need to work on the UI part that differs from `Assessment Brief.pdf`.
   Lets start with Notice card. First analyze images for [Image 1] and
   [Image 2] And make chnages to the card"
8. "Add a expandable arrow icon after the notice title. The icon is just for
   showing that the card is expandable"
9. "You do not need to run the app. I will do it and let you know"
10. "Remove the trailing icon below for Mark all read and Mark read and Mark
    unread"
11. "One last change make All, Unread, Classes, Generals in a single line. And
    remove the icons for Classes, generals. And use Warp widget for it. See
    image [Image 1] for reference"
12. "Start with the Deliverables. For video use link
    https://drive.google.com/drive/folders/11of0SR7VoftOdsKXEXekk_7dROyavGZe?usp=drive_link
    And for image use C:\Users\anjum\Desktop\apps\notice_101\screenshots"

## Mock API contract

The adapter implements the brief's endpoints with a 5-second response delay:

| Method | Path | Response |
| --- | --- | --- |
| GET | `/notices` | `{ server_time, notices: [...] }` |
| GET | `/notices?filter=unread` | Same shape, unread only |
| POST | `/notices/{id}/read` | `{ id, is_read: true }` |
| POST | `/notices/{id}/unread` | `{ id, is_read: false }` |
| POST | `/notices/read-all` | `{ updated: <count> }` |

The extra `/unread` route powers swipe-to-mark-unread. Notice data is fictional.
