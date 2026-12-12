/*Create the five related tables and populate them with the required test data. (3 Points)
Include:
Primary and foreign keys.
Appropriate nullability and data types.
Constraints rejecting a due date earlier than the start date, a return date earlier than the start date, 
and nonpositive daily rates.
A constraint preventing the same equipment item from appearing twice within one rental.
A relationship diagram or written explanation of the relationships.
*/


/*
=========================================================
Routine 01: Create and Populate Rental Database and Tables

Purpose:
Create the initial equipment rental database structure
consisting of five related tables: Customers,
EquipmentCategories, Equipment, Rentals, and RentalItems.

Establish primary keys, foreign keys, data types, nullability,
and integrity constraints to maintain accurate and
consistent rental records.

Populate the database with the required initial test data
and demonstrate constraint enforcement through rejected
inserts.

Database Context:
Requires an existing Rental database (or whatever you name it, so long as it's consistent)

Dependencies:
None. This is the initial database setup routine.

Important Assumptions:
- Each Equipment record represents one physical item.
- Each Rental may contain multiple equipment items.
- All items within a rental share the same rental dates.
- A NULL ReturnDate indicates an open rental.
- Historical rental rates are stored in RentalItems.
- Agreed charges use the planned rental duration, with
  a minimum of one billable day.
- Monetary values use DECIMAL(10,2).
- December 11, 2026, is the fixed reference date for
  overdue rental calculations.
- Taxes, deposits, discounts, and late fees are excluded.

Expected Results:
- Five related tables are successfully created.
- Primary keys, foreign keys, and CHECK/UNIQUE
  constraints enforce data integrity.
- Initial test data meets the minimum record requirements:
      12 Customers
       4 Equipment Categories
      16 Equipment Items
      20 Rentals
      35 Rental Items
- Customers without rentals and equipment never rented
  are included.
- Returned, open, and overdue rentals are represented.
- Multiple-category and cross-month rentals are included.
- Invalid inserts are rejected by the appropriate
  database constraints.

Cleanup Instructions:
WARNING: DESTRUCTIVE COMMANDS
This script drops existing versions of the five tables
before recreating them. All existing records in these
tables will be permanently deleted.

Execute only when creating or intentionally resetting
the initial assignment database.

Execution:
Run the complete script in SQL Server Management Studio.
Verify the resulting record counts, relationships,
and constraint tests using the included queries.

=========================================================
*/


/* =============================================
   EQUIPMENT RENTAL DATABASE
   TABLE CREATION
   ============================================= */

-- Drop existing tables in dependency order
DROP TABLE IF EXISTS RentalItems;
DROP TABLE IF EXISTS Rentals;
DROP TABLE IF EXISTS Equipment;
DROP TABLE IF EXISTS EquipmentCategories;
DROP TABLE IF EXISTS Customers;


/* =============================================
   1. CUSTOMERS
   ============================================= */

CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FName VARCHAR(40) NOT NULL,
    LName VARCHAR(40) NOT NULL,
    StreetAddress VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State CHAR(2) NOT NULL,
    ZipCode VARCHAR(10) NOT NULL
);


/* =============================================
   2. EQUIPMENT CATEGORIES
   ============================================= */

CREATE TABLE EquipmentCategories
(
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL UNIQUE,
    CategoryDescription VARCHAR(200) NULL
);


/* =============================================
   3. EQUIPMENT
   ============================================= */

CREATE TABLE Equipment
(
    EquipmentID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    EquipmentName VARCHAR(75) NOT NULL,
    DailyRate DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_Equipment_Categories
        FOREIGN KEY (CategoryID)
        REFERENCES EquipmentCategories(CategoryID),

    CONSTRAINT CK_Equipment_DailyRate
        CHECK (DailyRate > 0)
);


/* =============================================
   4. RENTALS
   ============================================= */

CREATE TABLE Rentals
(
    RentalID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    StartDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    ReturnDate DATE NULL,

    CONSTRAINT FK_Rentals_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT CK_Rentals_DueDate
        CHECK (DueDate >= StartDate),

    CONSTRAINT CK_Rentals_ReturnDate
        CHECK (ReturnDate IS NULL OR ReturnDate >= StartDate)
);


/* =============================================
   5. RENTAL ITEMS
   ============================================= */

CREATE TABLE RentalItems
(
    RentalItemID INT IDENTITY(1,1) PRIMARY KEY,
    RentalID INT NOT NULL,
    EquipmentID INT NOT NULL,
    AgreedDailyRate DECIMAL(10,2) NOT NULL,

    CONSTRAINT FK_RentalItems_Rentals
        FOREIGN KEY (RentalID)
        REFERENCES Rentals(RentalID),

    CONSTRAINT FK_RentalItems_Equipment
        FOREIGN KEY (EquipmentID)
        REFERENCES Equipment(EquipmentID),

    CONSTRAINT CK_RentalItems_AgreedRate
        CHECK (AgreedDailyRate > 0),

    CONSTRAINT UQ_RentalItems_RentalEquipment
        UNIQUE (RentalID, EquipmentID)
);

GO


/* =============================================
   POPULATE INITIAL TEST DATA
   ============================================= */


/* =============================================
   1. CUSTOMERS - 12 RECORDS
   ============================================= */

INSERT INTO Customers
    (FName, LName, StreetAddress, City, State, ZipCode)
