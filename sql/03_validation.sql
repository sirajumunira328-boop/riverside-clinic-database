-- Run against the sample data. ROLLBACK keeps the demo unchanged.
BEGIN;
SET LOCAL search_path TO riverside_clinic;
DO $$
DECLARE
    november_before numeric;
    november_after numeric;
    november_patient2 numeric;
    december_total numeric;
BEGIN
    SELECT SUM(vt.ChargedFee) INTO november_before
    FROM Visit v JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
    WHERE v.PatientID = 1 AND v.IsSelfPay
      AND v.VisitDate >= DATE '2026-11-01' AND v.VisitDate < DATE '2026-12-01';
    IF november_before IS DISTINCT FROM 160.00 THEN
        RAISE EXCEPTION 'Expected November patient 1 total of 160; got %', november_before;
    END IF;

    SELECT SUM(vt.ChargedFee) INTO november_patient2
    FROM Visit v JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
    WHERE v.PatientID = 2 AND v.IsSelfPay
      AND v.VisitDate >= DATE '2026-11-01' AND v.VisitDate < DATE '2026-12-01';
    IF november_patient2 IS DISTINCT FROM 60.00 THEN
        RAISE EXCEPTION 'Expected November patient 2 total of 60; got %', november_patient2;
    END IF;

    SELECT SUM(vt.ChargedFee) INTO december_total
    FROM Visit v JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
    WHERE v.PatientID = 1 AND v.IsSelfPay
      AND v.VisitDate >= DATE '2026-12-01' AND v.VisitDate < DATE '2027-01-01';
    IF december_total IS DISTINCT FROM 35.00 THEN
        RAISE EXCEPTION 'Expected December patient 1 total of 35; got %', december_total;
    END IF;

    UPDATE Treatment SET StandardFee = 75.00 WHERE TreatmentID = 7;
    SELECT SUM(vt.ChargedFee) INTO november_after
    FROM Visit v JOIN VisitTreatment vt ON vt.VisitID = v.VisitID
    WHERE v.PatientID = 1 AND v.IsSelfPay
      AND v.VisitDate >= DATE '2026-11-01' AND v.VisitDate < DATE '2026-12-01';
    IF november_after IS DISTINCT FROM november_before THEN
        RAISE EXCEPTION 'Historical charges changed unexpectedly';
    END IF;

    -- Negative fee must be rejected.
    BEGIN
        INSERT INTO Treatment VALUES (999, 'Invalid fee test', -1);
        RAISE EXCEPTION 'Negative fee was accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    -- A visit referencing a nonexistent patient must be rejected.
    BEGIN
        INSERT INTO Visit VALUES
            (999,99999,DATE '2026-11-15','09:00','10:00','Clinic',true);
        RAISE EXCEPTION 'Orphaned patient reference was accepted';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;

    -- Reversed visit times must be rejected.
    BEGIN
        INSERT INTO Visit VALUES
            (999,1,DATE '2026-11-15','10:00','09:00','Clinic',true);
        RAISE EXCEPTION 'Reversed visit times were accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    -- Duplicate therapist licence must be rejected.
    BEGIN
        INSERT INTO Therapist VALUES (999,'Test','Duplicate','TEST-PT-01');
        RAISE EXCEPTION 'Duplicate therapist licence was accepted';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;

    IF EXISTS (
        SELECT 1 FROM Visit v
        WHERE NOT EXISTS (SELECT 1 FROM VisitTreatment vt WHERE vt.VisitID = v.VisitID)
    ) THEN RAISE EXCEPTION 'Visit with no treatments found';
    END IF;

    IF EXISTS (
        SELECT 1 FROM AideAssignment aa JOIN Visit v ON v.VisitID = aa.VisitID
        WHERE aa.StartTime < v.TimeIn OR aa.EndTime > v.TimeOut
    ) THEN RAISE EXCEPTION 'Aide assignment is outside its visit';
    END IF;

    RAISE NOTICE 'All demo validation checks passed.';
END;
$$;
ROLLBACK;
