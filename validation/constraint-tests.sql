-- Run each test block separately after 01_setup.sql in a disposable database.
-- Expected errors are intentional. Always execute ROLLBACK after each block,
-- including after Workbench stops on an expected error. Do not COMMIT.
USE campus_access_class_project;

-- Duplicate email; expected MySQL error: 1062 (0 means success).
START TRANSACTION;
INSERT INTO CARDHOLDERS VALUES (90,'Test','Person','amina.cole@campus.example','Student');
ROLLBACK;

-- Invalid role; expected MySQL error: 3819 (0 means success).
START TRANSACTION;
INSERT INTO CARDHOLDERS VALUES (90,'Test','Person','test@campus.example','Guest');
ROLLBACK;

-- Missing cardholder; expected MySQL error: 1452 (0 means success).
START TRANSACTION;
INSERT INTO ID_CARDS VALUES (190,999,'TEST','2026-01-01','2027-01-01','Active');
ROLLBACK;

-- Second active card; expected MySQL error: 1062 (0 means success).
START TRANSACTION;
INSERT INTO ID_CARDS VALUES (190,1,'TEST','2026-01-01','2027-01-01','Active');
ROLLBACK;

-- Reactivate old card; expected MySQL error: 1062 (0 means success).
START TRANSACTION;
UPDATE ID_CARDS SET Status='Active' WHERE CardID=106;
ROLLBACK;

-- Invalid card dates; expected MySQL error: 3819 (0 means success).
START TRANSACTION;
UPDATE ID_CARDS SET ExpirationDateTime=IssueDateTime WHERE CardID=101;
ROLLBACK;

-- Invalid permission dates; expected MySQL error: 3819 (0 means success).
START TRANSACTION;
UPDATE ACCESS_PERMISSIONS SET ValidUntil=ValidFrom WHERE PermissionID=1;
ROLLBACK;

-- Missing building; expected MySQL error: 1452 (0 means success).
START TRANSACTION;
INSERT INTO ACCESS_PERMISSIONS VALUES (90,101,999,'2026-01-01','2027-01-01');
ROLLBACK;

-- Denied without reason; expected MySQL error: 3819 (0 means success).
START TRANSACTION;
INSERT INTO ACCESS_LOGS VALUES (90,101,'CAMP-101',1,'2026-11-01','Denied',NULL);
ROLLBACK;

-- Granted unknown card; expected MySQL error: 3819 (0 means success).
START TRANSACTION;
INSERT INTO ACCESS_LOGS VALUES (90,NULL,'UNKNOWN',1,'2026-11-01','Granted',NULL);
ROLLBACK;

-- Additional inactive card allowed; expected MySQL error: 0 (0 means success).
START TRANSACTION;
INSERT INTO ID_CARDS VALUES (190,1,'TEST','2026-01-01','2027-01-01','Deactivated');
ROLLBACK;
