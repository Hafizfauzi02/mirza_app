# PlantCare — Project Overview & Requirements Analysis

## 1. Executive Summary

**PlantCare** is a minimalist, mobile-first plant health companion built with **React Native (Expo, TypeScript, NativeWind)** on the frontend and **Supabase (PostgreSQL, Auth, Storage, Edge Functions)** on the backend.

Users photograph or upload images of their houseplants, receive plant species identification, health scores, disease alerts, and actionable treatment recommendations, and track every plant's health over time. During the MVP phase, AI disease detection is simulated via a clean **mock analysis service** so the full user experience and database pipeline can be built and verified before plugging in a live AI model.

---

## 2. Project Requirements Analysis

### 2.1 Functional Requirements

| Area | Requirement | Priority |
| --- | --- | --- |
| **Authentication** | Users can sign up, log in, log out, and keep their plant collection private to their account. | MVP |
| **Home Dashboard** | Shows a time-aware greeting, total registered plants, active alerts count, total scans count, a prominent **Scan a plant** CTA, and the most recent scans. | MVP |
| **Plant Scanner** | Users can capture a photo using the device camera or pick an existing photo from the gallery, preview it, and submit it for analysis (or retake/choose another). | MVP |
| **Analysis Results** | Displays identified plant name, species identification confidence (%), overall health score (0–100), detected disease (or "Healthy"), severity level (`healthy`, `warning`, `critical`), and step-by-step treatment/care recommendations. | MVP |
| **My Plants** | Lists all user-registered plants with thumbnail, latest health status badge, and quick access to plant details. Users can also add a plant manually or save a scanned plant to their garden. | MVP |
| **Plant Details** | Shows plant profile info, current health score, chronological health/scan history, previous diagnoses, and tailored care recommendations. | MVP |
| **Scan History** | Lists all past scan records with dates and results, with filters by **date range** and **health status** (`All`, `Healthy`, `Alerts`). | MVP |
| **Alerts** | Unhealthy scans (`warning` or `critical`) automatically surface as alerts on the Home Dashboard and in filtered views until resolved or superseded by a healthy follow-up scan. | MVP |
| **AI Detection** | Replace the mock analyzer behind the backend Edge Function with a real plant/disease vision API or custom ML model. | Phase 2 |

### 2.2 Non-Functional Requirements

- **Beginner-Friendly & Maintainable Codebase:** Strict TypeScript types across screens, components, hooks, and Supabase queries; clear separation between UI, API/data access, and analysis logic.
- **Responsive Mobile Performance:** Compress large camera photos on-device before upload to keep uploads fast on mobile networks.
- **Security & Privacy:** Every database table uses Supabase Row Level Security (RLS) so users can only read and modify their own plants, scans, and images.
- **Visual Consistency:** Editorial botanical aesthetic matching the reference dashboard—warm cream background, dark forest green primary accent, olive secondary tone, subtle 1px borders, serif display headers, and clean sans-serif data labels (no heavy drop shadows or flashy gradients).

### 2.3 Explicitly Out of Scope for MVP (Avoid Over-Engineering)

To keep the MVP focused and fast to ship, the following are deferred until after core flows work:
- Live AI vision model training or hosting
- Social feeds, community forums, or plant marketplaces
- Push notification reminders / hardware soil-sensor integrations
- Multi-language localization or dark mode

---

## 3. Design Direction (Inspired by Reference Dashboard)

| Visual Element | Design Token / Guideline |
| --- | --- |
| **Background Canvas** | Warm Cream / Beige (`#F3F1E8`) |
| **Card Surface** | Soft Ivory (`#FAF9F4`) with crisp 1px border (`#E1DFD4`) |
| **Primary Colour** | Dark Forest Green (`#3E5625`) for primary CTA banner and primary buttons |
| **Secondary Colour** | Olive / Botanical Green (`#5A7D36`) for active tabs, links (`See all >`), and healthy icons |
| **Status Badges** | Soft Green (`Healthy`), Warm Amber (`Alert` — Early/Moderate), Soft Terracotta (`Alert` — Severe) |
| **Typography** | Serif (`Georgia` / `Playfair Display` or system serif) for headings and italic diagnosis subtitles; clean Sans-Serif for uppercase labels, metrics, and body copy |
| **Navigation** | Clean 3–4 tab bottom navigation bar (`Home`, `Scan`, `My Plants`, `History`) with thin top divider and simple outline icons |

---

## 4. Application Modules

Breaking the app into clear modules keeps responsibilities separated and easy to learn:

1. **Auth Module (`features/auth`)**
   - Handles sign-in, sign-up, session restoration, and sign-out via Supabase Auth.
2. **Theme & Design System (`theme` + `components/ui`)**
   - Central NativeWind tokens and reusable UI primitives (`StatCard`, `StatusBadge`, `ScanCard`, `BotanicalHeader`, `EmptyState`).
3. **Garden / My Plants Module (`features/plants`)**
   - Manages the user's registered plants list, plant creation/linking, and the **Plant Details** view with historical diagnosis timeline.
4. **Scanner & Media Module (`features/scanner`)**
   - Wraps Expo Camera and Expo Image Picker (gallery), handles permissions, previews the chosen photo, compresses it, and uploads it to Supabase Storage.
5. **Analysis Module (`features/analysis`)**
   - Submits scan requests to the backend analysis endpoint and renders the **Analysis Results** screen (species, confidence, health score, severity, treatment steps). Uses mock results in Phase 1 and live AI in Phase 2.
6. **Dashboard & History Module (`features/dashboard`, `features/history`)**
   - Aggregates garden summary metrics (`Total Plants`, `Total Alerts`, `Total Scans`), displays recent scans on **Home**, and powers searchable/filterable **Scan History**.

---

## 5. Main Screens Breakdown

1. **Home Dashboard**
   - Time-aware uppercase greeting (`GOOD MORNING`) + serif title (`Your Garden`).
   - 3-column summary stat cards: **Plants**, **Alerts**, **Scans**.
   - Full-width dark forest green **Scan a plant** banner with camera icon tile.
   - **Recent Scans** list (top 3–5 scans) with **See all >** link to Scan History.
2. **Plant Scanner**
   - Camera viewfinder with leaf framing guide, capture button, and **Upload from Gallery** button.
   - **Image Preview** state before submitting: allows user to choose/link an existing plant (or auto-detect new plant), retake/change photo, and tap **Analyze Plant**.
3. **Analysis Results**
   - Hero preview of the scanned photo.
   - Identified plant name + identification confidence (`%`).
   - Health score meter/value (`0–100`) + severity badge (`Healthy`, `Warning`, `Critical`).
   - Detected condition/disease name and structured **Recommended Treatment** checklist.
   - Action button to save/view the plant in **My Plants**.
4. **My Plants**
   - Clean list/grid of registered plants showing latest photo, species/nickname, latest health badge, and last scanned date.
   - Button to add a new plant or jump straight to scanning.
5. **Scan History**
   - Complete chronological list of all scans.
   - Filter bar for **Health Status** (`All`, `Healthy`, `Alerts`) and **Date Range** (`All Time`, `Last 7 Days`, `Last 30 Days`, or custom date picker).
6. **Plant Details**
   - Plant header (photo, name, species, current health status & score).
   - **Care Recommendations** summary based on the latest diagnosis.
   - **Health History & Previous Diagnoses** timeline showing every past scan for that specific plant.
