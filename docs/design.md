# Design notes

The original work by Sirajum Munira consists of the clinic schema, sample entries, three operational reports, two testing queries and the database diagrams. The original design assumes 24 visits per day, five days per week and 50 weeks per year: about 6,000 visits and 12,000 treatment entries annually if each visit has two treatments. These are planning assumptions.

The original SQL and diagrams are retained. This version adds lookup indexes, a reusable monthly billing view, scheduling exception views and assertions. The report and log extracts leave out mailing details. These portfolio additions and documentation were prepared with AI assistance.

## Main relationships

- A patient can have any number of visits.
- A visit can contain several treatments, each provided by a therapist.
- The recorded charge belongs to the treatment entry. It is not calculated again from the standard fee.
- An aide may assist several visits, but assignments must not overlap on the same day.

The archived outputs support the original sample results. The current sample values and portable query logic were checked locally. PostgreSQL-specific SQL and assertions must still be checked by the included workflow.
