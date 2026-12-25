# Design notes

The original work by Sirajum Munira consists of the clinic schema, sample entries, three operational reports, two testing queries and the database diagrams. The original design assumes 24 visits per day, five days per week and 50 weeks per year: about 6,000 visits and 12,000 treatment entries annually if each visit has two treatments. These are planning assumptions.

The original SQL and diagrams are retained. This version adds lookup indexes, a reusable monthly billing view, scheduling exception views and assertions. The report and log extracts leave out mailing details. These portfolio additions and documentation were prepared with AI assistance.

## Main relationships

- A patient can have any number of visits.
- A visit can contain several treatments, each provided by a therapist.
- The recorded charge belongs to the treatment entry. It is not calculated again from the standard fee.
- An aide may assist several visits, but assignments must not overlap on the same day.

All four SQL scripts passed automated testing on PostgreSQL 16 through GitHub Actions. The tests confirmed that existing invoices remain unchanged when treatment prices are updated. They also verified that the database rejects duplicate therapist licence numbers, negative fees, invalid patient references and incorrect appointment times. Additional checks identified overlapping aide assignments and scheduling conflicts.
