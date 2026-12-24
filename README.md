# Riverside Physical Therapy Clinic Database

A PostgreSQL portfolio project modelling patient visits, treatments, staff assignments and billing for a fictional physical therapy clinic.

Originally developed as a Fall 2026 database design project at Western Connecticut State University. This portfolio edition adds documentation, demonstration queries and validation checks with AI-assisted preparation. All sample records are fictional; this is not a clinical production system.

## Business problem

A clinic needs to track which treatments patients receive, the staff who provide them, and the amounts charged. Changes to current treatment prices must not alter historical invoices. The system also needs consistent patient, visit and staffing records.

## Design

Seven related tables separate patients, visits, treatments, therapist records, aides, visit-treatment lines and aide assignments.

```mermaid
erDiagram
    PATIENT ||--o{ VISIT : attends
    VISIT ||--o{ VISIT_TREATMENT : contains
    TREATMENT ||--o{ VISIT_TREATMENT : specifies
    THERAPIST ||--o{ VISIT_TREATMENT : provides
    VISIT ||--o{ AIDE_ASSIGNMENT : has
    AIDE ||--o{ AIDE_ASSIGNMENT : assists
```

| Table | Purpose |
| --- | --- |
| Patient | Identifies a patient and their mailing information |
| Visit | Records appointment date, time, channel and payment category |
| Treatment | Stores the current standard fee |
| Therapist | Identifies providers by a unique licence reference |
| VisitTreatment | Records treatment, provider and the actual fee charged |
| Aide | Identifies assistants |
| AideAssignment | Records time spent assisting during a visit |

### Financial accuracy

A treatment's **StandardFee** represents its current price. The separate **ChargedFee** in VisitTreatment represents the amount charged at the visit. Invoice queries sum recorded charges rather than looking up today's standard fees.

Example: an exercise treatment currently costs $60. If the standard fee changes to $75, previously recorded $60 charges remain $60.

### Data integrity

- Primary and foreign keys connect records and prevent orphaned references.
- Unique constraints prevent duplicate therapist licence references and treatment names.
- Check constraints reject negative fees, invalid visit types and reversed time intervals.
- Fixed-precision numeric fields avoid binary floating-point rounding in monetary values.
- The reporting script audits visits missing treatment lines and assignments outside a visit's time window. These cross-table rules are audited rather than fully enforced by the schema.

## How to run

1. Install PostgreSQL and optionally pgAdmin.
2. Create an empty database (for example, `riverside_demo`).
3. Open its query tool and execute the files in this order:

| File | Purpose |
| --- | --- |
| [01_setup.sql](sql/01_setup.sql) | Creates a dedicated schema, seven tables and demonstration records |
| [02_reports.sql](sql/02_reports.sql) | Generates monthly self-pay billing details, totals, aide minutes and integrity audit results |
| [03_validation.sql](sql/03_validation.sql) | Asserts expected invoice totals, price-snapshot behaviour and rejection of invalid data |

The setup is intended for a new demo database. It does not drop existing tables. Use a fresh database for another clean run.

## Expected demonstration results

These are expected values derived from the included sample records, not results from a live production database.

| Scenario | Expected |
| --- | --- |
| Patient 1, November 2026 self-pay invoice | $160.00 |
| Patient 2, November 2026 self-pay invoice | $60.00 |
| Patient 1, December 2026 self-pay invoice | $35.00 |
| Patient 1 November invoice after changing a standard fee from $60 to $75 | Still $160.00 |
| Missing treatment and out-of-window aide audits | No rows for the sample data |

The portable schema and sample totals were cross-checked in an in-memory SQLite database; the PostgreSQL-specific reports and validation block still need to be run in PostgreSQL.

The validation script raises an error if an assertion fails. Its temporary changes are rolled back at the end.

## Scope and limitations

This is a relational database demonstration, not a deployed electronic health record, insurance claims platform or compliant patient-data system. It uses synthetic records only. It does not implement access controls, production security, insurance adjudication or full enforcement of all scheduling rules.

**Tools and methods:** PostgreSQL, SQL joins, aggregate queries, constraints, relational modelling and transaction-based validation.
