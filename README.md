
# Campus ID Building Access System

## Project Overview

A relational database prototype designed to manage campus ID cards, building access permissions, and security audit logs.

The project explores how database engineering can support identity management, physical access control, data integrity, and security auditing within a university environment.

## Technologies Used

- MySQL 8.0
- MySQL Workbench
- SQL
- Entity Relationship Modeling
- Database Normalization (3NF)

## System Architecture

```mermaid
erDiagram
    CARDHOLDERS ||--o{ ID_CARDS : owns
    ID_CARDS ||--o{ ACCESS_PERMISSIONS : receives
    BUILDINGS ||--o{ ACCESS_PERMISSIONS : has
    ID_CARDS o|--o{ ACCESS_LOGS : generates
    BUILDINGS ||--o{ ACCESS_LOGS : records
```

## Database Structure

| Table | Purpose |
|---|---|
| CARDHOLDERS | Stores student, faculty, and staff identities |
| ID_CARDS | Manages registered credentials and card status |
| BUILDINGS | Stores building information |
| ACCESS_PERMISSIONS | Defines time-based building permissions |
| ACCESS_LOGS | Records access attempts and outcomes |

## Security Features

- Unique credential identification.
- Card expiration and status tracking.
- Time-based building access permissions.
- Granted and denied access records.
- Denial reason tracking.
- Historical audit trail preservation.
- Referential integrity using foreign keys.
- Prevention of multiple active cards per cardholder.

## Database Design

The relational database is normalized to Third Normal Form (3NF) to reduce redundancy and prevent insertion, update, and deletion anomalies.

Primary keys, foreign keys, unique constraints, and CHECK constraints enforce database integrity.

## Testing and Validation

The project was tested using MySQL 8.0.46.

| Test Metric | Result |
|---|---|
| Cardholders | 5 |
| ID cards | 6 |
| Buildings | 5 |
| Access permissions | 7 |
| Access logs | 10 |
| Validation tests passed | 11 |
| Granted access attempts | 5 |
| Denied access attempts | 5 |
| Sample authorization outcome mismatches | 0 |

## Security Scenarios

The sample dataset demonstrates:

- Valid building access.
- Expired credentials.
- Inactive credentials.
- Missing building permissions.
- Unknown credentials.
- Permission start and end time boundaries.

## Skills Demonstrated

- Relational database engineering
- SQL development
- Identity and access management concepts
- Database integrity
- Security auditing
- Technical documentation
- Database testing and validation

## Project Scope

This is an academic database prototype using fictional sample data. It does not connect to physical card readers or a live university access control system.

Production authorization logic, staff authentication, and hardware integration would require further application development.

## Author

**Samwel Mchunga**

Cybersecurity Student | University of Detroit Mercy

[LinkedIn](https://www.linkedin.com/in/samwelmchunga)
