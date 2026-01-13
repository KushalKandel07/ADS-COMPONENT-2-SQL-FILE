/* ============================================================
   FULL ADDITIONAL DATA (UPDATED DATES ONLY)
   - Same number of rows as previously provided
   - Adds witness-supported + escalated cases for KPI/reporting
   - Adjusted dates to include 2018, 2020, 2021 and keep continuity
   ============================================================ */

---------------------------------------------------------------
-- BLOCK 1: (Original 30 crimes) SHIFTED:
-- 2023 -> 2022
-- 2024 -> 2023
-- 2025 -> 2024
---------------------------------------------------------------

-- A) EXTRA POLICE EMPLOYEES (safe new IDs)
INSERT INTO pl_police_employee VALUES(1010, 'Harper Holmes', 8);
INSERT INTO pl_police_employee VALUES(1011, 'Ishan Iqbal', 6);
INSERT INTO pl_police_employee VALUES(1012, 'Jaya Joshi', 7);
INSERT INTO pl_police_employee VALUES(1013, 'Kiran Khan', 9);
INSERT INTO pl_police_employee VALUES(1014, 'Liam Lewis', 5);

-- B) EXTRA WITNESSES
INSERT INTO pl_witness VALUES(950, 'Wit_Mila Miles',   'LS1 9AA', 800);
INSERT INTO pl_witness VALUES(951, 'Wit_Noah North',   'LS2 8BB', 800);
INSERT INTO pl_witness VALUES(952, 'Wit_Olivia Oaks',  'LS3 7CC', 801);
INSERT INTO pl_witness VALUES(953, 'Wit_Paul Price',   'LS4 6DD', 800);
INSERT INTO pl_witness VALUES(954, 'Wit_Quinn Queen',  'LS5 5EE', 803);
INSERT INTO pl_witness VALUES(955, 'Wit_Riya Rai',     'LS6 4FF', 800);
INSERT INTO pl_witness VALUES(956, 'Wit_Sam Stone',    'LS7 3GG', 801);
INSERT INTO pl_witness VALUES(957, 'Wit_Tara Trent',   'LS8 2HH', 800);
INSERT INTO pl_witness VALUES(958, 'Wit_Uma Uddin',    'LS9 1JJ', 803);
INSERT INTO pl_witness VALUES(959, 'Wit_Vik Vale',     'LS10 1KK', 800);
INSERT INTO pl_witness VALUES(960, 'Wit_Will West',    'LS11 2LL', 800);
INSERT INTO pl_witness VALUES(961, 'Wit_Xena Xiong',   'LS12 3MM', 801);
INSERT INTO pl_witness VALUES(962, 'Wit_Yash Young',   'LS13 4NN', 800);
INSERT INTO pl_witness VALUES(963, 'Wit_Zara Zed',     'LS14 5PP', 803);

-- C) EXTRA REPORTED CRIMES (7001-7039) with UPDATED dates

-- (Was 2023) -> NOW 2022
INSERT INTO pl_reported_crime VALUES(7001, TO_DATE('01/05/2022','MM/DD/YYYY'), 'LS1 9AA', 'CLOSED',   '01/18/2022', 110, 22);
INSERT INTO pl_reported_crime VALUES(7002, TO_DATE('02/14/2022','MM/DD/YYYY'), 'LS2 8BB', 'OPEN',     NULL,        120, 20);
INSERT INTO pl_reported_crime VALUES(7003, TO_DATE('03/09/2022','MM/DD/YYYY'), 'LS3 7CC', 'ESCALATE', NULL,        100, 23);
INSERT INTO pl_reported_crime VALUES(7004, TO_DATE('04/21/2022','MM/DD/YYYY'), 'LS4 6DD', 'CLOSED',   '05/02/2022', 200, 22);
INSERT INTO pl_reported_crime VALUES(7005, TO_DATE('06/11/2022','MM/DD/YYYY'), 'LS5 5EE', 'OPEN',     NULL,        210, 24);
INSERT INTO pl_reported_crime VALUES(7006, TO_DATE('08/07/2022','MM/DD/YYYY'), 'LS6 4FF', 'CLOSED',   '08/20/2022', 130, 25);
INSERT INTO pl_reported_crime VALUES(7007, TO_DATE('10/16/2022','MM/DD/YYYY'), 'LS7 3GG', 'OPEN',     NULL,        300, 27);
INSERT INTO pl_reported_crime VALUES(7008, TO_DATE('12/03/2022','MM/DD/YYYY'), 'LS8 2HH', 'CLOSED',   '12/19/2022', 310, 22);

