# PlantCare — System Architecture & Folder Structure

## 1. Recommended Architecture Overview

PlantCare uses a **3-Layer Decoupled Architecture** designed for an MVP that can scale cleanly when real AI is added:

1. **Frontend Client (React Native + Expo + TypeScript + NativeWind)**
   - Responsible strictly for UI rendering, camera/gallery capture, client-side validation, navigation, and displaying loading/error states.
   - Never contains AI API keys or direct AI inference logic.
2. **Backend Platform (Supabase: Auth + PostgreSQL + Storage + Edge Functions)**
   - **Supabase Auth:** Manages user accounts and JWT sessions.
   - **PostgreSQL + RLS:** Stores user profiles, plants, scan records, and recommendations securely per user.
   - **Supabase Storage:** Stores uploaded plant photos in a private bucket.
   - **Supabase Edge Function (`analyze-plant`):** Acts as the secure backend gateway between the mobile app and the analysis provider (Mock Engine in Phase 1 → AI Provider in Phase 2).
3. **AI Analysis Service (Pluggable Adapter — Mock First, Live AI Later)**
   - Treated as an isolated service behind `analyze-plant`.
   - In Phase 1, returns realistic deterministic mock analysis JSON.
   - In Phase 2, swaps in an external vision API (e.g., Plant.id / OpenAI Vision / custom model) without changing the mobile frontend code.

### High-Level Architecture Diagram

```mermaid
flowchart LR
    subgraph Mobile["Mobile App (Expo + React Native + TS + NativeWind)"]
        UI["Screens & UI Components"]
        Services["Typed Service Layer (Supabase Client)"]
        Media["Camera / Gallery + Compression"]
    end

    subgraph Supabase["Supabase Backend"]
        Auth["Supabase Auth (JWT)"]
        DB[("PostgreSQL + RLS")]
        Storage["Supabase Storage (plant-images)"]
        Edge["Edge Function: analyze-plant"]
    end

    subgraph AI["Analysis Provider (Behind Edge Function)"]
        Mock["Phase 1: Mock Analyzer"]
        LiveAI["Phase 2: AI Vision Service"]
    end

    UI --> Services
    UI --> Media
    Media --> Storage
    Services --> Auth
    Services --> DB
    Services --> Edge
    Edge --> DB
    Edge --> Mock
    Edge -.->|"Swap in Phase 2"| LiveAI
```

---

## 2. Why This Architecture Fits an MVP (Beginner-Friendly Explanation)

- **Why Supabase instead of building a custom Node/Express server?**
  Supabase gives you authentication, a real PostgreSQL database, file storage for photos, and serverless Edge Functions out of the box—saving weeks of backend boilerplate while still using industry-standard SQL.
- **Why put AI behind a Supabase Edge Function instead of calling AI directly from React Native?**
  1. **Security:** Secret AI API keys stay on the server, never inside the mobile app bundle.
  2. **Swap-ability:** The mobile app always calls the exact same `analyze-plant` endpoint. Switching from mock results to real AI later requires changing **only** the Edge Function, not the mobile app screens.
  3. **Consistency:** The Edge Function validates the response format and writes the scan record safely to PostgreSQL.

---

## 3. Proposed Project Folder Structure

Using **Expo Router** (file-based routing) with feature-grouped modules keeps files predictable and clean:

```text
plantcare/
├── app/                              # Expo Router screens & navigation
│   ├── _layout.tsx                   # Root layout (Auth gate + Theme provider)
│   ├── (auth)/                       # Unauthenticated routes
│   │   ├── login.tsx
│   │   └── register.tsx
│   ├── (tabs)/                       # Bottom navigation tabs
│   │   ├── _layout.tsx               # Cream/Forest-Green bottom tab bar
│   │   ├── index.tsx                 # 1. Home Dashboard
│   │   ├── scan.tsx                  # 2. Plant Scanner (Camera + Gallery)
│   │   ├── plants.tsx                # 4. My Plants
│   │   └── history.tsx               # 5. Scan History
│   ├── analysis/
│   │   └── [scanId].tsx              # 3. Analysis Results screen
│   └── plants/
│       └── [plantId].tsx             # 6. Plant Details screen
│
├── src/
│   ├── components/                   # Reusable UI components
│   │   ├── ui/                       # Generic primitives (Card, Badge, Button, ScreenHeader)
│   │   ├── dashboard/                # StatCard, ScanBannerCard
│   │   ├── plants/                   # PlantListItem, HealthHistoryTimeline
│   │   └── scans/                    # ScanRecordCard, ScanFilterBar
│   │
│   ├── features/                     # Feature hooks & business state
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── scanner/
│   │   ├── plants/
│   │   └── history/
│   │
│   ├── services/                     # Backend communication layer (no UI here)
│   │   ├── supabase.ts               # Supabase client initialization
│   │   ├── authService.ts            # Login, signup, session helpers
│   │   ├── storageService.ts         # Image compression & Storage upload
│   │   ├── plantService.ts           # CRUD & Plant Details queries
│   │   └── scanService.ts            # Scan history queries & analyze-plant calls
│   │
│   ├── types/                        # Shared TypeScript interfaces
│   │   ├── database.ts               # Generated/typed DB row types
│   │   └── analysis.ts               # Analysis request/response contracts
│   │
│   ├── mocks/                        # Phase 1 mock analysis & sample fallback data
│   │   └── mockAnalysis.ts
│   │
│   └── theme/                        # NativeWind / Tailwind color & font tokens
│       └── tokens.ts
│
├── supabase/                         # Backend definitions (version-controlled)
│   ├── migrations/                   # SQL schema & RLS policy migrations
│   └── functions/
│       └── analyze-plant/
│           ├── index.ts              # Edge Function entrypoint
│           ├── mockProvider.ts       # Phase 1 mock analyzer
│           └── aiProvider.ts         # Phase 2 AI integration adapter
│
├── docs/                             # Architecture & planning docs
├── app.json                          # Expo configuration & permissions
├── tailwind.config.js                # NativeWind theme setup
└── tsconfig.json                     # Strict TypeScript config
```