VALUES
    ('John', 'Carter', '125 Oak Street', 'Rockford', 'MI', '49341'),
    ('Emily', 'Davis', '240 Main Street', 'Grand Rapids', 'MI', '49503'),
    ('Michael', 'Brown', '85 Pine Avenue', 'Cedar Springs', 'MI', '49319'),
    ('Sarah', 'Wilson', '410 Maple Road', 'Greenville', 'MI', '48838'),
    ('Daniel', 'Miller', '72 Lake Street', 'Sparta', 'MI', '49345'),
    ('Olivia', 'Anderson', '190 Elm Street', 'Rockford', 'MI', '49341'),
    ('James', 'Thomas', '350 Fulton Street', 'Grand Rapids', 'MI', '49503'),
    ('Ava', 'Jackson', '55 Center Street', 'Cedar Springs', 'MI', '49319'),
    ('William', 'White', '810 Lafayette Street', 'Greenville', 'MI', '48838'),
    ('Sophia', 'Harris', '29 Division Street', 'Sparta', 'MI', '49345'),
    ('Benjamin', 'Martin', '600 Bridge Street', 'Rockford', 'MI', '49341'),
    ('Charlotte', 'Thompson', '140 Monroe Avenue', 'Grand Rapids', 'MI', '49503');


/* =============================================
   2. EQUIPMENT CATEGORIES - 4 RECORDS
   ============================================= */

INSERT INTO EquipmentCategories
    (CategoryName, CategoryDescription)
VALUES
    ('Construction', 'Construction and building equipment'),
    ('Landscaping', 'Lawn and outdoor maintenance equipment'),
    ('Power Tools', 'Portable electric and mechanical tools'),
    ('Transportation', 'Equipment used for moving and hauling materials');


/* =============================================
   3. EQUIPMENT - 16 RECORDS
   ============================================= */

INSERT INTO Equipment
    (CategoryID, EquipmentName, DailyRate)
VALUES
    (1, 'Mini Excavator', 185.00),
    (1, 'Skid Steer Loader', 160.00),
    (1, 'Concrete Mixer', 75.00),
    (1, 'Scaffolding Set', 45.00),

    (2, 'Commercial Lawn Mower', 95.00),
    (2, 'Wood Chipper', 125.00),
    (2, 'Leaf Blower', 35.00),
    (2, 'Lawn Aerator', 65.00),

    (3, 'Electric Drill', 25.00),
    (3, 'Circular Saw', 30.00),
    (3, 'Angle Grinder', 28.00),
    (3, 'Pressure Washer', 55.00),

    (4, 'Utility Trailer', 80.00),
    (4, 'Flatbed Trailer', 110.00),
    (4, 'Cargo Trailer', 90.00),

    (1, 'Portable Generator', 70.00);


/* =============================================
   4. RENTALS - 20 RECORDS
   Reference date: December 11, 2026
   ============================================= */

INSERT INTO Rentals
    (CustomerID, StartDate, DueDate, ReturnDate)
VALUES
    (1, '2026-01-05', '2026-01-08', '2026-01-08'),
    (2, '2026-01-20', '2026-01-22', '2026-01-23'),
    (3, '2026-02-10', '2026-02-10', '2026-02-10'),
    (1, '2026-03-28', '2026-04-02', '2026-04-01'),
    (4, '2026-04-15', '2026-04-18', NULL),
    (5, '2026-05-30', '2026-06-03', '2026-06-03'),
    (6, '2026-06-12', '2026-06-15', NULL),
    (7, '2026-07-01', '2026-07-05', '2026-07-06'),
    (8, '2026-07-29', '2026-08-02', NULL),
    (9, '2026-08-15', '2026-08-16', '2026-08-16'),
    (10, '2026-09-05', '2026-09-09', NULL),
    (2, '2026-09-28', '2026-10-03', '2026-10-02'),
    (3, '2026-10-10', '2026-10-12', NULL),
    (4, '2026-10-30', '2026-11-04', '2026-11-04'),
    (5, '2026-11-15', '2026-11-18', NULL),
    (6, '2026-11-25', '2026-11-27', '2026-11-27'),
    (7, '2026-12-01', '2026-12-05', NULL),
    (8, '2026-12-05', '2026-12-09', NULL),
    (9, '2026-12-08', '2026-12-12', NULL),
    (10, '2026-12-10', '2026-12-10', NULL);


/* =============================================
   5. RENTAL ITEMS - 35 RECORDS
   Agreed rates are stored independently
   of current equipment rates.
   ============================================= */

INSERT INTO RentalItems
    (RentalID, EquipmentID, AgreedDailyRate)
VALUES
    -- Rental 1
    (1, 1, 180.00),
    (1, 5, 90.00),

    -- Rental 2
    (2, 2, 155.00),
    (2, 6, 120.00),

    -- Rental 3
    (3, 3, 75.00),

    -- Rental 4
    (4, 4, 45.00),
    (4, 7, 35.00),

    -- Rental 5
    (5, 1, 185.00),
    (5, 8, 65.00),

    -- Rental 6
    (6, 2, 160.00),
    (6, 9, 25.00),

    -- Rental 7
    (7, 3, 75.00),

    -- Rental 8
    (8, 4, 45.00),
    (8, 10, 30.00),

    -- Rental 9
    (9, 5, 95.00),
    (9, 11, 28.00),

    -- Rental 10
    (10, 6, 125.00),

    -- Rental 11
    (11, 7, 35.00),
    (11, 12, 55.00),

    -- Rental 12
    (12, 8, 65.00),
    (12, 13, 80.00),

    -- Rental 13
    (13, 9, 25.00),

    -- Rental 14
    (14, 10, 30.00),
    (14, 14, 110.00),

    -- Rental 15
    (15, 11, 28.00),
    (15, 15, 90.00),

    -- Rental 16
    (16, 12, 55.00),

    -- Rental 17
    (17, 13, 80.00),
    (17, 1, 185.00),

    -- Rental 18
    (18, 14, 110.00),
    (18, 2, 160.00),

    -- Rental 19
    (19, 15, 90.00),
    (19, 3, 75.00),

    -- Rental 20
    (20, 4, 45.00),
    (20, 5, 95.00);

GO
