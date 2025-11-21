import express from "express";
import pool from "../db.js";

const router = express.Router();

// Get all properties
router.get("/", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM property");
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Get property by ID
router.get("/:id", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM property WHERE PropertyID = ?", [req.params.id]);
    res.json(rows[0] || null);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Create new property
router.post("/", async (req, res) => {
  const { PropertyID, Name, City, Country, State, Street, SqFeet, OwnerID, Type, Status, Facilities } = req.body;
  try {
    const [result] = await pool.query(
      `INSERT INTO property (PropertyID, Name, City, Country, State, Street, SqFeet, OwnerID, Type, Status, Facilities)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [PropertyID, Name, City, Country, State, Street, SqFeet, OwnerID, Type, Status, Facilities]
    );
    res.status(201).json({ message: "Property added", insertId: result.insertId });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Update property
router.put("/:id", async (req, res) => {
  const updates = req.body;
  const fields = Object.keys(updates);
  if (!fields.length) return res.status(400).json({ error: "No fields to update" });
  const setClause = fields.map(f => `${f} = ?`).join(", ");
  const values = fields.map(f => updates[f]);
  values.push(req.params.id);
  try {
    const [result] = await pool.query(`UPDATE property SET ${setClause} WHERE PropertyID = ?`, values);
    res.json({ message: "Property updated", affectedRows: result.affectedRows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Delete property
router.delete("/:id", async (req, res) => {
  try {
    const [result] = await pool.query("DELETE FROM property WHERE PropertyID = ?", [req.params.id]);
    res.json({ message: "Property deleted", affectedRows: result.affectedRows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

export default router;
