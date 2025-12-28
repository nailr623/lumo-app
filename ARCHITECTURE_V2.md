# LUMO V2 Architecture Blueprint & Implementation Guide

**Version:** 2.0
**Date:** 2025-12-25
**Architect:** Antigravity (Google DeepMind)
**Status:** Approved for Implementation

---

## 1️⃣ Executive Summary

LUMO V2 is re-architected to be a **local-first**, **privacy-centric**, and **free-tier compliant** AI-enhanced application. The core philosophy is "Stable Utility". We remove the reliance on cloud heavy-lifting to ensure the app remains free to operate forever (User-owned compute). Appwrite is strictly used for metadata and synchronization, never for heavy content storage or AI processing.

### Tech Stack
*   **Frontend:** Flutter (Android First)
*   **Architecture:** Feature-First, Repository Pattern
*   **State Management:** Provider / Riverpod (Transitioning to stable Provider for now)
*   **Backend:** Appwrite Cloud (Free Tier)
*   **AI Engine:** Local On-Device (TFLite / MediaPipe / ONNX) OR User-provided User Keys (if cloud needed). **Default: Local.**

---

## 2️⃣ Appwrite Free Tier Compliance Strategy

The following limits are **HARD** constraints. Breaking them freezes the project.

| Resource | Free Tier Limit | LUMO V2 Strategy |
| :--- | :--- | :--- |
| **Users** | Unlimited | ✅ Safe. Login is optional. |
| **Auth Requests** | Unlimited | ✅ Safe. |
| **Database** | **2 GB Total** | ⚠️ **DANGER ZONE.** Store ONLY text metadata. No base64 images. No long logs. |
| **Storage** | **10 GB Total** | ⚠️ **DANGER ZONE.** User avatars are compressed/resized < 50KB. No generated image hosting. |
| **Bandwidth** | **150 GB / mo** | ✅ Safe (Text JSON is small). |
| **Functions** | Limited | ❌ **AVOID.** Do not use Cloud Functions unless critical. Logic lives on the client. |

### 🛑 Critical Rules:
1.  **AI Outputs are Ephemeral:** Generated text/images live in the app's local temporary cache. They are **never** uploaded to Appwrite automatically.
2.  **Clean Up:** Implementation of a "Time-To-Live" (TTL) policy for local data.
3.  **Sync is Optional:** Users who don't log in cost $0 in backend resources.

---

## 3️⃣ Database Schema (Minimalist)

We use Appwrite only for what is strictly necessary.

### Collection: `users`
*Tracks identity and global status.*
*   `$id` (string): UserId
*   `username` (string): Display name
*   `created_at` (datetime): Join date
*   `last_active` (datetime): For retention stats
*   `is_guest` (boolean): If true, extensive profile data is skipped.

### Collection: `user_settings`
*Syncs preferences across devices.*
*   `$id` (string): Unique ID
*   `user_id` (string): Relation to `users`
*   `theme_mode` (string): 'system', 'light', 'dark'
*   `locale` (string): 'en', 'tr'
*   `sync_enabled` (boolean): Master switch

### Collection: `usage_metrics` (Anonymized)
*   `$id` (string): Unique ID
*   `feature_id` (string): e.g., 'ai_chat', 'image_gen'
*   `timestamp` (datetime)
*   *(No user content is logged here)*

---

## 4️⃣ Authentication Flow (Psychology-Based)

**Goal:** Zero Friction. Immediate Value.

```mermaid
graph TD
    A[App Launch] --> |First Time| B[Onboarding / Splash]
    B --> C[Home Screen (Guest Mode)]
    A --> |Returning| C
    
    C --> D{User Action}
    D --> |Uses Local AI| E[Result Generated]
    D --> |Tries to Backup/Sync| F[Auth Trigger]
    
    F --> G[Login / Register Modal]
    G --> |Success| H[Account Linked]
    G --> |Cancel| C
```

**Implementation Rules:**
1.  **Default State:** `AuthProvider` initializes as `status = unauthenticated` but the Router **allows** access to Home and AI features.
2.  **Data Persistence:** Local storage (Hive/SharedPreferences) holds data for Guests.
3.  **Account Conversion:** When a Guest signs up, local Hive data is pushed to Appwrite.

---

## 5️⃣ Folder Structure (Feature-First)

The codebase is organized by **what it does**, not **what it is**.

```
lib/
├── main.dart                  # Entry point
├── core/                      # Global utilities, shared UI, themes
│   ├── appwrite/              # Appwrite client singleton
│   ├── theme/                 # LumoDesign system
│   ├── storage/               # Hive/SharedPrefs wrappers
│   ├── ai/                    # Abstract AI interfaces (Local vs Cloud adapters)
│   └── components/            # Shared Atomic widgets (Buttons, Inputs)
│
├── features/                  # Distinct functional modules
│   ├── home/                  # Dashboard
│   ├── auth/                  # Login, Register, Guest Upgrade logic
│   ├── settings/              # Theme, Locale, Data controls
│   ├── ai_chat/               # Chat UI + Local LLM Logic
│   └── onbaording/            # First-run experience
│
└── services/                  # Business logic services
    ├── auth_service.dart      # Appwrite Auth wrapper
    ├── database_service.dart  # Appwrite DB wrapper
    └── sync_service.dart      # Orchestrator between Hive <-> Appwrite
```

---

## 6️⃣ UX / UI System (LumoDesign)

**Philosophy:** "Invisible Interface". The content (AI) is the hero.

*   **Default Theme:** Light Mode (Optimism, Clarity).
*   **Palette:**
    *   **Background:** `#FAFAFA` (Not pure white)
    *   **Surface:** `#FFFFFF` (Card elevation)
    *   **Primary:** `#4F46E5` (Lumo Violet - Intelligence)
    *   **Text:** `#111827` (Not pure black)
*   **Typography:**
    *   **Headings:** `Outfit` (Modern, geometric, friendly)
    *   **Body:** `Inter` (Highly readable ui font)
*   **Feedback:** Ripple effects on tap, Skeleton loaders (no spinners), Toasts for errors.

---

## 7️⃣ Stability & Performance Manifesto

1.  **Main Thread Sanctity:** Heavy JSON parsing and AI inference MUST run in `Isolate`s or background threads.
2.  **Graceful Degeneracy:** If Appwrite is unreachable, the app switches to **Offline Mode** silently. Data saves to Hive. Sync retries later.
3.  **No Exceptions:** All `Future`s must be wrapped in `try/catch`. Uncaught exceptions report to a local log (not a paid crash reporting service unless free).
4.  **Memory Management:** Large assets (images) must use `cached_network_image` with proper memCacheHeight/Width. Dispose controllers in `dispose()`.

---

## 8️⃣ Implementation Checklist for Developer

- [ ] **Step 1: Core Refactor**
    - [ ] Verify `LumoDesign` is used globally.
    - [ ] Refactor `AppRouter` to allow Guest access to Home.
    - [ ] Ensure `AuthProvider` handles "Guest" state correctly.

- [ ] **Step 2: Database Hardening**
    - [ ] Disable any existing image upload logic until compression is verified.
    - [ ] Audit `database_service.dart` to ensure it writes only to the 3 allowed collections.

- [ ] **Step 3: AI Layer**
    - [ ] Abstract code: `Future<String> generateText(prompt)`
    - [ ] Mock implementation (for now) or connect to On-Device model.

- [ ] **Step 4: Cleanup**
    - [ ] Delete unused features/files to reduce cognitive load.
    - [ ] Ensure no "Cyberpunk" dark mode remnants exist.

---
**End of Architecture Document**
