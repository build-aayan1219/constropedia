# Constropedia — Final Release Report

**Project:** Constropedia (`constropedia-7d7a3`)  
**Branch:** `home-redesign`  
**Date:** 2026-12-11

---

## 1. Overall Completion Status

- **Security Remediation:** `firestore.rules` updated with `quizHistory` subcollection rules (score/totalQuestions validation) and `users/{userId}` field allowlisting (`name`, `email`, `photoUrl`, `avatarId`, `createdAt`).
- **Project Cleanup:** Removed `tools/firebase_import/node_modules/` from Git tracking (`git rm -r --cached`) while preserving local dependencies.
- **Documentation:** Updated `README.md` and `docs/security_audit_report.md`.

## 2. Analyzer, Test & Build Results

- **`flutter analyze --no-fatal-infos`:** **PASSED** (`No issues found!`, 7.7s).
- **`flutter test`** (with `NO_PROXY=localhost,127.0.0.1`): **PASSED** (`+21: All tests passed!`).
- **`flutter build web`:** **PASSED** (`√ Built build\web` in 97.8s).
- **`flutter build apk --debug`:** **BLOCKED** in this environment by TLS proxy certificate inspection (`CERTIFICATE_VERIFY_FAILED` downloading `android-arm-profile/windows-x64.zip` from `storage.googleapis.com`).
- **`flutter build apk --release` / `appbundle --release`:** Not generated in this environment due to the same TLS proxy restriction and `android/app/build.gradle.kts` using `signingConfigs.getByName("debug")`.

## 3. Remaining Limitations & Manual Actions Required

1. **Android Release Signing & Build:** Configure a production upload keystore (`key.properties`) in `android/app/build.gradle.kts` and run `flutter build apk --release` / `flutter build appbundle --release` on a machine without TLS proxy interception.
2. **Client-Side Quiz Scoring:** Retained as a documented educational-app limitation (no Cloud Functions).
3. **Firebase Console Checks:** Verify App Check and API key restrictions in Firebase Console.