-- (Was 2024) -> NOW 2023
INSERT INTO pl_reported_crime VALUES(7010, TO_DATE('01/15/2023','MM/DD/YYYY'), 'LS1 1AB', 'CLOSED',   '01/29/2023', 110, 22);
INSERT INTO pl_reported_crime VALUES(7011, TO_DATE('02/05/2023','MM/DD/YYYY'), 'LS2 1AA', 'OPEN',     NULL,        120, 20);
INSERT INTO pl_reported_crime VALUES(7012, TO_DATE('02/28/2023','MM/DD/YYYY'), 'LS3 1AA', 'CLOSED',   '03/10/2023', 200, 23);
INSERT INTO pl_reported_crime VALUES(7013, TO_DATE('03/12/2023','MM/DD/YYYY'), 'LS4 1AC', 'ESCALATE', NULL,        100, 24);
INSERT INTO pl_reported_crime VALUES(7014, TO_DATE('04/08/2023','MM/DD/YYYY'), 'LS5 1AD', 'CLOSED',   '04/25/2023', 210, 25);
INSERT INTO pl_reported_crime VALUES(7015, TO_DATE('05/19/2023','MM/DD/YYYY'), 'LS6 1AD', 'OPEN',     NULL,        130, 27);
INSERT INTO pl_reported_crime VALUES(7016, TO_DATE('06/02/2023','MM/DD/YYYY'), 'LS7 3GG', 'CLOSED',   '06/18/2023', 300, 22);
INSERT INTO pl_reported_crime VALUES(7017, TO_DATE('07/23/2023','MM/DD/YYYY'), 'LS8 2HH', 'OPEN',     NULL,        310, 20);
INSERT INTO pl_reported_crime VALUES(7018, TO_DATE('08/14/2023','MM/DD/YYYY'), 'LS9 1JJ', 'CLOSED',   '08/29/2023', 120, 23);
INSERT INTO pl_reported_crime VALUES(7019, TO_DATE('09/30/2023','MM/DD/YYYY'), 'LS10 1KK','ESCALATE', NULL,        200, 24);
INSERT INTO pl_reported_crime VALUES(7020, TO_DATE('10/11/2023','MM/DD/YYYY'), 'LS11 2LL','CLOSED',   '10/28/2023', 110, 25);
INSERT INTO pl_reported_crime VALUES(7021, TO_DATE('11/06/2023','MM/DD/YYYY'), 'LS12 3MM','OPEN',     NULL,        210, 27);
INSERT INTO pl_reported_crime VALUES(7022, TO_DATE('12/09/2023','MM/DD/YYYY'), 'LS13 4NN','CLOSED',   '12/22/2023', 100, 22);

-- (Was 2025) -> NOW 2024
INSERT INTO pl_reported_crime VALUES(7030, TO_DATE('01/20/2024','MM/DD/YYYY'), 'LS14 5PP','OPEN',     NULL,        120, 20);
INSERT INTO pl_reported_crime VALUES(7031, TO_DATE('02/17/2024','MM/DD/YYYY'), 'LS1 9AA', 'CLOSED',   '03/02/2024', 130, 22);
INSERT INTO pl_reported_crime VALUES(7032, TO_DATE('03/05/2024','MM/DD/YYYY'), 'LS2 8BB', 'ESCALATE', NULL,        200, 23);
INSERT INTO pl_reported_crime VALUES(7033, TO_DATE('04/18/2024','MM/DD/YYYY'), 'LS3 7CC', 'CLOSED',   '05/01/2024', 210, 24);
INSERT INTO pl_reported_crime VALUES(7034, TO_DATE('06/09/2024','MM/DD/YYYY'), 'LS4 6DD', 'OPEN',     NULL,        300, 25);
INSERT INTO pl_reported_crime VALUES(7035, TO_DATE('07/27/2024','MM/DD/YYYY'), 'LS5 5EE', 'CLOSED',   '08/08/2024', 310, 27);
INSERT INTO pl_reported_crime VALUES(7036, TO_DATE('09/13/2024','MM/DD/YYYY'), 'LS6 4FF', 'CLOSED',   '09/30/2024', 110, 22);
INSERT INTO pl_reported_crime VALUES(7037, TO_DATE('10/04/2024','MM/DD/YYYY'), 'LS7 3GG', 'OPEN',     NULL,        100, 20);
INSERT INTO pl_reported_crime VALUES(7038, TO_DATE('11/19/2024','MM/DD/YYYY'), 'LS8 2HH', 'CLOSED',   '12/03/2024', 120, 23);
INSERT INTO pl_reported_crime VALUES(7039, TO_DATE('12/15/2024','MM/DD/YYYY'), 'LS9 1JJ', 'ESCALATE', NULL,        200, 24);

