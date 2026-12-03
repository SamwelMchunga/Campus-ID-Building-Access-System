-- Detailed reports from Project Part 5 of the project document.
-- Run 01_setup.sql first. Report 3 uses the current server time.

USE campus_access_class_project;
SET @BuildingID = 1;
SET @StartDate = '2026-11-01 00:00:00';
SET @EndDate = '2026-11-02 00:00:00';
SELECT b.BuildingName, l.ScanDateTime,
  COALESCE(CONCAT(h.FirstName, ' ', h.LastName),
    'Unknown') AS CardholderName,
  l.ScannedCredential, l.Result,
  SUM(l.Result = 'Granted') OVER () AS TotalGranted,
  SUM(l.Result = 'Denied') OVER () AS TotalDenied
FROM ACCESS_LOGS l
JOIN BUILDINGS b ON l.BuildingID = b.BuildingID
LEFT JOIN ID_CARDS c ON l.CardID = c.CardID
LEFT JOIN CARDHOLDERS h ON c.CardholderID = h.CardholderID
WHERE l.BuildingID = @BuildingID
  AND l.ScanDateTime >= @StartDate
  AND l.ScanDateTime < @EndDate
ORDER BY l.ScanDateTime, l.LogID;

USE campus_access_class_project;
SET @StartDate = '2026-11-01 00:00:00';
SET @EndDate = '2026-11-02 00:00:00';
SELECT l.LogID,
  COALESCE(CONCAT(h.FirstName, ' ', h.LastName),
    'Unknown') AS CardholderName,
  l.ScannedCredential, b.BuildingName,
  l.ScanDateTime, l.DenialReason
FROM ACCESS_LOGS l
JOIN BUILDINGS b ON l.BuildingID = b.BuildingID
LEFT JOIN ID_CARDS c ON l.CardID = c.CardID
LEFT JOIN CARDHOLDERS h ON c.CardholderID = h.CardholderID
WHERE l.Result = 'Denied'
  AND l.ScanDateTime >= @StartDate
  AND l.ScanDateTime < @EndDate
ORDER BY l.ScanDateTime, l.LogID;

USE campus_access_class_project;
SET @BuildingID = 1;
SET @ReportTime = NOW();
SELECT b.BuildingName,
  CONCAT(h.FirstName, ' ', h.LastName) AS CardholderName,
  h.Role, c.CardID, c.CredentialCode, c.Status,
  p.ValidFrom, p.ValidUntil
FROM ACCESS_PERMISSIONS p
JOIN BUILDINGS b ON p.BuildingID = b.BuildingID
JOIN ID_CARDS c ON p.CardID = c.CardID
JOIN CARDHOLDERS h ON c.CardholderID = h.CardholderID
WHERE p.BuildingID = @BuildingID
  AND c.Status = 'Active'
  AND @ReportTime >= c.IssueDateTime
  AND @ReportTime < c.ExpirationDateTime
  AND @ReportTime >= p.ValidFrom
  AND @ReportTime < p.ValidUntil
ORDER BY h.LastName, h.FirstName, c.CardID, p.ValidFrom;