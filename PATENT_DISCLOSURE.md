# Patent & Technical Disclosure: Vatsalya

## 1. Title of Invention
**Offline-First Adaptive Maternal and Infant Care System with Deterministic Local Notification Scheduling and On-Device Multilingual Translation**

## 2. Field of the Invention
The present disclosure relates generally to mobile healthcare informatics, and more specifically to an offline-first maternal and infant care management system that operates without mandatory cloud connectivity while providing deterministic local reminder scheduling, longitudinal health tracking, and optional user-controlled generative AI guidance.

## 3. Background & Problem Statement
Existing maternal and infant care applications typically suffer from three limitations:
1. **Cloud Dependency**: Critical tracking (feeding, sleep, vaccination, growth) fails in low-connectivity rural or developing regions.
2. **Privacy Exposure**: Sensitive maternal/pediatric health records are uploaded to third-party servers by default.
3. **Language & Accessibility Barriers**: Health guidance is often locked to a single language without runtime translation or consistent accessible theming.

## 4. Summary of the Invention
Vatsalya solves these problems through a layered, offline-first architecture:
- **Zero-Cloud Core**: All health records (feeding, sleep, growth, vaccinations, milestones, reminders) are persisted locally using Hive boxes, SQLite, and SharedPreferences.
- **Deterministic Local Notification Engine**: Timezone-aware local scheduling (`flutter_local_notifications` + `timezone`) persists reminder state alongside OS-level alarms, surviving app restarts without push-notification servers.
- **User-Controlled Optional AI**: Generative AI assistance (`google_generative_ai`) is decoupled behind a user-supplied API key stored locally in Settings, with graceful offline fallback and zero hardcoded credentials.
- **Runtime Multilingual & Theme Adaptation**: Dynamic translation (`translator_plus`) and Material 3 light/dark theming adapt the entire UI without requiring separate app builds.

## 5. System Architecture

```mermaid
flowchart TD
    UI[Presentation Layer - Material 3 + Localization] --> VM[Riverpod State & ViewModels]
    VM --> REM[Reminder & Notification Engine]
    VM --> STORE[Offline Persistence: Hive / SQLite / SharedPreferences]
    VM --> AI[Optional AI Service - User API Key]
    REM --> OS[Android Local Notifications & Timezone]
```

## 6. Novelty Claims (Draft)
1. **Claim 1**: A mobile health management method comprising: storing maternal and infant longitudinal care records exclusively in local on-device storage; scheduling deterministic timezone-aware local notifications synchronized with persistent reminder records; and operating without network connectivity.
2. **Claim 2**: The method of Claim 1, wherein generative AI health guidance is conditionally enabled only upon local verification of a user-supplied API key, defaulting to an offline-safe state when unconfigured or disconnected.
3. **Claim 3**: The method of Claim 1, further comprising runtime multilingual translation of care content and consistent Material 3 theme adaptation across all tracking modules.

## 7. Prior-Art Differentiation
Unlike cloud-tethered pregnancy/baby trackers (which require account creation, internet access, and server-side push notifications), Vatsalya guarantees full core functionality offline, eliminates mandatory PII/PHI transmission, and decouples AI/translation enhancements from core care tracking.
