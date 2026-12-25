-- Monthly invoices and operational checks, independent of a fixed report month.
BEGIN;
SET LOCAL search_path TO riverside_clinic;

CREATE VIEW monthly_self_pay AS
SELECT v.PatientID,
       CAST(date_trunc('month', v.VisitDate) AS date) AS invoice_month,
       COUNT(DISTINCT v.VisitID) AS visits,
       SUM(vt.ChargedFee) AS amount_due
FROM Visit v
JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
WHERE v.IsSelfPay
GROUP BY v.PatientID, CAST(date_trunc('month', v.VisitDate) AS date);

-- Return exceptions rather than mixing them into the billing report.
CREATE VIEW visit_without_treatment AS
SELECT v.VisitID, v.PatientID, v.VisitDate
FROM Visit v
WHERE NOT EXISTS (SELECT 1 FROM VisitTreatment vt WHERE vt.VisitID = v.VisitID);

CREATE VIEW aide_time_exceptions AS
SELECT aa.AssignmentID, aa.VisitID, aa.AideID, aa.StartTime, aa.EndTime
FROM AideAssignment aa
JOIN Visit v ON v.VisitID = aa.VisitID
WHERE aa.StartTime < v.TimeIn OR aa.EndTime > v.TimeOut;

CREATE VIEW aide_overlaps AS
SELECT a.AideID, v.VisitDate, a.AssignmentID AS first_assignment,
       b.AssignmentID AS second_assignment
FROM AideAssignment a
JOIN AideAssignment b ON b.AideID = a.AideID AND b.AssignmentID > a.AssignmentID
JOIN Visit v ON v.VisitID = a.VisitID
JOIN Visit w ON w.VisitID = b.VisitID AND w.VisitDate = v.VisitDate
WHERE a.StartTime < b.EndTime AND b.StartTime < a.EndTime;
COMMIT;

SELECT * FROM riverside_clinic.monthly_self_pay ORDER BY invoice_month, PatientID;
SELECT * FROM riverside_clinic.visit_without_treatment;
SELECT * FROM riverside_clinic.aide_time_exceptions;
SELECT * FROM riverside_clinic.aide_overlaps;
