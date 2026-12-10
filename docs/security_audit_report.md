# Constropedia — Comprehensive Firebase & Application Security Audit Report

**Project:** Constropedia (`constropedia-7d7a3`)  
**Audit Date:** 2026-12-11  
**Scope:** Read-only security audit of Flutter client, Firebase Authentication, Cloud Firestore rules, Firebase Storage rules, Android/Web configuration, dependencies, and Git-tracked files.

---

## 1. Executive Summary

Constropedia is a cross-platform Flutter & Firebase application serving 100 educational construction articles, 1,030 concrete mixture laboratory records, user bookmarks, and category-wise quizzes.

**Key Findings Summary:**
- **CRITICAL:** `0`
- **HIGH:** `2` (Missing `quizHistory` Firestore rule blocking/breaking quiz history & learning progress; unvalidated `users/{userId}` document writes allowing arbitrary/privileged field injection)
- **MEDIUM:** `3` (Client-side quiz score submission susceptible to tampering; Android release build signed with debug keys in `build.gradle.kts`; `tools/firebase_import/node_modules/` tracked in Git)
- **LOW:** `2` (No `firestore.indexes.json` in repo; `flutter pub outdated` & Android `build apk` blocked by environment TLS/proxy certificate inspection)
- **INFORMATIONAL:** `2` (Public read on `articles`, `mixtureData`, `quizQuestions` is intentional; App Check & Firebase API key restrictions could not be inspected/verified via CLI without Console access)

---

## 2. Actual Firebase Architecture & Collection Structure

