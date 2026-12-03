-- Read-only check of the unchanged demonstration data. Expected result: 0.
-- This uses current card status and permissions, not historical state snapshots.
USE campus_access_class_project;
SELECT COUNT(*) AS MismatchedSampleDecisions
FROM ACCESS_LOGS l
LEFT JOIN ID_CARDS c ON c.CardID = l.CardID
WHERE (l.Result = 'Granted') <> COALESCE((c.Status = 'Active'
  AND l.ScanDateTime >= c.IssueDateTime
  AND l.ScanDateTime < c.ExpirationDateTime
  AND EXISTS (
    SELECT 1 FROM ACCESS_PERMISSIONS p
    WHERE p.CardID = l.CardID AND p.BuildingID = l.BuildingID
      AND l.ScanDateTime >= p.ValidFrom
      AND l.ScanDateTime < p.ValidUntil
  )), 0);
