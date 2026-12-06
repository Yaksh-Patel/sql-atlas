# Healthcare: house style

**Willowbank Health**, an invented network of outpatient clinics offering routine check-ups,
physiotherapy and dental care. Its tables cover bookings and scheduling only: no diagnoses,
treatments or other clinical details, and every person in the data is invented. A problem
declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `clinics` | one row per clinic | `clinic_id int PK`, `name text`, `city text`, `opened_on date` |
| `providers` | one row per clinician | `provider_id int PK`, `full_name text`, `clinic_id int`, `specialty text` |
| `patients` | one row per patient record (registration form) | `patient_id int PK`, `clinic_id int`, `full_name text`, `email text`, `registered_at timestamp` |
| `appointments` | one row per booked appointment | `appointment_id int PK`, `patient_id int`, `provider_id int`, `status text`, `booked_at timestamp`, `scheduled_at timestamp`, `duration_min int` |

## Conventions

- Ids are positive integers: clinics from 1, providers from 100, patients from 1000,
  appointments from 5000.
- `appointments.status` is one of `scheduled` (still in the future), `completed`, `no_show`,
  `cancelled` (lower case, snake case).
- `providers.specialty`: `general_practice`, `physiotherapy`, `dental`, `nutrition`,
  `paediatrics`.
- `patients.email` is typed in by front-desk staff, so it can have mixed case and stray leading
  or trailing spaces; it is NULL when the patient gave none. Addresses use the reserved
  `example.com`, `example.org` and `example.net` domains.
- No money columns. Timestamps are `timestamp` (no time zone), read as clinic local time,
  between 2023 and 2025; appointments start on the quarter hour.
- `appointments.duration_min` is the booked length of the slot in minutes: a positive multiple
  of 15, usually 15 to 60, up to 240 for long sessions. A slot covers the half-open interval
  [`scheduled_at`, `scheduled_at + duration_min minutes`), so a 09:00 slot of 30 minutes ends
  as the 09:30 slot begins. Clinics open 07:00 to 21:00, so no slot runs past midnight. A
  problem includes the column only when it needs slot lengths.
- Names are invented and varied; no real people, clinics or health providers.
