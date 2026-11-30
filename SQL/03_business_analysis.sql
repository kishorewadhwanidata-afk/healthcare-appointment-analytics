USE healthcare_analytics;

-- BUSINESS ANALYSIS 1: Overall Appointment KPIs

SELECT
    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'No' THEN 1
        ELSE 0
    END) AS Attended_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate,

    ROUND(
        SUM(CASE WHEN No_show = 'No' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Attendance_Rate,

    ROUND(AVG(WaitingDays), 2) AS Average_Waiting_Days

FROM appointments_clean
WHERE DateQuality = 'Valid Dates';

-- BUSINESS ANALYSIS 2: No-show Rate by Waiting Period

SELECT
    CASE
        WHEN WaitingDays = 0 THEN 'Same Day'
        WHEN WaitingDays BETWEEN 1 AND 7 THEN '1-7 Days'
        WHEN WaitingDays BETWEEN 8 AND 30 THEN '8-30 Days'
        WHEN WaitingDays > 30 THEN 'Above 30 Days'
    END AS Waiting_Category,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean
WHERE DateQuality = 'Valid Dates'

GROUP BY Waiting_Category

ORDER BY
    CASE Waiting_Category
        WHEN 'Same Day' THEN 1
        WHEN '1-7 Days' THEN 2
        WHEN '8-30 Days' THEN 3
        WHEN 'Above 30 Days' THEN 4
    END;

/*
BUSINESS INSIGHT 1: WAITING PERIOD

Finding:
Same-day appointments have a 4.65% no-show rate,
compared with 33.00% for appointments scheduled
more than 30 days ahead.

Recommendation:
Investigate targeted appointment confirmation,
reminder and rescheduling strategies for patients
with longer waiting periods.

Limitation:
This is an observational association, not proof
of causation.
*/
-- BUSINESS ANALYSIS 3: SMS Reminder Analysis

SELECT
    SMS_received,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'

GROUP BY SMS_received
ORDER BY SMS_received;
-- BUSINESS ANALYSIS 4: SMS vs Waiting Period

SELECT
    CASE
        WHEN WaitingDays = 0 THEN 'Same Day'
        WHEN WaitingDays BETWEEN 1 AND 7 THEN '1-7 Days'
        WHEN WaitingDays BETWEEN 8 AND 30 THEN '8-30 Days'
        WHEN WaitingDays > 30 THEN 'Above 30 Days'
    END AS Waiting_Category,

    SMS_received,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'

GROUP BY Waiting_Category, SMS_received

ORDER BY
    CASE Waiting_Category
        WHEN 'Same Day' THEN 1
        WHEN '1-7 Days' THEN 2
        WHEN '8-30 Days' THEN 3
        WHEN 'Above 30 Days' THEN 4
    END,
    SMS_received;
    /*
BUSINESS INSIGHT 2: SMS REMINDER ANALYSIS

Finding:
Overall no-show rate:
Without SMS: 16.70%
With SMS: 27.57%

However, within comparable waiting-period groups,
the SMS group has lower no-show rates.

1-7 Days:
Without SMS: 24.36%
With SMS: 23.76%

8-30 Days:
Without SMS: 35.55%
With SMS: 29.13%

Above 30 Days:
Without SMS: 37.53%
With SMS: 30.20%

Statistical Observation:
This is an example of Simpson's Paradox.
The overall comparison differs from the
within-group comparisons.

Recommendation:
Investigate targeted SMS reminders for
appointments with longer waiting periods.

Limitation:
Observational analysis cannot establish
that SMS reminders caused lower no-show rates.
*/

-- BUSINESS ANALYSIS 5: No-show Rate by Age Group

SELECT
    CASE
        WHEN Age BETWEEN 0 AND 17 THEN 'Children (0-17)'
        WHEN Age BETWEEN 18 AND 35 THEN 'Young Adults (18-35)'
        WHEN Age BETWEEN 36 AND 60 THEN 'Adults (36-60)'
        WHEN Age BETWEEN 61 AND 100 THEN 'Seniors (Above 60)'
        ELSE 'Invalid Age'
    END AS Age_Group,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Age_Group

ORDER BY
    CASE Age_Group
        WHEN 'Children (0-17)' THEN 1
        WHEN 'Young Adults (18-35)' THEN 2
        WHEN 'Adults (36-60)' THEN 3
        WHEN 'Seniors (Above 60)' THEN 4
    END;

    /*
BUSINESS INSIGHT 3: AGE GROUP ANALYSIS

Finding:
Young Adults (18-35) have the highest no-show
rate at 23.81%.

Children (0-17): 21.90%
Young Adults (18-35): 23.81%
Adults (36-60): 19.10%
Seniors (Above 60): 15.20%

Recommendation:
Investigate flexible appointment scheduling,
targeted reminders and easier rescheduling
options for younger patients.

Limitation:
This is an observational association.
Age alone does not explain appointment behaviour.
*/

-- BUSINESS ANALYSIS 6A: Hypertension vs No-show Rate

SELECT
    Hypertension,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Hypertension
ORDER BY Hypertension;

-- BUSINESS ANALYSIS 6B: Diabetes vs No-show Rate

SELECT
    Diabetes,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Diabetes
ORDER BY Diabetes;

-- BUSINESS ANALYSIS 6C: Alcoholism vs No-show Rate

SELECT
    Alcoholism,

    COUNT(*) AS Total_Appointments,

    SUM(CASE
        WHEN No_show = 'Yes' THEN 1
        ELSE 0
    END) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Alcoholism
ORDER BY Alcoholism;


/* BUSINESS INSIGHT 4: HEALTH CONDITIONS ANALYSIS

Finding:

Hypertension:
Without hypertension: 20.90%
With hypertension: 17.30%

Diabetes:
Without diabetes: 20.36%
With diabetes: 18.00%

Alcoholism:
Without alcoholism: 20.19%
With alcoholism: 20.15%

Business Interpretation:

All three health conditions show slightly lower
no-show rates among patients recorded with the
condition in this dataset.

Alcoholism shows almost no difference.

Recommendation:

Healthcare administrators should not use health
conditions alone to identify patients at risk of
missing appointments. Waiting period and other
appointment-related factors may be more useful.

Limitation:

These are observational relationships.
They do not establish that health conditions
cause patients to attend or miss appointments.
*/


-- BUSINESS ANALYSIS 7: Scholarship vs No-show Rate

SELECT
    Scholarship,

    COUNT(*) AS Total_Appointments,

    SUM(
        CASE
            WHEN No_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Scholarship
ORDER BY Scholarship;


/* BUSINESS INSIGHT 5: SCHOLARSHIP ANALYSIS

Finding:

Patients without Scholarship:
No-show rate = 19.80%

Patients with Scholarship:
No-show rate = 23.74%

The scholarship group has a 3.94 percentage
point higher no-show rate.

Business Interpretation:

Patients enrolled in the Brazilian welfare
programme show a higher appointment
no-show rate in this dataset.

Recommendation:

Healthcare administrators could investigate
whether transport difficulties, appointment
timing, accessibility or other barriers affect
attendance among this patient group.

Limitation:

This is an observational finding.
Scholarship status alone does not explain
why patients miss appointments.
Further investigation is required.
*/


-- BUSINESS ANALYSIS 8: Handicap Level vs No-show Rate

SELECT
    Handicap,

    COUNT(*) AS Total_Appointments,

    SUM(
        CASE
            WHEN No_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Handicap
ORDER BY Handicap;


/* BUSINESS INSIGHT 6: HANDICAP LEVEL ANALYSIS

Finding:

Handicap Level 0:
No-show rate = 20.23%

Handicap Level 1:
No-show rate = 17.73%

Handicap Level 2:
No-show rate = 20.22%

Handicap Level 3:
No-show rate = 23.08%

Handicap Level 4:
No-show rate = 33.33%

Business Interpretation:

Handicap levels show different no-show rates.
However, levels 2, 3 and 4 have very small
sample sizes.

The result for level 4 is based on only
3 appointments and should not be treated
as a reliable trend.

Recommendation:

Healthcare administrators should investigate
accessibility and appointment-support needs
rather than making assumptions based only
on handicap level.

Limitation:

Small sample sizes make comparisons for
higher handicap levels unreliable.
This is an observational analysis.
*/


-- BUSINESS ANALYSIS 9: Neighbourhood-wise No-show Rate

SELECT
    Neighbourhood,

    COUNT(*) AS Total_Appointments,

    SUM(
        CASE
            WHEN No_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY Neighbourhood

HAVING COUNT(*) >= 100

ORDER BY No_Show_Rate DESC

LIMIT 10;


/* BUSINESS INSIGHT 7: NEIGHBOURHOOD ANALYSIS

Finding:

Santos Dumont has the highest no-show rate
among the top 10 neighbourhoods at 28.92%.

Itarara has the highest missed appointment
count among these neighbourhoods, with 923
missed appointments.

The overall no-show rate is approximately
20.19%.

Business Interpretation:

Appointment attendance varies across
neighbourhoods.

Some neighbourhoods have higher no-show
rates and may require additional attention.

Recommendation:

Healthcare administrators could investigate
local barriers such as transportation,
appointment accessibility and reminder
effectiveness.

Prioritise areas using both no-show rate
and missed appointment count.

Limitation:

This analysis identifies associations only.
It does not explain why patients miss
appointments in particular neighbourhoods.
*/


-- BUSINESS ANALYSIS 10: Weekday-wise Appointment Analysis

SELECT
    DAYNAME(AppointmentDate) AS Appointment_Weekday,

    COUNT(*) AS Total_Appointments,

    SUM(
        CASE
            WHEN No_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY
    DAYOFWEEK(AppointmentDate),
    DAYNAME(AppointmentDate)

ORDER BY DAYOFWEEK(AppointmentDate);


/* BUSINESS INSIGHT 8: WEEKDAY ANALYSIS

Finding:

Friday has the highest no-show rate among
weekdays with substantial appointment volume
at 21.23%.

Wednesday has the highest appointment volume
with 25,866 appointments.

Thursday has the lowest weekday no-show rate
at 19.34%.

Saturday has only 39 appointments, so its
23.08% no-show rate is not reliable.

Business Interpretation:

Appointment volume and attendance patterns
vary across weekdays.

Friday may require additional attention to
appointment confirmation and reminders.

Recommendation:

Healthcare administrators could review
Friday appointment schedules and investigate
whether targeted reminders or easier
rescheduling options could improve attendance.

Limitation:

Saturday has a very small sample size.
Weekday patterns show association and do not
establish the reasons for missed appointments.
*/


-- BUSINESS ANALYSIS 11: Month-wise Appointment Analysis

SELECT
    MONTH(AppointmentDate) AS Month_Number,

    MONTHNAME(AppointmentDate) AS Appointment_Month,

    COUNT(*) AS Total_Appointments,

    SUM(
        CASE
            WHEN No_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY
    MONTH(AppointmentDate),
    MONTHNAME(AppointmentDate)

ORDER BY Month_Number;


/* BUSINESS INSIGHT 9: MONTH-WISE ANALYSIS

Finding:

April:
No-show rate = 19.57%

May:
No-show rate = 20.78%

June:
No-show rate = 18.46%

May has the highest appointment volume
and the highest no-show rate.

June has the lowest no-show rate.

Business Interpretation:

Appointment attendance varies across the
three months available in the dataset.

May may require additional attention to
appointment confirmation and reminders.

Recommendation:

Healthcare administrators could monitor
monthly appointment trends and review
reminder strategies during higher
no-show periods.

Limitation:

The dataset covers only April to June 2016.
Three months of data are insufficient to
establish a full-year seasonal pattern.
These are observational findings.
*/


-- BUSINESS ANALYSIS 12: Appointment Hour-wise No-show Analysis

SELECT
    HOUR(ScheduledDateTime) AS Appointment_Hour,

    COUNT(*) AS Total_Appointments,

    SUM(
        CASE
            WHEN No_show = 'Yes' THEN 1
            ELSE 0
        END
    ) AS Missed_Appointments,

    ROUND(
        SUM(CASE WHEN No_show = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS No_Show_Rate

FROM appointments_clean

WHERE DateQuality = 'Valid Dates'
  AND AgeQuality = 'Valid Age'

GROUP BY HOUR(ScheduledDateTime)

ORDER BY Appointment_Hour;


/* BUSINESS INSIGHT 10: APPOINTMENT HOUR ANALYSIS

Finding:

7 AM has the highest appointment volume
with 19,212 appointments.

7 AM also has the lowest no-show rate
among hours with substantial volume:
15.15%.

5 PM has a no-show rate of 24.82%
across 2,909 appointments.

8 PM and 9 PM have very small sample sizes.

Business Interpretation:

Appointment attendance varies across
scheduled hours.

Early morning appointments show lower
no-show rates than several afternoon slots.

Recommendation:

Healthcare administrators could investigate
whether afternoon appointments need additional
confirmation reminders or easier rescheduling.

Limitation:

Very late appointment hours have small
sample sizes. These are observational
relationships and do not establish causation.
*/


-- BUSINESS ANALYSIS 13: Repeat Patient Appointment Analysis

SELECT
    CASE
        WHEN Patient_Appointment_Count = 1
            THEN 'One-time Patient'
        WHEN Patient_Appointment_Count BETWEEN 2 AND 5
            THEN '2-5 Appointments'
        WHEN Patient_Appointment_Count BETWEEN 6 AND 10
            THEN '6-10 Appointments'
        ELSE 'Above 10 Appointments'
    END AS Patient_Group,

    COUNT(*) AS Total_Patients,

    SUM(Patient_Appointment_Count) AS Total_Appointments,

    SUM(Missed_Appointments) AS Missed_Appointments,

    ROUND(
        SUM(Missed_Appointments) * 100.0 /
        SUM(Patient_Appointment_Count), 2
    ) AS No_Show_Rate

FROM
(
    SELECT
        PatientId,

        COUNT(*) AS Patient_Appointment_Count,

        SUM(
            CASE
                WHEN No_show = 'Yes' THEN 1
                ELSE 0
            END
        ) AS Missed_Appointments

    FROM appointments_clean

    WHERE DateQuality = 'Valid Dates'
      AND AgeQuality = 'Valid Age'

    GROUP BY PatientId

) AS Patient_Summary

GROUP BY Patient_Group

ORDER BY
    CASE Patient_Group
        WHEN 'One-time Patient' THEN 1
        WHEN '2-5 Appointments' THEN 2
        WHEN '6-10 Appointments' THEN 3
        WHEN 'Above 10 Appointments' THEN 4
    END;


/* BUSINESS INSIGHT 11: REPEAT PATIENT ANALYSIS

Finding:
6-10 appointments: Highest no-show rate (22.44%).
Above 10 appointments: Lowest rate (16.45%).

Recommendation:
Investigate appointment engagement and
reminder strategies for repeat patients.

Limitation:
The above-10 group has only 252 patients.
Results are observational, not causal.
*/


