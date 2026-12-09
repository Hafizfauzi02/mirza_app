# PlantCare — API Design & External Services

## 1. Required APIs & External Services

| Service | Purpose | Phase |
| --- | --- | --- |
| **Supabase Auth** | Email/password signup, login, logout, JWT refresh | MVP |
| **Supabase PostgREST (via `@supabase/supabase-js`)** | Typed CRUD & filtered queries for `plants`, `plant_scans`, `plant_alerts`, `profiles` | MVP |
| **Supabase Storage** | Private image upload (`plant-images`) & signed read URLs | MVP |
| **Supabase Edge Function (`analyze-plant`)** | Server-side orchestrator for scan analysis & DB persistence | MVP (Mock) → Phase 2 (AI) |
| **Expo Camera & Expo Image Picker** | On-device camera capture & gallery selection | MVP |
| **Expo Image Manipulator** | On-device JPEG resize/compression prior to upload | MVP |
| **External Plant AI Vision API** *(e.g. Plant.id, Kindwise, or OpenAI Vision)* | Real species identification & disease detection behind `analyze-plant` | Phase 2 |

---

## 2. Frontend Service Layer Contracts (TypeScript)

All Supabase calls live in `src/services/` so UI components never import raw database queries directly.

### 2.1 Shared Analysis Contract (`src/types/analysis.ts`)

Both the **Mock Analyzer** (Phase 1) and the **Live AI Provider** (Phase 2) must return this exact shape:

```ts
export type HealthSeverity = 'healthy' | 'warning' | 'critical';

export interface TreatmentRecommendation {
  title: string;
  description: string;
  priority: 'immediate' | 'routine';
}

export interface AnalyzePlantRequest {
  imagePath: string; // e.g., "user-uuid/scan-uuid.jpg"
  plantId?: string;  // optional existing plant to attach scan to
  plantNickname?: string;
}

export interface AnalyzePlantResult {
  scanId: string;
  plantId: string;
  identifiedSpecies: string;
  scientificName: string;
  identificationConfidence: number; // 0..100
  healthScore: number;              // 0..100
  diagnosisName: string;            // e.g., "Healthy" or "Root Rot (Early)"
  severity: HealthSeverity;
  recommendations: TreatmentRecommendation[];
  analysisSource: 'mock' | 'ai_v1';
  scannedAt: string;                // ISO timestamp
}
```

---

## 3. Screen-to-API Mapping

### 3.1 Authentication (`authService.ts`)
- `signUp(email, password, fullName)` → `supabase.auth.signUp(...)`
- `signIn(email, password)` → `supabase.auth.signInWithPassword(...)`
- `signOut()` → `supabase.auth.signOut()`
- `getCurrentSession()` → `supabase.auth.getSession()`

### 3.2 Home Dashboard (`dashboardService` / `scanService` + `plantService`)
Fetches in parallel when Home mounts or refreshes:
1. **Total Plants:** `supabase.from('plants').select('*', { count: 'exact', head: true })`
2. **Total Active Alerts:** `supabase.from('plant_alerts').select('*', { count: 'exact', head: true }).eq('is_resolved', false)`
3. **Total Scans:** `supabase.from('plant_scans').select('*', { count: 'exact', head: true })`
4. **Recent Scans (Top 5):**
   ```ts
   supabase
     .from('plant_scans')
     .select('id, plant_id, image_path, identified_species, diagnosis_name, severity, identification_confidence, health_score, scanned_at')
     .order('scanned_at', { ascending: false })
     .limit(5)
   ```

### 3.3 Plant Scanner & Analysis (`storageService.ts` + `scanService.ts`)
1. **Compress & Upload Photo:**
   - Resize image locally to max width `1080px`, JPEG quality `0.8`.
   - Upload to `plant-images/{userId}/{scanUuid}.jpg`:
     ```ts
     supabase.storage.from('plant-images').upload(path, fileBody, {
       contentType: 'image/jpeg',
       upsert: false,
     })
     ```
2. **Invoke Edge Function `analyze-plant`:**
   ```ts
   supabase.functions.invoke<AnalyzePlantResult>('analyze-plant', {
     body: { imagePath, plantId, plantNickname },
   })
   ```

### 3.4 Analysis Results (`scanService.ts`)
- `getScanById(scanId)`: fetches full `plant_scans` record + signed image URL (`supabase.storage.from('plant-images').createSignedUrl(imagePath, 3600)`).

### 3.5 My Plants & Plant Details (`plantService.ts`)
- `listPlants()`:
  ```ts
  supabase
    .from('plants')
    .select('*')
    .order('last_scanned_at', { ascending: false, nullsFirst: false })
  ```
- `createPlant(input)` / `updatePlant(id, input)` / `deletePlant(id)`
- `getPlantDetails(plantId)`:
  - Fetches the `plants` row
  - Fetches chronological scans for that plant (`plant_scans` where `plant_id = plantId`, newest first)
  - Fetches unresolved `plant_alerts` for that plant
- `resolveAlert(alertId)`: updates `is_resolved = true`, `resolved_at = now()`

### 3.6 Scan History (`scanService.ts`)
- `listScanHistory({ statusFilter, startDate, endDate, page, pageSize })`:
  - Filters `severity`:
    - `all`: no filter
    - `healthy`: `.eq('severity', 'healthy')`
    - `alerts`: `.in('severity', ['warning', 'critical'])`
  - Filters dates:
    - `.gte('scanned_at', startDate)` and `.lte('scanned_at', endDate)`
  - Paginates with `.range(from, to)` ordered by `scanned_at desc`.

---

## 4. Edge Function Contract (`supabase/functions/analyze-plant`)

### Responsibilities inside `analyze-plant`
1. **Authenticate:** Validate the `Authorization: Bearer <jwt>` header and extract `user.id`.
2. **Validate Input:** Ensure `imagePath` belongs to `{user.id}/...`.
3. **Run Analyzer:**
   - **Phase 1 (`ANALYSIS_PROVIDER=mock`):** Selects a realistic mock profile (e.g., *Monstera deliciosa — Healthy*, *Pothos aureum — Root Rot (Early)*, or *Fiddle Leaf Fig — Bacterial Leaf Spot*) deterministically or with controlled test scenarios.
   - **Phase 2 (`ANALYSIS_PROVIDER=ai_v1`):** Creates a short-lived signed URL for `imagePath`, sends it to the external AI vision provider, and normalizes the response into `AnalyzePlantResult`.
4. **Persist Atomically:**
   - If `plantId` was not provided, create a new row in `plants` (or match by user choice).
   - Insert the scan into `plant_scans`.
   - Update `plants.latest_health_status`, `latest_health_score`, and `last_scanned_at`.
   - If `severity` is `'warning'` or `'critical'`, insert a row in `plant_alerts`.
5. **Return JSON (`200 OK`)** with the saved `AnalyzePlantResult`.

### Error Handling Format
All Edge Function errors return a consistent JSON structure:
```json
{
  "error": {
    "code": "INVALID_IMAGE_PATH",
    "message": "The uploaded plant image could not be accessed."
  }
}
```
HTTP status codes: `400` (bad input), `401` (unauthorized), `502` (upstream AI provider failure in Phase 2), `500` (unexpected server error).
