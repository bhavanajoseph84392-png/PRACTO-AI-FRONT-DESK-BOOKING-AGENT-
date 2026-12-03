# Practo AI Front Desk — Part 0: Database Setup

## Project overview

Practo AI Front Desk is an AI assistant that helps patients find doctors and manage clinic visits. It will use tools to search doctors by speciality, location, fee, and language, check available appointment slots, and book, move, or cancel appointments. This repository is Part 0: the PostgreSQL database schema and sample data that those tools will use. The data is hosted on Supabase.

## Status

- Part 0 (database schema and sample data) is complete and verified on Supabase.
- Part 1 (booking tools) is in progress.

## Database schema

`db/schema.sql` creates the following tables. All primary keys are `SERIAL`.

### clinics

| Column | Type | Constraints |
| --- | --- | --- |
| clinic_id | SERIAL | PRIMARY KEY |
| name | TEXT | NOT NULL |
| area | TEXT | NOT NULL |
| city | TEXT | NOT NULL |
| phone | TEXT | NOT NULL |
| opening_hours | TEXT | NOT NULL |

### doctors

| Column | Type | Constraints |
| --- | --- | --- |
| doctor_id | SERIAL | PRIMARY KEY |
| clinic_id | INT | NOT NULL, REFERENCES clinics(clinic_id) |
| name | TEXT | NOT NULL |
| speciality | TEXT | NOT NULL |
| fee | NUMERIC(10,2) | NOT NULL, CHECK (fee >= 0) |
| languages | TEXT | NOT NULL |

### slots

| Column | Type | Constraints |
| --- | --- | --- |
| slot_id | SERIAL | PRIMARY KEY |
| doctor_id | INT | NOT NULL, REFERENCES doctors(doctor_id) |
| start_time | TIMESTAMPTZ | NOT NULL |
| end_time | TIMESTAMPTZ | NOT NULL |
| status | TEXT | NOT NULL, DEFAULT 'free', CHECK (status IN ('free', 'held', 'booked')) |
| held_until | TIMESTAMPTZ | NULL |
| — | — | UNIQUE (doctor_id, start_time) |
| — | — | CHECK (end_time > start_time) |

### patients

| Column | Type | Constraints |
| --- | --- | --- |
| patient_id | SERIAL | PRIMARY KEY |
| name | TEXT | NOT NULL |
| email | TEXT | NOT NULL, UNIQUE |
| phone | TEXT | NOT NULL |

### appointments

| Column | Type | Constraints |
| --- | --- | --- |
| appointment_id | SERIAL | PRIMARY KEY |
| patient_id | INT | NOT NULL, REFERENCES patients(patient_id) |
| slot_id | INT | NOT NULL, UNIQUE, REFERENCES slots(slot_id) |
| status | TEXT | NOT NULL, DEFAULT 'booked', CHECK (status IN ('booked', 'cancelled', 'completed', 'no-show')) |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

**Known limitation:** `appointments.slot_id` is `UNIQUE`, so a cancelled appointment still occupies its slot until the booking code updates or removes that row. Also, `slots.status` is not automatically kept in sync with `appointments`.

**How the constraints prevent double booking:** `slots UNIQUE (doctor_id, start_time)` ensures a doctor cannot have two slots starting at the same moment. `appointments.slot_id UNIQUE` ensures a single slot can have at most one appointment row, so two patients cannot both book it. The `CHECK` constraints keep `status` values valid on both tables, and `CHECK (end_time > start_time)` rejects malformed time ranges. The `held` status with `held_until` reserves a slot temporarily while a booking is being confirmed; if the hold expires, the slot should be treated as free again.

## Sample data

`db/seed.sql` loads:

- **5 clinics** across Hyderabad and Visakhapatnam.
- **15 doctors**, covering **7 specialities**: Dermatology, General Physician, Gynaecology, Cardiology, Orthopaedics, Paediatrics, and Neurology.
- **5 test patients** with example.com email addresses.
- **840 free slots**: every doctor gets 14 days × 4 hourly start times (10:00, 11:00, 16:00, 17:00 IST), so 56 slots per doctor × 15 doctors.

Slot times are stored as `TIMESTAMPTZ` (timezone-aware). The seed generates them in the `Asia/Kolkata` timezone, one hour per slot. Slot dates are relative to the day the seed is run, starting tomorrow; re-running on another day gives different dates but the same count.

## Setup steps

1. Create a new project in [Supabase](https://supabase.com).

   > **Note:** When creating the Supabase project, choose to run without Row Level Security (RLS). RLS is off for Stage 1. Privacy is enforced in the Python backend. Do not expose the Supabase anon key in any client-side code.

2. **Warning:** `db/schema.sql` drops and recreates all tables, so running it deletes existing data. Run it only on a fresh or test database.
3. In the Supabase SQL Editor, run the contents of `db/schema.sql`.
4. Then run the contents of `db/seed.sql`.
5. Verify the load with:

```sql
SELECT
  (SELECT count(*) FROM clinics)      AS clinics,
  (SELECT count(*) FROM doctors)      AS doctors,
  (SELECT count(*) FROM patients)     AS patients,
  (SELECT count(*) FROM slots)        AS slots,
  (SELECT count(*) FROM appointments) AS appointments;
```

Expected (verified on a fresh load): 5 clinics, 15 doctors, 5 patients, 840 slots, 0 appointments.

Connection details are not stored in this repository; use the Supabase dashboard or your own local environment file (`.env`, which is git-ignored).

## Model

The AI model has not been chosen yet.

## Known gaps

The following are planned but **not built yet**:

- Row Level Security (RLS) policies. RLS is currently off; privacy is enforced in the Python backend for Stage 1.
- Booking tools (search doctors, check slots, book, move, cancel).
- MCP server exposing those tools.
- Email notifications.
- Human handoff.
- Clinic dashboard.
- Evaluations (evals).
- Choice of AI model.

## Repository layout

```
Business Labs Project -2/
├── README.md
├── .gitignore
└── db/
    ├── schema.sql
    └── seed.sql
```
