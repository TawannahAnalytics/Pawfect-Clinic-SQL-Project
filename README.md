# Pawfect-Clinic-SQL-Project
A relational SQL database project for a veterinary clinic, including schema design, data population, and analytical queries to generate business insights.
# 🐾 PawfectClinic — Veterinary Database System
**Tool:** Microsoft SQL Server | **Tables:** 20 | **Domain:** Healthcare / Veterinary Services

---

## 📌 Project Overview

PawfectClinic is a fully relational veterinary clinic database designed to manage all core operations of a modern animal healthcare facility. The system supports clinical services including consultations, vaccinations, grooming, and surgeries, as well as a retail pet store offering food, accessories, and medications.

The database was designed from scratch — including entity-relationship planning, schema creation, data population, and analytical querying — to simulate a realistic, production-ready clinic management system.

---

## 🗂️ Database Schema

The database consists of 20 interrelated tables organised across four functional domains:

**Clinical Operations**
| Table | Description |
|---|---|
| Owner | Registered pet owners and their contact details |
| Pet | Pet profiles linked to owners, including breed, species, and allergy records |
| Staff | Clinic employees including veterinarians, nurses, and administrative staff |
| Appointment | Scheduled clinical visits linked to pets and staff |
| MedicalRecord | Diagnosis, treatment, and clinical notes per appointment |
| Prescription | Prescribed medications linked to medical records and products |
| Feedback | Client ratings and comments following appointments |

**Financial Management**
| Table | Description |
|---|---|
| Invoice | Billing records generated from clinical appointments |
| Sale | Retail store transactions linked to registered owners |
| SaleItem | Individual products within each retail sale |
| Payment | Financial transactions covering both clinical invoices and retail sales |

**Inventory & Procurement**
| Table | Description |
|---|---|
| Supplier | External vendors supplying clinic products |
| Product | Store and prescription items across multiple categories |
| Inventory | Stock levels and reorder thresholds per product |
| Purchase | Procurement orders placed with suppliers |
| PurchaseItem | Individual products within each purchase order |

**Service Catalogue**
| Table | Description |
|---|---|
| Service | Clinic service types (Consultation, Vaccination, Surgery, Grooming) |
| Package | Bundled service offerings at fixed prices |
| PackageService | Junction table resolving many-to-many between Package and Service |
| AppointmentService | Services actually performed during each appointment |

---

## 🔑 Key Design Decisions

**Composite Primary Keys** — Junction tables (PackageService, AppointmentService, PurchaseItem, SaleItem) use composite keys to uniquely identify each relationship without redundancy.

**Payment Table Architecture** — A single Payment table handles both retail sales and clinical invoices. A CHECK constraint enforces mutual exclusivity, preventing a payment from being linked to both a Sale and an Invoice simultaneously. This prevents financial ambiguity.

**Nullable OwnerID on Sale** — OwnerID is nullable in the Sale table to support walk-in customers who are not registered in the system, reflecting a realistic retail scenario.

**Audit Fields** — Every table includes CreatedAt and UpdatedAt fields to support data governance and change tracking.

**Self-Correcting Schema** — Where errors were identified during development (column naming inconsistencies, incorrect data types), corrections were applied using ALTER TABLE and sp_rename with full documentation of each change.

---

## 🛠️ Tools & Techniques

- **Microsoft SQL Server** — Database creation and management
- **DDL (Data Definition Language)** — CREATE TABLE, ALTER TABLE, constraints
- **DML (Data Manipulation Language)** — INSERT INTO, sample data population
- **DQL (Data Query Language)** — SELECT queries, JOINs, aggregations, CASE statements
- **Constraints** — PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, NOT NULL, DEFAULT
- **Schema corrections** — sp_rename, ALTER COLUMN
- **Query techniques** — INNER JOIN, LEFT JOIN, GROUP BY, ORDER BY, COUNT, SUM, AVG, CASE, WHERE, IS NOT NULL

---

## 📊 Data Analysis

The database was populated with realistic sample data representing clinic operations across March 2026, including 61 owners, 61 pets, 16 staff members, 10 appointments, 10 invoices, 10 retail sales, and 4 suppliers.

A set of 15 analytical queries were developed to extract key operational insights:

---

### Q1. Which pets are currently registered at PawfectClinic, and who are their owners?
```sql
SELECT Pet.PetName, Pet.Species, Owner.FirstName, Owner.LastName
FROM Pet
INNER JOIN Owner ON Pet.OwnerID = Owner.OwnerID;
```
**Result:** Displays all registered pets alongside their owners' full names.
**Insight:** Provides a complete view of the clinic's client base, linking each animal to its responsible owner for identification and relationship tracking.

