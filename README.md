# COMMUTE IQ (Axiom) — Flutter + Pure Dart

Campus ride-pooling prototype with a **Flutter Material 3 frontend** and a **pure-Dart HTTP backend** (zero Docker/PostgreSQL needed to run locally or host).

## Folder Structure

```text
d:\projects\axiom 2\
├── frontend\           # Flutter Material 3 frontend (Web, Android, iOS, Desktop)
│   ├── lib\
│   │   ├── api\api_client.dart           # HTTP client talking to /api/*
│   │   ├── models\api_models.dart        # Shared Dart JSON models
│   │   ├── state\commute_controller.dart # App state & actions
│   │   ├── screens\                      # Home, Find, Match Results, Offer, My Rides, Planner, Rewards, Saved, Profile
│   │   ├── widgets\                      # MatchCard, RouteTimeline, StatusBadge, StreakSummaryCard
│   │   └── theme\commute_theme.dart      # Material 3 design tokens (Sora + DM Sans)
│   └── build\web\                        # Built web app served directly by the Dart backend
│
├── backend\            # Pure-Dart REST API server (dart:io — zero external DB required)
│   ├── bin\server.dart                   # HTTP server on PORT (default 8080) serving /api/* + Flutter web
│   ├── lib\                              # CommuteTime, models, RideMatchingEngine, JSON-backed CommuteStore
│   └── data\commute_iq_db.json           # Auto-created persisted JSON database
│
├── serverpod_archive\  # Original GitHub repo files (Serverpod + Flutter + docs) moved here intact
├── START_LOCAL.bat     # Double-click to run on http://localhost:8080
└── README.md
```

## Run Locally (Windows)

### Option 1 — One Click
Double-click `START_LOCAL.bat`. It starts the Dart backend and opens `http://localhost:8080`.

### Option 2 — Terminal
```powershell
# 1. Start the Dart backend (serves API + built Flutter web app)
cd "d:\projects\axiom 2\backend"
dart run bin/server.dart
```
Open **http://localhost:8080** in your browser.

To develop the Flutter frontend with hot reload:
```powershell
cd "d:\projects\axiom 2\frontend"
flutter run -d chrome
```

To rebuild the production Flutter web bundle after editing `frontend/lib/`:
```powershell
cd "d:\projects\axiom 2\frontend"
flutter build web --base-href /
```

## API Endpoints

- `GET  /api/health`
- `POST /api/seed` / `POST /api/reset`
- `GET  /api/campuses` / `/api/profiles` / `/api/campus-stops?campusId=1` / `/api/nearby-pairs?campusId=1`
- `GET  /api/rides/campus?campusId=1` / `/api/rides/driver?driverProfileId=1`
- `POST /api/rides/offer` / `/api/rides/find` / `/api/rides/make-my-match`
- `GET  /api/requests/rider?riderProfileId=2` / `/api/requests/driver?driverProfileId=1`
- `POST /api/requests/create` / `/api/requests/respond` / `/api/requests/complete`
- `POST /api/planner`
- `GET  /api/saved-requests?riderProfileId=2` / `POST /api/saved-requests`
- `GET  /api/area-demand?campusId=1`
- `GET  /api/rewards?profileId=2`

## Hosting Later
The Dart backend reads `PORT` from the environment and automatically serves `../frontend/build/web` from the same origin, so you can deploy it directly on **Render**, **Railway**, **Fly.io**, or any VPS with Dart installed:
- Build command: `cd frontend && flutter build web --base-href /`
- Start command: `cd backend && dart run bin/server.dart`
