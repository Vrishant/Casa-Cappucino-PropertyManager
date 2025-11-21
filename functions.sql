-- =====================================================
-- 🏡 DBMS Project: Utility Functions Script (Fixed + Safe)
-- =====================================================
-- Includes:
-- 1️⃣ GetContractDuration(contractID)
-- 2️⃣ CalculateTotalRent(propertyID)
-- 3️⃣ GetPropertyOwnerName(propertyID)
-- 4️⃣ GetPendingMaintenanceCount(propertyID)
-- 5️⃣ GetContractMonthlyRent(contractID)
-- =====================================================

DELIMITER //

-- 🧮 1️⃣ Function: GetContractDuration(contractID)
-- Returns the duration (in days) between StartDate and EndDate for a contract
DROP FUNCTION IF EXISTS GetContractDuration;
CREATE FUNCTION GetContractDuration(contractID INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE duration INT;

    SELECT DATEDIFF(EndDate, StartDate)
    INTO duration
    FROM Contracts
    WHERE ContractID = contractID
    LIMIT 1;

    RETURN duration;
END;
//


-- 💰 2️⃣ Function: CalculateTotalRent(propertyID)
-- Calculates total rent collected for a given property
DROP FUNCTION IF EXISTS CalculateTotalRent;
CREATE FUNCTION CalculateTotalRent(propertyID INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);

    SELECT IFNULL(SUM(Amount), 0)
    INTO total
    FROM RentPayments
    WHERE PropertyID = propertyID;

    RETURN total;
END;
//


-- 🏠 3️⃣ Function: GetPropertyOwnerName(propertyID)
-- Returns the owner's full name for a given property
DROP FUNCTION IF EXISTS GetPropertyOwnerName;
CREATE FUNCTION GetPropertyOwnerName(propertyID INT)
RETURNS VARCHAR(100)
DETERMINISTIC
BEGIN
    DECLARE ownerName VARCHAR(100);

    SELECT name
    INTO ownerName
    FROM Owner
    WHERE OwnerID = (
        SELECT OwnerID FROM Property WHERE PropertyID = propertyID LIMIT 1
    )
    LIMIT 1;

    RETURN ownerName;
END;
//


-- 🔧 4️⃣ Function: GetPendingMaintenanceCount(propertyID)
-- Returns the number of open (non-closed) maintenance requests for a property
DROP FUNCTION IF EXISTS GetPendingMaintenanceCount;
CREATE FUNCTION GetPendingMaintenanceCount(propertyID INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE countOpen INT;

    SELECT COUNT(*)
    INTO countOpen
    FROM MaintenanceRequest
    WHERE PropertyID = propertyID
      AND Status <> 'Closed';

    RETURN countOpen;
END;
//

DELIMITER //

-- 💰 6️⃣ Function: GetPropertyMonthlyIncome(propertyID)
-- Returns the total monthly rent income for a given property
CREATE FUNCTION GetPropertyMonthlyIncome(propertyID INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE totalMonthlyIncome DECIMAL(10,2);

    -- Sum up monthly rent for all active contracts for the property
    SELECT IFNULL(SUM(Amount), 0)
    INTO totalMonthlyIncome
    FROM Contracts
    WHERE PropertyID = propertyID;

    RETURN totalMonthlyIncome;
END;
//

DELIMITER ;

-- =====================================================
-- ✅ Usage Examples (for quick testing)
-- =====================================================
-- SELECT GetContractDuration(3) AS ContractLengthDays;
-- SELECT CalculateTotalRent(5) AS TotalRentForProperty;
-- SELECT GetPropertyOwnerName(4) AS OwnerName;
-- SELECT GetPendingMaintenanceCount(3) AS OpenMaintenanceRequests;
-- SELECT GetContractMonthlyRent(1) AS MonthlyRentAmount;
-- =====================================================