---

### Q2. What appointments have been scheduled at the clinic, and which pets do they belong to?
```sql
SELECT Appointment.AppointmentDate, Appointment.Reason, Pet.PetName
FROM Appointment
INNER JOIN Pet ON Appointment.PetID = Pet.PetID;
```
**Result:** Displays all appointments with their dates, reasons, and associated pets.
**Insight:** Provides visibility into clinic activity and service demand, helping identify common appointment types and overall usage patterns.

---

### Q3. Which owners have made appointments — and are there registered owners who have not yet booked?
```sql
SELECT Owner.FirstName, Owner.LastName, Appointment.AppointmentDate
FROM Pet
LEFT JOIN Owner ON Pet.OwnerID = Owner.OwnerID
LEFT JOIN Appointment ON Pet.PetID = Appointment.PetID;
```
**Result:** Displays all owners with appointment dates, including those with no bookings (NULL values shown).
**Insight:** Identifies both active and inactive customers, helping the clinic target owners who have not yet utilised its services.

---

### Q4. Which pets have recorded allergies, and who are their owners?
```sql
SELECT Owner.FirstName, Owner.LastName, Pet.PetName, Pet.Allergies
FROM Owner
INNER JOIN Pet ON Owner.OwnerID = Pet.OwnerID
WHERE Pet.Allergies IS NOT NULL;
```
**Result:** Displays pets with allergies alongside their owners.
**Insight:** Identifies pets with specific health conditions, enabling personalised care and appropriate precautions during appointments.

---

### Q5. Which pets have had completed appointments, and what were those appointments for?
```sql
SELECT Pet.PetName, Pet.Species, Appointment.AppointmentDate,
       Appointment.AppointmentStatus, Appointment.Reason
FROM Pet
INNER JOIN Appointment ON Pet.PetID = Appointment.PetID
WHERE Appointment.AppointmentStatus = 'Completed';
```
**Result:** Displays all completed appointments with dates, reasons, and pet details.
**Insight:** Focuses on successfully delivered services, providing a clear view of actual clinic activity and completed treatments.

---

### Q6. Which pet owners have paid invoices, and what were the total amounts charged?
```sql
SELECT Pet.PetName, Owner.FirstName, Invoice.TotalAmount
FROM Pet
INNER JOIN Owner ON Pet.OwnerID = Owner.OwnerID
INNER JOIN Appointment ON Pet.PetID = Appointment.PetID
INNER JOIN Invoice ON Appointment.AppointmentID = Invoice.AppointmentID
WHERE Invoice.Status = 'Paid';
```
**Result:** Displays pets and their owners who have paid invoices with total amounts.
**Insight:** Highlights revenue-generating customers and provides visibility into payment activity within the clinic.

---

### Q7. Which staff members handled completed appointments, and on what dates?
```sql
SELECT Staff.FirstName, Staff.LastName, Appointment.AppointmentDate
FROM Staff
INNER JOIN Appointment ON Staff.StaffID = Appointment.StaffID
WHERE Appointment.AppointmentStatus = 'Completed';
```
**Result:** Displays staff members and the dates of their completed appointments.
**Insight:** Provides visibility into staff involvement in completed services, supporting performance monitoring and workload assessment.

---

### Q8. How can the clinic categorise its pets by age group based on date of birth?
```sql
SELECT Pet.PetName, Pet.DateOfBirth,
CASE
    WHEN Pet.DateOfBirth < '2019-01-01' THEN 'Senior'
    WHEN Pet.DateOfBirth < '2021-01-01' THEN 'Adult'
    ELSE 'Young'
END AS AgeGroup
FROM Pet;
```
**Result:** Categorises each pet as Senior, Adult, or Young.
**Insight:** Enables segmentation of the clinic's pet population, helping tailor care plans and services to different life stages.

---

### Q9. What is the current payment standing of each pet owner based on invoice status?
```sql
SELECT Pet.PetName, Owner.FirstName,
CASE
    WHEN Invoice.Status = 'Paid' THEN 'Good Standing'
    WHEN Invoice.Status = 'Unpaid' THEN 'Owes Balance'
    ELSE 'Unknown'
END AS PaymentStatus
FROM Pet
INNER JOIN Owner ON Pet.OwnerID = Owner.OwnerID
INNER JOIN Appointment ON Pet.PetID = Appointment.PetID
INNER JOIN Invoice ON Appointment.AppointmentID = Invoice.AppointmentID;
```
**Result:** Classifies each owner as Good Standing, Owes Balance, or Unknown.
**Insight:** Provides a clear view of customer payment behaviour, supporting credit control and follow-up strategies for outstanding balances.

