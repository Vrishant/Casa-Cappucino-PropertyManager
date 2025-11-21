import express from "express";
import pool from "../db.js";

const router = express.Router();

// Get all table names and row counts
router.get("/", async (req, res) => {
  try {
    const [tables] = await pool.query("SHOW TABLES");
    const tableKey = Object.keys(tables[0])[0]; // e.g. "Tables_in_realestate_db"

    const results = [];
    for (const row of tables) {
      const tableName = row[tableKey];
      const [countResult] = await pool.query(`SELECT COUNT(*) AS count FROM \`${tableName}\``);
      results.push({ name: tableName, count: countResult[0].count });
    }
    res.json(results);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// Get data for a specific table (limit 50 rows)
router.get("/:name", async (req, res) => {
  try {
    const table = req.params.name;
    const [rows] = await pool.query(`SELECT * FROM \`${table}\` LIMIT 50`);
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: `Failed to fetch table ${req.params.name}` });
  }
});

export default router;
