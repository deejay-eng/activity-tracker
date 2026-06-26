# Fake Step Detector

A production-ready system for detecting fake step data from health platforms (Health Connect on Android, HealthKit on iOS). The system collects multi-modal sensor and health data, computes fraud risk scores using a 5-tier detection engine, and uploads structured data to a backend server.

> **CRITICAL**: No step data may ever be deleted or discarded, regardless of risk score. All raw data is preserved in an unmarked collection. A separate marked collection stores computed risk scores and flags.

## Architecture

```mermaid
graph TB
    subgraph "User Device"
        HC[Health Connect / HealthKit]
        S[Sensors - Accel/Gyro/Mag/Baro]
        GPS[GPS / Location]
        AR[Activity Recognition]
        SC[Hardware Step Counter]
    end

    subgraph "Flutter App"
        HDC[Health Data Collector]
        SDC[Sensor Data Collector]
        LC[Location Collector]
        CB[5-Min Chunk Builder]
        FE[Local Fraud Engine]
        SQ[Sync Queue - Drift SQLite]
    end

    subgraph "Backend - FastAPI"
        API[REST API - Port 8000]

        CW[Celery Workers]
        FFT[FFT Service]
    end

    subgraph "Data Stores"
        MDB[(MongoDB - fake_step_detector)]
        RD[(Redis)]
    end

    HC --> HDC
    S --> SDC
    GPS --> LC
    AR --> LC
    SC --> SDC

    HDC --> CB
    SDC --> CB
    LC --> CB

    CB --> |raw_chunks| SQ
    CB --> FE
    FE --> |marked_chunks| SQ

    SQ --> API
    API --> MDB

    API --> |Queue| RD
    RD --> CW
    CW --> FFT
    CW --> MDB
```

## Project Structure

```
fake-step-detector/
├── apps/
│   ├── mobile/                    # Flutter app (Android + iOS)
│   │   ├── android/
│   │   ├── ios/
│   │   ├── lib/
│   │   │   ├── core/             # Theme, routing, constants, providers
│   │   │   ├── data/             # Models, datasources, repositories, database
│   │   │   ├── features/         # Onboarding, dashboard, chunk explorer, etc.
│   │   │   ├── services/         # Background, notifications, HMAC, anti-tamper
│   │   │   └── utils/
│   │   └── pubspec.yaml
│   └── server/                    # Python/FastAPI backend
│       ├── src/
│       │   ├── auth/             # JWT authentication
│       │   ├── chunks/           # Raw & marked chunk endpoints
│       │   ├── fraud/            # Fraud detection engine & API
│       │   ├── review/           # Manual review queue

│       ├── migrations/
│       ├── requirements.txt
│       └── Dockerfile
├── packages/
│   ├── fraud_detection/           # Shared Dart fraud scoring logic
│   │   └── lib/src/
│   │       ├── engine/           # 5-tier scoring: physical, regularity, temporal, cross-modal, spectral
│   │       ├── models/           # Chunk, risk score, flag data models
│   │       └── utils/            # FFT, statistics, chunk utilities
│   └── api_client/                # Dart API client for backend
├── docker-compose.yml
├── .github/workflows/
└── README.md
```

## 5-Minute Chunking System

All data is organized into **288 chunks per day** (5-minute windows):
- Chunk 0: 00:00 - 00:05
- Chunk 1: 00:05 - 00:10
- ...
- Chunk 287: 23:55 - 00:00

Each chunk contains aggregated health data, sensor readings, GPS points, and activity recognition events.

## Dual Collection Architecture

| Collection | Purpose | Mutability |
|-----------|---------|------------|
| `raw_chunks` | Stores data exactly as received | **Immutable** (append-only) |
| `marked_chunks` | Stores computed risk scores and flags | **Computed** (async, per chunk) |

**Both collections retain data forever**. Raw data is never deleted, filtered, or excluded.

## 5-Tier Fraud Detection Engine

