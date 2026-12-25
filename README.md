# Riverside Physical Therapy Clinic

PostgreSQL database for a fictional clinic. It keeps patient visits, treatments, staff assignments and self-pay bills in one relational model.

## Database design

There are seven main tables. `VisitTreatment` connects a visit to its treatment and therapist. `AideAssignment` records the time spent by an aide during a visit.

[Full database diagram](docs/clinic-erd.png) | [Patient and visit relationship](docs/patient-visit.png)

![Patient and visit relationship](docs/patient-visit.png)

The treatment table holds the standard fee, but each visit records the actual charged fee separately. This means a later price change does not change the amount billed for an earlier visit.

## Reports

- Visit details with treatments, therapists and charges
- Time spent by aides and total hours worked
- Monthly self-pay invoices, excluding insured visits
- Patients without visits and treatment usage ranking
- Missing treatments, aide scheduling conflicts and out-of-visit assignments

The original saved November report shows two self-pay invoices, for $160.00 and $60.00. [Invoice detail](docs/evidence/november-invoices.csv) and [treatment usage](docs/evidence/treatment-usage.csv) contain excerpts from those results.

## Running the database

Create an empty PostgreSQL database in pgAdmin. Open Query Tool and run these files in order:

1. [01_setup.sql](sql/01_setup.sql): tables and sample data
2. [02_reports.sql](sql/02_reports.sql): visit, billing and staffing reports
3. [03_billing_views.sql](sql/03_billing_views.sql): reusable invoice and audit views
4. [04_checks.sql](sql/04_checks.sql): validation checks

The checks are run inside a transaction that rolls back. They test billing totals, fee changes, foreign keys and invalid appointment times. The GitHub Actions workflow is configured to run the scripts on PostgreSQL 16. See the Actions tab for its actual status.

## Limits

All records are fictional. The scheduling exception views identify problems but do not prevent every conflicting assignment. This is a database model, not a clinical records application or an insurance billing system.

See [development notes](docs/design.md) for the original work, later additions and verification details.
