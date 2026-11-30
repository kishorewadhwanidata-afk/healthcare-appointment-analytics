
USE healthcare_analytics;

-- 1. Total records and unique IDs
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT AppointmentID) AS unique_appointments,
    COUNT(DISTINCT PatientId) AS unique_patients
FROM appointments_raw;

-- 2. Check age quality
SELECT AgeQuality, COUNT(*) AS total_records
FROM appointments_clean
GROUP BY AgeQuality;

-- 3. Check date quality
SELECT DateQuality, COUNT(*) AS total_records
FROM appointments_clean
GROUP BY DateQuality;

-- 4. Check waiting days
SELECT
    COUNT(*) AS total_records,
    MIN(WaitingDays) AS minimum_waiting_days,
    MAX(WaitingDays) AS maximum_waiting_days,
    ROUND(AVG(WaitingDays), 2) AS average_waiting_days,
    SUM(CASE WHEN WaitingDays IS NULL THEN 1 ELSE 0 END) AS missing_waiting_days
FROM appointments_clean;

-- 5. Validate numeric columns
SELECT
    MIN(Scholarship) AS min_scholarship,
    MAX(Scholarship) AS max_scholarship,
    MIN(Hypertension) AS min_hypertension,
    MAX(Hypertension) AS max_hypertension,
    MIN(Diabetes) AS min_diabetes,
    MAX(Diabetes) AS max_diabetes,
    MIN(Alcoholism) AS min_alcoholism,
    MAX(Alcoholism) AS max_alcoholism,
    MIN(SMS_received) AS min_sms,
    MAX(SMS_received) AS max_sms,
    MIN(Handicap) AS min_handicap,
    MAX(Handicap) AS max_handicap
FROM appointments_clean;

-- 6. Check gender distribution
SELECT Gender, COUNT(*) AS total_records
FROM appointments_clean
GROUP BY Gender;

-- 7. Check appointment status
SELECT No_show, COUNT(*) AS total_records
FROM appointments_clean
GROUP BY No_show;
