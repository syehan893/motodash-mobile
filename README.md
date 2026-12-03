# Motodash Mobile

Flutter client for the Motodash multi-branch car & motorcycle wash operations platform.

## Stack

- Flutter 3.27+ / Dart 3.6+
- Clean Architecture (feature-first): `presentation` · `domain` · `data`
- State: Riverpod
- Navigation: go_router
- HTTP: Dio + JWT auth interceptor
- Tokens: flutter_secure_storage
- Typography: Plus Jakarta Sans (google_fonts)
- UI: Airbnb-inspired neutrals + coral CTA (`#FF385C`)

## Project structure

```
lib/
  app/                 # MaterialApp + go_router
  core/                # theme tokens, network, storage, errors
  features/
    auth/
    branch/
    services/
    home/              # role-aware shell (Washer / Owner)
    queue/             # stub (next wave)
    job/               # stub
    membership/        # stub
    analytics/         # stub
    employees/         # stub
    accounting/        # stub
  shared/widgets/
```

## Run

```bash
flutter pub get

# Mock-first UI work (no Nest required)
flutter run --dart-define=USE_MOCK_API=true

# Against local Nest API (fallback to mock if unreachable)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1

# iOS simulator / desktop localhost
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

Android emulator uses `10.0.2.2` to reach the host machine.

### Demo credentials (mock / expected Nest seed)

| Role   | Identifier           | Password    |
|--------|----------------------|-------------|
| Owner  | `owner@motodash.id`  | `Password123` |
| Washer | `washer@motodash.id` | `Password123` |
| Washer | `+6281234567890`     | `Password123` |

## Nest API contracts (expected)

Base URL configurable via `API_BASE_URL` (default `http://localhost:3000/api/v1`).

| Method | Path | Notes |
|--------|------|-------|
| POST | `/auth/login` | `{ identifier, password }` → `{ accessToken, refreshToken, user }` |
| POST | `/auth/refresh` | `{ refreshToken }` |
| POST | `/auth/logout` | Bearer |
| GET | `/auth/me` | Bearer |
| GET | `/branches` | Bearer |
| GET | `/branches/:id` | Bearer |
| GET | `/branches/:id/services` | Bearer |

When the API is unreachable (or `USE_MOCK_API=true`), the app uses in-memory mock data so UI work can continue.

## Analyze / test

```bash
flutter analyze
flutter test
```
