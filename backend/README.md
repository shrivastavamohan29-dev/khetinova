# AgriNova Backend

> **One platform for every farming need.**

AgriNova is an AI-powered agricultural platform that helps farmers make smarter decisions by combining farm data, weather intelligence, market prices, crop disease detection, and a Gemini-powered AI assistant — all in one place.

This repository contains the **FastAPI backend** that powers the AgriNova Flutter mobile application.

---

## Architecture Overview

```
backend/
│
├── app/
│   ├── main.py                    # FastAPI entry point, middleware, router wiring
│   │
│   ├── core/
│   │   ├── config.py              # Pydantic Settings — all env vars
│   │   ├── database.py            # Async SQLAlchemy engine, session, Base, get_db()
│   │   ├── security.py            # Password hashing, JWT creation/decoding
│   │   ├── logging.py             # Structured logging setup
│   │   └── exceptions.py          # Custom exceptions + global handlers
│   │
│   ├── models/
│   │   ├── base.py                # TimestampMixin (created_at, updated_at)
│   │   ├── user.py                # User, FarmerProfile
│   │   ├── farm.py                # Farm, Field
│   │   └── crop.py                # Crop, CropCycle, FarmTask, FarmExpense
│   │
│   ├── schemas/
│   │   ├── base.py                # AgriNovaBase, TimestampSchema
│   │   ├── user.py                # UserCreate/Update/Response, FarmerProfileCreate/Update/Response
│   │   ├── farm.py                # FarmCreate/Update/Response, FieldCreate/Update/Response
│   │   └── crop.py                # CropCreate/Update/Response, CropCycle*, FarmTask*, FarmExpense*
│   │
│   ├── crud/
│   │   ├── base.py                # Generic async CRUDBase[Model, Create, Update]
│   │   ├── user.py                # CRUDUser, CRUDFarmerProfile
│   │   ├── farm.py                # CRUDFarm, CRUDField
│   │   └── crop.py                # CRUDCrop, CRUDCropCycle, CRUDFarmTask, CRUDFarmExpense
│   │
│   ├── api/
│   │   └── v1/
│   │       ├── router.py          # Master v1 router (all phase placeholders)
│   │       └── system.py          # GET /health, GET /info
│   │
│   ├── services/                  # Business logic layer (Phase 3+)
│   ├── ml/                        # ML models, Gemini, RAG (Phase 4+)
│   └── utils/                     # Shared helpers
│
├── tests/
│   ├── conftest.py                # Session-scoped TestClient fixture
│   ├── test_phase1.py             # 22 Phase 1 tests
│   └── test_phase2.py             # 45 Phase 2 tests
│
├── alembic/
│   ├── env.py                     # Migration environment (imports all models)
│   ├── script.py.mako
│   └── versions/                  # Migration files live here
│
├── .env                           # Local secrets — NEVER commit
├── .env.example                   # Template
├── .gitignore
├── requirements.txt
├── alembic.ini
├── pytest.ini
└── README.md
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | FastAPI 0.141+ |
| Server | Uvicorn |
| Database | PostgreSQL 15+ |
| ORM | SQLAlchemy 2.0.52+ (async, Python 3.14 compatible) |
| Migrations | Alembic |
| DB Driver | psycopg3 (binary, async) |
| Validation | Pydantic v2 |
| Auth | JWT (python-jose) + bcrypt (passlib) |
| HTTP Client | httpx |
| Testing | pytest + TestClient |

---

## Database Models

### Phase 2 introduces these tables:

| Table | Description |
|---|---|
| `users` | Core identity — email, phone, hashed password, role, active/verified flags |
| `farmer_profiles` | Agriculture profile — location (state/district/village), experience, preferred crops |
| `farms` | A physical farm — area, soil type, irrigation, GPS coordinates |
| `fields` | A plot within a farm — tracks individual crop cycles |
| `crops` | Master crop catalogue — wheat, rice, etc. (verified data only) |
| `crop_cycles` | One growing season on a field — sowing to harvest, health status |
| `farm_tasks` | Actionable tasks — fertilise, irrigate, harvest, etc. |
| `farm_expenses` | Financial records — seeds, labour, machinery, etc. |

### Relationship chain:
```
User (1) ──────────────── (1) FarmerProfile
                               │
                          (1:N) Farms
                               │
                          (1:N) Fields
                               │
                          (1:N) CropCycles ◄── Crop (many:1)
                               │
                    ┌──────────┴──────────┐
               (1:N) FarmTasks     (1:N) FarmExpenses
```

---

## Requirements

- Python 3.11+ (tested on 3.14)
- PostgreSQL 15+
- pip

---

## Setup

### 1. Navigate to the backend

```powershell
cd "C:\Users\ANUJ KUMAR\Desktop\khetinova\backend"
```

### 2. Create and activate virtual environment

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
```

