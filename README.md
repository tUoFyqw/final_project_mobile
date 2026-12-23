# Study Planner

A Flutter task manager for students. You sign in with your own account, add
your assignments with a subject, a priority and a deadline, and the app keeps
them in the cloud. It also downloads the real public-holiday calendar for your
country and mixes it into your timeline, so you can see when the days off fall
and get a warning before you set a deadline on one of them.

Mobile Application Development (MAPP407) — final project.

---

## Main features

- **Accounts** — register, sign in, sign out, and "Forgot password?" (Firebase
  sends the reset email).
- **Stay signed in** — closing the app does not sign you out.
- **Tasks** — add, edit, delete, and tick off. Each task has a title, subject,
  notes, priority (low / medium / high) and a deadline.
- **Live sync** — the list updates by itself, on this phone and on any other
  device signed into the same account.
- **Progress card** — how many tasks are done, due today and overdue.
- **Filter** — All / Pending / Done.
- **Upcoming timeline** — your next tasks *and* the next public holidays in one
  list, sorted by date.
- **Holidays tab** — every public holiday of a year, with a day counter, and
  arrows to look at the previous or next year.
- **Deadline warning** — if the day you pick is a public holiday, the task
  editor says so before you save.
- **Country setting** — choose which country's calendar to use; the choice is
  saved to your account.

---

## Database — Cloud Firestore

Firestore is a NoSQL database: data is kept in **documents**, and documents are
grouped into **collections**.

```
users/{uid}                     the profile   { name, email, countryCode, createdAt }
users/{uid}/tasks/{taskId}      one task      { title, dueDate, subject, notes, priority, isDone }
```

Keeping the tasks **inside** the user's own document means the security rule is
just "your uid must match", and no user can ever read another user's tasks.
The rules are in [`firestore.rules`](firestore.rules).

Reading is done with `snapshots()`, which is a **Stream**: Firestore pushes a
new list every time a document changes, and `StreamBuilder` redraws the list.
That is why nothing in the app ever calls "refresh" after saving.

All the Firestore code is in one place: `lib/services/task_service.dart`.

---

## API — Nager.Date public holidays

- `GET https://date.nager.at/api/v3/PublicHolidays/{year}/{countryCode}`
- `GET https://date.nager.at/api/v3/AvailableCountries`

A real, public, live API. It needs **no API key**, so there is no secret in
this repository.

Example of one element of the response:

```json
{
  "date": "2026-03-21",
  "localName": "Nowruz",
  "name": "Nowruz",
  "countryCode": "IQ",
  "global": true
}
```

What the app does with it (`lib/services/holiday_api.dart`):

1. builds the URL,
2. `await http.get(url)` — asynchronous, so the screen never freezes,
3. checks `response.statusCode` (200 = OK, 404 = unknown country),
4. `jsonDecode(response.body)` turns the JSON array into a **List of Map**,
5. `Holiday.fromJson(...)` turns each Map into a real object.

The result is not just printed. It is used in three places: the Holidays tab,
the Upcoming timeline, and the holiday warning in the task editor.

---

## Object oriented programming

The four principles, and where each one actually is in the code:

| Principle | Where | What it does |
|---|---|---|
| **Abstraction** | `PlannerEntry` (`lib/models/planner_entry.dart`) | An `abstract class` that says a planner entry is "a title on a date". It cannot be created directly. The service classes are abstraction too: a screen calls `authService.login(...)` and never touches `FirebaseAuth` itself. |
| **Inheritance** | `Task extends PlannerEntry`, `Holiday extends PlannerEntry` | `id`, `title`, `date`, `daysLeft`, `relativeDate` and `formattedDate` are written once in the parent and reused by both children. |
| **Polymorphism** | `subtitle`, `icon`, `color` | These are abstract in the parent and `@override`-ridden in each child. `EntryTile` just writes `entry.icon` — Dart picks Task's version or Holiday's version at run time. |
| **Encapsulation** | `Task._isDone` | The underscore makes the field private. Outside code can only read it through the `isDone` getter and change it through `markDone()` / `reopen()`. The services do the same with `_auth` and `_db`. |

The payoff is the **Upcoming** screen: tasks come from a database, holidays come
from an HTTP response, but both are `PlannerEntry` objects, so they go into one
`List<PlannerEntry>`, use one sort, and are drawn by one widget — with no
`if (item is Task)` anywhere.

---

## How the data flows

**Starting the app**
`main()` → `Firebase.initializeApp()` → `AuthGate`. `AuthGate` listens to
`authStateChanges()`. If it gets a `User`, it shows `HomeScreen`; if it gets
`null`, it shows `LoginScreen`. Nothing else in the app decides this, which is
why `login_screen.dart` has no `Navigator.push` to the home screen and
`profile_screen.dart` has none after sign out.

