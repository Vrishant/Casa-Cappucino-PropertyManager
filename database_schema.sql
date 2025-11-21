-- ============================================
-- DBMS Mini Project: Property Management System
-- Robust Schema with Integrity Constraints
-- ============================================

-- Drop existing tables in reverse order
DROP TABLE IF EXISTS RentPayments;
DROP TABLE IF EXISTS MaintenanceRequest;
DROP TABLE IF EXISTS PropertyExpenses;
DROP TABLE IF EXISTS SaleAgreement;
DROP TABLE IF EXISTS Contracts;
DROP TABLE IF EXISTS Property;
DROP TABLE IF EXISTS Buyer;
DROP TABLE IF EXISTS Tenant;
DROP TABLE IF EXISTS Owner;

-- ============================================
-- OWNER
-- ============================================
CREATE TABLE Owner (
    OwnerID       INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    PhoneNo       VARCHAR(15) UNIQUE CHECK (PhoneNo REGEXP '^[0-9]{7,15}$'),
    Email         VARCHAR(100) UNIQUE CHECK (Email LIKE '%@%.%'),
    DOB           DATE CHECK (YEAR(DOB) BETWEEN 1940 AND 2010)
);

-- ============================================
-- BUYER
-- ============================================
CREATE TABLE Buyer (
    BuyerID       INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    PhoneNo       VARCHAR(15) UNIQUE CHECK (PhoneNo REGEXP '^[0-9]{7,15}$'),
    Email         VARCHAR(100) UNIQUE CHECK (Email LIKE '%@%.%'),
    DOB           DATE CHECK (YEAR(DOB) BETWEEN 1940 AND 2010)
);

-- ============================================
-- TENANT
-- ============================================
CREATE TABLE Tenant (
    TenantID      INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    PhoneNo       VARCHAR(15) UNIQUE CHECK (PhoneNo REGEXP '^[0-9]{7,15}$'),
    Email         VARCHAR(100) UNIQUE CHECK (Email LIKE '%@%.%'),
    DOB           DATE CHECK (YEAR(DOB) BETWEEN 1940 AND 2010)
);

