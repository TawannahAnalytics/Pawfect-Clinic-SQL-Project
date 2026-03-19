CREATE Database PawfectClinicDB;
USE PawfectClinicDB;
GO
-- PawfectClinic is a veterinary clinic offering consultations, grooming, vaccinations, surgeries, 
-- and operates a pet store with food, accessories, and medications.
-- ------------------------------------------------------------------------------------------------
-- Step 1: Create Owner's table
-- Purpose: Stores personal and contact information of clients registered at the clinic.
-- Primary Key: OwnerID uniquely identifies each pet owner.
-- Relationships: One Owner can have many Pets (1-to-many).
-- Business Justification: Owners are the legal and financial responsible parties for pets, invoices, and retail sales.
---------------------------------------------------------------------------------------------------

CREATE TABLE Owner (
--Name             Datatype         Contraint
OwnerID        INT IDENTITY (1,1) PRIMARY KEY,
FirstName       NVARCHAR(50)       NOT NULL,
LastName        NVARCHAR(50)       NOT NULL,
PhoneNumber     VARCHAR(25)        NOT NULL,
Adrress         NVARCHAR(100)      NULL,
Email            NVARCHAR(100)     NULL UNIQUE,

--Status and Metadata
IsActive BIT NOT NULL DEFAULT 1,
RegistrationDate DATETIME NOT NULL DEFAULT GETDATE(),

--Audit Fields

CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
UpdatedAt DATETIME NOT NULL DEFAULT GETDATE()
);


-- Step 2: Create Staff Table
-- Purpose:Stores information about clinic employees such as veterinarians, nurses, and administrative staff.
-- Primary key: StaffID uniquely identifies each staff member.
-- Relationship:One Staff member can handle many Appointments (1-to-many).
-- StaffID in the Appointment table ensures each appointment is assigned to a responsible professional.
-- ---------------------------------------------------------------------------------------------------------*/
CREATE TABLE  Staff (
StaffID       INT IDENTITY(1,1)      PRIMARY KEY,
FirstName     NVARCHAR(50)            NOT NULL,
LastName      NVARCHAR(50)            NOT NULL,
PhoneNumber   VARCHAR(25)             NOT NULL,
JobRole        NVARCHAR(30)            NOT NULL,
Email         NVARCHAR(100)           NULL UNIQUE,
HireDate        DATE                  NOT NULL,
Specilization  NVARCHAR(100)          NOT NULL,
LicenseNumber  NVARCHAR(50)           NOT NULL UNIQUE,

--Status and Metadata
IsActive BIT NOT NULL DEFAULT 1,
--Audit Fields
CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
UpdatedAt DATETIME NOT NULL DEFAULT GETDATE()
);

-- Renamed Column 'Jobrole' to 'JobRole' to follow consistent naming conventions ( CamelCase)
-- and improve readability across the database schema
EXEC sp_rename 'Staff.Jobrole', 'JobRole', 'COLUMN';




--  Step 3: Create Pet Table
--  Purpose: Stores medical and descriptive information about each pet.
--  Why linked to Owner: Each Pet must belong to exactly one Owner.
--  This enforces accountability and ensures every animal in the system has a responsible client.
-- Relationship: One Owner → Many Pets Foreign Key: OwnerID
-- Without this link, pets would exist without ownership, which violates business rules.
-- ------------------------------------------------------------------------------------------*/

Create Table Pet (
PetID           INT IDENTITY(1,1)    PRIMARY KEY,
OwnerID         INT                  NOT NULL,
Petname         NVARCHAR(50)         NOT NULL,
Species         NVARCHAR(50)         NOT NULL,
Breed           NVARCHAR(50)         NOT NULL,
Gender          NVARCHAR(20)         NOT NULL,
DateOfBirth     DATE                 NULL,
petWeight       DECIMAL(5,2)         NULL,
Allergies       NVARCHAR(255)        NULL,
IsActive        BIT DEFAULT 1,
Constraint FK_Pet_Owner
FOREIGN KEY (OwnerID) REFERENCES Owner( OwnerID),
--Audit Fields
CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
UpdatedAt DATETIME NOT NULL DEFAULT GETDATE()
);

-- Step 4: Create Appointment Table
-- Purpose:,Stores scheduled clinical visits for pets.
-- Why linked to Pet: An appointment is always for a specific pet.
-- Why linked to Staff: Each appointment must be handled by a staff member (e.g., veterinarian).
-- Relationships: One Pet → Many Appointments One Staff → Many Appointments
-- This ensures traceability of both patient and responsible professional.
-- ---------------------------------------------------------------------------------------------*/

CREATE TABLE Appointment (
AppointmentID    INT IDENTITY(1,1)   PRIMARY KEY,
PetID            INT                NOT NULL,
StaffID          INT                NOT NULL,
AppointmentDate   DATETIME          NOT NULL,
Reason            NVARCHAR(255)     NOT NULL,
Appointmentstatus            NVARCHAR(30)      NOT NULL    DEFAULT 'Scheduled',
CHECK (Appointmentstatus IN ('Scheduled', 'Completed', 'Cancelled', 'Rescheduled', 'Inprogress')),
Notes             NVARCHAR(500)     NULL,
IsActive          BIT               NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt         DATETIME          NOT NULL   DEFAULT GETDATE(),
UpdatedAt         DATETIME          NOT NULL   DEFAULT GETDATE(),
CONSTRAINT FK_Appointment_Pet
FOREIGN KEY (PetID) REFERENCES Pet(PetID),
CONSTRAINT FK_Appointment_Staff
FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
);
--I Altered the Appointment Table becuase i forgot to add the Unique Contraints
ALTER TABLE Appointment
ADD CONSTRAINT UQ_Pet_Date UNIQUE (PetID, AppointmentDate);
ALTER TABLE Appointment
ADD CONSTRAINT UQ_Staff_Date UNIQUE (StaffID, AppointmentDate);

-- Step 5: Create MedicalRecords Table
-- Purpose:Stores diagnosis, treatment, and clinical notes.
-- Why linked to Appointment: A medical record cannot exist without an appointment.
-- It documents the outcome of a visit.
-- Relationship: One Appointment → One Medical Record
-- This enforces clinical integrity.
-- -------------------------------------------------------------------------------------------------*/
Create Table MedicalRecord (
MedicalRecordID     INT IDENTITY(1,1)     PRIMARY KEY,
AppointmentID         INT               NOT NULL UNIQUE,
Diagnosis            NVARCHAR(100)      NOT NULL,
Treatment            NVARCHAR(100)      NOT NULL,
Notes                NVARCHAR(MAX)      NULL,
RecordDate           DATETIME           NOT NULL    DEFAULT GETDATE(),
IsActive             BIT                NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt            DATETIME          NOT NULL   DEFAULT GETDATE(),
UpdatedAt            DATETIME          NOT NULL   DEFAULT GETDATE(),
CONSTRAINT FK_MedicalRecord_Appointment
FOREIGN KEY (AppointmentID) REFERENCES Appointment(AppointmentID)
);

-- Step 6: Create Supplier's Table
-- Purpose:Stores information about vendors providing clinic inventory.
-- Suppliers are external business entities providing products for resale or prescription use.
-- ---------------------------------------------------------------------------------------------*/
CREATE TABLE Supplier (
SupplierID INT IDENTITY(1,1)   PRIMARY KEY,
SupplierName    NVARCHAR(50)            NOT NULL,
ContactName     NVARCHAR(50)            NOT NULL,
PhoneNumber     VARCHAR(20)             NOT NULL,
Email           NVARCHAR(100)           NULL,
Address         NVARCHAR(5)             NOT NULL,
IsActive             BIT                NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt            DATETIME          NOT NULL   DEFAULT GETDATE(),
UpdatedAt            DATETIME          NOT NULL   DEFAULT GETDATE()
);
-- Noticed the Address Datatype was incorrect  
ALTER TABLE Supplier 
ALTER COLUMN Address NVARCHAR(50) NOT NULL;