**Adding a task**
`AddTaskScreen` reads the controllers → builds a `Task` object →
`taskService.addTask(task)` → `task.toMap()` → `collection.add(map)` →
Firestore stores the document → the `snapshots()` stream fires →
`StreamBuilder` in `TasksScreen` rebuilds → `Task.fromFirestore(...)` turns the
document back into an object → `EntryTile` draws it.

**Loading the holidays**
`HomeScreen.initState()` → `getProfileOnce()` reads `countryCode` from
Firestore → `holidayApi.fetchHolidays(year, code)` → `http.get` →
`jsonDecode` → a list of `Holiday` objects → `setState` → the list is handed
down to `UpcomingScreen`, `HolidaysScreen` and `AddTaskScreen`.

**The deadline warning**
`AddTaskScreen.build()` calls `_holidayOnDueDate()`, which loops through that
same list and calls `holiday.fallsOn(_dueDate)`. If one matches, the purple
box is added to the widget tree; if not, it is never built.

---

## Project structure

```
lib/
  main.dart                     starts Firebase, holds AuthGate
  firebase_options.dart         generated by flutterfire configure
  models/
    planner_entry.dart          abstract parent class
    task.dart                   extends PlannerEntry, maps to/from Firestore
    holiday.dart                extends PlannerEntry, built from JSON
    country.dart                one row of the country dropdown
  services/
    auth_service.dart           Firebase Authentication
    task_service.dart           Cloud Firestore
    holiday_api.dart            the HTTP calls
  screens/
    login_screen.dart
    register_screen.dart
    home_screen.dart            bottom bar + the shared holiday list
    upcoming_screen.dart        tasks + holidays in one timeline
    tasks_screen.dart           the task list, progress and filter
    add_task_screen.dart        add and edit in one screen
    holidays_screen.dart        the API results
    profile_screen.dart         stats, country setting, sign out
  widgets/
    entry_tile.dart             one row, works for any PlannerEntry
    status_view.dart            loading / error / empty states
test/
  widget_test.dart              unit tests for the models
firestore.rules                 who may read and write
```

---

## Running the app

`lib/firebase_options.dart` is **not in this repository** — it is listed in
`.gitignore`, because it holds the settings of one particular Firebase
project. You have to create it before the app will compile:

```bash
flutter pub get
cp lib/firebase_options.example.dart lib/firebase_options.dart
```

On Windows PowerShell use `Copy-Item` instead of `cp`. Then open the copy and
replace `YOUR_API_KEY`, `YOUR_APP_ID`, `YOUR_MESSAGING_SENDER_ID` and
`YOUR_PROJECT_ID` with the values from your own project (Firebase console →
Project settings → Your apps → Web app → Config), and run:

```bash
flutter run -d chrome
```

Sections 2 to 6 below explain how to create that Firebase project, enable
Email/Password sign-in and publish the database rules. Running
`flutterfire configure` writes `lib/firebase_options.dart` for you and also
adds the Android and iOS entries, which the example file does not carry.

### 1. Requirements

Flutter (3.27 or newer), Node.js 20+, and a Google account.

```bash
flutter --version
node --version
```

### 2. Install the command line tools (once per computer)

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

### 3. Create a Firebase project and connect it

```bash
firebase projects:create studyplanner-<something-unique> --display-name "Study Planner"

cd final_project_mobile
flutter pub get
flutterfire configure --project=studyplanner-<something-unique>
```

Pick **android** (and **ios** on a Mac) when it asks. This overwrites
`lib/firebase_options.dart` with your own project's settings — until you do
this, the app starts and then tells you Firebase is not configured.

### 4. Turn on Email/Password sign-in

```bash
firebase init auth --project studyplanner-<something-unique>
firebase deploy --only auth --project studyplanner-<something-unique>
```

Or in the Firebase Console: **Authentication → Sign-in method → Email/Password → Enable**.

### 5. Create the database and upload the rules

```bash
firebase init firestore --project studyplanner-<something-unique>
```

Choose a location (it cannot be changed later). Keep the `firestore.rules` file
from this repository, then:

```bash
firebase deploy --only firestore:rules --project studyplanner-<something-unique>
```

### 6. Run

```bash
flutter run
```

Run the model tests with:

```bash
flutter test
```

---

## A note on keys

The holiday API needs no key at all.

`firebase_options.dart` and `google-services.json` hold Firebase **client**
identifiers. Google publishes these inside every shipped app, so they are not
secrets — the account is protected by the Firestore security rules on the
server, not by hiding those files. No password, private key or service-account
file is in this repository.

---

## Known limits

- Firestore caches data offline, but a holiday list that was never downloaded
  is not available without internet.
- The holiday warning only checks the year that is currently loaded.
- Deadlines are whole days; there is no time of day and no notification.
