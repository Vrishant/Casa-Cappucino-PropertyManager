DELIMITER //

-- 🧱 (1a) Prevent Overlapping Contracts for the Same Property
CREATE TRIGGER trg_no_overlapping_contracts
BEFORE INSERT ON Contracts
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM Contracts
    WHERE PropertyID = NEW.PropertyID
      AND (
           (NEW.StartDate BETWEEN StartDate AND EndDate)
        OR (NEW.EndDate BETWEEN StartDate AND EndDate)
        OR (StartDate BETWEEN NEW.StartDate AND NEW.EndDate)
        OR (EndDate BETWEEN NEW.StartDate AND NEW.EndDate)
      )
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Overlapping contract exists for this property';
  END IF;
END;
//


-- 🧑‍🔧 (1d) Auto-close Maintenance Requests When Contract Ends
CREATE TRIGGER trg_close_maintenance_on_contract_end
AFTER UPDATE ON Contracts
FOR EACH ROW
BEGIN
  IF NEW.EndDate < CURRENT_DATE() THEN
    UPDATE MaintenanceRequest
    SET Status = 'Closed'
    WHERE PropertyID = NEW.PropertyID
      AND TenantID = NEW.TenantID
      AND Status <> 'Closed';
  END IF;
END;
//


-- 🏡 (1e) Automatically Update Property Status on Contract Insert/Delete
CREATE TRIGGER trg_update_property_status_on_contract
AFTER INSERT ON Contracts
FOR EACH ROW
BEGIN
  UPDATE Property
  SET Status = 'Rented'
  WHERE PropertyID = NEW.PropertyID;
END;
//

CREATE TRIGGER trg_update_property_status_on_contract_delete
AFTER DELETE ON Contracts
FOR EACH ROW
BEGIN
  UPDATE Property
  SET Status = 'Vacant'
  WHERE PropertyID = OLD.PropertyID;
END;
//


-- ✅ Integrity Trigger 1: Contract StartDate < EndDate
CREATE TRIGGER trg_contracts_date_check
BEFORE INSERT ON Contracts
FOR EACH ROW
BEGIN
    IF NEW.StartDate >= NEW.EndDate THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Contract StartDate must be earlier than EndDate';
    END IF;
END;
//

CREATE TRIGGER trg_contracts_date_update
BEFORE UPDATE ON Contracts
FOR EACH ROW
BEGIN
    IF NEW.StartDate >= NEW.EndDate THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Contract StartDate must be earlier than EndDate';
    END IF;
END;
//


-- ✅ Integrity Trigger 2: Tenant DOB should be realistic (between 1940 and today)
CREATE TRIGGER trg_tenant_dob_check
BEFORE INSERT ON Tenant
FOR EACH ROW
BEGIN
    IF NEW.DOB > CURRENT_DATE OR YEAR(NEW.DOB) < 1940 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tenant DOB must be between 1940 and current date';
    END IF;
END;
//

DELIMITER ;