# PlantCare — Step-by-Step Development Roadmap

## 1. Guiding Strategy

Build **UI-first with mock data**, then wire **Supabase Auth, Database, and Storage**, and finally swap in **live AI detection** behind the Edge Function. This keeps feedback fast, lets you test every screen on your phone early, and avoids blocking frontend progress on AI setup.

---

## 2. Phase-by-Phase Implementation Plan

### Phase 0: Workspace Setup & Expo Initialization *(Do This First)*
**Goal:** Establish a clean TypeScript + Expo + NativeWind foundation.
- Decide how to handle the existing Flutter files in this repository (replace/archive or create an Expo subdirectory).
- Initialize Expo app with TypeScript template and Expo Router.
- Configure **NativeWind** (Tailwind CSS for React Native) and theme tokens matching the cream/forest-green/olive reference design.
- Set up folder structure (`app/`, `src/components/`, `src/services/`, `src/types/`, `src/theme/`, `supabase/`).
- **Done when:** App boots cleanly in Expo Go / Android Emulator with the bottom tab bar and theme colors.

### Phase 1: Design System & Core UI Screens (Mock Data)
**Goal:** Build all 6 main screens visually so every user flow is interactive before connecting a backend.
1. **Shared UI Kit (`src/components/ui`):** `StatCard`, `StatusBadge`, `ScanRecordCard`, `ScreenHeader`, `BotanicalButton`.
2. **Screen 1 — Home Dashboard:** Greeting, 3 stat cards (`Plants`, `Alerts`, `Scans`), dark forest green `Scan a plant` banner, `Recent Scans` list, `See all >` link.
3. **Screen 2 — Plant Scanner:** Camera viewfinder (`expo-camera`), gallery upload (`expo-image-picker`), image preview screen with retake/analyze controls.
4. **Screen 3 — Analysis Results:** Shows mock species, confidence %, health score, disease name, severity badge, and treatment steps.
5. **Screen 4 — My Plants & Screen 6 — Plant Details:** Registered plant list, tapping a plant opens Plant Details with health history and care recommendations.
6. **Screen 5 — Scan History:** Full list of mock scans with date-range and health-status (`All`, `Healthy`, `Alerts`) filters.
- **Done when:** A user can navigate all 6 screens end-to-end using in-memory mock data (`src/mocks/mockAnalysis.ts`).

### Phase 2: Supabase Project, Schema & Auth
**Goal:** Set up real user accounts and cloud PostgreSQL persistence.
- Create Supabase project and save `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `.env` (gitignored).
- Run SQL migrations for `profiles`, `plants`, `plant_scans`, `plant_alerts`, and RLS policies.
- Create the private `plant-images` Storage bucket and folder-scoped policies.
- Build `Login` and `Register` screens + root Auth gate in `app/_layout.tsx`.
- **Done when:** Users can sign up, log in, stay signed in across app restarts, and only access their own rows.

### Phase 3: Real Data & Storage Integration (Mock Edge Function)
**Goal:** Replace in-memory mock arrays with live Supabase queries, Storage uploads, and the `analyze-plant` Edge Function running in `mock` mode.
- Implement `storageService.ts` (client-side compression + upload to `plant-images`).
- Deploy `supabase/functions/analyze-plant` using `mockProvider.ts` so every scan uploads a real photo, generates realistic mock results on the server, saves to `plant_scans`, updates `plants`, and creates `plant_alerts` when unhealthy.
- Connect Home Dashboard, My Plants, Plant Details, and Scan History to real PostgreSQL queries.
- **Done when:** Taking or uploading a photo creates a persisted scan with a real stored image and updates Dashboard totals, My Plants, and Scan History.

### Phase 4: Live AI Plant & Disease Detection
**Goal:** Replace `mockProvider.ts` with real AI analysis without changing the mobile app UI.
- Store AI provider API key securely in Supabase Edge Function Secrets (`supabase secrets set ...`).
- Implement `aiProvider.ts` inside `analyze-plant` to send the signed image URL to the chosen AI provider and normalize its output into `AnalyzePlantResult` (validated with Zod).
- Switch `ANALYSIS_PROVIDER=ai_v1`.
- **Done when:** Real plant photos return live AI species identification, disease diagnosis, and treatment recommendations.

### Phase 5: Quality, Testing & Polish
**Goal:** Make the app reliable for real users.
- Add loading skeletons, offline/upload-failure retry states, and empty states (e.g., first-time user with 0 plants).
- Add unit tests for service adapters and Edge Function response validation.
- Test camera/gallery flows on both Android and iOS physical devices.

---

## 3. What Should Be Implemented First?

Start with **Phase 0 + Phase 1 (Design System → Home Dashboard → Scanner Preview → Mock Analysis Results)**:
1. Confirm the workspace/repository layout (Flutter cleanup vs new folder).
2. Set up Expo + TypeScript + NativeWind + the exact botanical color/font tokens.
3. Build the **Home Dashboard** (matching your reference image) and **Bottom Navigation** first so you can immediately verify the visual look and feel on your phone.
4. Add the **Plant Scanner** (camera + gallery + preview) and **Analysis Results** (mock data), followed by **My Plants**, **Scan History**, and **Plant Details**, before wiring Supabase.
