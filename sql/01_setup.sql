-- Campus ID Building Access System
-- Samwel Mchunga | MySQL 8.0.16 or newer
-- Run once in a new schema. No existing database is dropped.
-- People and credentials are fictional; building names are from McNichols Campus.
CREATE DATABASE campus_access_class_project
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE campus_access_class_project;

CREATE TABLE CARDHOLDERS (
  CardholderID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  FirstName VARCHAR(50) NOT NULL,
  LastName VARCHAR(50) NOT NULL,
  CampusEmail VARCHAR(254) NOT NULL UNIQUE,
  Role VARCHAR(10) NOT NULL,
  CONSTRAINT ck_person_names CHECK
    (CHAR_LENGTH(TRIM(FirstName)) > 0
     AND CHAR_LENGTH(TRIM(LastName)) > 0),
  CONSTRAINT ck_email_present CHECK
    (CHAR_LENGTH(TRIM(CampusEmail)) > 0),
  CONSTRAINT ck_role CHECK
    (Role IN ('Student','Faculty','Staff'))
) ENGINE=InnoDB;

CREATE TABLE BUILDINGS (
  BuildingID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  BuildingName VARCHAR(100) NOT NULL,
  Location VARCHAR(150) NOT NULL,
  CONSTRAINT ck_building_text CHECK
    (CHAR_LENGTH(TRIM(BuildingName)) > 0
     AND CHAR_LENGTH(TRIM(Location)) > 0)
) ENGINE=InnoDB;

CREATE TABLE ID_CARDS (
  CardID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  CardholderID INT UNSIGNED NOT NULL,
  CredentialCode VARCHAR(64)
    CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL UNIQUE,
  IssueDateTime DATETIME NOT NULL,
  ExpirationDateTime DATETIME NOT NULL,
  Status VARCHAR(12) NOT NULL,
  CONSTRAINT fk_card_person FOREIGN KEY (CardholderID)
    REFERENCES CARDHOLDERS(CardholderID)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT ck_card_dates CHECK
    (ExpirationDateTime > IssueDateTime),
  CONSTRAINT ck_credential CHECK
    (CHAR_LENGTH(TRIM(CredentialCode)) > 0),
  CONSTRAINT ck_card_status CHECK
    (Status IN ('Active','Lost','Deactivated'))
) ENGINE=InnoDB;

-- MySQL permits several NULLs in a UNIQUE index.
-- Each Active card indexes its owner; other cards index NULL.
CREATE UNIQUE INDEX uq_one_active_card
  ON ID_CARDS ((CASE WHEN Status = 'Active'
    THEN CardholderID ELSE NULL END));

CREATE TABLE ACCESS_PERMISSIONS (
  PermissionID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  CardID INT UNSIGNED NOT NULL,
  BuildingID INT UNSIGNED NOT NULL,
  ValidFrom DATETIME NOT NULL,
  ValidUntil DATETIME NOT NULL,
  CONSTRAINT fk_permission_card FOREIGN KEY (CardID)
    REFERENCES ID_CARDS(CardID)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_permission_building FOREIGN KEY (BuildingID)
    REFERENCES BUILDINGS(BuildingID)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT ck_permission_dates CHECK (ValidUntil > ValidFrom),
  CONSTRAINT uq_permission_window UNIQUE
    (CardID, BuildingID, ValidFrom, ValidUntil)
) ENGINE=InnoDB;

CREATE TABLE ACCESS_LOGS (
  LogID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  CardID INT UNSIGNED NULL,
  ScannedCredential VARCHAR(64)
    CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  BuildingID INT UNSIGNED NOT NULL,
  ScanDateTime DATETIME NOT NULL,
  Result VARCHAR(7) NOT NULL,
  DenialReason VARCHAR(100) NULL,
  CONSTRAINT fk_log_card FOREIGN KEY (CardID)
    REFERENCES ID_CARDS(CardID)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_log_building FOREIGN KEY (BuildingID)
    REFERENCES BUILDINGS(BuildingID)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT ck_scan_value CHECK
    (CHAR_LENGTH(TRIM(ScannedCredential)) > 0),
  CONSTRAINT ck_log_result CHECK (
    (Result = 'Granted' AND CardID IS NOT NULL
      AND DenialReason IS NULL)
    OR
    (Result = 'Denied' AND DenialReason IS NOT NULL
      AND CHAR_LENGTH(TRIM(DenialReason)) > 0)
  ),
  CONSTRAINT ck_unknown_card CHECK
    (CardID IS NOT NULL OR
      (Result = 'Denied' AND DenialReason = 'Unknown credential')),
  INDEX ix_log_building_time (BuildingID, ScanDateTime)
) ENGINE=InnoDB;

START TRANSACTION;
INSERT INTO CARDHOLDERS
  (CardholderID, FirstName, LastName, CampusEmail, Role)
VALUES
  (1,'Amina','Cole','amina.cole@campus.example','Student'),
  (2,'Daniel','Reed','daniel.reed@campus.example','Faculty'),
  (3,'Maya','Chen','maya.chen@campus.example','Staff'),
  (4,'Noah','Brooks','noah.brooks@campus.example','Student'),
  (5,'Elena','Patel','elena.patel@campus.example','Student');

