import express from "express";
import pool from "../db.js";

const router = express.Router();

/**
 * ✅ List of stored procedures (schema-aligned)
 */
router.get("/", (req, res) => {
  const procedures = [
    {
      name: "AddNewOwner",
      description: "Add a new owner record to the Owner table.",
      params: [
        { name: "Name", type: "text" },
        { name: "PhoneNo", type: "text" },
        { name: "Email", type: "email" },
        { name: "DOB", type: "date" },
      ],
    },
    {
      name: "RecordRentPayment",
      description: "Record a rent payment for a tenant's contract.",
      params: [
        { name: "ContractID", type: "number" },
        { name: "TenantID", type: "number" },
        { name: "Amount", type: "number" },
        { name: "PaymentDate", type: "date" },
        { name: "PaymentMethod", type: "text" },
        { name: "Status", type: "text" },
      ],
    },
    {
      name: "GenerateContractSummary",
      description: "View full details of a specific contract.",
      params: [
        { name: "ContractID", type: "number" },
      ],
    },
    {
      name: "ListPropertyMaintenance",
      description: "List open or pending maintenance requests for a property.",
      params: [
        { name: "PropertyID", type: "number" },
      ],
    },
    {
      name: "TransferPropertyOwnership",
      description: "Transfer ownership of a property and log the sale in SaleAgreement.",
      params: [
        { name: "PropertyID", type: "number" },
        { name: "NewOwnerID", type: "number" },
        { name: "BuyerID", type: "number" },
        { name: "Amount", type: "number" },
        { name: "Conditions", type: "text" },
      ],
    },
  ];

  res.json(procedures);
});

/**
 * 🚀 Execute any stored procedure dynamically
 */
router.post("/run", async (req, res) => {
  const { name, params } = req.body;

  if (!name) return res.status(400).json({ error: "Procedure name required" });

  try {
    const placeholders = params && params.length ? params.map(() => "?").join(",") : "";
    const [rows] = await pool.query(`CALL ${name}(${placeholders})`, params);

    res.json({
      message: `Procedure ${name} executed successfully`,
      result: rows,
    });
  } catch (err) {
    console.error("Procedure run error:", err);
    res.status(500).json({
      error: `Error executing ${name}: ${err.message}`,
    });
  }
});

export default router;
