# HR: house style

**Copperfern**, an engineering and design consultancy of about 400 people across a handful of
offices. Its tables are a staff directory, departments and pay history. Every HR problem uses
these tables and conventions; a problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `departments` | one row per department | `department_id int PK`, `name text`, `office text` |
| `employees` | one row per person ever employed (leavers stay in the table) | `employee_id int PK`, `full_name text`, `department_id int`, `manager_id int`, `job_title text`, `level text`, `salary numeric(10,2)`, `hired_on date`, `left_on date` |
| `salary_changes` | one row per pay change | `change_id int PK`, `employee_id int`, `effective_on date`, `old_salary numeric(10,2)`, `new_salary numeric(10,2)` |
| `salary_history` | one row per salary a person has been on, starting salary first; unique on (`employee_id`, `effective_on`) | `record_id int PK`, `employee_id int`, `effective_on date`, `salary int` |
| `absences` | one row per period of leave | `absence_id int PK`, `employee_id int`, `kind text`, `starts_on date`, `ends_on date` |
| `public_holidays` | one row per closure date per region list; primary key (`holiday_on`, `region`) | `holiday_on date`, `region text`, `name text` |
| `applicants` | one row per applicant record on the careers site (recruiting; one person can have several) | `applicant_id int PK`, `full_name text`, `email text`, `phone text`, `cv_url text`, `portfolio_url text`, `created_at timestamp` |

## Conventions

- Ids are positive integers: employees from 1, departments in tens (10, 20, 30, …), salary
  changes and absences from 1.
- `employees.manager_id` is another `employee_id`. It is NULL for the chief executive, and for
  the odd new hire whose manager hasn't been recorded yet.
- Reporting lines have no cycles: following `manager_id` upwards always ends at someone whose
  `manager_id` is NULL. Each such person is the top of a separate tree.
- A leaver's row keeps the `manager_id` they had when they left (it can point at a current
  employee or at another leaver). When someone leaves, their reports are moved to another
  manager, so a current employee's `manager_id` is always a current employee, or NULL.
- `employees.department_id` is NULL for a new hire still waiting to be placed.
- `employees.left_on` is NULL while the person still works here; leavers keep their row. It is
  set only once someone has actually left, so it is never a future date (no notice periods).
- `departments.name`: `Engineering`, `Design`, `Finance`, `People`, `Sales`, `Operations`,
  `Legal`.
  `departments.office`: `Leeds`, `Bristol`, `Glasgow`, `Remote`. A name can repeat across
  offices (Engineering in Leeds and Engineering in Bristol are two departments), so join and
  group on `department_id`, never on `name`.
- `absences.kind` is one of `annual`, `sick`, `parental`, `unpaid` (lower case).
  `starts_on` and `ends_on` are the first and last days away, both included (a one-day absence
  has them equal); `ends_on` is never before `starts_on`. An absence can start or end on a
  weekend.
- `public_holidays` is the company closure calendar, merged from two lists: `region` is
  `England and Wales` or `Scotland`. Copperfern closes on every listed date in every office, so
  a date on both lists appears twice. A holiday on a weekend is listed on its real date, usually
  with a weekday `… (substitute day)` row as well. Weekends are Saturday and Sunday.
- `salary` is the current annual salary, `numeric(10,2)` in one currency, from 26,000.00 to
  240,000.00. No negative or zero salaries.
- `salary_history` was migrated from the old payroll system: an employee's first record is the
  starting salary on joining, and each later record is the salary from that date. `salary` there
  is in whole currency units (`int`), as pay letters state it. `record_id` follows the order
  records were loaded, not `effective_on`: some history was back-filled later.
- Dates are `date` (no time of day), between 2015 and 2025.
- Names are invented and varied; two people can share a name, so join on ids, never on names.
- `employees.level` is the career level, `L1` (graduate) to `L6` (director), never NULL. The
  text sorts in level order (single digit), so `ORDER BY level` is `L1` first.
- `applicants` are people who applied, not staff; they don't link to `employees`. Ids from
  1001. `email` can be NULL, empty or only spaces, and is typed as people typed it (stray
  leading/trailing spaces, mixed case) but never has a space inside it; emails use reserved `.example` domains
  (`postbox.example`, `inbox.example`, `mail.example`, `fastmail.example`). `phone`, `cv_url`
  and `portfolio_url` are optional and can be NULL, `''` or only spaces. URLs live under
  `https://files.example/cv/…` and `https://portfolio.example/…`; phones are UK-style
  `07700 9xxxxx`. `created_at` is a plain `timestamp` in 2025; records imported in one batch
  share a `created_at`.

### Added for training records (2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `courses` | one row per course in the training catalogue | `course_code text PK`, `title text`, `mandatory boolean` |
| `training_completions` | one row each time someone finishes a course | `completion_id int PK`, `employee_id int`, `contractor_name text`, `course_code text`, `completed_on date` |

- `courses.course_code` is a short upper-case code with a number: `HS-101` (Health and safety
  at work), `DP-101` (Data protection basics), `EQ-101` (Equality and inclusion), `FA-201`
  (First aid at work), `CAD-310`, `PM-220`, `FIRE-01`, `PRES-150`. `mandatory` is never NULL;
  a mandatory course is required of every current employee.
- `training_completions`: contractors take courses alongside staff. Their rows have
  `employee_id` NULL and their name in `contractor_name`; a staff row has `contractor_name`
  NULL (exactly one of the two is set). Contractors are not in `employees`. A course can be
  completed more than once by the same person; any completion counts.
- Absences can run into 2026, or lie wholly in it: leave is booked ahead, so `starts_on` and
  `ends_on` can fall as late as the summer of 2026. This is the one exception to dates ending in 2025.

### Added for performance reviews (2026-12-10)

| Table | Grain | Key columns |
|---|---|---|
| `review_scores` | one row per employee per review year; primary key (`employee_id`, `review_year`) | `employee_id int`, `review_year int`, `q1_score smallint`, `q2_score smallint`, `q3_score smallint`, `q4_score smallint` |

- Copperfern reviews everyone once a quarter and keeps the year **wide**, as the old
  spreadsheet did: one column per quarter. Scores are whole numbers from 1 (poor) to 5
  (outstanding).
- A quarter's score is NULL when no review took place that quarter (the person joined
  mid-year, was on long leave, or had left). A year can have every quarter NULL: the row is
  created for everyone in January and filled in as reviews happen.
- `review_year` is 2023 to 2025.

### Added for timesheets (2026-12-22)

| Table / column | Grain | Key columns |
|---|---|---|
| `timesheets` | one row per timesheet handed in, usually one per person per week | `timesheet_id int PK`, `employee_id int`, `week_starting date`, `hours numeric(4,1)` |
| `employees` (extra column) | | `cost_centre text` |

- Timesheets come from a separate time-tracking tool where people type their own employee number,
  so `timesheets.employee_id` has no foreign key: it can be NULL, or a number nobody in `employees`
  has. Someone can hand in two timesheets for one week. Ids from 3001.
- `week_starting` is a Monday. `hours` is in half hours and can be 0.
- `employees.cost_centre` is where the person's time is charged: `CC-` and three digits (`CC-210`).
- `job_title` and `cost_centre` are filled in by hand after someone joins, so in timesheet problems
  either can be NULL, `''` or only spaces. A blank one means missing, the same as NULL.
