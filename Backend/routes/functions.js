import express from "express";
import pool from "../db.js";

const router = express.Router();

/**
 * Utility endpoint to call DB functions dynamically
 * Example frontend call: /api/functions/run?name=GetContractDuration&param=3
 */
router.get("/run", async (req, res) => {
  const { name, param } = req.query;

  if (!name) return res.status(400).json({ error: "Function name required" });

  try {
    const [rows] = await pool.query(`SELECT ${name}(?) AS result`, [param]);
    res.json(rows[0]);
  } catch (err) {
    console.error("Function run error:", err);
    res.status(500).json({ error: `Error executing ${name}: ${err.message}` });
  }
});

/**
 * Optional: Endpoint to list available functions (static list)
 */
router.get("/", (req, res) => {
  const functions = [
    { name: "GetContractDuration", paramLabel: "Contract ID" },
    { name: "CalculateTotalRent", paramLabel: "Property ID" },
    { name: "GetPropertyOwnerName", paramLabel: "Property ID" },
    { name: "GetPendingMaintenanceCount", paramLabel: "Property ID" },
    // { name: "GetContractMonthlyRent", paramLabel: "Contract ID" },
    { name: "GetPropertyMonthlyIncome", paramLabel: "Property ID" },
  ];
  res.json(functions);
});

export default router;