INSERT INTO BUILDINGS (BuildingID, BuildingName, Location)
VALUES
  (1,'Library','McNichols Campus'),
  (2,'Engineering Building','McNichols Campus'),
  (3,'Student Union','McNichols Campus'),
  (4,'Administration','McNichols Campus'),
  (5,'Shiple Hall','McNichols Campus');

INSERT INTO ID_CARDS
  (CardID, CardholderID, CredentialCode,
   IssueDateTime, ExpirationDateTime, Status)
VALUES
  (101,1,'CAMP-101','2026-08-01','2027-08-01','Active'),
  (102,2,'CAMP-102','2026-08-01','2027-08-01','Active'),
  (103,3,'CAMP-103','2026-08-01','2027-08-01','Active'),
  (104,4,'CAMP-104','2026-08-01','2027-08-01','Lost'),
  (105,5,'CAMP-105','2025-08-01','2026-10-01','Active'),
  (106,1,'CAMP-OLD','2025-08-01','2026-08-01','Deactivated');

INSERT INTO ACCESS_PERMISSIONS
  (PermissionID, CardID, BuildingID, ValidFrom, ValidUntil)
VALUES
  (1,101,1,'2026-09-01','2027-06-01'),
  (2,101,3,'2026-09-01','2027-06-01'),
  (3,102,2,'2026-09-01','2027-06-01'),
  (4,103,4,'2026-09-01','2027-06-01'),
  (5,104,5,'2026-09-01','2027-06-01'),
  (6,105,1,'2026-09-01','2027-06-01'),
  (7,102,1,'2026-11-01 08:00:00','2026-11-01 18:00:00');

-- Preserve the raw reader value, including letter case.
-- Registration lookup is case insensitive; the audit value is exact.
INSERT INTO ACCESS_LOGS
  (LogID, CardID, ScannedCredential, BuildingID,
   ScanDateTime, Result, DenialReason)
VALUES
  (1,101,'CAMP-101',1,'2026-11-01 09:00:00','Granted',NULL),
  (2,102,'CAMP-102',2,'2026-11-01 09:05:00','Granted',NULL),
  (3,103,'CAMP-103',4,'2026-11-01 09:10:00','Granted',NULL),
  (4,104,'CAMP-104',5,'2026-11-01 09:15:00','Denied',
    'Inactive card'),
  (5,105,'CAMP-105',1,'2026-11-01 09:20:00','Denied',
    'Expired card'),
  (6,101,'CAMP-101',2,'2026-11-01 09:25:00','Denied',
    'No valid building permission'),
  (7,NULL,'UNKNOWN-999',1,'2026-11-01 09:30:00','Denied',
    'Unknown credential'),
  (8,101,'camp-101',3,'2026-11-01 09:35:00','Granted',NULL),
  (9,102,'CAMP-102',1,'2026-11-01 08:00:00','Granted',NULL),
  (10,102,'CAMP-102',1,'2026-11-01 18:00:00','Denied',
    'No valid building permission');
COMMIT;

-- Verify every ERD table has records.
SELECT 'CARDHOLDERS' AS TableName, COUNT(*) AS Records
FROM CARDHOLDERS UNION ALL
SELECT 'ID_CARDS', COUNT(*) FROM ID_CARDS UNION ALL
SELECT 'BUILDINGS', COUNT(*) FROM BUILDINGS UNION ALL
SELECT 'ACCESS_PERMISSIONS', COUNT(*) FROM ACCESS_PERMISSIONS
UNION ALL SELECT 'ACCESS_LOGS', COUNT(*) FROM ACCESS_LOGS;

-- Reproduce a report at a fixed classroom demonstration time.
SET @ReportTime = '2026-11-01 09:00:00';
SELECT DISTINCT h.FirstName, h.LastName, h.Role,
  c.CardID, b.BuildingName
FROM ACCESS_PERMISSIONS p
JOIN ID_CARDS c ON c.CardID = p.CardID
JOIN CARDHOLDERS h ON h.CardholderID = c.CardholderID
JOIN BUILDINGS b ON b.BuildingID = p.BuildingID
WHERE c.Status = 'Active'
  AND @ReportTime >= c.IssueDateTime
  AND @ReportTime < c.ExpirationDateTime
  AND @ReportTime >= p.ValidFrom
  AND @ReportTime < p.ValidUntil
ORDER BY c.CardID, b.BuildingName;

SELECT b.BuildingName,
  COUNT(*) AS ScanAttempts,
  SUM(l.Result = 'Granted') AS Granted,
  SUM(l.Result = 'Denied') AS Denied
FROM ACCESS_LOGS l
JOIN BUILDINGS b ON b.BuildingID = l.BuildingID
WHERE l.ScanDateTime >= '2026-11-01'
  AND l.ScanDateTime < '2026-11-02'
GROUP BY b.BuildingID, b.BuildingName
ORDER BY b.BuildingID;

SELECT l.LogID, l.ScannedCredential, b.BuildingName,
  l.ScanDateTime, l.DenialReason
FROM ACCESS_LOGS l
JOIN BUILDINGS b ON b.BuildingID = l.BuildingID
WHERE l.Result = 'Denied'
ORDER BY l.ScanDateTime, l.LogID;