| Tier | Category | Max Score | Examples |
|------|----------|-----------|----------|
| 1 | Physical Impossibility | 50 | Cadence >220 SPM, >500 steps in 15s, >100k steps/day |
| 2 | Machine Regularity | 30 | CV <3%, identical records, square-wave, cadence lock |
| 3 | Temporal Anomalies | 15 | Night activity 2-5AM, >4h continuous, backdated |
| 4 | Cross-Modal Inconsistency | 20 | Hardware mismatch, zero distance, no HR elevation |
| 5 | Spectral Analysis | 25 | FFT anomaly, washing machine, fan/motor, vehicle |

**Composite Score** = min(100, Tier1 + Tier2 + Tier3 + Tier4 + Tier5)

### Risk Labels

| Score Range | Label | Action |
|-------------|-------|--------|
| 0-30 | 🟢 Green | Accept, no action |
| 30-60 | 🟡 Yellow | Soft flag, log for analysis |
| 60-85 | 🟠 Orange | Hard flag, queue for manual review |
| 85-100 | 🔴 Red | Critical flag, escalate immediately (data NEVER deleted) |

## Quick Start

### Prerequisites

- Docker & Docker Compose
- Flutter SDK 3.22+
- Python 3.11+ (for local backend development)

### 1. Start Infrastructure

```bash
cd fake-step-detector

# Start MongoDB, Redis, API server, and Celery workers
docker-compose up -d

# With Mongo Express admin UI (dev only)
docker-compose --profile dev up -d
```

### 2. Initialize Database

```bash
cd apps/server
python -m migrations.init_db
```

### 3. Run Backend Locally (without Docker)

```bash
cd apps/server
pip install -r requirements.txt

# Start API server
uvicorn src.main:app --host 0.0.0.0 --port 8000 --reload

# Start Celery worker (separate terminal)
celery -A celery_worker.celery_app worker --loglevel=info
```

### 4. Run Flutter App

```bash
cd apps/mobile
flutter pub get
flutter run
```

## API Documentation

Once the server is running, access the interactive API docs at:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

### Key Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/auth/register` | Register device |
| POST | `/api/v1/auth/refresh` | Refresh JWT token |
| POST | `/api/v1/chunks/raw/batch` | Upload raw chunks |
| POST | `/api/v1/chunks/marked/batch` | Upload marked chunks |
| GET | `/api/v1/chunks/raw/{user_id}` | Get raw chunks by date |
| GET | `/api/v1/chunks/marked/{user_id}` | Get marked chunks by date |
| POST | `/api/v1/fraud/analyze` | Trigger fraud analysis |
| GET | `/api/v1/fraud/summary/{user_id}` | Get fraud summary |
| GET | `/api/v1/fraud/alerts/{user_id}` | Get fraud alerts |
| POST | `/api/v1/review/flag` | Flag for manual review |


## Ports

| Service | Port | Description |
|---------|------|-------------|
| FastAPI | 8000 | Backend API |
| MongoDB | 27018 | Database (separate from habit-engage) |
| Redis | 6380 | Cache & message broker |
| Mongo Express | 8081 | DB admin UI (dev profile only) |

## Testing

```bash
# Backend tests
cd apps/server
pytest tests/ -v --cov=src

# Flutter tests
cd apps/mobile
flutter test
flutter analyze
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `MONGODB_URL` | `mongodb://localhost:27018` | MongoDB connection URL |
| `DATABASE_NAME` | `fake_step_detector` | MongoDB database name |
| `REDIS_URL` | `redis://localhost:6380` | Redis connection URL |
| `JWT_SECRET` | Random | JWT signing secret |
| `API_PORT` | `8000` | Backend API port |
| `PLAY_INTEGRITY_ENABLED` | `false` | Enable Play Integrity API |
| `APP_ATTEST_ENABLED` | `false` | Enable App Attest |

## License

Private — Internal use only.
