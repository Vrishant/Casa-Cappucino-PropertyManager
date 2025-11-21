import express from "express";
import pool from "../db.js";

const router = express.Router();

// Get all contracts with joins
router.get("/", async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT c.*, p.Name AS PropertyName, t.Name AS TenantName
      FROM contracts c
      LEFT JOIN property p ON c.PropertyID = p.PropertyID
      LEFT JOIN tenant t ON c.TenantID = t.TenantID
    `);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Create contract
router.post("/", async (req, res) => {
  const {
    ContractID, PropertyID, TenantID, StartDate, EndDate,
    Amount, SecurityDeposit, Type, LateFeePolicy, MaxOccupants, NoticePeriod, Conditions
  } = req.body;

  try {
    const [result] = await pool.query(
      `INSERT INTO contracts (ContractID, PropertyID, TenantID, StartDate, EndDate,
        Amount, SecurityDeposit, Type, LateFeePolicy, MaxOccupants, NoticePeriod, Conditions)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [ContractID, PropertyID, TenantID, StartDate, EndDate, Amount,
       SecurityDeposit, Type, LateFeePolicy, MaxOccupants, NoticePeriod, Conditions]
    );
    res.status(201).json({ message: "Contract added", insertId: result.insertId });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update contract
router.put("/:id", async (req, res) => {
  const updates = req.body;
  const fields = Object.keys(updates);
  if (!fields.length) return res.status(400).json({ error: "No fields to update" });
  const setClause = fields.map(f => `${f} = ?`).join(", ");
  const values = fields.map(f => updates[f]);
  values.push(req.params.id);
  try {
    const [result] = await pool.query(`UPDATE contracts SET ${setClause} WHERE ContractID = ?`, values);
    res.json({ message: "Contract updated", affectedRows: result.affectedRows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Delete contract
router.delete("/:id", async (req, res) => {
  try {
    const [result] = await pool.query("DELETE FROM contracts WHERE ContractID = ?", [req.params.id]);
    res.json({ message: "Contract deleted", affectedRows: result.affectedRows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;
