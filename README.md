<div align="center">
<img src="docs/showcase/logo.webp" width="240" alt="Original Constropedia logo">

# Constropedia

**Construction Knowledge, Simplified.**

<img src="https://readme-typing-svg.demolab.com?font=Inter&weight=600&size=20&pause=1800&color=B78B25&center=true&vCenter=true&width=440&lines=Explore+construction+knowledge;Learn.+Practice.+Build.;Your+construction+learning+companion" alt="Explore. Learn. Build.">

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black) ![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

[![Download APK](https://img.shields.io/badge/Download_Android_APK-v1.0.0-B78B25?style=for-the-badge&logo=android&logoColor=white)](https://github.com/build-aayan1219/constropedia/releases/download/v1.0.0/Constropedia-v1.0.0.apk)

[Showcase](#application-showcase) · [Features](#features) · [Setup](#getting-started) · [Release](https://github.com/build-aayan1219/constropedia/releases/tag/v1.0.0)
</div>

---

Constropedia is a Flutter and Firebase construction education application developed in collaboration with **Binary and Bricks**, bringing structured reading, quizzes and experimental concrete data into one learning experience.

| Articles | Categories | Laboratory records | Automated tests |
| :---: | :---: | :---: | :---: |
| **100** | **5** | **1,030** | **21 passed** |

## Application showcase

<div align="center">
<table><tr><th>Home</th><th>Categories</th><th>Quiz</th></tr><tr><td><img src="docs/showcase/home.png" width="230" alt="Home"></td><td><img src="docs/showcase/categories.png" width="230" alt="Categories"></td><td><img src="docs/showcase/quiz.png" width="230" alt="Quiz"></td></tr></table>
<table><tr><th>Profile</th><th>Learning progress</th></tr><tr><td><img src="docs/showcase/profile.png" width="230" alt="Profile"></td><td><img src="docs/showcase/progress.png" width="230" alt="Learning progress"></td></tr></table>
</div>

*Actual application screenshots; personal account details masked.*

## Features

- 100 illustrated articles across Materials, Structural, Finishing, Site Safety, and Tools & Machinery.
- Search, bookmarks and Term of the Day.
- Category quizzes with ten questions per category, scoring and history.
- Learning statistics and category performance.
- Concrete mixture explorer with 1,030 experimental records.
- Firebase authentication, Google Sign-In and light/dark themes.

## Architecture

```mermaid
flowchart LR
 UI[Flutter UI] --> AS[AuthService] --> AUTH[Firebase Auth]
 UI --> FS[FirestoreService] --> DB[(Cloud Firestore)]
 FS --> M[Data models] --> UI
```

## Getting started

Install Flutter, Git and Chrome; Android development also requires the Android SDK and compatible Java tooling.

```bash
git clone https://github.com/build-aayan1219/constropedia.git
cd constropedia
flutter pub get
flutter run -d chrome
```

For a separate deployment configure your own Firebase project and data. Never commit private keys or signing credentials.

```bash
flutter analyze
flutter test
flutter build web
flutter build apk --release
```

## Project structure

`lib/models` — data models · `lib/screens` — screens · `lib/services` — Firebase access · `lib/widgets` — reusable UI · `lib/theme` — themes · `assets` — bundled assets · `Datasets` — experimental data · `tools` — import tooling · `docs` — documentation.

## Release and verification

Version 1.0.0 is an internal pre-release. Download the 75 MB APK, allow installation from the selected source if prompted, install and sign in. Firebase-dependent features require internet access.

| Check | v1.0.0 result |
| --- | --- |
| Analyzer | No issues reported |
| Automated tests | 21/21 passed |
| Web and Android release builds | Successful |
| Android installation | Successful |
| Published APK checksum | Matched |
| Release / APK build commits | `d446715` / `8d1ac22` |

SHA-256: `6c91353593fdef4aa02dc3b3990d39b75ff7295b3da0ad3c44960e1b73e41c7a`

See [security audit](docs/security_audit_report.md), [release report](docs/final_release_report.md), [Firestore rules](firestore.rules) and [image provenance](tools/content_pipeline/image_manifest.json). The historical release report predates the successful Android build.

## Known limitations

Quiz scores are client-side; educational content awaits expert review; some supplementary dataset links have availability limitations. The APK is debug-signed and not intended for production distribution. Educational material is not a substitute for professional engineering or safety guidance.

## Contributors and status

Thanks to the [project contributors](https://github.com/build-aayan1219/constropedia/graphs/contributors) and Binary and Bricks. Active development is frozen; essential maintenance only.

---
<div align="center"><b>Constropedia — Construction Knowledge, Simplified.</b></div>
