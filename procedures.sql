-- =====================================================
-- 🏡 DBMS Project: Stored Procedures (Updated for Final Schema)
-- =====================================================
-- Tables Used:
--  Buyer, Tenant, Owner, Property, Contracts, RentPayments,
--  MaintenanceRequest, SaleAgreement, PropertyExpenses
-- =====================================================

-- DELIMITER //

-- -- 👤 1️⃣ AddNewTenant
-- -- Adds a new tenant record into Tenant table.
-- DROP PROCEDURE IF EXISTS AddNewTenant;
-- CREATE PROCEDURE AddNewTenant(
--     IN p_Name VARCHAR(100),
--     IN p_PhoneNo VARCHAR(15),
--     IN p_Email VARCHAR(100),
--     IN p_DOB DATE
-- )
-- BEGIN
--     INSERT INTO Tenant (Name, PhoneNo, Email, DOB)
--     VALUES (p_Name, p_PhoneNo, p_Email, p_DOB);
-- END;
-- //
DELIMITER //

DROP PROCEDURE IF EXISTS AddNewOwner;
CREATE PROCEDURE AddNewOwner(
    IN p_Name VARCHAR(100),
    IN p_PhoneNo VARCHAR(15),
    IN p_Email VARCHAR(100),
    IN p_DOB DATE
)
BEGIN
    INSERT INTO Owner (Name, PhoneNo, Email, DOB)
    VALUES (p_Name, p_PhoneNo, p_Email, p_DOB);
END;
//


-- 💰 2️⃣ RecordRentPayment
-- Records a rent payment for an existing contract.
DROP PROCEDURE IF EXISTS RecordRentPayment;
CREATE PROCEDURE RecordRentPayment(
    IN p_ContractID INT,
    IN p_TenantID INT,
    IN p_Amount DECIMAL(10,2),
    IN p_PaymentDate DATE,
    IN p_PaymentMethod VARCHAR(50),
    IN p_Status VARCHAR(20)
)
BEGIN
    IF p_Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be greater than 0';
    ELSE
        INSERT INTO RentPayments (ContractID, TenantID, Amount, Date, PaymentMethod, Status)
        VALUES (p_ContractID, p_TenantID, p_Amount, p_PaymentDate, p_PaymentMethod, p_Status);
    END IF;
END;
//


-- 📄 3️⃣ GenerateContractSummary
-- Returns contract, property, and tenant details for a given contract.
DROP PROCEDURE IF EXISTS GenerateContractSummary;
CREATE PROCEDURE GenerateContractSummary(IN p_ContractID INT)
BEGIN
    SELECT 
        c.ContractID,
        c.Type AS ContractType,
        c.Amount,
        c.SecurityDeposit,
        c.StartDate,
        c.EndDate,
        c.LateFeePolicy,
        c.MaxOccupants,
        c.NoticePeriod,
        c.Conditions,
        p.Name AS PropertyName,
        CONCAT(p.Street, ', ', p.City, ', ', p.State, ', ', p.Country) AS PropertyAddress,
        t.Name AS TenantName,
        t.Email AS TenantEmail,
        t.PhoneNo AS TenantPhone
    FROM Contracts c
    JOIN Property p ON c.PropertyID = p.PropertyID
    JOIN Tenant t ON c.TenantID = t.TenantID
    WHERE c.ContractID = p_ContractID;
END;
//


-- 🔧 4️⃣ ListPropertyMaintenance
-- Lists open or pending maintenance requests for a property.
DROP PROCEDURE IF EXISTS ListPropertyMaintenance;
CREATE PROCEDURE ListPropertyMaintenance(IN p_PropertyID INT)
BEGIN
    SELECT 
        mr.RequestID,
        mr.Date,
        mr.Description,
        mr.Priority,
        mr.Status,
        mr.Type AS RequestType,
        t.Name AS TenantName
    FROM MaintenanceRequest mr
    JOIN Tenant t ON mr.TenantID = t.TenantID
    WHERE mr.PropertyID = p_PropertyID
      AND mr.Status <> 'Closed'
    ORDER BY mr.Date DESC;
END;
//

DELIMITER ;

🏠 5️⃣ TransferPropertyOwnership
Transfers ownership of a property to a new owner and logs it in SaleAgreement.
DROP PROCEDURE IF EXISTS TransferPropertyOwnership;
DELIMITER //
CREATE PROCEDURE TransferPropertyOwnership(
    IN p_PropertyID INT,
    IN p_NewOwnerID INT,
    IN p_BuyerID INT,
    IN p_Amount DECIMAL(12,2),
    IN p_Conditions TEXT
)
BEGIN
    DECLARE oldOwner INT;

    -- 1️⃣ Get current owner of the property
    SELECT OwnerID INTO oldOwner
    FROM Property
    WHERE PropertyID = p_PropertyID;

    -- 2️⃣ Integrity & existence checks
    IF oldOwner IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Property does not exist';
    ELSEIF oldOwner = p_NewOwnerID THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'New owner cannot be the same as the current owner';
    ELSEIF NOT EXISTS (SELECT 1 FROM Owner WHERE OwnerID = p_NewOwnerID) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'New owner does not exist in Owner table';
    ELSEIF NOT EXISTS (SELECT 1 FROM Buyer WHERE BuyerID = p_BuyerID) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Buyer does not exist in Buyer table';
    ELSE
        -- 3️⃣ Update property ownership to new owner
        UPDATE Property
        SET OwnerID = p_NewOwnerID
        WHERE PropertyID = p_PropertyID;

        -- 4️⃣ Insert a SaleAgreement record
        INSERT INTO SaleAgreement (PropertyID, OwnerID, BuyerID, Amount, Conditions, Date)
        VALUES (p_PropertyID, oldOwner, p_BuyerID, p_Amount, p_Conditions, CURRENT_DATE);
    END IF;
END;
//

DELIMITER ;

-- -- =====================================================
-- -- ✅ Usage Examples
-- -- =====================================================
-- -- CALL AddNewTenant('Aarav Mehta', '9876543210', 'aarav@example.com', '1998-04-15');
-- -- CALL RecordRentPayment(2, 3, 15000.00, '2025-10-01', 'UPI', 'Paid');
-- -- CALL GenerateContractSummary(3);
-- -- CALL ListPropertyMaintenance(5);
-- -- CALL TransferPropertyOwnership(4, 2, 7, 5500000.00, 'Full payment confirmed');
-- -- =====================================================


