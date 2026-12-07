-- Local demonstration records. Existing ward timings and complaint updates take precedence.
USE jalsetu2;
START TRANSACTION;

INSERT INTO supply_schedules (area_id, day_of_week, start_time, end_time, notes)
SELECT a.id, d.day_name, t.starts, ADDTIME(t.starts, '01:00:00'), 'Sample supply timing'
FROM areas a
JOIN (
    SELECT 'Ward 1' ward, TIME('06:00:00') starts UNION ALL
    SELECT 'Ward 2', TIME('07:00:00') UNION ALL SELECT 'Ward 3', TIME('17:00:00') UNION ALL
    SELECT 'Ward 4', TIME('08:00:00') UNION ALL SELECT 'Ward 5', TIME('18:00:00')
) t ON t.ward = a.name
CROSS JOIN (
    SELECT 'MON' day_name UNION ALL SELECT 'TUE' UNION ALL SELECT 'WED'
    UNION ALL SELECT 'THU' UNION ALL SELECT 'FRI' UNION ALL SELECT 'SAT' UNION ALL SELECT 'SUN'
) d
WHERE NOT EXISTS (SELECT 1 FROM supply_schedules s WHERE s.area_id = a.id AND s.day_of_week = d.day_name);

-- The office can issue a password for this demo resident through Admin > Users.
INSERT INTO users (full_name, email, password_hash, area_id)
SELECT 'Demo Resident', 'resident@demo.invalid', 'awaiting-office-reset', a.id
FROM areas a WHERE a.name = 'Ward 1'
AND NOT EXISTS (SELECT 1 FROM users WHERE email = 'resident@demo.invalid');

INSERT INTO complaints (user_id, area_id, category, description, status, admin_remarks)
SELECT u.id, a.id, x.category, x.description, x.status, x.remarks
FROM (
    SELECT 'Ward 1' ward, 'LEAKAGE' category, 'Sample: Water is leaking from the standpipe beside the community hall.' description,
           'IN_PROGRESS' status, 'Repair team assigned to replace the valve.' remarks
    UNION ALL SELECT 'Ward 2', 'QUALITY', 'Sample: Cloudy water came from the market tap during morning supply.',
           'PENDING', NULL
    UNION ALL SELECT 'Ward 3', 'NO_SUPPLY', 'Sample: The evening supply did not reach the school lane.',
           'RESOLVED', 'Water pressure restored after clearing the inlet.'
) x JOIN areas a ON a.name = x.ward
JOIN users u ON u.email = 'resident@demo.invalid' AND u.full_name = 'Demo Resident' AND u.role = 'RESIDENT'
WHERE NOT EXISTS (SELECT 1 FROM complaints c WHERE c.user_id = u.id AND c.description = x.description);

COMMIT;