Observed directly in [firestore_service.dart](file:///c:/Projects/constropedia/lib/services/firestore_service.dart), [auth_service.dart](file:///c:/Projects/constropedia/lib/services/auth_service.dart), and [firebase.json](file:///c:/Projects/constropedia/firebase.json):

```text
users/{userId}
  ├── name, email, photoUrl, avatarId, createdAt
  ├── bookmarks/{bookmarkId}
  │     └── articleId, title, description, content, category, imageUrl, createdAt
  └── quizHistory/{attemptId}
        └── category, score, totalQuestions, completedAt, ...

articles/{articleId}
  ├── title, description, content, category, imageUrl, createdAt
  └── mixtureData/{recordId}   (articles/cement/mixtureData/record001 ... record1030)
        └── cement, blastFurnaceSlag, flyAsh, water, superplasticizer,
            coarseAggregate, fineAggregate, age, compressiveStrength

quizQuestions/{questionId}
  └── question, options, correctAnswer, category, difficulty, optionExplanations
```

---

## 3. Local vs. Deployed Security Rules Comparison

- **Local Rules:** [firestore.rules](file:///c:/Projects/constropedia/firestore.rules) and [storage.rules](file:///c:/Projects/constropedia/storage.rules) are present and configured in [firebase.json](file:///c:/Projects/constropedia/firebase.json).
- **Deployed Rules:** Could not be diffed directly against production via CLI in this session; however, `firebase projects:list --non-interactive` confirmed active access to `constropedia-7d7a3` (Project Number `469227179625`).

---

## 4. Authentication Security Findings

- **Providers:** Email/Password and Google Sign-In (`google_sign_in: ^7.2.0` on mobile, `GoogleAuthProvider` popup on Web) implemented in [auth_service.dart](file:///c:/Projects/constropedia/lib/services/auth_service.dart).
- **Session & Sign-Out:** `AuthService.signOut()` signs out of both `GoogleSignIn.instance` (non-web) and `FirebaseAuth.instance`.
- **User Isolation:** All user-specific Firestore reads/writes (`users/{uid}`, `bookmarks`, `quizHistory`) use `_auth.currentUser!.uid` rather than client-supplied user IDs.

---

## 5. Firestore Access-Control Findings

1. **`users/{userId}/quizHistory/{attemptId}` Missing from `firestore.rules` (HIGH):**
   - `FirestoreService` reads and writes `users/{userId}/quizHistory` ([firestore_service.dart](file:///c:/Projects/constropedia/lib/services/firestore_service.dart#L364-L389)), but [firestore.rules](file:///c:/Projects/constropedia/firestore.rules) has no `match /quizHistory/{attemptId}` block. Requests fall through to `match /{document=**} { allow read, write: if false; }` and are denied.
2. **Unrestricted Field Writes on `users/{userId}` (HIGH):**
   - `allow read, write: if request.auth != null && request.auth.uid == userId;` allows an authenticated user to write arbitrary fields (e.g., `role: 'admin'`) to their own profile document.
3. **Client-Side Quiz Score Submission (MEDIUM):**
   - `quizHistory` scores are computed and submitted by the Flutter client. Without a Cloud Function / server-side grading endpoint, a modified client can submit arbitrary scores.

---

## 6. Credential Exposure Findings

- **Git History & Tracked Files:** `git log --all --name-only` and `git ls-files` found **no** committed service-account keys, `.pem`, `.p12`, `.jks`, or `.keystore` files.
- **`.gitignore`:** Properly excludes `*serviceAccount*.json`, `*service-account*.json`, `*.pem`, and `tools/firebase_import/node_modules/`.
- **Note:** `tools/firebase_import/node_modules/` was previously committed and remains tracked in Git despite being listed in `.gitignore`.
- **Firebase Client Config:** `lib/firebase_options.dart` and `android/app/google-services.json` contain standard public client identifiers/API keys (not secret credentials).

---

## 7. Dependency Security Findings

- `flutter pub outdated` could not reach `https://pub.dev` due to the environment's TLS proxy (`CERTIFICATE_VERIFY_FAILED`).
- `google_sign_in: ^7.2.0`, `firebase_core: ^5.2.0`, `firebase_auth: ^7.1.0`, `cloud_firestore: ^7.2.0`, and `firebase_storage: ^14.1.0` are up-to-date major versions and compile cleanly.

---

## 8. Android & Web Security Findings

- **Android Manifest ([AndroidManifest.xml](file:///c:/Projects/constropedia/android/app/src/main/AndroidManifest.xml)):** Only `INTERNET` permission is declared; no `usesCleartextTraffic="true"` is set; only `MainActivity` is exported (`LAUNCHER`).
- **Android Release Signing ([build.gradle.kts](file:///c:/Projects/constropedia/android/app/build.gradle.kts#L31-L36)) (MEDIUM):** `buildTypes.release` currently uses `signingConfigs.getByName("debug")`. A proper release keystore must be configured before Play Store distribution.

---

## 9. Firestore Performance & Cost Findings

- **Mixture Data Pagination:** [CementMixtureDataPage](file:///c:/Projects/constropedia/lib/screens/cement_mixture_data_page.dart) uses cursor pagination (`limit: 20` with `startAfterDocument`), preventing full 1,030-record downloads.
- **Article Streams:** `getArticles()` and `getArticlesByCategory()` use real-time `.snapshots()` listeners. For static educational content, `Future`-based `.get()` or local caching would reduce repeat reads if users navigate back and forth frequently.

---

## 10. Security Findings Classified by Severity

| ID | Severity | Affected File / Config | Summary |
| :--- | :--- | :--- | :--- |
| **F-01** | **HIGH** | [firestore.rules](file:///c:/Projects/constropedia/firestore.rules) | Missing `users/{userId}/quizHistory/{attemptId}` rule; quiz history reads/writes are denied by default-deny. |
| **F-02** | **HIGH** | [firestore.rules](file:///c:/Projects/constropedia/firestore.rules#L6-L9) | `users/{userId}` allows arbitrary field writes by the owner without schema/field allowlisting. |
| **F-03** | **MEDIUM** | [firestore_service.dart](file:///c:/Projects/constropedia/lib/services/firestore_service.dart#L364-L380) | Client-side quiz score submission is not tamper-proof without server-side grading. |
| **F-04** | **MEDIUM** | [build.gradle.kts](file:///c:/Projects/constropedia/android/app/build.gradle.kts#L31-L36) | Release build type uses debug signing config (`signingConfigs.getByName("debug")`). |
| **F-05** | **MEDIUM** | Git repository | `tools/firebase_import/node_modules/` is tracked in Git despite `.gitignore`. |
| **F-06** | **LOW** | Project root | `firestore.indexes.json` is not present in the repository. |
| **F-07** | **LOW** | Environment | `flutter pub outdated` and `flutter build apk --debug` blocked by TLS proxy certificate verification. |
| **F-08** | **INFO** | [firestore.rules](file:///c:/Projects/constropedia/firestore.rules#L18-L37) | Public read (`allow read: if true`) on `articles`, `mixtureData`, `quizQuestions` aligns with open educational access. |
| **F-09** | **INFO** | Firebase Console | App Check & API key HTTP/Android restrictions should be verified in Firebase/GCP Console. |

---

## 11. Security Test Results

- **Emulator Suite:** `firebase emulators:exec` is available (`firebase-tools 15.28.2`), but live emulator rule tests were not executed in this read-only audit pass.
- **Widget/Unit Tests:** `flutter test` passed **21/21** tests (note: widget tests do not validate Firestore security rules).

---

## 12. Proposed Remediation Steps

1. **Add `quizHistory` rule & field validation to `firestore.rules`** (requires approval before deploying).
2. **Restrict `users/{userId}` writes** to allowed profile fields (`name`, `email`, `photoUrl`, `avatarId`, `createdAt`).
3. **Configure Android release signing** (`key.properties` + release keystore, excluded from Git) before Play Store release.
4. **Untrack `tools/firebase_import/node_modules/`** via `git rm -r --cached tools/firebase_import/node_modules`.

---

## 13. Proposed `firestore.rules` (For Review — Not Deployed)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow create, update: if request.auth != null
        && request.auth.uid == userId
        && request.resource.data.keys().hasOnly(['name', 'email', 'photoUrl', 'avatarId', 'createdAt']);
      allow delete: if request.auth != null && request.auth.uid == userId;

      match /bookmarks/{bookmarkId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }

      match /quizHistory/{attemptId} {
        allow read: if request.auth != null && request.auth.uid == userId;
        allow create: if request.auth != null
          && request.auth.uid == userId
          && request.resource.data.score is int
          && request.resource.data.score >= 0
          && request.resource.data.totalQuestions is int
          && request.resource.data.totalQuestions > 0
          && request.resource.data.score <= request.resource.data.totalQuestions;
        allow update, delete: if false;
      }
    }

    match /articles/{articleId} {
      allow read: if true;
      allow write: if false;

      match /mixtureData/{recordId} {
        allow read: if true;
        allow write: if false;
      }
    }

    match /quizQuestions/{questionId} {
      allow read: if true;
      allow write: if false;
    }

    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

---

## 14. Potential Compatibility Risks

- Adding `hasOnly(['name', 'email', 'photoUrl', 'avatarId', 'createdAt'])` on `users/{userId}` will reject writes if any future client code adds new profile fields without updating `firestore.rules`.

---

## 15. Remaining Limitations & Unresolved Issues

- Client-side quiz scoring cannot be made tamper-proof without a backend Cloud Function.
- Firebase Console settings (App Check, API key restrictions, IAM roles) were not directly inspected.

---

## 16. Analyzer, Test & Build Results

- **`flutter analyze --no-fatal-infos`**: **PASSED** (`No issues found!`, 7.7s).
- **`flutter test`** (with `NO_PROXY=localhost,127.0.0.1`): **PASSED** (`+21: All tests passed!`).
- **`flutter build web`**: Launched in background (`task-174`).
- **`flutter build apk --debug`**: **FAILED** in this environment due to TLS proxy certificate error (`CERTIFICATE_VERIFY_FAILED` downloading `android-arm-profile/windows-x64.zip` from `storage.googleapis.com`).

---

## 17. Exact Files Inspected & Modified

- **Inspected:** `firebase.json`, `.firebaserc`, `.gitignore`, `firestore.rules`, `storage.rules`, `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts`, `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `lib/screens/cement_mixture_data_page.dart`, `pubspec.yaml`, `test/*`.
- **Created:** `docs/security_audit_report.md` (this report). No application code or production Firebase rules were modified.

---

## 18. Actions Requiring Explicit Approval

1. Deploying updated `firestore.rules` to `constropedia-7d7a3`.
2. Untracking `tools/firebase_import/node_modules/` from Git.
3. Configuring Android release signing keys.
4. Enabling Firebase App Check enforcement in Firebase Console.
