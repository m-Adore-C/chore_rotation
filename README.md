<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/poster-dark.png">
    <img src="assets/poster.png" alt="Chore Rotation project poster" width="100%">
  </picture>
</p>

<p align="center">
  <img src="assets/banner.svg" alt="Chore Rotation. Fair chores. Every week." width="100%">
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black">
  <img alt="Provider" src="https://img.shields.io/badge/State-Provider-7C4DFF?style=for-the-badge">
  <img alt="Figma" src="https://img.shields.io/badge/Design-Figma-F24E1E?style=for-the-badge&logo=figma&logoColor=white">
  <img alt="Platform" src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=black">
</p>

<p align="center">
  <b>Less "whose turn?" More "all done."</b><br>
  A shared-house duty manager that splits chores fairly by points, rotates them every week,
  and keeps the whole house in sync in real time.
</p>

<p align="center">
  <a href="https://github.com/m-Adore-C/chore_rotation/releases/latest"><b>⬇ Download the APK</b></a>
  &nbsp;•&nbsp;
  <a href="https://youtu.be/YOUR_VIDEO_ID"><b>▶ Watch the demo</b></a>
  &nbsp;•&nbsp;
  <a href="#getting-started"><b>🛠 Run it yourself</b></a>
</p>

---

## ▶ Demo video

<p align="center">
  <a href="https://youtu.be/YOUR_VIDEO_ID">
    <img src="https://img.youtube.com/vi/YOUR_VIDEO_ID/maxresdefault.jpg" alt="Watch the Chore Rotation demo on YouTube" width="720">
  </a>
</p>

A full walkthrough of how to get around the app. Tap a time to jump straight there.