> If you get an execution policy error:
> `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`

### 3. Install dependencies

```powershell
pip install -r requirements.txt
```

---

## PostgreSQL Configuration

### You need to create the database manually.

1. Open **pgAdmin** or **psql** and run:

```sql
CREATE DATABASE agrinova;
CREATE USER agrinova_user WITH PASSWORD 'your_secure_password';
GRANT ALL PRIVILEGES ON DATABASE agrinova TO agrinova_user;
-- PostgreSQL 15+ requires this additional grant:
\c agrinova
GRANT ALL ON SCHEMA public TO agrinova_user;
```

2. Note your connection string — you will need it in `.env`.

---

## Environment Variables

Copy the template and fill in your values:

```powershell
copy .env.example .env
```

Minimum required values in `.env`:

```env
DATABASE_URL=postgresql+psycopg://agrinova_user:your_secure_password@localhost:5432/agrinova
JWT_SECRET_KEY=a-long-random-secret-at-least-32-chars
DEBUG=true
```

> **Never commit `.env` to version control.** It is in `.gitignore`.

---

## Database Migrations (Alembic)

### Create the initial migration (generates SQL from your models):

```powershell
cd "C:\Users\ANUJ KUMAR\Desktop\khetinova\backend"
.\venv\Scripts\Activate.ps1
alembic revision --autogenerate -m "initial database models"
```

### Apply all pending migrations:

```powershell
alembic upgrade head
```

### Roll back one step:

```powershell
alembic downgrade -1
```

### View migration history:

```powershell
alembic history --verbose
```

### Check current DB revision:

```powershell
alembic current
```

> **Important:** Never use `Base.metadata.create_all()` in production. Always use Alembic.

---

## Running the Server

```powershell
cd "C:\Users\ANUJ KUMAR\Desktop\khetinova\backend"
.\venv\Scripts\Activate.ps1
python -m uvicorn app.main:app --reload
```

Accessible at **http://localhost:8000**

To bind all interfaces (for Flutter on a physical device):

```powershell
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

---

## API Documentation

| URL | Description |
|---|---|
| http://localhost:8000/docs | Swagger UI (interactive) |
| http://localhost:8000/redoc | ReDoc (read-only) |
| http://localhost:8000/openapi.json | Raw OpenAPI schema |

---

## Key Endpoints (Phase 1 & 2)

| Method | URL | Description |
|---|---|---|
| GET | `/` | Welcome — confirms API is reachable |
| GET | `/api/v1/system/health` | Liveness + DB connectivity check |
| GET | `/api/v1/system/info` | App metadata, version, phase roadmap |

> Authentication endpoints (`/api/v1/auth/*`) will be added in Phase 3.

---

## Running Tests

```powershell
cd "C:\Users\ANUJ KUMAR\Desktop\khetinova\backend"
.\venv\Scripts\Activate.ps1
python -m pytest tests/ -v
```

Expected result: **67 passed** (22 Phase 1 + 45 Phase 2)

Tests run without a live database — all Phase 2 model/schema/CRUD tests are offline. The health test gracefully handles both DB-up (200) and DB-down (503).

---

## Error Response Format

```json
{
  "success": false,
  "message": "Resource not found",
  "error_code": "NOT_FOUND"
}
```

Validation errors:

```json
{
  "success": false,
  "message": "Request validation failed",
  "error_code": "VALIDATION_ERROR",
  "details": {
    "fields": [
      { "field": "body.email", "message": "value is not a valid email address" }
    ]
  }
}
```

---

## Future Phases

| Phase | Feature |
|---|---|
| **Phase 3** | **Authentication — JWT, Farmer registration, login, refresh** |
| Phase 4 | Farm, Field & Crop management + Crop Calendar |
| Phase 5 | AI Crop Doctor — image upload + disease detection |
| Phase 6 | Farm Intelligence Engine — risk prediction, recommendations |
| Phase 7 | Weather & Market (Mandi) Intelligence |
| Phase 8 | Marketplace — buy/sell, cart, orders |
| Phase 9 | Livestock management |
| Phase 10 | Gemini AI Assistant with RAG & Knowledge Base |
| Phase 11 | Education, Government Schemes, Agriculture Officers |
| Phase 12 | Notifications & Admin panel |
| Phase 13 | Security hardening, Docker, CI/CD, Flutter integration |

---

## AgriNova Farm Intelligence Engine

The long-term core of AgriNova combines:

```
Farmer + Farm + Crop + Disease + Weather + Market + Expenses + History + AI
```

to answer one powerful question:

> **"What should this farmer do next?"**

Every model, relationship, and service in this codebase is designed to feed into that engine.
