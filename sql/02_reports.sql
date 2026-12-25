-- Treatment detail for every visit.
SELECT
    v.VisitID,
    v.VisitDate,
    p.FirstName || ' ' || p.LastName AS patient,
    v.VisitType,
    v.TimeIn,
    v.TimeOut,
    t.TreatmentName AS treatment,
    th.FirstName || ' ' || th.LastName AS therapist,
    vt.ChargedFee AS fee
FROM riverside_clinic.Visit AS v
JOIN riverside_clinic.Patient AS p
    ON p.PatientID = v.PatientID
JOIN riverside_clinic.VisitTreatment AS vt
    ON vt.VisitID = v.VisitID
JOIN riverside_clinic.Treatment AS t
    ON t.TreatmentID = vt.TreatmentID
JOIN riverside_clinic.Therapist AS th
    ON th.TherapistID = vt.TherapistID
ORDER BY v.VisitDate, v.TimeIn, v.VisitID, vt.VisitTreatmentID;


-- Aide time by visit and total hours per aide
SELECT
    a.FirstName || ' ' || a.LastName AS aide,
    v.VisitID,
    v.VisitDate,
    p.FirstName || ' ' || p.LastName AS patient,
    aa.StartTime,
    aa.EndTime,
    aa.EndTime - aa.StartTime AS time_with_patient,
    ROUND(
        EXTRACT(EPOCH FROM SUM(aa.EndTime - aa.StartTime)
            OVER (PARTITION BY a.AideID)) / 3600,
        2
    ) AS total_hours_for_aide
FROM riverside_clinic.AideAssignment AS aa
JOIN riverside_clinic.Aide AS a ON a.AideID = aa.AideID
JOIN riverside_clinic.Visit AS v ON v.VisitID = aa.VisitID
JOIN riverside_clinic.Patient AS p ON p.PatientID = v.PatientID
ORDER BY a.AideID, v.VisitDate, aa.StartTime;

-- Monthly self-pay invoices for November 2026
SELECT
    p.PatientID,
    p.FirstName || ' ' || p.LastName AS patient,
    v.VisitDate,
    v.VisitID,
    t.TreatmentName AS treatment,
    th.FirstName || ' ' || th.LastName AS therapist,
    vt.ChargedFee AS treatment_charge,
    SUM(vt.ChargedFee) OVER (
        PARTITION BY p.PatientID
    ) AS monthly_total_due
FROM riverside_clinic.Patient AS p
JOIN riverside_clinic.Visit AS v
    ON v.PatientID = p.PatientID
JOIN riverside_clinic.VisitTreatment AS vt
    ON vt.VisitID = v.VisitID
JOIN riverside_clinic.Treatment AS t
    ON t.TreatmentID = vt.TreatmentID
JOIN riverside_clinic.Therapist AS th
    ON th.TherapistID = vt.TherapistID
WHERE v.IsSelfPay
  AND v.VisitDate >= DATE '2026-11-01'
  AND v.VisitDate < DATE '2026-12-01'
ORDER BY p.PatientID, v.VisitDate, v.VisitID, vt.VisitTreatmentID;
-- Find registered patients who have never had a visit.
SELECT
    p.PatientID,
    p.FirstName,
    p.LastName
FROM riverside_clinic.Patient AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM riverside_clinic.Visit AS v
    WHERE v.PatientID = p.PatientID
)
ORDER BY p.PatientID;

-- Rank treatments by how often they were provided.
SELECT
    t.TreatmentName AS treatment,
    COUNT(vt.VisitTreatmentID) AS times_provided,
    DENSE_RANK() OVER (
        ORDER BY COUNT(vt.VisitTreatmentID) DESC
    ) AS usage_rank
FROM riverside_clinic.Treatment AS t
LEFT JOIN riverside_clinic.VisitTreatment AS vt
    ON vt.TreatmentID = t.TreatmentID
GROUP BY t.TreatmentID, t.TreatmentName
ORDER BY usage_rank, t.TreatmentName;