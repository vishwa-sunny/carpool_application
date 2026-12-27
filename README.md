# COMMUTE IQ

**Smarter Matches. Better Commutes.**

COMMUTE IQ is a campus ride-pooling application built with **Flutter (Material 3)** and a **pure-Dart REST backend**. It replaces manual WhatsApp ride searches with deterministic route, time-window, and recurring-day matching for students and campus commuters.

---

## Product Preview

### Home & Active Campus Rides
![Home Screen](screenshots/home.png)

### Find a Ride & Quick Demo Scenarios
![Find a Ride](screenshots/find-ride.png)

### Commute Streak & Rewards
![Commute Streak and Rewards](screenshots/rewards.png)

---

## Key Features
- **Deterministic Route & Time Matching** — Matches riders and drivers by ordered stops, pickup time window, vehicle type (`Car` / `Bike`), recurring travel days, and per-day seat availability.
- **Make My Match** — When no exact ride is available, explores ±15 minute time alternatives and nearby sample stops with transparent adjustment notes.
- **Offer & Manage Rides** — Drivers can post multi-stop routes, manage incoming requests, and update seat counts per day.
- **Weekly Commute Planner** — Live Monday–Sunday commute status computed from persisted requests and matching rides.
- **Streaks & Rewards** — Dual-confirmation ride completion tracking with consecutive-day streaks and demo badges.
- **Area-Level Demand** — Privacy-safe aggregate rider demand summaries without exposing exact addresses.

---

## Run Locally

### Windows (One Click)
Double-click `START_LOCAL.bat` to build/start the Dart server and open `http://localhost:8080`.

### Terminal
```bash
# Build Flutter web frontend
cd frontend
flutter build web --base-href /

# Start Dart backend (serves both /api/* and the Flutter web app)
cd ../backend
dart run bin/server.dart
```

---

## Deploy
Includes a production `Dockerfile` and `render.yaml` Blueprint for one-click deployment on **Render**, **Railway**, or any Docker host.