-- Step 7: Create Product Table
-- Purpose:Stores store and prescription items (food, medicine, accessories).
-- Why linked to Supplier:Each product must come from a supplier for procurement tracking and restocking.
-- Relationship:One Supplier → Many Products.
-- This supports purchasing and inventory control.
-- ---------------------------------------------------------------------------------------------------------*/
CREATE TABLE Product (
ProductID      INT IDENTITY        PRIMARY KEY,
SupplierID      INT                 NOT NULL,
ProductName    NVARCHAR(300)        NOT NULL UNIQUE,
Category       NVARCHAR(100)        NOT NULL,
Price          DECIMAL(10,2)        NOT NULL,
CONSTRAINT     Ck_Product_Price CHECK (Price >= 0),
Description     NVARCHAR(200)        NULL,
IsActive               BIT          NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt     DATETIME              NOT NULL   DEFAULT GETDATE(),
UpdatedAt     DATETIME              NOT NULL   DEFAULT GETDATE(),
CONSTRAINT FK_Product_Supplier
FOREIGN KEY( SupplierID ) REFERENCES Supplier ( SupplierID)
);

--Step 8: Create prescripton Table
-- Purpose:Stores prescribed medications for a medical case.
-- Why linked to MedicalRecord: A prescription must be tied to a diagnosis.
-- Why linked to Product:The prescribed item must exist in the Product table to maintain inventory and pricing accuracy.
-- Relationships: One MedicalRecord → Many Prescriptions, One Product → Many Prescriptions
-- This connects clinical treatment with physical stock.
-- -------------------------------------------------------------------------------------*/
Create Table Prescription (
PrescriptionID      INT IDENTITY(1,1)    PRIMARY KEY,
MedicalRecordID      INT                 NOT NULL,
ProductID            INT                 NOT NULL,
Dosage              NVARCHAR(100)        NOT NULL,
Frequency           NVARCHAR(150)        NOT NULL,
Duration            INT                  NOT NULL,
Instructions        NVARCHAR(MAX)        NOT NULL,
StartDate           DATETIME             NOT NULL,
EndDate             DATETIME             NULL,
IsACtive            BIT                  NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt           DATETIME             NOT NULL   DEFAULT GETDATE(),
UpdatedAt           DATETIME     NOT NULL   DEFAULT GETDATE(),
CONSTRAINT FK_Prescription_MedicalRecord
FOREIGN KEY(MedicalRecordID) REFERENCES MedicalRecord(MedicalRecordID),
CONSTRAINT FK_Prescription_Product
FOREIGN KEY(ProductID) REFERENCES Product (ProductID)
);