---

### Q10. How can the clinic assess staff workload by appointment volume?
```sql
SELECT Staff.FirstName, Staff.LastName,
COUNT(*) AS TotalAppointments,
CASE
    WHEN COUNT(*) > 5 THEN 'Busy'
    WHEN COUNT(*) > 2 THEN 'Moderate'
    ELSE 'Light'
END AS WorkloadLevel
FROM Staff
INNER JOIN Appointment ON Staff.StaffID = Appointment.StaffID
GROUP BY Staff.FirstName, Staff.LastName;
```
**Result:** James Brown — 5 appointments (Moderate), Ava Lewis — 3 (Moderate), Noah King — 2 (Light).
**Insight:** Workload is unevenly distributed. The clinic should monitor staff capacity and consider rebalancing appointment assignments to prevent overutilisation.

---

### Q11. What is the total revenue generated from clinical services?
```sql
SELECT SUM(Invoice.TotalAmount) AS TotalRevenue
FROM Invoice;
```
**Result:** Total clinical revenue = £820.00
**Insight:** The clinic generated £820 from 10 completed appointments, indicating steady income from clinical services.

---

### Q12. Which staff member has handled the most appointments?
```sql
SELECT Staff.FirstName, Staff.LastName,
COUNT(*) AS TotalAppointments
FROM Staff
INNER JOIN Appointment ON Staff.StaffID = Appointment.StaffID
GROUP BY Staff.FirstName, Staff.LastName
ORDER BY TotalAppointments DESC;
```
**Result:** James Brown leads with 5 appointments, followed by Ava Lewis (3) and Noah King (2).
**Insight:** Workload is unevenly distributed, with one staff member handling significantly more appointments than others. Management should review scheduling to ensure equitable distribution.

---

### Q13. What is the most popular product category purchased from the clinic store?
```sql
SELECT Product.ProductName, Product.Category,
COUNT(*) AS TotalSold
FROM Product
INNER JOIN SaleItem ON Product.ProductID = SaleItem.ProductID
GROUP BY Product.ProductName, Product.Category
ORDER BY TotalSold DESC;
```
**Result:** Medical supplies and medication are the most frequently purchased categories.
**Insight:** Customers prioritise health-related purchases over non-essential items. The clinic could consider bundling popular health products with routine appointments to drive additional revenue.

---

### Q14. What is the average invoice amount per appointment?
```sql
SELECT AVG(Invoice.TotalAmount) AS AverageAmount
FROM Invoice
INNER JOIN Appointment ON Invoice.AppointmentID = Appointment.AppointmentID;
```
**Result:** Average invoice amount = £82.00
**Insight:** On average, each appointment generates £82 in revenue, providing a useful benchmark for pricing strategy and service value assessment.

---

### Q15. How many pets of each species are registered at the clinic?
```sql
SELECT Pet.Species,
COUNT(*) AS SpeciesCount
FROM Pet
GROUP BY Pet.Species;
```
**Result:** Dogs = 32, Cats = 29
**Insight:** Dogs slightly outnumber cats, suggesting higher demand for canine-related services. The clinic could use this data to inform stock purchasing and staffing specialisation decisions.

---

## 💡 Overall Business Insights

The analysis provides a comprehensive view of PawfectClinic's operations across four key areas:

**Customer Engagement** — The clinic has a broad registered client base with both active and inactive owners, presenting opportunities for targeted re-engagement campaigns.

**Service Utilisation** — All 10 recorded appointments were completed successfully, with medical treatments and vaccinations being the most common service types.

**Revenue & Payments** — Total clinical revenue stands at £820 with an average of £82 per appointment. All recorded invoices are in Paid status, indicating healthy payment behaviour in the current dataset.

**Staff Performance** — Appointment distribution is uneven, with James Brown handling 50% of all recorded appointments. Balanced scheduling should be a priority as clinic volume grows.

---

## 📁 Project Structure

```
PawfectClinicDB/
│
├── PAWFECT_CLINIC_SQL_PORTFOLIO_G.sql   ← Full database script
└── README.md                            ← This file
```

---

*This project was completed as part of a structured data analysis learning programme. All data is fictitious and created solely for portfolio demonstration purposes.*

## 🚀 Key Takeaways

- Designed and implemented a fully relational database from scratch
- Applied SQL concepts including joins, aggregations, constraints, and case logic
- Translated raw data into actionable business insights
- Demonstrated understanding of real-world clinic operations and data workflows

