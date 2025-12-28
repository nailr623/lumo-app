# LUMO V2 Implementation Plan (Updated with AI Strategy)

This plan executes the re-architecture defined in `ARCHITECTURE_V2.md` and `AI_ARCHITECTURE_STRATEGY.md`.

## Phase 1: Unlocking the Gates (Auth & Routing) ✅ DONE
- [x] **1.1 Refactor AuthProvider** (Guest Login)
- [x] **1.2 Update AppRouter** (Unlock Home)
- [x] **1.3 Harden Home Screen Features** (Guest UI in Profile)
- [x] **1.4 Onboarding Screen** (Skipped for now, effectively handled by Guest Mode)

## Phase 2: AI Foundation (The "Brain") 🚧 CURRENT
**Goal:** Enable offline AI model management and basic inference.

- [ ] **2.1 Model Management Service**
    - [ ] Create `services/ai/model_manager_service.dart`.
    - [ ] Implement logic to check if models exist locally.
    - [ ] Implement "Download Model" logic (using `dio` for pause/resume).
    - [ ] Define `AIModel` struct (name, path, size, type).

- [ ] **2.2 Device Profiling**
    - [ ] Create `services/device_performance_service.dart`.
    - [ ] Detect RAM and Platform.
    - [ ] Assign `DeviceTier` (Low, Mid, High).

- [ ] **2.3 Local LLM Integration (Chat)**
    - [ ] Add `fllama` or `mediapipe_genai` dependency (or stub for now if native deps are hard).
    - [ ] Create `services/ai/local_llm_service.dart`.
    - [ ] Implement `streamResponse(String prompt)`.

- [ ] **2.4 Image Generation Stub (ONNX)**
    - [ ] Create `services/ai/local_image_service.dart`.
    - [ ] Since ONNX/TFLite setup is complex, start with a "Mock" that simulates processing time to test UX flow first.

## Phase 3: Database Safety & Limits
**Goal:** Ensure we NEVER hit Appwrite limits.

- [ ] **3.1 Audit DatabaseService**
    - [ ] verify `createUserProfile` uses correct collections.
    - [ ] **Disable** any image upload logic (avatars) for now.
    - [ ] Implement "Text Only" rule for metadata.

- [ ] **3.2 Local Storage (Hive)**
    - [ ] Set up Hive boxes for: `guest_settings`, `guest_chat_history`.
    - [ ] Ensure AI chat history saves locally by default.

## Phase 4: UX Polish (Lumo V2)
**Goal:** "Invisible Interface".

- [ ] **4.1 Verify Theme**
    - [ ] Check all screens against `LumoDesign`.
    - [ ] Remove hardcoded colors.

## Execution Order
1.  **Phase 2.1 & 2.2**: We need the ability to "Manage the Brain" before we can "Use the Brain".
2.  **Phase 3**: Secure the backend before scaling usage.
3.  **Phase 2.3**: Turn on the Chat.
