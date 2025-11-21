import express from "express";
import pool from "../db.js";

const router = express.Router();

// Get all rent payments
router.get("/", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM rentpayments");
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Create rent payment
router.post("/", async (req, res) => {
  const { PaymentID, ContractID, TenantID, Date, Amount, PaymentMethod, Status } = req.body;
  try {
    const [result] = await pool.query(
      `INSERT INTO rentpayments (PaymentID, ContractID, TenantID, Date, Amount, PaymentMethod, Status)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [PaymentID, ContractID, TenantID, Date, Amount, PaymentMethod, Status]
    );
    res.status(201).json({ message: "Payment added", insertId: result.insertId });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Aggregate: Total rent by tenant
router.get("/summary/total-by-tenant", async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT TenantID, SUM(Amount) AS TotalRent
      FROM rentpayments
      GROUP BY TenantID
    `);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;
