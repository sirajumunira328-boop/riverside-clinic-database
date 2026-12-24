SET search_path TO riverside_clinic;

-- Monthly self-pay invoice totals: use historical recorded charges.
SELECT p.PatientID, p.FirstName, p.LastName,
       p.StreetAddress, p.City, p.State, p.ZipCode,
       DATE_TRUNC('month', v.VisitDate)::date AS BillingMonth,
       SUM(vt.ChargedFee) AS InvoiceTotal
FROM Patient p
JOIN Visit v ON v.PatientID = p.PatientID
JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
WHERE v.IsSelfPay
GROUP BY p.PatientID, p.FirstName, p.LastName,
         p.StreetAddress, p.City, p.State, p.ZipCode,
         DATE_TRUNC('month', v.VisitDate)
ORDER BY BillingMonth, p.PatientID;

-- Invoice line items for November 2026.
SELECT p.PatientID, v.VisitDate, t.TreatmentName,
       th.FirstName AS TherapistFirstName, th.LastName AS TherapistLastName,
       vt.ChargedFee
FROM Visit v
JOIN Patient p ON p.PatientID = v.PatientID
JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
JOIN Treatment t ON t.TreatmentID = vt.TreatmentID
JOIN Therapist th ON th.TherapistID = vt.TherapistID
WHERE v.IsSelfPay AND v.VisitDate >= DATE '2026-11-01'
  AND v.VisitDate < DATE '2026-12-01'
ORDER BY p.PatientID, v.VisitDate, vt.VisitTreatmentID;

-- Total aide time in minutes by staff member.
SELECT a.AideID, a.FirstName, a.LastName,
       COALESCE(SUM(EXTRACT(EPOCH FROM (aa.EndTime - aa.StartTime)) / 60), 0)
           AS TotalMinutes
FROM Aide a
LEFT JOIN AideAssignment aa ON aa.AideID = a.AideID
GROUP BY a.AideID, a.FirstName, a.LastName
ORDER BY a.AideID;

-- Audit: visits without treatment records.
SELECT v.VisitID
FROM Visit v
WHERE NOT EXISTS (SELECT 1 FROM VisitTreatment vt WHERE vt.VisitID = v.VisitID);

-- Audit: aide assignment falling outside the time window of its visit.
SELECT aa.AssignmentID, aa.VisitID
FROM AideAssignment aa
JOIN Visit v ON v.VisitID = aa.VisitID
WHERE aa.StartTime < v.TimeIn OR aa.EndTime > v.TimeOut;
