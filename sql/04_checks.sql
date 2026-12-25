-- Validate billing and the original visit data. No lasting changes.
BEGIN;
SET LOCAL search_path TO riverside_clinic;
DO $$
BEGIN
    IF (SELECT amount_due FROM monthly_self_pay
        WHERE PatientID = 1 AND invoice_month = DATE '2026-11-01') IS DISTINCT FROM 160.00
       OR (SELECT amount_due FROM monthly_self_pay
        WHERE PatientID = 2 AND invoice_month = DATE '2026-11-01') IS DISTINCT FROM 60.00
       OR (SELECT amount_due FROM monthly_self_pay
        WHERE PatientID = 1 AND invoice_month = DATE '2026-12-01') IS DISTINCT FROM 35.00 THEN
        RAISE EXCEPTION 'Incorrect sample invoice totals';
    END IF;
    -- Check that two therapists cannot share a licence number.
    BEGIN
        INSERT INTO Therapist
            (TherapistID, FirstName, LastName, LicenseNumber)
        VALUES
            (999, 'Test', 'Duplicate', 'TEST-PT-01');

        RAISE EXCEPTION 'Duplicate therapist licence accepted';
    EXCEPTION
        WHEN unique_violation THEN NULL;
    END;

    UPDATE Treatment SET StandardFee = 75 WHERE TreatmentID = 7;
    IF (SELECT amount_due FROM monthly_self_pay
        WHERE PatientID = 1 AND invoice_month = DATE '2026-11-01') IS DISTINCT FROM 160.00 THEN
        RAISE EXCEPTION 'Price change affected an existing invoice';
    END IF;

    IF EXISTS (SELECT 1 FROM visit_without_treatment)
       OR EXISTS (SELECT 1 FROM aide_time_exceptions)
       OR EXISTS (SELECT 1 FROM aide_overlaps) THEN
        RAISE EXCEPTION 'Unexpected scheduling exception';
    END IF;
    IF (SELECT COUNT(*) FROM Visit) <> 5 OR (SELECT COUNT(*) FROM VisitTreatment) <> 7
       OR (SELECT SUM(EXTRACT(EPOCH FROM (EndTime - StartTime))/60) FROM AideAssignment) IS DISTINCT FROM 75 THEN
        RAISE EXCEPTION 'Unexpected original activity totals';
    END IF;

    BEGIN
        INSERT INTO Treatment VALUES (999, 'Invalid fee', -1);
        RAISE EXCEPTION 'Negative fee accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO Visit VALUES (999, 999, '2026-11-15', '09:00', '10:00', 'Clinic', true);
        RAISE EXCEPTION 'Missing patient accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO Visit VALUES (999, 1, '2026-11-15', '10:00', '09:00', 'Clinic', true);
        RAISE EXCEPTION 'Reversed visit time accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    -- A row can satisfy the table checks and still conflict with its visit.
    INSERT INTO AideAssignment VALUES (999, 101, 1, '09:55', '10:05');
    IF NOT EXISTS (SELECT 1 FROM aide_time_exceptions WHERE AssignmentID = 999)
       OR NOT EXISTS (SELECT 1 FROM aide_overlaps WHERE second_assignment = 999) THEN
        RAISE EXCEPTION 'Aide audit missed an invalid assignment';
    END IF;
    RAISE NOTICE 'Clinic checks passed';
END;
$$;
ROLLBACK;
