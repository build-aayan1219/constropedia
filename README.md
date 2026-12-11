<div align="center">

<img src="assets/images/constropedia_logo.jpg" alt="Constropedia logo" width="160">

# Constropedia

**Construction Knowledge, Simplified.**

A construction education encyclopedia, interactive quiz platform and concrete mixture data explorer.

Developed in collaboration with **Binary and Bricks**.

[![Version](https://img.shields.io/badge/version-1.0.0-F59E0B)](https://github.com/build-aayan1219/constropedia/releases/tag/v1.0.0)
![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

**[Download Android APK](https://github.com/build-aayan1219/constropedia/releases/download/v1.0.0/Constropedia-v1.0.0.apk) · [Release notes](https://github.com/build-aayan1219/constropedia/releases/tag/v1.0.0) · [Getting started](#getting-started)**

</div>

---

## Overview

Constropedia brings construction terminology, engineering concepts and practical learning resources together in a single mobile-friendly application. It combines structured reading, visual references, interactive quizzes and experimental concrete data to support students and construction learners.

| Educational articles | Knowledge categories | Concrete mix records | Automated tests |
| :---: | :---: | :---: | :---: |
| **100** | **5** | **1,030** | **21 passed** |

## Explore the knowledge library

| Category | Learning focus |
| --- | --- |
| Materials | Cement, aggregates, binders and construction materials |
| Structural | Structural elements and engineering concepts |
| Finishing | Surface treatments, finishes and workmanship |
| Site Safety | Safe working practices and hazard awareness |
| Tools & Machinery | Construction equipment and its applications |

## Features

| Feature | Description |
| --- | --- |
| Article reader | Structured articles with images and references |
| Term of the Day | Discover a featured construction term |
| Search and bookmarks | Find topics and save articles to a personal library |
| Category quizzes | Multiple-choice questions, scoring and explanations |
| Learning progress | Review quiz history and track learning activity |
| Concrete mixture explorer | Browse 1,030 experimental records, filter data and inspect mixture components |
| Authentication | Email/password, password reset and Google Sign-In |
| Adaptive interface | Material 3 light and dark themes |

## Download and install

**[Constropedia v1.0.0 — Android APK (75 MB)](https://github.com/build-aayan1219/constropedia/releases/download/v1.0.0/Constropedia-v1.0.0.apk)**

1. Download the APK from the GitHub release.
2. Open it on a compatible Android device and permit installation from that source if prompted.
3. Install, launch and sign in or create an account.

An internet connection is required for Firebase-dependent features. This is a debug-signed internal pre-release, not a production-signed Play Store distribution.

<details>
<summary>Release integrity and source details</summary>

| Item | Value |
| --- | --- |
| Version | 1.0.0+1 |
| Release source | `d446715` |
| APK build source | `8d1ac22` |
| SHA-256 | `6c91353593fdef4aa02dc3b3990d39b75ff7295b3da0ad3c44960e1b73e41c7a` |

The tracked source trees of the release and APK build commits were verified to be identical. The published asset checksum matches the backed-up APK.

</details>

## Technology stack

| Layer | Technologies |
| --- | --- |
| Interface | Flutter, Dart, Material 3, Flutter Markdown |
| Authentication | Firebase Authentication, Google Sign-In |
| Database | Cloud Firestore |
| Assets | Bundled images and fonts |
| Data tooling | Node.js, Firebase Admin SDK, XLS/CSV import tools |
| Validation | Flutter analyzer, Flutter tests |

## Architecture

```mermaid
flowchart TD
    UI[Flutter screens and widgets] --> AS[AuthService]
    UI --> FS[FirestoreService]
    AS --> AUTH[Firebase Authentication]
    FS --> DB[(Cloud Firestore)]
    FS --> M[Article and quiz models]
    M --> UI
    UI --> A[Bundled visual assets]
```

```text
constropedia/
├── lib/
│   ├── models/       # Article, mixture and quiz data models
│   ├── screens/      # Application screens
│   ├── services/     # Authentication and data access
│   ├── theme/        # Material 3 themes
│   ├── widgets/      # Reusable UI
│   ├── firebase_options.dart
│   └── main.dart
├── assets/           # Images and fonts
├── Datasets/         # Concrete experimental data
├── tools/            # Content and data import tooling
├── test/             # Automated tests
├── docs/             # Audit and release documentation
├── android/          # Android platform project
├── web/              # Web platform project
└── firestore.rules  # Database access controls
```

## Getting started

Install Flutter with a compatible Dart SDK (project constraint: `^3.12.2`), Git and Chrome. Android builds also require the Android SDK and compatible Java/Gradle tooling.

```bash
git clone https://github.com/build-aayan1219/constropedia.git
cd constropedia
flutter pub get
flutter run -d chrome
```

For Android, connect an authorized device or start an emulator and use `flutter devices` followed by `flutter run -d <device-id>`.

The repository includes Firebase client configuration. For a separate deployment, configure your own Firebase project, authentication providers and Firestore data. Never commit Admin SDK credentials, private keys or signing keystores.

### Validation and builds

```bash
flutter analyze
flutter test
flutter build web
flutter build apk --release
```

For architecture-specific Android packages, use `flutter build apk --release --split-per-abi`. Production distribution requires a dedicated release signing configuration.

## Data and security

The concrete mixture explorer uses experimental data maintained in [Datasets](Datasets/) and [import tooling](tools/firebase_import/). Records include mixture ingredients, curing age and compressive strength in MPa. Image provenance is maintained in the [image manifest](tools/content_pipeline/image_manifest.json).

[Firestore rules](firestore.rules) restrict private profile and bookmark access to the authenticated owner, allow owner-only quiz history reads and validated creates, and disable client writes to articles, mixture records and quiz questions. Profile writes use a field allowlist.

## Release verification

| Check | v1.0.0 result |
| --- | --- |
| Static analysis | No issues reported |
| Automated tests | 21/21 passed |
| Web build | Successful |
| Android release build | Successful |
| Android installation | Successful |
| Published APK checksum | Matched |

See the [security audit](docs/security_audit_report.md) and [release report](docs/final_release_report.md) for historical audit details. The release report predates the successful Android build on a separate machine.

## Known limitations

- Quiz scores are calculated client-side, not independently graded by a trusted server.
- Educational content awaits professional expert review and is not a substitute for engineering design or site-specific safety guidance.
- Some supplementary laboratory dataset links have known availability limitations.
- The internal APK uses debug signing. Wider distribution requires production signing and appropriate security review.

## Project status and contributors

Version 1.0.0 is frozen for internal distribution. Future changes are limited to essential fixes, security updates and compatibility maintenance.

Thanks to the [project contributors](https://github.com/build-aayan1219/constropedia/graphs/contributors) and Binary and Bricks for their collaboration.

---

<div align="center">

**Constropedia — Construction Knowledge, Simplified.**

[Repository](https://github.com/build-aayan1219/constropedia) · [Releases](https://github.com/build-aayan1219/constropedia/releases) · [Issues](https://github.com/build-aayan1219/constropedia/issues)

</div>