| Time | What you'll see |
|---|---|
| [0:00](https://youtu.be/YOUR_VIDEO_ID?t=0) | Sign up with validation errors, then a valid account |
| [0:25](https://youtu.be/YOUR_VIDEO_ID?t=25) | Create a house and get its 6-character invite code |
| [0:50](https://youtu.be/YOUR_VIDEO_ID?t=50) | A second phone joins: wrong code first, then the right one |
| [1:15](https://youtu.be/YOUR_VIDEO_ID?t=75) | **Duties** tab: add recurring duties, shuffle the week |
| [1:50](https://youtu.be/YOUR_VIDEO_ID?t=110) | **Home** tab: mark a duty done and watch both phones update live |
| [2:15](https://youtu.be/YOUR_VIDEO_ID?t=135) | **Ranks** tab: the weekly leaderboard |
| [2:35](https://youtu.be/YOUR_VIDEO_ID?t=155) | **Manage** tab: all houses at a glance, who needs a check-in |
| [3:00](https://youtu.be/YOUR_VIDEO_ID?t=180) | Dark mode, leaving a house, offline error and Retry |

---

## ✨ Highlights

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>⚖️ Fair by points, not by count</h3>
      Workload is balanced using <b>duty points</b>, so someone doesn't end up with all the heavy jobs.
      Duties rotate week to week, and new members are included in the next shuffle.
    </td>
    <td width="50%" valign="top">
      <h3>⚡ Live across every phone</h3>
      Firestore snapshot streams feed the app, so a tick on one phone shows up on every other
      phone in the house instantly. No pull-to-refresh anywhere.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>🏠 Houses, codes and roles</h3>
      Create a house, share its unique 6-character code, and let people join. Roles are per house:
      manage one, be a member of another, and switch between them in a tap.
    </td>
    <td valign="top">
      <h3>🔐 Locked down on the server</h3>
      Firestore Security Rules decide who can read, join, leave or change anything.
      Only house members see a house, and only its manager can create or delete duties.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>🧭 Manager view across houses</h3>
      One screen shows every house's progress with <i>on track</i> and <i>falling behind</i> status,
      plus a list of members who haven't completed anything yet.
    </td>
    <td valign="top">
      <h3>🌗 Light and dark mode</h3>
      A hand-built neo-brutalist theme with a System / Light / Dark switch that remembers your choice.
      Bright cards keep dark text in both themes.
    </td>
  </tr>
</table>

Plus: validated forms with clear messages, loading / error + Retry / empty states on every screen,
leaving a house with automatic **fair reassignment** of unfinished duties, and completed duties that never move.

---

## 📱 Screenshots

<table>
  <tr>
    <td align="center" width="33%"><img src="assets/screens/01-welcome.png" alt="Create or join a house" width="240"><br><sub><b>Create or join</b><br>a house with a 6-character code</sub></td>
    <td align="center" width="33%"><img src="assets/screens/02-home.png" alt="Home dashboard" width="240"><br><sub><b>Home</b><br>team progress, your points and rank</sub></td>
    <td align="center" width="33%"><img src="assets/screens/03-duties.png" alt="Weekly duty rota" width="240"><br><sub><b>Duties</b><br>the weekly rota, Everyone and Mine</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="assets/screens/04-ranks.png" alt="Weekly leaderboard" width="240"><br><sub><b>Ranks</b><br>bragging rights, fresh every week</sub></td>
    <td align="center"><img src="assets/screens/05-manage.png" alt="Manager overview across houses" width="240"><br><sub><b>Manage</b><br>every house in one view</sub></td>
    <td align="center"><img src="assets/screens/06-dark-mode.png" alt="Dark mode" width="240"><br><sub><b>Dark mode</b><br>same look, easy on the eyes</sub></td>
  </tr>
</table>

---

## 🎨 Design: Figma first

Every screen was designed in Figma **before** any code was written, in both light and dark.
👉 [**Open the Figma file**](https://www.figma.com/design/bD0fTbMduG9ffc2C8NeoWS/Mobile-project--chore-rotation?m=auto&t=sLYFng1GgCxcoHYE-1)

<table>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/figma/welcome-dark.png">
        <img src="assets/figma/welcome-light.png" alt="Welcome screen design" width="240">
      </picture>
      <br><sub><b>Welcome aboard</b><br>create or join a house</sub>
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/figma/home-dark.png">
        <img src="assets/figma/home-light.png" alt="Home screen design" width="240">
      </picture>
      <br><sub><b>Your house</b><br>team effort, points and rank</sub>
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/figma/rota-dark.png">
        <img src="assets/figma/rota-light.png" alt="Weekly rota design" width="240">
      </picture>
      <br><sub><b>Weekly rota</b><br>the duty shuffle</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/figma/rankings-dark.png">
        <img src="assets/figma/rankings-light.png" alt="Weekly rankings design" width="240">
      </picture>
      <br><sub><b>Weekly rankings</b><br>big house energy</sub>
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/figma/manager-dark.png">
        <img src="assets/figma/manager-light.png" alt="Manager overview design" width="240">
      </picture>
      <br><sub><b>Manager overview</b><br>every house in one view</sub>
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="assets/figma/photo-proof-dark.png">
        <img src="assets/figma/photo-proof-light.png" alt="Photo proof design" width="240">
      </picture>
      <br><sub><b>Photo proof</b><br>planned for a future version</sub>
    </td>
  </tr>
</table>

<sub>Tip: switch your GitHub theme between light and dark and the designs above swap with it.</sub>

### Design language

Thick outlines, hard offset shadows, big friendly headings and flat colour blocks.
The five bright card colours stay the same in both themes, with dark text on top,
while the background and plain cards flip.

| | Light | Dark |
|---|---|---|
| Page background | ![#FFF9ED](https://img.shields.io/badge/-%20%20%20%20-FFF9ED?style=flat-square) `#FFF9ED` | ![#15151E](https://img.shields.io/badge/-%20%20%20%20-15151E?style=flat-square) `#15151E` |
| Cards and inputs | ![#FFFFFF](https://img.shields.io/badge/-%20%20%20%20-FFFFFF?style=flat-square) `#FFFFFF` | ![#22222E](https://img.shields.io/badge/-%20%20%20%20-22222E?style=flat-square) `#22222E` |
| Text and outlines | ![#25252B](https://img.shields.io/badge/-%20%20%20%20-25252B?style=flat-square) `#25252B` | ![#FFF7EA](https://img.shields.io/badge/-%20%20%20%20-FFF7EA?style=flat-square) `#FFF7EA` |

| Accent | Colour | Used for |
|---|---|---|
| Yellow | ![#FFCF43](https://img.shields.io/badge/-%20%20%20%20-FFCF43?style=flat-square) `#FFCF43` | Team progress, active tab, top rank |
| Coral | ![#FF6B52](https://img.shields.io/badge/-%20%20%20%20-FF6B52?style=flat-square) `#FF6B52` | Main actions, falling behind |
| Sky | ![#83CFFA](https://img.shields.io/badge/-%20%20%20%20-83CFFA?style=flat-square) `#83CFFA` | Overview, third place |
| Mint | ![#B7E4BE](https://img.shields.io/badge/-%20%20%20%20-B7E4BE?style=flat-square) `#B7E4BE` | On track, your share |
| Lilac | ![#C7B6F6](https://img.shields.io/badge/-%20%20%20%20-C7B6F6?style=flat-square) `#C7B6F6` | Points, rank, check-ins |

---

## 🧰 Tech stack

| Layer | Choice | Why |
|---|---|---|
| UI | **Flutter** + **Dart** | One codebase, smooth custom-styled widgets |
| State | **Provider** (`ChangeNotifier`) | Simple, testable, app-wide shared state |
| Auth | **Firebase Authentication** | Email and password, persistent sessions |
| Database | **Cloud Firestore** | Real-time streams and offline cache |
| Security | **Firestore Security Rules** | Access is decided on the server, never trusted to the client |
| Local storage | **shared_preferences** | Remembers the theme choice |
| Design | **Figma** | Every screen designed up front |

---

## 🏗️ Architecture

Four clean layers, and only one of them knows Firebase exists.

```mermaid
flowchart LR
    UI["Screens<br/>(widgets)"] -- "watch / read" --> S["State<br/>AuthState · HouseState · ThemeState"]
    S -- "calls" --> R["Repository<br/>HouseRepository"]
    R -- "streams + writes" --> F[("Cloud Firestore")]
    A["Firebase Auth"] --> S
    F -. "live snapshots" .-> R
    R -. "Stream&lt;List&gt;" .-> S
    S -. "notifyListeners()" .-> UI
```

```
lib/
├── main.dart                 app entry, AuthGate, HouseGate
├── theme.dart                palette, light + dark theme, shared widgets
├── utils.dart                validators, week helpers
├── models/models.dart        House, Duty
├── repository/repository.dart  the ONLY file that imports cloud_firestore
├── state/
│   ├── auth_state.dart       signed-in user
│   ├── house_state.dart      houses, duties, fairness, rankings
│   └── theme_state.dart      System / Light / Dark
└── screens/
    ├── login_screen.dart     welcome_screen.dart   house_switcher.dart
    └── shell.dart  home_tab.dart  duties_tab.dart  ranks_tab.dart  manage_tab.dart
```

`setState` is only used for tiny local things (the tab index, the Everyone / Mine toggle, password visibility).
Everything shared lives in Provider.

---

## ⚖️ How the fair rota works

When the manager taps **Shuffle the week**:

1. Sort duties from the **highest points to the lowest**.
2. Give each one to the member with the **fewest assigned points so far**.
3. If someone did the same duty last week, they get a small **+0.5 penalty**, so ties rotate instead of repeating.

**Example:** four duties for three housemates.

| Duty | Points | Goes to | Why |
|---|---|---|---|
| Cook dinner | 30 | Maya | everyone starts at 0 |
| Clean the kitchen | 20 | Jamie | Maya already has 30 |
| Refill water | 10 | Noah | Noah has 0 |
| Take out the trash | 10 | Noah | Noah has 10, Jamie 20, Maya 30 |

Result: **Maya 30 · Jamie 20 · Noah 20 points**, balanced by effort rather than number of jobs.

When someone **leaves**, only their *unfinished* duties are shared out among the remaining members
by the same rule. Completed duties never move, so the history stays honest.

**Ranking:** points from completed duties, then number of completed duties, then name (a consistent tie-break).

---

## 🗄️ Data model and security

```mermaid
erDiagram
    HOUSE ||--o{ DUTY : has
    HOUSE {
        string name
        string type
        string code
        string managerId
        list memberIds
        map members
    }
    DUTY {
        string name
        int points
        string repeat
        string assigneeId
        bool done
    }
    HOUSECODE {
        string houseId
        string managerId
    }
```

| Rule | Who can do it |
|---|---|
| Read a house or its duties | Members of that house only |
| Create a house | Any signed-in user (becomes its only member and manager) |
| Join or leave | A user can add or remove **only themselves** |
| Create or delete duties | The house manager |
| Mark a duty done | Any member of the house |
| Look up a join code | Any signed-in user, one code at a time (no listing) |

The full rules are in [`firestore.rules`](firestore.rules).

---

## ✅ Requirements checklist

| Requirement | Where it lives |
|---|---|
| Sign up, log in, log out, users only see their own data | `AuthState`, `LoginScreen`, `firestore.rules` |
| Data in the cloud with create, view, edit, delete | `HouseRepository` (houses, duties) |
| Live updates without a manual refresh | Firestore `snapshots()` streams in `HouseState` |
| Validated input | `utils.dart` validators on every form (email format, required fields, numeric ranges) |
| Loading, error with Retry, and empty states | `HouseGate`, `ErrorRetry`, `EmptyNote` |
| State management with Provider | `AuthState`, `HouseState`, `ThemeState` |
| Own design, made in Figma first | [Figma file](https://www.figma.com/design/bD0fTbMduG9ffc2C8NeoWS/Mobile-project--chore-rotation?m=auto&t=sLYFng1GgCxcoHYE-1) |
| APK and GitHub repo with real commits | [Latest release](https://github.com/m-Adore-C/chore_rotation/releases/latest) |

---

## 🚀 Getting started

**You'll need:** Flutter SDK, Android Studio (or VS Code), and a free [Firebase](https://console.firebase.google.com) account.

```bash
# 1. Clone and install
git clone https://github.com/m-Adore-C/chore_rotation.git
cd chore_rotation
flutter pub get

# 2. Connect your own Firebase project
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure

# 3. Run
flutter run
```

In the Firebase console:

1. **Authentication → Sign-in method →** enable **Email/Password**.
2. **Firestore Database →** create a database.
3. **Firestore → Rules →** paste in [`firestore.rules`](firestore.rules) and **Publish**.

On Android, make sure `minSdk` is **23** or higher in `android/app/build.gradle`.

**Build the APK:**

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧪 Try the full journey

1. Phone A signs up and **creates a house**. Copy its invite code.
2. Phone B signs up, tries a **wrong code** (see the error), then the right one.
3. On A, add a few **duties** with different points and tap **Shuffle the week**.
4. B marks a duty done. Watch A's progress, points and **ranks update live**.
5. Open **Manage** to see every house, then switch to **Dark** under *Appearance*.
6. B leaves the house from **Manage**. Their unfinished duties are re-shared with A.

---

## 🛣️ What's next

- [ ] Photo proof for completed duties, with a 24-hour dispute window
- [ ] Nudges and push notifications for members who are falling behind
- [ ] Weekly history and long-term leaderboards
- [ ] Transfer the manager role

---

<p align="center">
  Built with Flutter, Firebase, and a lot of arguing about whose turn it was.<br>
  <b>Mugisha Adore Christian</b> · <a href="https://github.com/m-Adore-C">@m-Adore-C</a>
</p>