-- D) WORK ALLOCATION (UPDATED years to match reported dates above)
INSERT INTO pl_work_allocation VALUES(7001, 1010, 'Initial Investigation', 1010, TO_DATE('01/06/2022','MM/DD/YYYY'), TO_DATE('01/20/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7002, 1011, 'Interviews',            1011, TO_DATE('02/15/2022','MM/DD/YYYY'), TO_DATE('03/01/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7003, 1012, 'Escalation Review',     1012, TO_DATE('03/10/2022','MM/DD/YYYY'), TO_DATE('03/30/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7004, 1013, 'Case Processing',       1013, TO_DATE('04/22/2022','MM/DD/YYYY'), TO_DATE('05/05/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7005, 1014, 'Evidence Review',       1014, TO_DATE('06/12/2022','MM/DD/YYYY'), TO_DATE('06/25/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7006, 1010, 'Investigation',         1010, TO_DATE('08/08/2022','MM/DD/YYYY'), TO_DATE('08/25/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7007, 1011, 'Follow-up',             1011, TO_DATE('10/17/2022','MM/DD/YYYY'), TO_DATE('11/02/2022','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7008, 1012, 'Closure Work',          1012, TO_DATE('12/04/2022','MM/DD/YYYY'), TO_DATE('12/20/2022','MM/DD/YYYY'));

INSERT INTO pl_work_allocation VALUES(7010, 1013, 'Investigation',         1013, TO_DATE('01/16/2023','MM/DD/YYYY'), TO_DATE('02/01/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7011, 1014, 'Interviews',            1014, TO_DATE('02/06/2023','MM/DD/YYYY'), TO_DATE('02/20/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7012, 1010, 'Case Processing',       1010,TO_DATE('02/28/2023','MM/DD/YYYY'), TO_DATE('03/15/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7013, 1011, 'Escalation Review',     1011, TO_DATE('03/13/2023','MM/DD/YYYY'), TO_DATE('03/30/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7014, 1012, 'Evidence Review',       1012, TO_DATE('04/09/2023','MM/DD/YYYY'), TO_DATE('04/28/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7015, 1013, 'Follow-up',             1013, TO_DATE('05/20/2023','MM/DD/YYYY'), TO_DATE('06/05/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7016, 1014, 'Closure Work',          1014, TO_DATE('06/03/2023','MM/DD/YYYY'), TO_DATE('06/20/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7017, 1010, 'Interviews',            1010, TO_DATE('07/24/2023','MM/DD/YYYY'), TO_DATE('08/05/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7018, 1011, 'Investigation',         1011, TO_DATE('08/15/2023','MM/DD/YYYY'), TO_DATE('09/01/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7019, 1012, 'Escalation Review',     1012, TO_DATE('10/01/2023','MM/DD/YYYY'), TO_DATE('10/20/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7020, 1013, 'Case Processing',       1013, TO_DATE('10/12/2023','MM/DD/YYYY'), TO_DATE('11/01/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7021, 1014, 'Evidence Review',       1014, TO_DATE('11/07/2023','MM/DD/YYYY'), TO_DATE('11/25/2023','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7022, 1010, 'Closure Work',          1010, TO_DATE('12/10/2023','MM/DD/YYYY'), TO_DATE('12/24/2023','MM/DD/YYYY'));

INSERT INTO pl_work_allocation VALUES(7030, 1011, 'Interviews',            1011, TO_DATE('01/21/2024','MM/DD/YYYY'), TO_DATE('02/05/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7031, 1012, 'Investigation',         1012, TO_DATE('02/18/2024','MM/DD/YYYY'), TO_DATE('03/03/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7032, 1013, 'Escalation Review',     1013, TO_DATE('03/06/2024','MM/DD/YYYY'), TO_DATE('03/25/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7033, 1014, 'Case Processing',       1014, TO_DATE('04/19/2024','MM/DD/YYYY'), TO_DATE('05/02/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7034, 1010, 'Evidence Review',       1010, TO_DATE('06/10/2024','MM/DD/YYYY'), TO_DATE('06/25/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7035, 1011, 'Closure Work',          1011, TO_DATE('07/28/2024','MM/DD/YYYY'), TO_DATE('08/10/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7036, 1012, 'Case Processing',       1012, TO_DATE('09/14/2024','MM/DD/YYYY'), TO_DATE('10/02/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7037, 1013, 'Follow-up',             1013, TO_DATE('10/05/2024','MM/DD/YYYY'), TO_DATE('10/25/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7038, 1014, 'Closure Work',          1014, TO_DATE('11/20/2024','MM/DD/YYYY'), TO_DATE('12/05/2024','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7039, 1010, 'Escalation Review',     1010, TO_DATE('12/16/2024','MM/DD/YYYY'), TO_DATE('01/05/2025','MM/DD/YYYY'));

-- E) WITNESS STATEMENTS (unchanged; no dates here)
INSERT INTO pl_statement VALUES(7001, 950, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7001, 951, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7002, 952, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7003, 953, 'phone', 'Wales');
INSERT INTO pl_statement VALUES(7003, 954, 'text',  'Wales');
INSERT INTO pl_statement VALUES(7003, 955, 'email', 'Wales');
INSERT INTO pl_statement VALUES(7004, 956, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7004, 957, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7005, 958, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7006, 959, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7006, 960, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7007, 961, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7008, 962, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7008, 963, 'text',  'Leeds');

INSERT INTO pl_statement VALUES(7010, 950, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7010, 952, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7011, 953, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7012, 954, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7012, 955, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7013, 956, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7013, 957, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7013, 958, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7014, 959, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7014, 960, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7015, 961, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7016, 962, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7016, 963, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7017, 950, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7018, 951, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7018, 952, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7019, 953, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7019, 954, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7020, 955, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7021, 956, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7021, 957, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7022, 958, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7022, 959, 'text',  'Leeds');

INSERT INTO pl_statement VALUES(7030, 960, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7031, 961, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7031, 962, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7032, 963, 'phone', 'Wales');
INSERT INTO pl_statement VALUES(7032, 950, 'text',  'Wales');
INSERT INTO pl_statement VALUES(7033, 951, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7034, 952, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7034, 953, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7035, 954, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7035, 955, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7035, 956, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7036, 957, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7036, 958, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7037, 959, 'email', 'Leeds');
INSERT INTO pl_statement VALUES(7038, 960, 'phone', 'Leeds');
INSERT INTO pl_statement VALUES(7038, 961, 'text',  'Leeds');
INSERT INTO pl_statement VALUES(7039, 962, 'phone', 'Wales');
INSERT INTO pl_statement VALUES(7039, 963, 'text',  'Wales');

---------------------------------------------------------------
-- BLOCK 2: (Original 60 crimes) SHIFTED:
-- 2022 -> 2018
-- 2023 -> 2020
-- 2024 -> 2021
-- 2025 stays 2025
-- 2026 stays 2026
---------------------------------------------------------------

-- 1) EXTRA EMPLOYEES
INSERT INTO pl_police_employee VALUES(1020, 'Nina Neel', 6);
INSERT INTO pl_police_employee VALUES(1021, 'Omar Owen', 7);
INSERT INTO pl_police_employee VALUES(1022, 'Pema Park', 8);
INSERT INTO pl_police_employee VALUES(1023, 'Rohan Roe', 5);
INSERT INTO pl_police_employee VALUES(1024, 'Sara Snow', 9);

-- 2) EXTRA WITNESSES
INSERT INTO pl_witness VALUES(970, 'Wit_Ava Ash',    'CF10 1AA', 800);
INSERT INTO pl_witness VALUES(971, 'Wit_Ben Brook',  'CF10 2BB', 801);
INSERT INTO pl_witness VALUES(972, 'Wit_Cara Cole',  'CF10 3CC', 800);
INSERT INTO pl_witness VALUES(973, 'Wit_Dan Drew',   'CF10 4DD', 803);
INSERT INTO pl_witness VALUES(974, 'Wit_Ellie Eve',  'CF10 5EE', 800);
INSERT INTO pl_witness VALUES(975, 'Wit_Finn Fox',   'CF10 6FF', 801);
INSERT INTO pl_witness VALUES(976, 'Wit_Gia Gale',   'CF10 7GG', 800);
INSERT INTO pl_witness VALUES(977, 'Wit_Hari Hall',  'CF10 8HH', 803);
INSERT INTO pl_witness VALUES(978, 'Wit_Ivy Ives',   'CF10 9JJ', 800);
INSERT INTO pl_witness VALUES(979, 'Wit_Jay Jade',   'CF10 1KK', 801);

-- 3) REPORTED CRIMES (7040-7099) with UPDATED dates

-- (Was 2022) -> NOW 2018
INSERT INTO pl_reported_crime VALUES(7040, TO_DATE('01/08/2018','MM/DD/YYYY'),'CF10 1AA','CLOSED','01/20/2018',110,22);
INSERT INTO pl_reported_crime VALUES(7041, TO_DATE('02/12/2018','MM/DD/YYYY'),'CF10 2BB','OPEN',  NULL,        120,20);
INSERT INTO pl_reported_crime VALUES(7042, TO_DATE('03/05/2018','MM/DD/YYYY'),'CF10 3CC','ESCALATE',NULL,        100,23);
INSERT INTO pl_reported_crime VALUES(7043, TO_DATE('04/18/2018','MM/DD/YYYY'),'CF10 4DD','CLOSED','05/02/2018',200,24);
INSERT INTO pl_reported_crime VALUES(7044, TO_DATE('05/22/2018','MM/DD/YYYY'),'CF10 5EE','OPEN',  NULL,        210,25);
INSERT INTO pl_reported_crime VALUES(7045, TO_DATE('06/10/2018','MM/DD/YYYY'),'CF10 6FF','ESCALATE',NULL,        310,27);
INSERT INTO pl_reported_crime VALUES(7046, TO_DATE('07/14/2018','MM/DD/YYYY'),'CF10 7GG','CLOSED','07/28/2018',130,22);
INSERT INTO pl_reported_crime VALUES(7047, TO_DATE('08/19/2018','MM/DD/YYYY'),'CF10 8HH','OPEN',  NULL,        300,20);
INSERT INTO pl_reported_crime VALUES(7048, TO_DATE('09/03/2018','MM/DD/YYYY'),'CF10 9JJ','CLOSED','09/17/2018',120,23);
INSERT INTO pl_reported_crime VALUES(7049, TO_DATE('10/11/2018','MM/DD/YYYY'),'CF10 1KK','ESCALATE',NULL,        200,24);
INSERT INTO pl_reported_crime VALUES(7050, TO_DATE('11/06/2018','MM/DD/YYYY'),'CF10 2BB','CLOSED','11/18/2018',110,25);
INSERT INTO pl_reported_crime VALUES(7051, TO_DATE('12/09/2018','MM/DD/YYYY'),'CF10 3CC','OPEN',  NULL,        210,27);

-- (Was 2023) -> NOW 2020
INSERT INTO pl_reported_crime VALUES(7052, TO_DATE('01/13/2020','MM/DD/YYYY'),'CF10 4DD','ESCALATE',NULL,        100,22);
INSERT INTO pl_reported_crime VALUES(7053, TO_DATE('02/21/2020','MM/DD/YYYY'),'CF10 5EE','CLOSED','03/05/2020',120,20);
INSERT INTO pl_reported_crime VALUES(7054, TO_DATE('03/16/2020','MM/DD/YYYY'),'CF10 6FF','OPEN',  NULL,        200,23);
INSERT INTO pl_reported_crime VALUES(7055, TO_DATE('04/07/2020','MM/DD/YYYY'),'CF10 7GG','CLOSED','04/19/2020',210,24);
INSERT INTO pl_reported_crime VALUES(7056, TO_DATE('05/28/2020','MM/DD/YYYY'),'CF10 8HH','ESCALATE',NULL,        310,25);
INSERT INTO pl_reported_crime VALUES(7057, TO_DATE('06/15/2020','MM/DD/YYYY'),'CF10 9JJ','OPEN',  NULL,        110,27);
INSERT INTO pl_reported_crime VALUES(7058, TO_DATE('07/09/2020','MM/DD/YYYY'),'CF10 1AA','CLOSED','07/25/2020',130,22);
INSERT INTO pl_reported_crime VALUES(7059, TO_DATE('08/12/2020','MM/DD/YYYY'),'CF10 2BB','OPEN',  NULL,        300,20);
INSERT INTO pl_reported_crime VALUES(7060, TO_DATE('09/23/2020','MM/DD/YYYY'),'CF10 3CC','CLOSED','10/06/2020',120,23);
INSERT INTO pl_reported_crime VALUES(7061, TO_DATE('10/03/2020','MM/DD/YYYY'),'CF10 4DD','ESCALATE',NULL,        200,24);
INSERT INTO pl_reported_crime VALUES(7062, TO_DATE('11/18/2020','MM/DD/YYYY'),'CF10 5EE','CLOSED','12/01/2020',110,25);
INSERT INTO pl_reported_crime VALUES(7063, TO_DATE('12/05/2020','MM/DD/YYYY'),'CF10 6FF','OPEN',  NULL,        210,27);

-- (Was 2024) -> NOW 2021
INSERT INTO pl_reported_crime VALUES(7064, TO_DATE('01/10/2021','MM/DD/YYYY'),'CF10 7GG','CLOSED','01/24/2021',300,22);
INSERT INTO pl_reported_crime VALUES(7065, TO_DATE('02/14/2021','MM/DD/YYYY'),'CF10 8HH','ESCALATE',NULL,        100,20);
INSERT INTO pl_reported_crime VALUES(7066, TO_DATE('03/08/2021','MM/DD/YYYY'),'CF10 9JJ','OPEN',  NULL,        120,23);
INSERT INTO pl_reported_crime VALUES(7067, TO_DATE('04/21/2021','MM/DD/YYYY'),'CF10 1KK','CLOSED','05/06/2021',200,24);
INSERT INTO pl_reported_crime VALUES(7068, TO_DATE('05/11/2021','MM/DD/YYYY'),'CF10 2BB','ESCALATE',NULL,        310,25);
INSERT INTO pl_reported_crime VALUES(7069, TO_DATE('06/19/2021','MM/DD/YYYY'),'CF10 3CC','OPEN',  NULL,        110,27);
INSERT INTO pl_reported_crime VALUES(7070, TO_DATE('07/04/2021','MM/DD/YYYY'),'CF10 4DD','CLOSED','07/18/2021',130,22);
INSERT INTO pl_reported_crime VALUES(7071, TO_DATE('08/16/2021','MM/DD/YYYY'),'CF10 5EE','OPEN',  NULL,        210,20);
INSERT INTO pl_reported_crime VALUES(7072, TO_DATE('09/09/2021','MM/DD/YYYY'),'CF10 6FF','ESCALATE',NULL,        200,23);
INSERT INTO pl_reported_crime VALUES(7073, TO_DATE('10/22/2021','MM/DD/YYYY'),'CF10 7GG','CLOSED','11/08/2021',120,24);
INSERT INTO pl_reported_crime VALUES(7074, TO_DATE('11/06/2021','MM/DD/YYYY'),'CF10 8HH','OPEN',  NULL,        300,25);
INSERT INTO pl_reported_crime VALUES(7075, TO_DATE('12/12/2021','MM/DD/YYYY'),'CF10 9JJ','CLOSED','12/28/2021',110,27);

-- (2025 stays 2025)
INSERT INTO pl_reported_crime VALUES(7076, TO_DATE('01/08/2025','MM/DD/YYYY'),'CF10 1AA','ESCALATE',NULL,        100,22);
INSERT INTO pl_reported_crime VALUES(7077, TO_DATE('02/19/2025','MM/DD/YYYY'),'CF10 2BB','CLOSED','03/04/2025',210,20);
INSERT INTO pl_reported_crime VALUES(7078, TO_DATE('03/07/2025','MM/DD/YYYY'),'CF10 3CC','OPEN',  NULL,        120,23);
INSERT INTO pl_reported_crime VALUES(7079, TO_DATE('04/24/2025','MM/DD/YYYY'),'CF10 4DD','CLOSED','05/08/2025',200,24);
INSERT INTO pl_reported_crime VALUES(7080, TO_DATE('05/16/2025','MM/DD/YYYY'),'CF10 5EE','OPEN',  NULL,        310,25);
INSERT INTO pl_reported_crime VALUES(7081, TO_DATE('06/03/2025','MM/DD/YYYY'),'CF10 6FF','ESCALATE',NULL,        300,27);
INSERT INTO pl_reported_crime VALUES(7082, TO_DATE('07/14/2025','MM/DD/YYYY'),'CF10 7GG','CLOSED','07/29/2025',130,22);
INSERT INTO pl_reported_crime VALUES(7083, TO_DATE('08/08/2025','MM/DD/YYYY'),'CF10 8HH','OPEN',  NULL,        110,20);
INSERT INTO pl_reported_crime VALUES(7084, TO_DATE('09/21/2025','MM/DD/YYYY'),'CF10 9JJ','CLOSED','10/03/2025',120,23);
INSERT INTO pl_reported_crime VALUES(7085, TO_DATE('10/10/2025','MM/DD/YYYY'),'CF10 1KK','ESCALATE',NULL,        200,24);
INSERT INTO pl_reported_crime VALUES(7086, TO_DATE('11/05/2025','MM/DD/YYYY'),'CF10 2BB','CLOSED','11/20/2025',210,25);
INSERT INTO pl_reported_crime VALUES(7087, TO_DATE('12/17/2025','MM/DD/YYYY'),'CF10 3CC','OPEN',  NULL,        310,27);

-- (2026 stays 2026; <= 01/13/2026)
INSERT INTO pl_reported_crime VALUES(7088, TO_DATE('01/01/2026','MM/DD/YYYY'),'CF10 4DD','CLOSED','01/08/2026',110,22);
INSERT INTO pl_reported_crime VALUES(7089, TO_DATE('01/02/2026','MM/DD/YYYY'),'CF10 5EE','OPEN',  NULL,        120,20);
INSERT INTO pl_reported_crime VALUES(7090, TO_DATE('01/03/2026','MM/DD/YYYY'),'CF10 6FF','ESCALATE',NULL,        100,23);
INSERT INTO pl_reported_crime VALUES(7091, TO_DATE('01/04/2026','MM/DD/YYYY'),'CF10 7GG','OPEN',  NULL,        200,24);
INSERT INTO pl_reported_crime VALUES(7092, TO_DATE('01/05/2026','MM/DD/YYYY'),'CF10 8HH','CLOSED','01/10/2026',210,25);
INSERT INTO pl_reported_crime VALUES(7093, TO_DATE('01/06/2026','MM/DD/YYYY'),'CF10 9JJ','OPEN',  NULL,        300,27);
INSERT INTO pl_reported_crime VALUES(7094, TO_DATE('01/07/2026','MM/DD/YYYY'),'CF10 1AA','ESCALATE',NULL,        310,22);
INSERT INTO pl_reported_crime VALUES(7095, TO_DATE('01/08/2026','MM/DD/YYYY'),'CF10 2BB','CLOSED','01/10/2026',130,20);
INSERT INTO pl_reported_crime VALUES(7096, TO_DATE('01/09/2026','MM/DD/YYYY'),'CF10 3CC','OPEN',  NULL,        110,23);
INSERT INTO pl_reported_crime VALUES(7097, TO_DATE('01/10/2026','MM/DD/YYYY'),'CF10 4DD','ESCALATE',NULL,        120,24);
INSERT INTO pl_reported_crime VALUES(7098, TO_DATE('01/10/2026','MM/DD/YYYY'),'CF10 5EE','OPEN',  NULL,        200,25);
INSERT INTO pl_reported_crime VALUES(7099, TO_DATE('01/10/2026','MM/DD/YYYY'),'CF10 6FF','CLOSED','01/10/2026',210,27);

-- 4) WORK ALLOCATION (UPDATED years for 7040-7075 only; 2025/2026 unchanged)

-- 2018 group (was 2022)
INSERT INTO pl_work_allocation VALUES(7040, 1020, 'Investigation',     1020, TO_DATE('01/09/2018','MM/DD/YYYY'), TO_DATE('01/22/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7041, 1021, 'Interviews',        1021, TO_DATE('02/13/2018','MM/DD/YYYY'), TO_DATE('02/28/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7042, 1022, 'Escalation Review', 1022, TO_DATE('03/06/2018','MM/DD/YYYY'), TO_DATE('03/20/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7043, 1023, 'Case Processing',   1023, TO_DATE('04/19/2018','MM/DD/YYYY'), TO_DATE('05/06/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7044, 1024, 'Evidence Review',   1024, TO_DATE('05/23/2018','MM/DD/YYYY'), TO_DATE('06/05/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7045, 1020, 'Escalation Review', 1020, TO_DATE('06/11/2018','MM/DD/YYYY'), TO_DATE('06/28/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7046, 1021, 'Investigation',     1021, TO_DATE('07/15/2018','MM/DD/YYYY'), TO_DATE('07/30/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7047, 1022, 'Follow-up',         1022, TO_DATE('08/20/2018','MM/DD/YYYY'), TO_DATE('09/05/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7048, 1023, 'Case Processing',   1023, TO_DATE('09/04/2018','MM/DD/YYYY'), TO_DATE('09/20/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7049, 1024, 'Escalation Review', 1024, TO_DATE('10/12/2018','MM/DD/YYYY'), TO_DATE('10/30/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7050, 1020, 'Closure Work',      1020, TO_DATE('11/07/2018','MM/DD/YYYY'), TO_DATE('11/22/2018','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7051, 1021, 'Evidence Review',   1021, TO_DATE('12/10/2018','MM/DD/YYYY'), TO_DATE('12/28/2018','MM/DD/YYYY'));

-- 2020 group (was 2023)
INSERT INTO pl_work_allocation VALUES(7052, 1022, 'Escalation Review', 1022, TO_DATE('01/14/2020','MM/DD/YYYY'), TO_DATE('01/30/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7053, 1023, 'Case Processing',   1023, TO_DATE('02/22/2020','MM/DD/YYYY'), TO_DATE('03/07/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7054, 1024, 'Interviews',        1024, TO_DATE('03/17/2020','MM/DD/YYYY'), TO_DATE('03/31/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7055, 1020, 'Closure Work',      1020, TO_DATE('04/08/2020','MM/DD/YYYY'), TO_DATE('04/22/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7056, 1021, 'Escalation Review', 1021, TO_DATE('05/29/2020','MM/DD/YYYY'), TO_DATE('06/15/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7057, 1022, 'Follow-up',         1022, TO_DATE('06/16/2020','MM/DD/YYYY'), TO_DATE('07/05/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7058, 1023, 'Investigation',     1023, TO_DATE('07/10/2020','MM/DD/YYYY'), TO_DATE('07/28/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7059, 1024, 'Evidence Review',   1024, TO_DATE('08/13/2020','MM/DD/YYYY'), TO_DATE('08/30/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7060, 1020, 'Closure Work',      1020, TO_DATE('09/24/2020','MM/DD/YYYY'), TO_DATE('10/08/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7061, 1021, 'Escalation Review', 1021, TO_DATE('10/04/2020','MM/DD/YYYY'), TO_DATE('10/24/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7062, 1022, 'Case Processing',   1022, TO_DATE('11/19/2020','MM/DD/YYYY'), TO_DATE('12/05/2020','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7063, 1023, 'Interviews',        1023, TO_DATE('12/06/2020','MM/DD/YYYY'), TO_DATE('12/22/2020','MM/DD/YYYY'));

-- 2021 group (was 2024)
INSERT INTO pl_work_allocation VALUES(7064, 1024, 'Closure Work',      1024, TO_DATE('01/11/2021','MM/DD/YYYY'), TO_DATE('01/26/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7065, 1020, 'Escalation Review', 1020, TO_DATE('02/15/2021','MM/DD/YYYY'), TO_DATE('03/05/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7066, 1021, 'Interviews',        1021, TO_DATE('03/09/2021','MM/DD/YYYY'), TO_DATE('03/24/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7067, 1022, 'Case Processing',   1022, TO_DATE('04/22/2021','MM/DD/YYYY'), TO_DATE('05/10/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7068, 1023, 'Escalation Review', 1023, TO_DATE('05/12/2021','MM/DD/YYYY'), TO_DATE('05/30/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7069, 1024, 'Follow-up',         1024, TO_DATE('06/20/2021','MM/DD/YYYY'), TO_DATE('07/06/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7070, 1020, 'Investigation',     1020, TO_DATE('07/05/2021','MM/DD/YYYY'), TO_DATE('07/22/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7071, 1021, 'Evidence Review',   1021, TO_DATE('08/17/2021','MM/DD/YYYY'), TO_DATE('09/02/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7072, 1022, 'Escalation Review', 1022, TO_DATE('09/10/2021','MM/DD/YYYY'), TO_DATE('09/28/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7073, 1023, 'Closure Work',      1023, TO_DATE('10/23/2021','MM/DD/YYYY'), TO_DATE('11/10/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7074, 1024, 'Interviews',        1024, TO_DATE('11/07/2021','MM/DD/YYYY'), TO_DATE('11/25/2021','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7075, 1020, 'Closure Work',      1020, TO_DATE('12/13/2021','MM/DD/YYYY'), TO_DATE('12/30/2021','MM/DD/YYYY'));

-- 2025/2026 allocations (unchanged from earlier version)
INSERT INTO pl_work_allocation VALUES(7076, 1021, 'Escalation Review', 1021, TO_DATE('01/09/2025','MM/DD/YYYY'), TO_DATE('01/28/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7077, 1022, 'Case Processing',   1022, TO_DATE('02/20/2025','MM/DD/YYYY'), TO_DATE('03/06/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7078, 1023, 'Interviews',        1023, TO_DATE('03/08/2025','MM/DD/YYYY'), TO_DATE('03/25/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7079, 1024, 'Closure Work',      1024, TO_DATE('04/25/2025','MM/DD/YYYY'), TO_DATE('05/10/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7080, 1020, 'Evidence Review',   1020, TO_DATE('05/17/2025','MM/DD/YYYY'), TO_DATE('06/03/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7081, 1021, 'Escalation Review', 1021, TO_DATE('06/04/2025','MM/DD/YYYY'), TO_DATE('06/22/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7082, 1022, 'Closure Work',      1022, TO_DATE('07/15/2025','MM/DD/YYYY'), TO_DATE('08/01/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7083, 1023, 'Interviews',        1023, TO_DATE('08/09/2025','MM/DD/YYYY'), TO_DATE('08/26/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7084, 1024, 'Case Processing',   1024, TO_DATE('09/22/2025','MM/DD/YYYY'), TO_DATE('10/06/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7085, 1020, 'Escalation Review', 1020, TO_DATE('10/11/2025','MM/DD/YYYY'), TO_DATE('10/30/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7086, 1021, 'Closure Work',      1021, TO_DATE('11/06/2025','MM/DD/YYYY'), TO_DATE('11/22/2025','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7087, 1022, 'Evidence Review',   1022, TO_DATE('12/18/2025','MM/DD/YYYY'), TO_DATE('01/05/2026','MM/DD/YYYY'));

INSERT INTO pl_work_allocation VALUES(7088, 1023, 'Closure Work',      1023, TO_DATE('01/02/2026','MM/DD/YYYY'), TO_DATE('01/09/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7089, 1024, 'Interviews',        1024, TO_DATE('01/03/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7090, 1020, 'Escalation Review', 1020, TO_DATE('01/04/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7091, 1021, 'Case Processing',   1021, TO_DATE('01/05/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7092, 1022, 'Closure Work',      1022, TO_DATE('01/06/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7093, 1023, 'Follow-up',         1023, TO_DATE('01/07/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7094, 1024, 'Escalation Review', 1024, TO_DATE('01/08/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7095, 1020, 'Closure Work',      1020, TO_DATE('01/09/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7096, 1021, 'Interviews',        1021, TO_DATE('01/10/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7097, 1022, 'Escalation Review', 1022, TO_DATE('01/10/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7098, 1023, 'Evidence Review',   1023, TO_DATE('01/10/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));
INSERT INTO pl_work_allocation VALUES(7099, 1024, 'Closure Work',      1024, TO_DATE('01/10/2026','MM/DD/YYYY'), TO_DATE('01/10/2026','MM/DD/YYYY'));

-- 5) WITNESS STATEMENTS (unchanged; no dates here)
-- Escalated high engagement
INSERT INTO pl_statement VALUES(7042, 970, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7042, 971, 'text',  'Cardiff');
INSERT INTO pl_statement VALUES(7042, 972, 'email', 'Cardiff');

INSERT INTO pl_statement VALUES(7045, 973, 'phone', 'Swansea');
INSERT INTO pl_statement VALUES(7045, 974, 'text',  'Swansea');

INSERT INTO pl_statement VALUES(7049, 975, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7049, 976, 'text',  'Newport');
INSERT INTO pl_statement VALUES(7049, 977, 'email', 'Newport');

INSERT INTO pl_statement VALUES(7052, 978, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7052, 979, 'text',  'Cardiff');

INSERT INTO pl_statement VALUES(7056, 970, 'phone', 'Wrexham');
INSERT INTO pl_statement VALUES(7056, 972, 'email', 'Wrexham');

INSERT INTO pl_statement VALUES(7061, 971, 'phone', 'Bangor');
INSERT INTO pl_statement VALUES(7061, 973, 'text',  'Bangor');
INSERT INTO pl_statement VALUES(7061, 974, 'email', 'Bangor');

INSERT INTO pl_statement VALUES(7065, 975, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7065, 976, 'text',  'Cardiff');

INSERT INTO pl_statement VALUES(7068, 977, 'phone', 'Swansea');
INSERT INTO pl_statement VALUES(7068, 978, 'text',  'Swansea');
INSERT INTO pl_statement VALUES(7068, 979, 'email', 'Swansea');

INSERT INTO pl_statement VALUES(7072, 970, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7072, 971, 'text',  'Newport');

INSERT INTO pl_statement VALUES(7076, 972, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7076, 973, 'text',  'Cardiff');

INSERT INTO pl_statement VALUES(7081, 974, 'phone', 'Swansea');
INSERT INTO pl_statement VALUES(7081, 975, 'text',  'Swansea');
INSERT INTO pl_statement VALUES(7081, 976, 'email', 'Swansea');

INSERT INTO pl_statement VALUES(7085, 977, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7085, 978, 'text',  'Newport');

INSERT INTO pl_statement VALUES(7090, 979, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7090, 970, 'text',  'Cardiff');

INSERT INTO pl_statement VALUES(7094, 971, 'phone', 'Swansea');
INSERT INTO pl_statement VALUES(7094, 972, 'text',  'Swansea');

INSERT INTO pl_statement VALUES(7097, 973, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7097, 974, 'text',  'Newport');

-- Normal engagement
INSERT INTO pl_statement VALUES(7040, 975, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7043, 976, 'text',  'Swansea');
INSERT INTO pl_statement VALUES(7046, 977, 'email', 'Newport');
INSERT INTO pl_statement VALUES(7048, 978, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7053, 979, 'text',  'Swansea');
INSERT INTO pl_statement VALUES(7055, 970, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7058, 971, 'email', 'Cardiff');
INSERT INTO pl_statement VALUES(7060, 972, 'phone', 'Swansea');
INSERT INTO pl_statement VALUES(7062, 973, 'text',  'Newport');
INSERT INTO pl_statement VALUES(7064, 974, 'phone', 'Cardiff');
INSERT INTO pl_statement VALUES(7067, 975, 'email', 'Swansea');
INSERT INTO pl_statement VALUES(7070, 976, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7073, 977, 'text',  'Cardiff');
INSERT INTO pl_statement VALUES(7075, 978, 'email', 'Swansea');
INSERT INTO pl_statement VALUES(7077, 979, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7079, 970, 'text',  'Cardiff');
INSERT INTO pl_statement VALUES(7082, 971, 'email', 'Swansea');
INSERT INTO pl_statement VALUES(7084, 972, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7086, 973, 'text',  'Cardiff');
INSERT INTO pl_statement VALUES(7088, 974, 'email', 'Swansea');
INSERT INTO pl_statement VALUES(7092, 975, 'phone', 'Newport');
INSERT INTO pl_statement VALUES(7095, 976, 'text',  'Cardiff');
INSERT INTO pl_statement VALUES(7099, 977, 'email', 'Swansea');

COMMIT;
