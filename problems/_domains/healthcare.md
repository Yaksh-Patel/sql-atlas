# Healthcare: house style

**Willowbank Health**, an invented network of outpatient clinics offering routine check-ups,
physiotherapy and dental care, with a small inpatient unit at one site (recovery and rehab
wards). Its tables cover bookings, scheduling, ward stays and the bare numbers of routine
check-up lab results: no diagnoses, treatments, reference ranges or other clinical details, and
every person in the data is invented. A problem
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
- `appointments.status` is one of `scheduled`, `completed`, `no_show`, `cancelled` (lower case,
  snake case). `scheduled` means not yet marked: usually the slot is still in the future, but a
  past slot stays `scheduled` until the desk updates it, so a `scheduled` appointment can be
  dated before a `completed` one in the same data.
- `providers.specialty`: `general_practice`, `physiotherapy`, `dental`, `nutrition`,
  `paediatrics`.
- `patients.email` is typed in by front-desk staff, so it can have mixed case and stray leading
  or trailing spaces. When the patient gave none it is NULL, or the form saved it empty or only
  spaces; a blank email means no email, the same as NULL, never an address two records share.
  Addresses use the reserved `example.com`, `example.org` and `example.net` domains.
- No money columns. Timestamps are `timestamp` (no time zone), read as clinic local time,
  between 2023 and 2025.
- `appointments.duration_min` is the booked length of the slot in minutes: a positive multiple
  of 15, usually 15 to 60, up to 240 for long sessions. A slot covers the half-open interval
  [`scheduled_at`, `scheduled_at + duration_min minutes`), so a 09:00 slot of 30 minutes ends
  as the 09:30 slot begins. A problem includes the column only when it needs slot lengths.
- Clinics open 07:00 to 21:00, and most appointments start on the quarter hour within those
  hours. Not all: a clinician can fit a patient in at any minute, and the out-of-hours service
  books slots at any time of night, so a late slot can run past midnight into the next day. An
  appointment booked without a time is stored at 00:00 on its day.
- Names are invented and varied; no real people, clinics or health providers.

## Supply room stock takes (added 2026-12-06)

| Table | Grain | Key columns |
|---|---|---|
| `previous_count`, `latest_count` (or any `<when>_count`) | one row per line of a supply-room stock-take sheet | `line_id int PK`, `shelf text`, `item_code text`, `quantity int` |

- Consumables only (gloves, masks, swabs, dressings, ice packs, resistance bands), no medicines.
- `item_code` is three capital letters, a hyphen and two digits (`GLV-02`, `ICE-70`). Codes are
  typed by hand, so they can arrive in lower case or with stray spaces at either end.
- `shelf` is a letter and a digit (`A1` to `F6`). An item can have several lines in one stock
  take (several shelves or boxes); its quantity is the total of its lines.
- `quantity` is a whole number of units; NULL (left blank on the sheet) means none were found.

## Lab result exports (added 2026-12-09)

| Table | Grain | Key columns |
|---|---|---|
| `lab_export`, `record_export` (or any `<system>_export`) | one line of one system's nightly export of lab results | `line_no int PK`, `patient_id int`, `test_code text`, `taken_on date`, `value numeric`, `unit text` |

- Blood tests from routine check-ups only, as bare numbers: no reference ranges, flags,
  interpretations or diagnoses. Codes and units: `HBA1C` (`mmol/mol`), `CHOL` and `GLU`
  (`mmol/L`), `FERR` (`ug/L`), `VITD` (`nmol/L`), `TSH` (`mU/L`), `B12` (`ng/L`), and `INR`,
  a ratio with no unit (`unit` NULL).
- `line_no` numbers the lines of one export file from 1; it never identifies a result across
  exports.
- `test_code` and `unit` can be typed differently by each system (lower case, stray spaces at
  either end); they are compared after `upper(trim(…))`. A unit is never an empty string.
- `value` is NULL when the sample couldn't be analysed. The same result can legitimately appear
  on several lines (repeat samples on the same day).

## Inpatient unit (added 2026-12-09)

One Willowbank site has a small inpatient unit for patients recovering after day surgery or on
intensive rehabilitation.

| Table | Grain | Key columns |
|---|---|---|
| `wards` | one row per ward | `ward_id int PK`, `name text` |
| `stays` | one patient's spell on one ward | `stay_id int PK`, `patient_id int`, `ward_id int`, `admitted_at timestamp`, `discharged_at timestamp` |

- Ward ids from 10; ward names are trees (`Larch`, `Rowan`, `Hazel`, `Alder`, `Birch`, …).
  Stay ids from 20000.
- `discharged_at` is NULL while the patient is still on the ward, and otherwise later than
  `admitted_at`. A stay covers the half-open interval [`admitted_at`, `discharged_at`).
- A move to another ward ends one stay and starts a new one at the same moment, so a patient's
  stays never overlap.
- Nurses hand over at 07:00, 15:00 and 23:00. Stays run round the clock (unlike most
  appointments, they routinely cross midnight) and are recorded to the minute.
- A reporting window is given as a one-row `report_period (first_day date, last_day date)`,
  both days included.

## Visit types (added 2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `visit_types` | one row per kind of visit Willowbank books | `visit_type text PK`, `label text`, `is_active boolean` |

- `appointments.clinic_id int`: the clinic the appointment is at. `appointments.visit_type text`:
  the kind of visit, a `visit_types.visit_type` (never NULL).
- `visit_type` codes are lower-case snake case: `gp_checkup`, `physio_session`,
  `dental_checkup`, `dental_hygiene`, `nutrition_consult`, `child_review`, and the withdrawn
  `posture_class` and `sports_massage`. `label` is the plain name shown to patients
  (`GP check-up`).
- `is_active` is false for a kind that is no longer offered; its old appointments stay in the
  data.
- Clinic names are short place names (`Harbourside`, `Eastgate`, `Millbrook`), in invented
  towns (`Kestwick`, `Brantley`, `Hollins Cross`).

## Physiotherapy referrals (added 2026-12-10)

A GP check-up can end in a referral to physiotherapy. The physiotherapy team first sees the
patient for an assessment, then books a course of sessions.

| Table / column | Meaning |
|---|---|
| `referrals` | one row per referral: `referral_id int PK` (from 40000), `patient_id int`, `referred_on date` (the day the referral was received) |
| `appointments.referral_id int` | the referral an appointment was booked under; NULL for an appointment booked without one |

- Referral appointments mostly use the visit types `physio_assessment` (label `Physiotherapy
  assessment`) and `physio_session`, but other visits (a GP follow-up) can be booked under a
  referral too, so filter on the visit type. A referral can have several of each (a missed slot is
  rebooked, a repeat assessment is booked), and a patient can have several referrals, each with
  its own appointments.
- Appointments are recorded against a referral by hand, so now and then one is dated before the
  referral was received, or a session before the assessment.
- Promises are counted in calendar days, by `scheduled_at::date`, never in 24-hour periods.