-- ============================================
-- PROPERTY
-- ============================================
CREATE TABLE Property (
    PropertyID    INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    Type          VARCHAR(50) CHECK (Type IN ('Apartment', 'Villa', 'House', 'Condo', 'Plot')),
    SqFeet        INT CHECK (SqFeet > 0),
    Status        VARCHAR(50) CHECK (Status IN ('Vacant', 'Rented', 'Under Maintenance', 'Sold')),
    Facilities    TEXT,
    Street        VARCHAR(100),
    City          VARCHAR(50),
    State         VARCHAR(50),
    Country       VARCHAR(50),
    OwnerID       INT NOT NULL,
    FOREIGN KEY (OwnerID) REFERENCES Owner(OwnerID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ============================================
-- CONTRACTS
-- ============================================
CREATE TABLE Contracts (
    ContractID       INT AUTO_INCREMENT PRIMARY KEY,
    Amount           DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    SecurityDeposit  DECIMAL(12,2) CHECK (SecurityDeposit >= 0),
    StartDate        DATE NOT NULL,
    EndDate          DATE NOT NULL,
    LateFeePolicy    VARCHAR(200),
    MaxOccupants     INT CHECK (MaxOccupants > 0),
    Type             VARCHAR(50) CHECK (Type IN ('Rental', 'Lease')),
    NoticePeriod     VARCHAR(100),
    Conditions       TEXT,
    PropertyID       INT NOT NULL,
    TenantID         INT NOT NULL,
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (TenantID) REFERENCES Tenant(TenantID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT uq_contract_per_property UNIQUE (PropertyID, TenantID, StartDate)
);

-- ============================================
-- RENT PAYMENTS
-- ============================================
CREATE TABLE RentPayments (
    PaymentID     INT AUTO_INCREMENT PRIMARY KEY,
    Status        VARCHAR(50) DEFAULT 'Pending' CHECK (Status IN ('Paid', 'Pending', 'Overdue')),
    Date          DATE NOT NULL,
    PaymentMethod VARCHAR(50) CHECK (PaymentMethod IN ('Cash', 'Credit Card', 'Debit Card', 'Bank Transfer', 'UPI')),
    Amount        DECIMAL(12,2) NOT NULL CHECK (Amount >= 0),
    ContractID    INT NOT NULL,
    TenantID      INT NOT NULL,
    FOREIGN KEY (ContractID) REFERENCES Contracts(ContractID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (TenantID) REFERENCES Tenant(TenantID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ============================================
-- PROPERTY EXPENSES
-- ============================================
CREATE TABLE PropertyExpenses (
    ExpenseID     INT AUTO_INCREMENT PRIMARY KEY,
    Date          DATE NOT NULL,
    Amount        DECIMAL(12,2) CHECK (Amount >= 0),
    Description   VARCHAR(200),
    Type          VARCHAR(50) CHECK (Type IN ('Maintenance', 'Repair', 'Tax', 'Insurance', 'Other')),
    Vendor        VARCHAR(100),
    PropertyID    INT NOT NULL,
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ============================================
-- MAINTENANCE REQUEST
-- ============================================
CREATE TABLE MaintenanceRequest (
    RequestID     INT AUTO_INCREMENT PRIMARY KEY,
    Date          DATE NOT NULL,
    Status        VARCHAR(50) CHECK (Status IN ('Open', 'Closed', 'In Progress')),
    Description   VARCHAR(200),
    Priority      VARCHAR(50) CHECK (Priority IN ('Low', 'Medium', 'High', 'Critical')),
    Type          VARCHAR(50) CHECK (Type IN ('Electrical', 'Plumbing', 'HVAC', 'Carpentry', 'Other')),
    PropertyID    INT NOT NULL,
    TenantID      INT NOT NULL,
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (TenantID) REFERENCES Tenant(TenantID)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ============================================
-- SALE AGREEMENT
-- ============================================
CREATE TABLE SaleAgreement (
    SaleID        INT AUTO_INCREMENT PRIMARY KEY,
    Date          DATE NOT NULL,
    Amount        DECIMAL(12,2) CHECK (Amount > 0),
    Conditions    TEXT,
    PropertyID    INT NOT NULL,
    OwnerID       INT NOT NULL,
    BuyerID       INT NOT NULL,
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (OwnerID) REFERENCES Owner(OwnerID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (BuyerID) REFERENCES Buyer(BuyerID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT uq_sale_per_property UNIQUE (PropertyID)
);

-- ============================================
-- Property Management System
-- Data Population Script (Valid for Updated Schema)
-- ============================================

-- ---------- OWNER ----------
INSERT INTO Owner (Name, PhoneNo, Email, DOB) VALUES
('John Smith', '9876543210', 'john.smith@example.com', '1980-05-10'),
('Priya Sharma', '9123456780', 'priya.sharma@example.com', '1985-03-22'),
('Wei Chen', '9912345678', 'wei.chen@example.com', '1978-09-14'),
('Amit Patel', '9988776655', 'amit.patel@example.com', '1982-11-25'),
('Maria Lopez', '9876501234', 'maria.lopez@example.com', '1989-06-09'),
('Rahul Mehta', '9001234567', 'rahul.mehta@example.com', '1979-01-15'),
('Sophia Müller', '9012345678', 'sophia.mueller@example.com', '1990-02-18'),
('Kiran Reddy', '9112233445', 'kiran.reddy@example.com', '1983-08-10'),
('Olivia Brown', '9098765432', 'olivia.brown@example.com', '1986-12-02'),
('Daniel Kim', '9123009876', 'daniel.kim@example.com', '1975-04-19');

-- ---------- BUYER ----------
INSERT INTO Buyer (Name, PhoneNo, Email, DOB) VALUES
('Alice Johnson', '9551234567', 'alice.johnson@example.com', '1990-07-05'),
('Ahmed Khan', '9887654321', 'ahmed.khan@example.com', '1988-09-22'),
('Riya Das', '9123409876', 'riya.das@example.com', '1993-03-11'),
('Michael Brown', '9567890123', 'michael.brown@example.com', '1984-01-02'),
('Nisha Gupta', '9011122233', 'nisha.gupta@example.com', '1991-06-25'),
('William Scott', '9786543210', 'william.scott@example.com', '1982-04-18'),
('Lakshmi Nair', '9898001234', 'lakshmi.nair@example.com', '1995-10-09'),
('David Wilson', '9445566778', 'david.wilson@example.com', '1987-12-15'),
('Ananya Iyer', '9090909090', 'ananya.iyer@example.com', '1994-08-20'),
('Henry Clark', '9667788990', 'henry.clark@example.com', '1981-05-13');

-- ---------- TENANT ----------
INSERT INTO Tenant (Name, PhoneNo, Email, DOB) VALUES
('Rohan Kumar', '9776655443', 'rohan.kumar@example.com', '1996-01-19'),
('Emma Davis', '9001239876', 'emma.davis@example.com', '1992-02-12'),
('Arjun Rao', '9223344556', 'arjun.rao@example.com', '1994-07-30'),
('Sophia Fernandez', '9334455667', 'sophia.fernandez@example.com', '1993-09-15'),
('Aditya Verma', '9112233557', 'aditya.verma@example.com', '1990-04-10'),
('Liam Johnson', '9881122334', 'liam.johnson@example.com', '1989-12-05'),
('Meera Krishnan', '9778899001', 'meera.krishnan@example.com', '1997-05-28'),
('Noah Patel', '9331122445', 'noah.patel@example.com', '1991-03-17'),
('Anjali Menon', '9557788990', 'anjali.menon@example.com', '1998-07-22'),
('Ethan White', '9111223344', 'ethan.white@example.com', '1995-11-11');

-- ---------- PROPERTY ----------
INSERT INTO Property (Name, Type, SqFeet, Status, Facilities, Street, City, State, Country, OwnerID) VALUES
('Palm Residency', 'Apartment', 1200, 'Rented', 'Lift, Gym, Parking', '12 Palm Road', 'Mumbai', 'Maharashtra', 'India', 1),
('Ocean View Villa', 'Villa', 2500, 'Vacant', 'Garden, Pool, Garage', '44 Seaside Lane', 'Chennai', 'Tamil Nadu', 'India', 2),
('Skyline Towers', 'Apartment', 950, 'Rented', 'Lift, Security', '77 High Street', 'London', 'England', 'UK', 3),
('Silver Lake House', 'House', 1800, 'Vacant', 'Garden, Balcony', '56 Lake View', 'Bangalore', 'Karnataka', 'India', 4),
('Emerald Estate', 'Condo', 1450, 'Rented', 'Clubhouse, Gym', '10 Green Ave', 'Toronto', 'Ontario', 'Canada', 5),
('Rosewood Apartments', 'Apartment', 1100, 'Rented', 'Lift, Security, Parking', '34 Main Road', 'Delhi', 'Delhi', 'India', 6),
('Maple Villa', 'Villa', 2700, 'Vacant', 'Garage, Terrace', '89 Maple Street', 'New York', 'NY', 'USA', 7),
('Hilltop Residency', 'Apartment', 1000, 'Rented', 'Gym, Pool', '7 Sunrise Blvd', 'Hyderabad', 'Telangana', 'India', 8),
('Golden Residency', 'Apartment', 900, 'Rented', 'Lift, Security', '88 Sunset Road', 'Pune', 'Maharashtra', 'India', 9),
('Pearl Heights', 'Condo', 1600, 'Vacant', 'Parking, Gym', '22 Pearl Street', 'Singapore', 'Singapore', 'Singapore', 10);

-- ---------- CONTRACTS ----------
INSERT INTO Contracts (Amount, SecurityDeposit, StartDate, EndDate, LateFeePolicy, MaxOccupants, Type, NoticePeriod, Conditions, PropertyID, TenantID) VALUES
(25000, 50000, '2024-01-01', '2024-12-31', '₹500 after 5 days', 4, 'Rental', '1 month', 'No smoking indoors', 1, 1),
(30000, 60000, '2024-02-01', '2025-01-31', '₹1000 after 7 days', 3, 'Rental', '2 months', 'No pets allowed', 3, 2),
(22000, 45000, '2024-03-15', '2025-03-14', '₹500 after 5 days', 4, 'Rental', '1 month', 'Maintain cleanliness', 5, 3),
(28000, 55000, '2024-04-01', '2025-03-31', '₹500 after 3 days', 2, 'Rental', '2 months', 'No loud music', 6, 4),
(27000, 54000, '2024-05-01', '2025-04-30', '₹750 after 5 days', 3, 'Rental', '1 month', 'Pets allowed', 8, 5),
(26000, 50000, '2024-06-01', '2025-05-31', '₹500 after 7 days', 3, 'Rental', '1 month', 'Regular maintenance required', 9, 6),
(29500, 60000, '2024-07-01', '2025-06-30', '₹1000 after 5 days', 4, 'Rental', '2 months', 'Maintain garden', 10, 7),
(23000, 47000, '2024-01-15', '2025-01-14', '₹300 after 5 days', 4, 'Rental', '1 month', 'No subletting', 5, 8),
(32000, 65000, '2024-03-01', '2025-02-28', '₹1000 after 7 days', 5, 'Rental', '2 months', 'No damage to property', 1, 9),
(24000, 48000, '2024-04-15', '2025-04-14', '₹500 after 5 days', 3, 'Rental', '1 month', 'Keep balcony clean', 6, 10);

-- ---------- RENT PAYMENTS ----------
INSERT INTO RentPayments (Status, Date, PaymentMethod, Amount, ContractID, TenantID) VALUES
('Paid', '2024-01-05', 'UPI', 25000, 1, 1),
('Paid', '2024-02-05', 'Credit Card', 25000, 1, 1),
('Paid', '2024-03-07', 'Bank Transfer', 30000, 2, 2),
('Paid', '2024-04-05', 'UPI', 22000, 3, 3),
('Pending', '2024-05-05', 'UPI', 28000, 4, 4),
('Paid', '2024-05-01', 'Cash', 27000, 5, 5),
('Overdue', '2024-06-10', 'UPI', 26000, 6, 6),
('Paid', '2024-07-03', 'Credit Card', 29500, 7, 7),
('Paid', '2024-01-20', 'UPI', 23000, 8, 8),
('Paid', '2024-04-05', 'UPI', 32000, 9, 9);

-- ---------- PROPERTY EXPENSES ----------
INSERT INTO PropertyExpenses (Date, Amount, Description, Type, Vendor, PropertyID) VALUES
('2024-01-10', 1500, 'Pipe leak repair', 'Maintenance', 'QuickFix Plumbing', 1),
('2024-02-18', 5000, 'Painting', 'Repair', 'ColorWorld', 3),
('2024-03-25', 2500, 'Gardening service', 'Maintenance', 'GreenLeaf Co.', 5),
('2024-04-05', 1000, 'Security Camera Repair', 'Repair', 'SecureTech', 6),
('2024-05-08', 3500, 'Deep cleaning', 'Maintenance', 'CleanPro Services', 8),
('2024-06-02', 1200, 'AC servicing', 'Maintenance', 'CoolBreeze', 9),
('2024-06-25', 1800, 'Painting corridor', 'Repair', 'PaintEasy', 10),
('2024-07-12', 4500, 'Roof leak repair', 'Repair', 'SkyRoof Solutions', 5),
('2024-07-20', 2200, 'Plumbing issue fix', 'Maintenance', 'QuickFix Plumbing', 1),
('2024-08-01', 3000, 'Wall repair', 'Repair', 'BuildStrong', 3);

-- ---------- MAINTENANCE REQUEST ----------
INSERT INTO MaintenanceRequest (Date, Status, Description, Priority, Type, PropertyID, TenantID) VALUES
('2024-01-12', 'Open', 'Water leakage in bathroom', 'High', 'Plumbing', 1, 1),
('2024-02-10', 'Closed', 'AC not cooling', 'Medium', 'Electrical', 3, 2),
('2024-03-05', 'In Progress', 'Broken kitchen shelf', 'Low', 'Carpentry', 5, 3),
('2024-04-12', 'Open', 'Lift malfunctioning', 'Critical', 'Electrical', 6, 4),
('2024-05-01', 'Closed', 'Clogged drain', 'Medium', 'Plumbing', 8, 5),
('2024-05-10', 'Open', 'Cracked window glass', 'Low', 'Other', 9, 6),
('2024-06-05', 'Open', 'Fan not working', 'Low', 'Electrical', 10, 7),
('2024-06-15', 'In Progress', 'Balcony railing loose', 'Medium', 'Carpentry', 5, 8),
('2024-07-02', 'Closed', 'AC filter cleaning', 'Low', 'Electrical', 1, 9),
('2024-07-20', 'Open', 'Sink blockage', 'High', 'Plumbing', 6, 10);

-- ---------- SALE AGREEMENT ----------
INSERT INTO SaleAgreement (Date, Amount, Conditions, PropertyID, OwnerID, BuyerID) VALUES
('2024-01-25', 9500000, 'Includes furniture', 2, 2, 1),
('2024-02-28', 8700000, 'Immediate transfer', 4, 4, 2),
('2024-03-15', 7800000, 'Payment in 2 installments', 7, 7, 3),
('2024-03-30', 10500000, 'Full payment upfront', 10, 10, 4),
('2024-04-10', 9000000, 'Furniture included', 5, 5, 5),
('2024-05-05', 8900000, 'Ownership transfer after 30 days', 6, 6, 6),
('2024-05-20', 9300000, 'Includes parking', 3, 3, 7),
('2024-06-15', 9700000, 'Immediate sale', 8, 8, 8),
('2024-07-10', 9100000, 'No broker fee', 9, 9, 9),
('2024-08-01', 10200000, 'Includes warranty on fittings', 1, 1, 10);