-- Step 9: Create Inventory Table
-- Purpose:Tracks stock levels for products.
-- Why linked to ProductID:Each inventory record corresponds to exactly one product.
-- Why ProductID is Primary Key:Inventory is a 1-to-1 extension of Product.
-- There should only be one stock record per product.
-- If ProductID was not primary, you could have duplicate stock entries.
-- -----------------------------------------------------------------------------------*/
CREATE TABLE Inventory ( 
ProductID       INT        PRIMARY KEY,
QuantityInStock INT        NOT NULL DEFAULT 0,
ReorderLevel    INT        NOT NULL DEFAULT 5,
LastRestockDate DATETIME    NULL,
IsActive        BIT        NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt DATETIME         NOT NULL DEFAULT GETDATE(),
UpdatedAt DATETIME         NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_Inventory_Product
FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- Step 10: Create Purchase Table
-- Purpose: Stores procurement transactions from suppliers.
-- Why linked to Supplier: Each purchase order must reference the supplier it was bought from.
-- Relationship: One Supplier → Many Purchases.
-- -------------------------------------------------------------------------------------------------*/

CREATE TABLE Purchase (
PurchaseID       INT    IDENTITY(1,1)   PRIMARY KEY,
SupplierID       INT                    NOT NULL,
PurchaseDate     DATETIME               NOT NULL DEFAULT GETDATE(),
Status           NVARCHAR(30)           NOT NULL DEFAULT 'Pending',
TotalAmount      DECIMAL(12,2)          NULL,
IsActive         BIT                    NOT NULL DEFAULT 1,
CreatedAt      DATETIME                 NOT NULL DEFAULT GETDATE(),
UpdatedAt      DATETIME                 NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_Purchase_Supplier
FOREIGN KEY (SupplierID)  REFERENCES Supplier(SupplierID)
);

-- Step 11: Create PurchaseItem Table
-- Purpose: Stores individual products within a purchase order.
-- Why linked to Purchase:A purchase can contain multiple products.
-- Why linked to Product: Each line item refers to a specific product.
-- Why both PurchaseID and ProductID are Primary Key?
-- This is a composite key because:
-- The same product can appear in different purchases and a purchase contains multiple products.
-- The combination uniquely identifies each row.
-- This is a junction table (many-to-many resolution)
-- --------------------------------------------------------------------------------------------------*/

CREATE TABLE PurchaseItem (
PurchaseID          INT              NOT NULL,
ProductID           INT              NOT NULL,
Quantity            INT              NOT NULL,
UnitCost            DECIMAL(10,2)    NOT NULL,
CreatedAt           DATETIME         NOT NULL DEFAULT GETDATE(),
UpdatedAt           DATETIME         NOT NULL DEFAULT GETDATE(),
CONSTRAINT PK_PurchaseItem
PRIMARY KEY (PurchaseID, ProductID),
CONSTRAINT FK_PurchaseItem_Purchase
FOREIGN KEY (PurchaseID) REFERENCES Purchase(PurchaseID),
CONSTRAINT FK_PurchaseItem_Product
FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

-- Step 12: Create Invoice Table
-- Purpose:Stores billing information for clinical services.
-- Why linked to Appointment:Each invoice is generated from a specific appointment.
-- This ensures financial records align with medical services rendered.
-- ----------------------------------------------------------------------------------*/

CREATE TABLE Invoice (
InvoiceID       INT IDENTITY(1,1)      PRIMARY KEY,
AppointmentID   INT                     NOT NULL UNIQUE,
InvoiceDate     DATETIME                NOT NULL DEFAULT GETDATE(),
TotalAmount     DECIMAL(12,2)           NOT NULL CHECK (TotalAmount >= 0),
Status          NVARCHAR(30)            NOT NULL  CHECK (Status IN ('Unpaid','Partially Paid','Paid','Cancelled')),
IsActive       BIT                     NOT NULL DEFAULT 1,
CreatedAt      DATETIME                NOT NULL DEFAULT GETDATE(),
UpdatedAt      DATETIME                NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_Invoice_Appointment
FOREIGN KEY (AppointmentID)  REFERENCES  Appointment(AppointmentID),
CONSTRAINT CK_Invoice_Total CHECK (TotalAmount >= 0)
);


-- Step 13: Create Sale Table
-- Purpose:Stores retail transactions (store purchases).
-- Why linked to Owner:Retail sales are tied to registered customers.
-- One Owner → Many Sales.
-- ------------------------------------------------------------------------------------------*/

CREATE TABLE Sale (
SaleID         INT IDENTITY(1,1)     PRIMARY KEY,
OwnerID        INT                    NULL,
SaleDate       DATETIME              NOT NULL DEFAULT GETDATE(),
Status         NVARCHAR(30)          NOT NULL DEFAULT 'Completed',
IsActive       BIT                   NOT NULL DEFAULT 1,
CreatedAt      DATETIME              NOT NULL DEFAULT GETDATE(),
UpdatedAt      DATETIME              NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_Sale_Owner
FOREIGN KEY (OwnerID)   REFERENCES Owner(OwnerID)
);
--  OwnerID is nullable to support walk-in customers not registered in the system

-- Step 14: Create SaleItem Table
-- Purpose:Stores individual products within a retail sale.
-- Why linked to Sale:A sale can include multiple products.
-- Why linked to Product:Each line references a specific product.
-- Why composite primary key (SaleID + ProductID)?
-- Same logic as PurchaseItem:It uniquely identifies each product within a sale.
-- Also a junction table.
-- ------------------------------------------------------------------------------------------*/

Create Table SaleItem (
SaleID         INT              NOT NULL,
ProductID      INT              NOT NULL,
Quantity       INT              NOT NULL,
UnitPrice     DECIMAL(10,2)     NOT NULL,
CreatedAt     DATETIME          NOT NULL DEFAULT GETDATE(),
UpdatedAt DATETIME              NOT NULL DEFAULT GETDATE(),
CONSTRAINT PK_Sales_Product
PRIMARY KEY (SaleID, ProductID),
CONSTRAINT FK_SaleItem_Sales
FOREIGN KEY (SaleID) REFERENCES Sale(SaleID)
ON DELETE CASCADE,
CONSTRAINT FK_SalesItem_Product
FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);


-- Step 15: Create Payment Table
-- Purpose:Records financial transactions.
-- Why linked to Invoice and Sale?
-- Payments can be made for:Clinical invoices and Retail sales
-- Why the CHECK constraint (only one must be NOT NULL)?
-- To enforce business logic:
-- A payment cannot belong to both an invoice and a sale at the same time.
--This prevents data ambiguity and financial corruption.
-- ---------------------------------------------------------------------------------------*/

CREATE TABLE Payment (
 PaymentID      INT IDENTITY(1,1)   PRIMARY KEY,
 InvoiceID      INT                  NULL,
 SaleID         INT                  NULL,
Amount          DECIMAL(12,2)        NOT NULL CHECK (Amount > 0),
PaymentMethod   NVARCHAR(30)         NOT NULL CHECK (PaymentMethod IN ('Cash', 'Card', 'Transfer')),
 PaymentDate    DATETIME            NOT NULL DEFAULT GETDATE(),
 Status         NVARCHAR(30)        NOT NULL DEFAULT 'Completed',
 IsActive       BIT                 NOT NULL DEFAULT 1,
 CreatedAt      DATETIME            NOT NULL DEFAULT GETDATE(),
 UpdatedAt      DATETIME            NOT NULL DEFAULT GETDATE(),
 CONSTRAINT FK_Payment_Invoice
 FOREIGN KEY (InvoiceID)  REFERENCES Invoice(InvoiceID),
 CONSTRAINT FK_Payment_Sale
 FOREIGN KEY (SaleID)   REFERENCES Sale(SaleID),
 CONSTRAINT CHK_Payment_OneSource
 CHECK (   (InvoiceID IS NOT NULL AND SaleID IS NULL) OR
(InvoiceID IS NULL AND SaleID IS NOT NULL)) 
);


-- Step 16: Create Package Table
-- Purpose:Stores bundled service offerings (Puppy Starter Package).
-- Packages group multiple services at a defined price.
-- -----------------------------------------------------------------------------*/
CREATE TABLE Package (
PackageID      INT IDENTITY(1,1)   PRIMARY KEY,
PackageName    NVARCHAR(200)       NOT NULL UNIQUE,
Description    NVARCHAR(500)       NULL,
Price          DECIMAL(12,2)      NOT NULL CHECK (Price >= 0),
IsActive       BIT                NOT NULL DEFAULT 1,
CreatedAt     DATETIME            NOT NULL DEFAULT GETDATE(),
UpdatedAt     DATETIME            NOT NULL DEFAULT GETDATE()
);


-- Step 17: Create Service Table
-- Purpose:Stores individual services offered by the clinic.
-- Examples: Consultation, Vaccination, Surgery.
-- Services are reusable clinical components.
-- -----------------------------------------------------------------------------------------*/
CREATE TABLE Service (
ServiceID    INT IDENTITY(1,1)   PRIMARY KEY,
ServiceName   NVARCHAR(200)      NOT NULL UNIQUE CHECK (ServiceName IN ('Consultation', 'Vaccination', 'Surgeries', 'Grooming')),
Description   NVARCHAR(500)      NULL,
BasePrice     DECIMAL(12,2)      NOT NULL CHECK (BasePrice >= 0),
DurationMinutes  INT             NULL CHECK (DurationMinutes > 0),
IsActive         BIT              NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt        DATETIME         NOT NULL DEFAULT GETDATE(),
UpdatedAt        DATETIME         NOT NULL DEFAULT GETDATE()
);


-- Dropped CHECK Constraint on ServiceName to allow more flexible and realistic service entries
-- This enable the system to support multiple variations of services
-- for example (Emergency visits) rather than limiting entries to a fixed predefined list.


-- =====================================================================================================
-- Queried constraint name before dropping to ensure correct constraint is targeted
-- ==================================================================================================

SELECT name
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID ('Service');

ALTER TABLE Service
DROP CONSTRAINT CK__Service__Service__45BE5BA9;


-- Step 18: Create PackageService Table
-- Purpose:Resolves many-to-many relationship between Package and Service.
-- Why junction table?
-- One package contains many services and One service can belong to many packages.
-- Why composite primary key?
-- (PackageID, ServiceID) ensures no duplicate pairings.
-- -----------------------------------------------------------------------------------------------*/

CREATE TABLE PackageService (
PackageID   INT       NOT NULL,
ServiceID   INT       NOT NULL,
CONSTRAINT PK_PackageService 
PRIMARY KEY (PackageID, ServiceID),
CONSTRAINT FK_PackageService_Package
FOREIGN KEY (PackageID)   REFERENCES Package(PackageID),
CONSTRAINT FK_PackageService_Service
FOREIGN KEY (ServiceID)    REFERENCES Service(ServiceID)
);

-- Step 19: Create AppointmentService Table
-- Purpose:Stores services actually performed during an appointment.
-- Why junction table?
-- One appointment can include multiple services and One service can appear in multiple appointments.
-- Why composite primary key? (AppointmentID, ServiceID) uniquely identifies each service instance.
-- Why ON DELETE CASCADE?
-- If an appointment is deleted, its service records must also be deleted automatically to prevent orphan records.
-- ---------------------------------------------------------------------------------------------------------------------*/

CREATE TABLE AppointmentService (
AppointmentID      INT              NOT NULL,
ServiceID          INT              NOT NULL,
ServicePrice       DECIMAL(12,2)    NOT NULL CHECK (ServicePrice >= 0),
CreatedAt          DATETIME         NOT NULL DEFAULT GETDATE(),
UpdatedAt          DATETIME         NOT NULL DEFAULT GETDATE(),
CONSTRAINT PK_AppointmentService
PRIMARY KEY (AppointmentID, ServiceID),
CONSTRAINT FK_AppointmentService_Appointment
FOREIGN KEY (AppointmentID)   REFERENCES Appointment(AppointmentID)
ON DELETE CASCADE,
CONSTRAINT FK_AppointmentService_Service
FOREIGN KEY (ServiceID)  REFERENCES Service(ServiceID)
);

-- Step 20: Create Feedback Table
-- Purpose:Stores client ratings after appointments.
-- Why linked to Appointment?
-- Feedback relates to a specific clinical visit.
-- Why AppointmentID is UNIQUE? One appointment should have at most one feedback entry.
-- --------------------------------------------------------------------------------------------------------------------*/

CREATE TABLE Feedback (
FeedbackID       INT IDENTITY(1,1)   PRIMARY KEY,
AppointmentID    INT                 NOT NULL UNIQUE,
Rating           INT                 NOT NULL   CHECK (Rating BETWEEN 1 AND 5),
Comment          NVARCHAR(1000)      NULL,
FeedbackDate     DATETIME            NOT NULL DEFAULT GETDATE(),
IsActive         BIT                 NOT NULL DEFAULT 1,
-- Audit Fields
CreatedAt        DATETIME            NOT NULL DEFAULT GETDATE(),
UpdatedAt        DATETIME            NOT NULL DEFAULT GETDATE(),
CONSTRAINT FK_Feedback_Appointment
FOREIGN KEY (AppointmentID)  REFERENCES Appointment(AppointmentID)
);

-- ======================================================================================
-- Queried Owner table and identified a spelling error in the Address column (Adrress).
-- The column was renamed below to correct the schema before inserting data.
-- ========================================================================================

SELECT * FROM Owner;

EXEC sp_rename 'Owner.Adrress','Address', 'COLUMN';

INSERT INTO Owner (FirstName,LastName,PhoneNumber,Address,Email)


VALUES 

('Coral','Chapley','07346428213','1 stowe street Thornaby','CoralC@gmail.com'),
('Sarah','stead','073459890','24 Harewood Street Stockton','Sarahstead101@gmail.com'),
('Lucas','Tucker','07450054321','10 Tenyson street Thornaby','Lucastk@gmail.com'),
('Peter','Wright','07461213908','114 Candem street Middlesbrough','PeterW@gmail.com'),
('Fiona','Langwood','0753244510',NULL,NULL),
('Priya','Singh','07655432190','112 Ross Street Stockton','Priyasgh@gmail.com'),
('Luke','Cambell','0743904510','14 Crescent miiddlesbrough','Lukecam@gmail.com'),
('Emily','Stone','07428765190','93 Albert Road Stockton',NULL),
('Leon','Kennedy','07455123780','72 Wilton Street Thornaby','LeonKen@gmail.com'),
('Leon','Stoves','07899735350','18 Essex Street Middlesbrough','LeStoves9@outlook.com'),
('Patrick','Sawyer','07433678510','64 Borough Road Middlesbrough',NULL),
('Jack','Bauer','07455567556','13 Witlow Street Hartlepool',NULL),
('Jude','Law','08477834550',NULL,NULL),
('Damson','Abacha','07866545330','77 Linthorpe Road Middlesbrough',NULL),
('Su','Lee','07462294120',NULL,NULL),
('John','Derryson','07440041132','54 Warwick Street Stockton',NULL),
('Philomena','Daryl','07462791244',NULL,NULL),
('Lara','Anderson','07871227391',NULL,NULL),
('Ada','Wong','07450052352','26 Faraday Street Middlesbrough','Adawong@yahoo.com'),
('Haniwa','Jun','07460011342','45 Portman Street Middlesbrough','Haniwajun@gmail.com'),
('Kofun','Voss','07453217890','47 Portman street Middlesbrough','Kofunvoss@gmail.com'),
('Kimberly','Bone','07439907642',NULL,NULL),
('Sundas','Brick','07450098751',NULL,NULL);

-- ------------------------------------------------------------------------------------------
-- I noticed my Supplier Address Datatype was incorrect NVARCHAR(5) instead of NVARCHAR(50)
ALTER TABLE Supplier 
ALTER COLUMN Address NVARCHAR(50) NOT NULL;

-- ==============================================================================================================
-- Queried constraint name before dropping to ensure correct constraint is targeted
-- ==============================================================================================================
SELECT name
FROM sys.key_constraints
WHERE parent_object_id = OBJECT_ID('Owner');

ALTER TABLE owner
DROP CONSTRAINT UQ__Owner__A9D10534F06C3B18;

CREATE UNIQUE INDEX UQ_Owner_Email
ON Owner(Email)
WHERE Email IS NOT NULL;

INSERT INTO Owner (FirstName,LastName,PhoneNumber,Address,Email)

VALUES 

('Brian', 'Smith', '07432178961', '112 deshon street Stockton', 'BrianSmoth@outlook.com'),
('Bryan', 'Wood', '07866987650', '10 Crescent Street', NULL),
('Luke', 'Hopkins', '07464532177', NULL, NULL),
('Maryam', 'Anderson', '07867554880', NULL, NULL),
('Bukayo', 'Layole', '07441922231', '82 Glebe Road Middlesbrough', NULL),
('Silas', 'Stone', '07457538399', '24 Tenyson Street Thornaby', 'SSthorne@gmail.com'),
('Tom', 'George', '07413425007', NULL, 'TomGeorge@gmail.com'),
('Anthony', 'Stoves', '07876888894', NULL, NULL),
('Donald', 'Sparrow', '07867584944', NULL, NULL),
('Peter', 'Roland', '07434566783', NULL, NULL),
('Rick', 'Wayne', '0743908752', NULL, NULL),
('Erick', 'Wave', '07437089061', NULL, NULL),
('Leah', 'Waters', '07423098611', '21 Tenyson Street Thornaby', NULL),
('Michael', 'Turner', '07450123456', NULL, NULL),
('Aisha', 'Khan', '07890123457', NULL, NULL),
('Daniel', 'Moore', '07461234568', NULL, NULL),
('Hannah', 'Brooks', '07900123469', '15 Outram Street Stockton', NULL),
('Samuel', 'Price', '07472345670', NULL, 'SamuelPrice@outlook.co.uk'),
('Nina', 'Patel', '07811234571', NULL, NULL),
('Oliver', 'Reed', '07483456782', NULL, NULL),
('Fatima', 'Ali', '07922345683', NULL, NULL),
('Joshua', 'Cole', '07494567894', '64 Tenyson Street Thornaby', NULL),
('Amir', 'Hassan', '07833456795', NULL, NULL),
('Rebecca', 'Mills', '07505678906', NULL, NULL),
('Thomas', 'Evans', '07944567807', NULL, NULL),
('Zara', 'Ahmed', '07516789018', NULL, NULL),
('Nathan', 'Green', '07855678919', NULL, NULL),
('Sophie', 'Clarke', '07527890120', NULL, NULL),
('Omar', 'Farouk', '07966789021', NULL, NULL),
('Benjamin', 'Hall', '07538901232', NULL, NULL),
('Layla', 'Yusuf', '07877890133', NULL, NULL),
('Aaron', 'Scott', '07549012344', NULL, NULL),
('Imran', 'Malik', '07988901245', NULL, NULL),
('Chloe', 'Bennett', '07560123456', NULL, NULL),
('Ryan', 'Foster', '07899012357', NULL, NULL),
('Noor', 'Rahman', '07571234568', NULL, NULL),
('Ethan', 'Parker', '07910123469', NULL, NULL),
('Maya', 'Shah', '07582345670', NULL, NULL);


INSERT INTO Pet ( OwnerID, Petname, Species, Breed,Gender,DateOfBirth,Petweight,Allergies)

VALUES 

(17,'Bella','Dog','Labrador','Female','2021-05-10',25.5,NULL),
(18,'Max','Dog','German Shepherd','Male','2019-03-14',32.0,NULL),
(19,'Luna','Cat','Siamese','Female','2022-01-20',4.2,'Fish allergy'),
(20,'Charlie','Dog','Beagle','Male','2020-07-11',13.6,NULL),
(21,'Milo','Cat','Bengal','Male','2021-11-03',5.1,NULL),
(22,'Daisy','Dog','Cocker Spaniel','Female','2018-08-09',16.3,NULL),
(23,'Oscar','Cat','Maine Coon','Male','2019-12-15',7.8,'Grain allergy'),
(24,'Ruby','Dog','Poodle','Female','2020-04-21',9.2,NULL),
(25,'Simba','Cat','Persian','Male','2022-05-25',4.0,NULL),
(26,'Maggie','Dog','Bulldog','Female','2017-09-17',22.5,NULL),
(27,'Leo','Cat','British Shorthair','Male','2020-01-30',5.3,NULL),
(28,'Rosie','Dog','Golden Retriever','Female','2019-05-13',28.0,NULL),
(29,'Toby','Dog','Dachshund','Male','2021-03-22',8.4,NULL),
(30,'Nala','Cat','Russian Blue','Female','2022-06-10',3.7,NULL),
(31,'Archie','Dog','Boxer','Male','2018-02-14',29.9,'Chicken allergy'),
(32,'Willow','Cat','Ragdoll','Female','2020-07-28',4.9,NULL),
(33,'Jack','Dog','Border Collie','Male','2019-10-05',21.7,NULL),
(34,'Poppy','Cat','Scottish Fold','Female','2021-04-16',3.6,NULL),
(35,'Bailey','Dog','Shih Tzu','Male','2017-12-25',7.0,NULL),
(36,'Lily','Cat','Norwegian Forest','Female','2022-03-18',5.4,NULL),
(37,'Buddy','Dog','Staffordshire Bull Terrier','Male','2020-09-30',24.3,NULL),
(38,'Coco','Cat','Sphynx','Female','2019-07-21',3.2,'Dairy allergy'),
(39,'Rex','Dog','Doberman','Male','2018-06-12',34.6,NULL),
(40,'Misty','Cat','Abyssinian','Female','2021-12-05',4.7,NULL),
(41,'Sam','Dog','Great Dane','Male','2019-04-19',54.1,NULL),
(42,'Tilly','Cat','Birman','Female','2020-10-22',3.8,NULL),
(43,'Buster','Dog','Saint Bernard','Male','2017-08-07',65.0,'Wheat allergy'),
(44,'Ziggy','Cat','Oriental','Male','2022-02-14',2.9,NULL),
(45,'Ellie','Dog','West Highland Terrier','Female','2021-06-23',9.8,NULL),
(46,'Felix','Cat','Cornish Rex','Male','2018-11-30',4.3,NULL),
(47,'Honey','Dog','Chihuahua','Female','2020-05-26',2.7,NULL),
(48,'Mocha','Cat','Turkish Van','Female','2019-03-02',5.0,'Fish allergy'),
(49,'Ralph','Dog','Irish Setter','Male','2022-07-19',29.0,NULL),
(50,'Peanut','Cat','Devon Rex','Male','2021-09-13',3.4,NULL),
(51,'Lola','Dog','Papillon','Female','2018-01-11',3.6,NULL),
(52,'Shadow','Cat','Manx','Female','2020-08-21',4.1,NULL),
(53,'Rocky','Dog','Siberian Husky','Male','2019-02-17',27.2,NULL),
(54,'Pumpkin','Cat','Munchkin','Female','2022-04-28',2.8,NULL),
(55,'Harvey','Dog','Whippet','Male','2021-11-07',14.4,NULL),
(56,'Olive','Cat','Exotic Shorthair','Female','2017-10-16',3.9,NULL),
(57,'Benji','Dog','Akita','Male','2020-06-09',32.5,NULL),
(58,'Socks','Cat','Himalayan','Male','2019-01-25',4.6,'Grain allergy'),
(59,'Skye','Dog','Samoyed','Female','2021-02-03',23.2,NULL),
(60,'Sasha','Cat','Tonkinese','Female','2018-05-14',4.5,NULL),
(61,'Murphy','Dog','Newfoundland','Male','2019-09-28',68.7,NULL),
(62,'Amber','Cat','Balinese','Female','2022-04-09',3.3,NULL),
(63,'Finn','Dog','Basenji','Male','2020-12-23',11.9,NULL),
(64,'Flossie','Cat','LaPerm','Female','2019-05-31',3.8,NULL),
(65,'Jake','Dog','Pointer','Male','2018-07-27',27.6,'Chicken allergy'),
(66,'Millie','Cat','European Burmese','Female','2021-03-15',4.1,NULL),
(67,'Bruce','Dog','Shar Pei','Male','2017-11-22',24.7,NULL),
(68,'Hazel','Cat','American Curl','Female','2020-06-17',3.5,NULL),
(69,'Duke','Dog','Cairn Terrier','Male','2019-10-11',7.9,NULL),
(70,'Mimi','Cat','Japanese Bobtail','Female','2022-08-05',2.7,NULL),
(71,'Zara','Dog','Saluki','Female','2021-05-19',21.2,NULL),
(72,'Tom','Cat','Singapura','Male','2018-09-02',2.5,NULL),
(73,'Freddie','Dog','Greyhound','Male','2020-03-04',28.3,NULL),
(74,'Pearl','Cat','Cymric','Female','2019-12-20',3.6,NULL),
(75,'Eddie','Dog','Basset Hound','Male','2021-07-08',23.5,NULL),
(76,'Tiggy','Cat','Selkirk Rex','Female','2017-06-18',4.2,NULL),
(77,'Monty','Dog','Tibetan Terrier','Male','2022-03-31',11.2,NULL);

SELECT *
FROM Pet;
-- Queried Pet table to verify data before renaming Specialization column
-- Noticed Specialization was spelt Specilization so i had to rename before inserting values
-- ------------------------------------------------------------------------------------------*/
EXEC sp_rename 'Staff.Specilization', 'Specialization', 'COLUMN';

INSERT INTO Staff (FirstName, LastName, PhoneNumber, JobRole, Email, HireDate, Specialization, LicenseNumber)

VALUES
('Emma','Wilson','07451234567','Veterinarian','emma.wilson@pawfectclinic.com','2019-04-12','Small Animal Surgery','VET1001'),

('James','Brown','07452345678','Veterinarian','james.brown@pawfectclinic.com','2018-09-23','Internal Medicine','VET1002'),

('Ava','Lewis','07457890123','Veterinarian','ava.lewis@pawfectclinic.com','2017-11-30','Dermatology','VET1003'),

('Noah','King','07462345678','Veterinarian','noah.king@pawfectclinic.com','2019-12-14','Emergency Care','VET1004'),

('Jack','Adams','07466789012','Veterinarian','jack.adams@pawfectclinic.com','2017-09-17','Orthopedic Surgery','VET1005'),

('Olivia','Taylor','07453456789','Veterinary Nurse','olivia.taylor@pawfectclinic.com','2021-02-10','Surgical Assistance','VN2001'),

('Daniel','Johnson','07454567890','Veterinary Nurse','daniel.johnson@pawfectclinic.com','2020-07-05','Post Operative Care','VN2002'),

('Henry','Walker','07458901234','Veterinary Nurse','henry.walker@pawfectclinic.com','2020-06-15','Animal Handling','VN2003'),

('Lucas','Allen','07460123456','Veterinary Nurse','lucas.allen@pawfectclinic.com','2021-08-22','Anesthesia Monitoring','VN2004'),

('Abiola','Lalekan','07463456789','Veterinary Nurse','abiola.lalekan@pawfectclinic.com','2020-04-20','Laboratory Support','VN2005'),

('Grace','Turner','07464567890','Veterinary Nurse','grace.turner@pawfectclinic.com','2022-01-05','Emergency Assistance','VN2006'),

('Sophia','Martin','07455678901','Receptionist','sophia.martin@pawfectclinic.com','2022-01-18','Client Services','REC3001'),

('Charlotte','Baker','07465678901','Receptionist','charlotte.baker@pawfectclinic.com','2023-06-01','Appointment Scheduling','REC3002'),

('Isabella','Hall','07459012345','Practice Manager','isabella.hall@pawfectclinic.com','2016-05-09','Clinic Operations','PM4001'),

('Benjamin','Green','07464567891','Lab Technician','benjamin.green@pawfectclinic.com','2018-02-28','Diagnostic Testing','LAB5001'),

('Mia','Young','07461234567','Grooming Specialist','mia.young@pawfectclinic.com','2023-03-02','Pet Grooming','GR6001');


INSERT INTO Supplier (SupplierName,ContactName,PhoneNumber,Email,Address)
VALUES

('VetMed Supplies','Emmanuel Ihenacho','07310023450','E.Ihenacho@vetmed.co.uk','12 Clapam Road London'),
('PetCare Pharma','Sarah Mills','07453123907','s.mills@petcarepharma.com','88 Vista Avenue Manchester'),
('Animal Health Ltd','Hammed Hassan','074567890','H.Hassan@animalhealth.co.uk','46 Medina Street Isle of Wight'),
('Pet Grooming Co','Laura White','07478091234','l.white@groomingco.com','22 Faraday Street Birmingham');



INSERT INTO Product (SupplierID,ProductName,Category,Price,Description)
VALUES


-- --------------------------------------------------------------------------------------
-- MEDICATION
-- --------------------------------------------------------------------------------------
(1,'Amoxicillin Injection','Medication',120.50,'Antibiotic used to treat bacterial infections'),
(1,'Deworming Tablets','Medication',15.99,'Treatment for intestinal parasites'),
(2,'Flea & Tick Treatment','Medication',18.50,'Monthly flea and tick prevention'),
(2,'Vitamin Supplements','Medication',16.25,'Nutritional supplements for pets'),
(1,'Pain Relief Injection','Medication',22.00,'Post-operative pain management'),

-- -----------------------------------------------------------------------------------
-- VACCINES
-- -----------------------------------------------------------------------------------
(2,'Rabies Vaccine','Vaccine',80.00,'Vaccination for rabies prevention'),

-- ---------------------------------------------------------------------------------------------
-- MEDICAL SUPPLIES
-- ------------------------------------------------------------------------------------------
(3,'Surgical Gloves','Medical Supplies',15.00,'Disposable sterile gloves used during procedures'),
(3,'Elastic Bandage','Medical Supplies',18.75,'Bandage used for injury support'),

-- ------------------------------------------------------------------------------------------
-- GROOMING PRODUCTS
-- ----------------------------------------------------------------------------------
(4,'Pet Shampoo','Grooming',19.50,'Gentle shampoo for pet grooming'),
(4,'Nail Clippers','Grooming',36.00,'Professional pet nail trimming tool'),

-- -----------------------------------------------------------------------------------------
-- PET FOOD
-- -------------------------------------------------------------------------------------------
(3,'Premium Dog Food','Pet Food',25.99,'High protein dry food for adult dogs'),
(3,'Premium Cat Food','Pet Food',22.50,'Balanced nutrition dry food for cats'),
(3,'Puppy Starter Food','Pet Food',24.75,'Special formula for growing puppies'),

-- --------------------------------------------------------------------------------------
-- PET TOYS
-- ------------------------------------------------------------------------------------
(4,'Rubber Dog Chew Toy','Toy',6.99,'Durable chew toy for dogs'),
(4,'Cat Feather Teaser','Toy',8.50,'Interactive feather toy for cats'),
(4,'Squeaky Dog Ball','Toy',7.25,'Rubber ball toy with squeaker');


      
INSERT INTO Sale (OwnerID,SaleDate,Status)
VALUES

(17,'2026-03-10','Completed'),
(27,'2026-03-10','Completed'),
(38,'2026-03-11','Completed'),
(19,'2026-03-11','Completed'),
(49,'2026-03-12','Completed'),
(66,'2026-03-12','Completed'),
(52,'2026-03-12','Completed'),
(22,'2026-03-13','Completed'),
(33,'2026-03-14','Completed'),
(19,'2026-03-15','Completed');


INSERT INTO SaleItem (SaleID, ProductID, Quantity, UnitPrice)
VALUES
(1,14,1,6.99),   -- dog toy
(1,2,1,15.99),   -- deworming tablets

(2,3,1,18.50),   -- flea treatment

(3,6,1,80.00),   -- rabies vaccine
(3,8,1,18.75),   -- bandage

(4,9,1,19.50),   -- shampoo

(5,11,2,25.99),  -- dog food

(6,7,1,15.00),   -- surgical gloves
(6,8,1,18.75),   -- bandage

(7,3,2,18.50),   -- flea treatment

(8,14,1,6.99),   -- dog toy
(8,15,1,8.50),   -- cat feather toy

(9,13,1,24.75),  -- puppy food

(10,16,2,7.25);  -- squeaky ball


-- Retail payment
INSERT INTO Payment (SaleID, Amount, PaymentMethod)
VALUES
(1, 22.98, 'Card'),
(2, 18.50, 'Cash'),
(3, 98.75, 'Card'),
(4, 19.50, 'Cash'),
(5, 51.98, 'Card'),
(6, 33.75, 'Card'),
(7, 37.00, 'Cash'),
(8, 15.49, 'Card'),
(9, 24.75, 'Cash'),
(10, 14.50, 'Card');



INSERT INTO Appointment (PetID, StaffID, AppointmentDate, Reason, Appointmentstatus)
VALUES
(1,2,'2026-03-10','General Checkup','Completed'),
(2,3,'2026-03-10','Vaccination','Completed'),
(3,2,'2026-03-11','Health Check','Completed'),
(4,4,'2026-03-11','Skin Treatment','Completed'),
(5,2,'2026-03-12','Vaccination','Completed'),
(1,3,'2026-03-13','Follow-up','Completed'),
(2,4,'2026-03-14','Allergy Treatment','Completed'),
(3,2,'2026-03-14','Routine Exam','Completed'),
(4,3,'2026-03-15','Procedure','Completed'),
(5,2,'2026-03-15','Consultation','Completed');




-- i inserted the same date as the AppointmentDate because invoices are given during Appointments.

INSERT INTO Invoice (AppointmentID, InvoiceDate, TotalAmount, Status)
VALUES
(1,'2026-03-10',65,'Paid'),
(2,'2026-03-10',80,'Paid'),
(3,'2026-03-11',55,'Paid'),
(4,'2026-03-11',120,'Paid'),
(5,'2026-03-12',95,'Paid'),
(6,'2026-03-13',70,'Paid'),
(7,'2026-03-14',60,'Paid'),
(8,'2026-03-14',50,'Paid'),
(9,'2026-03-15',150,'Paid'),
(10,'2026-03-15',75,'Paid');




-- Clinical payments
INSERT INTO Payment (InvoiceID, Amount, PaymentMethod)
VALUES
(1,65,'Card'),
(2,80,'Cash'),
(3,55,'Card'),
(4,120,'Card'),
(5,95,'Cash'),
(6,70,'Card'),
(7,60,'Cash'),
(8,50,'Card'),
(9,150,'Card'),
(10,75,'Cash');

-- ---------------------------------------------------
-- Payment Records
-- ----------------------------------------------------
-- The Payment table stores all financial transactions
-- for the clinic system.

-- A payment can belong to either:
-- 1. A retail store transaction (Sale)
-- 2. A clinical service invoice (Invoice)

-- Retail payments:
-- When a customer purchases products (toys, food, medication)
-- from the clinic store, the payment is linked to the Sale table.
-- In this case:
--    SaleID is populated
--    InvoiceID remains NULL

-- Clinical payments:
-- When a pet receives a medical service during an appointment,
-- an invoice is generated. The payment for that service is
-- linked to the Invoice table.
-- In this case:
--    InvoiceID is populated
--    SaleID remains NULL

-- A CHECK constraint in the Payment table ensures that
-- a payment cannot be linked to both a Sale and an Invoice
-- at the same time. This prevents financial ambiguity.

-- This design allows the system to track both retail revenue
-- and clinical service revenue using a single Payment table.

----------------------------------------------------------------------------------
-- =================================================================================
-- -------------------------------------------------------------------------------------*/


-- The Service table represents the catalog of services offered by the clinic.
-- Each service type (Consultation, Vaccination, Surgeries, Grooming) should only
-- appear once in this table, therefore ServiceName is defined as UNIQUE.
--
-- The table is not intended to store multiple occurrences of services performed.
-- Instead, it acts as a reference table describing the types of services available.
--
-- Actual service usage is recorded through related tables such as Appointment
-- and Invoice, which reference these services when they are performed.
--
-- This design follows relational database normalization principles and prevents
-- duplicate service definitions while allowing services to be reused across many
-- appointments and invoices.


INSERT INTO Service (ServiceName, BasePrice, Description)
VALUES
('Consultation', 50, 'Routine health consultation for pets'),
('Vaccination', 80, 'Standard pet vaccination'),
('Surgeries', 200, 'General surgical procedures'),
('Grooming', 40, 'Basic grooming service');



-- ----------------------------------------------------------------------------
-- The Package table stores bundled service offerings provided by the clinic.
-- Packages combine multiple services into a single offering at a set price.
-- This allows the clinic to promote preventive care plans and treatment bundles.
-- The individual services included in each package are linked through the
-- PackageService junction table.
-- ----------------------------------------------------------------------------*/

INSERT INTO Package (PackageName, Price, Description)
VALUES
('Puppy Starter Package', 120, 'Consultation and initial vaccination for puppies'),
('Annual Wellness Package', 150, 'Annual consultation and vaccination bundle'),
('Grooming Care Package', 70, 'Full grooming session including hygiene treatment'),
('Surgical Care Package', 250, 'Pre-surgery consultation and surgical procedure'),
('Senior Pet Care Package', 140, 'Health consultation and wellness screening for senior pets'),
('Preventive Care Package', 130, 'Routine consultation and preventive vaccination services');


-- -------------------------------------------------------------------*/

-- Links packages to the services included in them
-- This junction table resolves the many-to-many relationship
-- between Package and Service.

INSERT INTO PackageService (PackageID, ServiceID)
VALUES
(1,5), -- Puppy Starter → Consultation
(1,6), -- Puppy Starter → Vaccination

(2,5), -- Annual Wellness → Consultation
(2,6), -- Annual Wellness → Vaccination

(3,8), -- Grooming Package → Grooming

(4,5), -- Surgical Package → Consultation
(4,7), -- Surgical Package → Surgeries

(5,5), -- Senior Pet Care → Consultation

(6,5), -- Preventive Care → Consultation
(6,6); -- Preventive Care → Vaccination


INSERT INTO MedicalRecord (AppointmentID, Diagnosis, Treatment, Notes, RecordDate)
VALUES
(1, 'Healthy', 'No treatment required', 'Pet in good condition', '2026-03-10'),

(2, 'Healthy', 'Vaccination administered', 'Routine vaccination completed', '2026-03-10'),

(3, 'Healthy', 'No treatment required', 'Routine health check, no issues found', '2026-03-11'),

(4, 'Skin Infection', 'Topical medication prescribed', 'Mild skin irritation observed, follow-up advised', '2026-03-11'),

(5, 'Healthy', 'Vaccination administered', 'Booster vaccination given', '2026-03-12'),

(6, 'Recovering Condition', 'Progress monitored', 'Follow-up visit shows improvement', '2026-03-13'),

(7, 'Allergic Reaction', 'Antihistamines prescribed', 'Allergy symptoms treated, monitor response', '2026-03-14'),

(8, 'Healthy', 'No treatment required', 'Routine examination completed', '2026-03-14'),

(9, 'Surgical Condition', 'Procedure performed', 'Minor procedure completed successfully', '2026-03-15'),

(10, 'General Consultation', 'Advice provided', 'Consultation completed, no major concerns', '2026-03-15');



-- ===================================================================================================================
-- DATA ANALYSIS SECTION
-- ===================================================================================================================
-- The database has been fully populated with realistic sample data representing
-- Clinic operations, including appointments, medical records, sales and payments.
-- ---------------------------------------------------------------------------------------------------------------------
-- The following queries are designed  to extract meaningful insights such as customer engagement, service usage, revenue tracking and staff load distribution.

-- QUESTION 1. Which pets are currently registered at PawfectClinic, and who are their owners?


 SELECT Pet.PetName, Pet.Species , Owner.FirstName, Owner.Lastname 
 FROM Pet 
 INNER JOIN Owner ON Pet.OwnerID = Owner.OwnerID ;          
 
 -- =============================================================================================
 -- Result: Displays all registered pets along with their owners' names.
 -- Insight: Provides a complete view of the clinic’s customer base,
 -- linking each pet to its owner for identification and relationship tracking.
 -- ===============================================================================================


 -- QUESTION 2. What appointments have been scheduled at the clinic, and which pets do they belong to?

 SELECT Appointment.AppointmentDate, Appointment.Reason, Pet.Petname
 FROM Appointment
 INNER JOIN Pet ON Appointment.PetID = Pet.PetID;

 -- ==================================================================================
 -- Result: Displays all scheduled appointments with their dates,
 -- reasons, and the pets they are associated with.
 -- Insight: Provides visibility into clinic activity and service demand,
 -- helping identify common appointment types and overall usage patterns.
 -- ====================================================================================


 -- QUESTION 3. Which owners have made appointments at the clinic — and are there any registered owners who have not yet booked an appointment?

 SELECT Owner.FirstName, Owner.LastName,Appointment.AppointmentDate
 FROM Pet
 LEFT JOIN Owner ON Pet.OwnerID = Owner.OwnerID
 LEFT JOIN Appointment ON Pet.PetID = Appointment.PetID;


 -- ==========================================================================================
 -- Result: Displays all owners along with their appointment dates,
 -- including those who have not booked any appointments (NULL values).
 -- Insight: Identifies both active and inactive customers, helping the
 -- clinic recognise engagement levels and target owners who have not
 -- yet utilised services.
 -- ============================================================================================



 -- QUESTION 4. Which pets on the clinic register have recorded allergies, and who are their owners?

 
 SELECT Owner.FirstName, Owner.LastName, Pet.Petname, Pet.Allergies
 FROM Owner
 INNER JOIN Pet ON Owner.OwnerID = Pet.OwnerID
 WHERE Pet.Allergies IS NOT NULL ;

 -- =====================================================================================
 -- Result: Displays pets with recorded allergies along with their owners.
 -- Insight: Identifies pets with specific health conditions, enabling the
 -- clinic to provide personalised care and monitor high-risk cases.
 -- Additionally,this information supports better treatment planning and helps
 -- ensure appropriate precautions are taken during appointments.
 -- ===========================================================================================


 -- QUESTION 5. Which pets have had completed appointments, and what were those appointments for?

SELECT pet.Petname, Pet.Species, Appointment.AppointmentDate, Appointment.Appointmentstatus, Appointment.Reason
FROM Pet
INNER JOIN Appointment ON Pet.PetID = Appointment.PetID
WHERE Appointment.Appointmentstatus = 'Completed';


-- ==============================================================================================================
-- Result: Displays pets that have completed appointments,
-- including the date and reason for each visit.
-- Insight: Focuses on successfully delivered services, providing a
-- clear view of actual clinic activity and completed treatments.
-- =============================================================================================================


-- QUESTION 6. Which pet owners have paid invoices, and what were the total amounts charged?

SELECT Pet.Petname, Owner.FirstName, Invoice.TotalAmount
FROM Pet
INNER JOIN Owner ON Pet.OwnerID = Owner.OwnerID
INNER JOIN Appointment ON Pet.PetID = Appointment.PetID
INNER JOIN Invoice ON Appointment.AppointmentID = Invoice.AppointmentID
WHERE Invoice.Status ='paid';

-- =======================================================================================================
-- Result: Displays pets and their owners who have paid invoices,
-- along with the total amounts charged.
-- Insight: Highlights revenue-generating customers and provides
-- visibility into payment activity within the clinic.
-- =======================================================================================================


-- QUESTION 7. Which staff members handled completed appointments, and on what dates did those appointments take place?


SELECT Staff.FirstName, Staff.LastName, Appointment.AppointmentDate
FROM Staff
INNER JOIN Appointment ON Staff.StaffID = Appointment.StaffID
WHERE Appointment.Appointmentstatus = 'Completed';

-- =========================================================================================================================
-- Result: Displays staff members who handled completed appointments,
-- along with the dates those appointments took place.
-- Insight: Provides visibility into staff involvement in completed
-- services, helping assess performance and workload distribution.
-- =========================================================================================================================


-- QUESTION 8. How can the clinic categorise its registered pets by age group — Senior, Adult, or Young — based on date of birth?

SELECT 
Pet.DateOfBirth,Pet.PetName,
CASE
    WHEN Pet.DateOfBirth < '2019-01-01' THEN 'Senior'
    WHEN Pet.DateOfBirth < '2021-01-01' THEN 'Adult'
    ELSE 'Young'
    END AS AgeGroup
FROM Pet;

-- ==================================================================================================================================
-- Result: Categorises pets into age groups (Young, Adult, Senior)
-- based on their date of birth.
-- Insight: Enables segmentation of the clinic’s pet population,
-- helping tailor services, treatments, and care plans for different age groups.
-- ====================================================================================================================================



-- QUESTION 9. What is the current payment standing of each pet owner based on their invoice status?

SELECT Pet.Petname, Owner.FirstName,
CASE
    WHEN Invoice.Status = 'Paid' THEN 'Good Standing'
    WHEN Invoice.Status = 'Unpaid' THEN 'Owes Balance'
ELSE 'Unknown'
END AS PaymentStatus
FROM Pet
INNER JOIN Owner ON Pet.OwnerID = Owner.OwnerID
INNER JOIN Appointment ON Pet.PetID = Appointment.PetID
INNER JOIN Invoice ON Appointment.AppointmentID = Invoice.AppointmentID ;

-- ========================================================================================================
-- Result: Classifies each pet owner’s payment status based on invoice data
-- (e.g., Good Standing or Owes Balance).
-- Insight: Provides a clear view of customer payment behaviour, helping
-- the clinic monitor financial health and identify outstanding balances.
-- Additionally,this supports credit control and follow-up strategies,
-- enabling the clinic to manage unpaid invoices effectively.
-- ========================================================================================================




-- QUESTION 10. How can the clinic assess staff workload by categorising each staff member's appointment volume as Busy, Moderate, or Light?

SELECT Staff.FirstName, Staff.Lastname,
Count (*) AS TotalAppointments,
CASE 
    WHEN COUNT(*) > 5 THEN 'Busy'
    WHEN COUNT(*) > 2 THEN 'Moderate'
    ELSE 'Light'
END AS Workloadlevel
FROM Staff
INNER JOIN Appointment ON Staff.StaffID = Appointment.StaffID
GROUP BY Staff.FirstName, Staff.LastName;

-- =======================================================================================================================================
-- Result: Categorises staff members based on the number of appointments
-- they have handled (e.g., Busy, Moderate, Light workload).
-- Insight: Provides a clear view of staff workload distribution,
-- helping the clinic identify overworked or underutilised staff.
-- Additionally, this supports efficient staff scheduling and resource allocation,
-- ensuring balanced workloads and improved operational efficiency.
-- ==========================================================================================================================================

-- QUESTION 11. What is the total revenue generated by the clinic from clinical services?

SELECT 
    SUM(Invoice.TotalAmount) AS TotalRevenue
FROM 
    Invoice;

-- ===============================================================================
-- Result: Total clinical revenue = £820.00
-- Insight: The clinic generated £820 from completed appointments,
-- indicating steady income from clinical services.
-- ==============================================================================

-- QUESTION 12. Which staff member has handled the most appointments?

SELECT
        Staff.FirstName, Staff.LastName,
COUNT(*) AS HighestAppointment
FROM 
    Staff
INNER JOIN Appointment ON Staff.StaffID = Appointment.StaffID
GROUP BY Staff.FirstName, Staff.LastName
ORDER BY HighestAppointment DESC;

-- =====================================================================================
-- Result: James Brown handles the highest number of appointments, 
-- Followed by Ava Lewis and Noah king.
-- Insight: Workload is unevenly distributed, with one staff member
-- handling significantly more appointments than others
-- ======================================================================================

-- QUESTION 13. What is the most popular service category purchased from the clinic store?

SELECT Product.ProductName,Product.Category,
COUNT(*) AS MostPopular
FROM Product
INNER JOIN SaleItem ON Product.ProductID = SaleItem.ProductID
GROUP BY Product.ProductName,Product.Category
ORDER BY MostPopular DESC;

-- ====================================================================================
-- Result: Medical Related products such as treatments and supplies
-- are among the most frequently purchased items.
-- Insight: Customers prioritise health-related purchases over
-- non-essential items, highlighting demand for medical products.
-- =======================================================================================

-- QUESTION 14. What is the average invoice amount per appointment?

SELECT
   AVG (Invoice.TotalAmount) AS AverageAmount
FROM Invoice
INNER JOIN Appointment ON Invoice.AppointmentID = Appointment.AppointmentID;

-- ==========================================================================================
-- Result: Average invoice amount = £82.00
-- Insight: On average, each appointment generate moderate revenue,
-- providing a benchmark for pricing and service value.
-- ================================================================================================

-- QUESTION 15. How many pets of each species are registered at the clinic?

SELECT Pet.Species,
COUNT(*) AS SpeciesCount
FROM Pet
GROUP BY Pet.Species;

-- =====================================================================================================
-- Result: Dogs = 32, Cats = 29
-- Insight: Dogs slightly outnumbered cats, suggesting higher demand
-- for Canine-related services at the clinic.
-- ========================================================================================================



-- OVERALL INSIGHT:

-- The analysis provides a comprehensive view of the clinic’s operations,
-- covering customer engagement, service utilisation, revenue generation,
-- and staff performance.
--
-- The clinic demonstrates consistent service demand and steady revenue,
-- with a slightly higher number of dog registrations compared to cats.
-- Medical services and health-related products are the primary drivers
-- of activity and sales.
--
-- Customer analysis highlights both active and inactive owners,
-- presenting opportunities for improved engagement and retention strategies.
-- Financial insights show stable payment behaviour, with most customers
-- in good standing.
--
-- Staff workload analysis reveals variations in appointment distribution,
-- indicating the need for balanced scheduling to optimise efficiency
-- and prevent overutilisation.
--
-- Overall, the clinic is operating effectively, with opportunities to
-- enhance customer targeting, optimise staff allocation, and further
-- increase revenue through service and product strategies.
-- =============================================================================================================================================================*/