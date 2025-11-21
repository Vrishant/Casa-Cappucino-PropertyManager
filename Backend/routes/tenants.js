import express from "express";
import pool from "../db.js";

const router = express.Router();

// Get all tenants
router.get("/", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM tenant");
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Create tenant
router.post("/", async (req, res) => {
  const { TenantID, Name, Email, PhoneNo, DOB } = req.body;
  try {
    const [result] = await pool.query(
      "INSERT INTO tenant (TenantID, Name, Email, PhoneNo, DOB) VALUES (?, ?, ?, ?, ?)",
      [TenantID, Name, Email, PhoneNo, DOB]
    );
    res.status(201).json({ message: "Tenant added", insertId: result.insertId });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update tenant
router.put("/:id", async (req, res) => {
  const updates = req.body;
  const fields = Object.keys(updates);
  if (!fields.length) return res.status(400).json({ error: "No fields to update" });
  const setClause = fields.map(f => `${f} = ?`).join(", ");
  const values = fields.map(f => updates[f]);
  values.push(req.params.id);
  try {
    const [result] = await pool.query(`UPDATE tenant SET ${setClause} WHERE TenantID = ?`, values);
    res.json({ message: "Tenant updated", affectedRows: result.affectedRows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Delete tenant
router.delete("/:id", async (req, res) => {
  try {
    const [result] = await pool.query("DELETE FROM tenant WHERE TenantID = ?", [req.params.id]);
    res.json({ message: "Tenant deleted", affectedRows: result.affectedRows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;
