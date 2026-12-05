# HR: house style

**Copperfern**, an engineering and design consultancy of about 400 people across a handful of
offices. Its tables are a staff directory, departments and pay history. Every HR problem uses
these tables and conventions; a problem declares only the tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `departments` | one row per department | `department_id int PK`, `name text`, `office text` |
| `employees` | one row per person ever employed (leavers stay in the table) | `employee_id int PK`, `full_name text`, `department_id int`, `manager_id int`, `job_title text`, `salary numeric(10,2)`, `hired_on date`, `left_on date` |
| `salary_changes` | one row per pay change | `change_id int PK`, `employee_id int`, `effective_on date`, `old_salary numeric(10,2)`, `new_salary numeric(10,2)` |
| `absences` | one row per period of leave | `absence_id int PK`, `employee_id int`, `kind text`, `starts_on date`, `ends_on date` |

## Conventions

- Ids are positive integers: employees from 1, departments in tens (10, 20, 30, …), salary
  changes and absences from 1.
- `employees.manager_id` is another `employee_id`. It is NULL for the chief executive, and for
  the odd new hire whose manager hasn't been recorded yet.
- `employees.department_id` is NULL for a new hire still waiting to be placed.
- `employees.left_on` is NULL while the person still works here; leavers keep their row.
- `departments.name`: `Engineering`, `Design`, `Finance`, `People`, `Sales`, `Operations`.
  `departments.office`: `Leeds`, `Bristol`, `Glasgow`, `Remote`.
- `absences.kind` is one of `annual`, `sick`, `parental`, `unpaid` (lower case).
- `salary` is the current annual salary, `numeric(10,2)` in one currency, from 26,000.00 to
  240,000.00. No negative or zero salaries.
- Dates are `date` (no time of day), between 2015 and 2025.
- Names are invented and varied; two people can share a name, so join on ids, never on names.
