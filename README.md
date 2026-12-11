# Constropedia

**Constropedia** is a cross-platform construction knowledge encyclopedia, interactive engineering quiz platform, and concrete mixture analytics explorer built with **Flutter**, **Dart**, and **Google Firebase**, developed in collaboration with **Binary and Bricks**.

---

## Features

- **5 Construction Knowledge Categories**: *Materials*, *Structural*, *Finishing*, *Site Safety*, and *Tools & Machinery*.
- **Rich Article Reader & Term of the Day**: Structured engineering articles with visual assets, descriptions, and daily featured terms.
- **Concrete Mixture Analytics Explorer**: Paginated browsing (`20` records/page) across **1,030 empirical concrete mix records** (`Datasets/Concrete_Data.xls` & `tools/firebase_import/dataset.csv`) with component-level breakdowns (cement, blast furnace slag, fly ash, water, superplasticizer, coarse/fine aggregates, curing age, and compressive strength in MPa).
- **Interactive Category Quizzes & Learning Progress**: Category-wise MCQs with live scoring, option-level explanations, quiz history, and progress tracking.
- **Search & Personal Bookmarks**: Real-time keyword search and user-scoped bookmarks synced to Cloud Firestore.
- **Authentication & Themes**: Email/Password, password reset, Google Sign-In, and Light/Dark Material 3 themes.

---

## Technology Stack

- **Frontend:** Flutter (Dart `^3.12.2`), Material 3 (`lib/theme/app_theme.dart`)
- **Backend / Cloud:** Firebase Core (`^5.2.0`), Firebase Auth (`^7.1.0`), Cloud Firestore (`^7.2.0`), Firebase Storage (`^14.1.0`), Google Sign-In (`^7.2.0`)
- **Data Pipeline:** Node.js (`tools/firebase_import/import_dataset.js`, `xlsx`, `firebase-admin`)

---

## Project Architecture

```text
lib/
├── main.dart                     # App entrypoint & Material 3 theme
├── firebase_options.dart         # Platform Firebase configuration
├── models/                       # Article, ConcreteMixtureRecord, QuizQuestionModel
├── services/                     # AuthService, FirestoreService
├── screens/                      # Login, Signup, Home, Category, Article, MixtureData, Search, Bookmarks, Quiz, QuizHistory, Profile
├── theme/                        # Light & Dark Material 3 theme definitions
└── widgets/                      # Reusable UI components (CategoryCard, AppUI)
```

---

## Setup & Execution

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run static analysis & tests:**
   ```bash
   flutter analyze --no-fatal-infos
   flutter test
   ```
3. **Run the app:**
   ```bash
   flutter run -d chrome
   ```
4. **Build for Web / Android:**
   ```bash
   flutter build web
   flutter build apk --release
   ```

---

## Security & Known Limitations

- **Firestore Security Rules (`firestore.rules`):**
  - `users/{userId}`: Owner-only read/write with field allowlisting (`name`, `email`, `photoUrl`, `avatarId`, `createdAt`).
  - `users/{userId}/bookmarks` & `users/{userId}/quizHistory`: Owner-only access with score range validation on `quizHistory` creation.
  - `articles`, `mixtureData`, `quizQuestions`: Public read, client writes disabled (`allow write: if false`).
- **Known Limitations:**
  - Quiz scores are computed client-side before saving to `quizHistory` (no Cloud Functions backend grading).
  - Android `release` build in `android/app/build.gradle.kts` uses debug signing until a production keystore is configured.
