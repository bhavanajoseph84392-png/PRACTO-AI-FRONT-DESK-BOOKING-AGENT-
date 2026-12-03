-- Drop in reverse dependency order so the script can be re-run
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS slots CASCADE;
DROP TABLE IF EXISTS patients CASCADE;
DROP TABLE IF EXISTS doctors CASCADE;
DROP TABLE IF EXISTS clinics CASCADE;

CREATE TABLE clinics (
    clinic_id      SERIAL PRIMARY KEY,
    name           TEXT NOT NULL,
    area           TEXT NOT NULL,
    city           TEXT NOT NULL,
    phone          TEXT NOT NULL,
    opening_hours  TEXT NOT NULL
);

CREATE TABLE doctors (
    doctor_id    SERIAL PRIMARY KEY,
    clinic_id    INT NOT NULL REFERENCES clinics(clinic_id),
    name         TEXT NOT NULL,
    speciality   TEXT NOT NULL,
    fee          NUMERIC(10,2) NOT NULL CHECK (fee >= 0),
    languages    TEXT NOT NULL
);

CREATE TABLE slots (
    slot_id      SERIAL PRIMARY KEY,
    doctor_id    INT NOT NULL REFERENCES doctors(doctor_id),
    start_time   TIMESTAMPTZ NOT NULL,
    end_time     TIMESTAMPTZ NOT NULL,
    status       TEXT NOT NULL DEFAULT 'free'
                 CHECK (status IN ('free', 'held', 'booked')),
    held_until   TIMESTAMPTZ,
    CHECK (end_time > start_time),
    UNIQUE (doctor_id, start_time)
);

CREATE TABLE patients (
    patient_id   SERIAL PRIMARY KEY,
    name         TEXT NOT NULL,
    email        TEXT NOT NULL UNIQUE,
    phone        TEXT NOT NULL
);

CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    patient_id   INT NOT NULL REFERENCES patients(patient_id),
    slot_id      INT NOT NULL UNIQUE REFERENCES slots(slot_id),
    status       TEXT NOT NULL DEFAULT 'booked'
                 CHECK (status IN ('booked', 'cancelled', 'completed', 'no-show')),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);