---

## 4. Communication Flow: Frontend ↔ Backend ↔ AI Service

### 4.1 End-to-End Scan & Analysis Flow

```mermaid
sequenceDiagram
    actor User
    participant App as "React Native App"
    participant Storage as "Supabase Storage"
    participant Edge as "Edge Function (analyze-plant)"
    participant Analyzer as "Mock / AI Service"
    participant DB as "PostgreSQL (Supabase)"

    User->>App: Capture or pick plant photo
    App->>App: Preview & compress image (JPEG, max ~1200px)
    User->>App: Tap "Analyze Plant"
    App->>Storage: Upload image to plant-images/{userId}/{uuid}.jpg
    Storage-->>App: Return storage path
    App->>Edge: POST /analyze-plant (imagePath, optional plantId)
    Edge->>Edge: Verify user JWT & download/sign image URL
    Edge->>Analyzer: Send image for analysis (Mock in Phase 1, AI in Phase 2)
    Analyzer-->>Edge: Return structured JSON (species, confidence, healthScore, disease, severity, treatment)
    Edge->>DB: Insert/update plant_scans (and plant if new)
    Edge-->>App: Return saved PlantScan record
    App->>User: Navigate to Analysis Results screen
```

### 4.2 Responsibility Boundaries

| Layer | Owns | Does NOT Own |
| --- | --- | --- |
| **Frontend (Expo)** | UI layout, camera/gallery access, image preview/resizing, state/loading UI, calling typed service functions | Raw SQL, secret API keys, AI prompt/model logic, authorization enforcement |
| **Backend (Supabase)** | User authentication, RLS security, file storage, SQL queries, Edge Function orchestration | UI formatting, camera hardware |
| **AI Service (Adapter)** | Stateless image-to-diagnosis inference returning a fixed JSON contract | Database writes, user accounts, file storage |

---

## 5. Potential Technical Challenges & Mitigations

1. **Large Phone Photos Slowing Uploads**
   - *Challenge:* Modern phone cameras capture 5–12 MB images, which cause slow uploads and timeouts on cellular networks.
   - *Mitigation:* Resize and compress images on the client using `expo-image-manipulator` (e.g., max width `1080px`, JPEG quality `0.8`) before uploading to Supabase Storage.
2. **Camera & Gallery Permissions Across iOS and Android**
   - *Challenge:* Users may deny permissions, or iOS/Android behave differently in Expo Go vs development builds.
   - *Mitigation:* Configure permission strings cleanly in `app.json`, check permission status before opening camera/picker, and display a helpful fallback button linking to device settings if denied.
3. **Securing Private Plant Photos**
   - *Challenge:* Making the Storage bucket public exposes other users' photos; private buckets require signed URLs to display images.
   - *Mitigation:* Keep `plant-images` **private** with user-scoped folder paths (`{user_id}/...`) and generate short-lived signed URLs via Supabase Storage helpers (cached briefly in memory).
4. **AI Response Format Drift (Phase 2)**
   - *Challenge:* Real AI/LLM vision APIs can occasionally return unexpected fields, missing confidence scores, or inconsistent severity labels.
   - *Mitigation:* Enforce a strict TypeScript schema validator (e.g., Zod) inside the `analyze-plant` Edge Function before writing to PostgreSQL, with safe defaults if an optional field is missing.
5. **Existing Repository Contents**
   - *Note:* The current workspace (`/Users/hafizfauzi/development/mirza_app`) contains an initialized Flutter template project. Before starting implementation, we should decide whether to archive/replace it or place the new Expo project in a clean directory (listed in the approval questions).
