// // server.js - Express app entrypoint
// const express = require('express');
// const cors = require('cors');
// const dotenv = require('dotenv');

// dotenv.config();
// const app = express();
// app.use(cors());
// app.use(express.json()); // parse JSON bodies

// // routes
// const propertiesRouter = require('./routes/properties');
// const tenantsRouter = require('./routes/tenants');
// const contractsRouter = require('./routes/contracts');
// const rentpaymentsRouter = require('./routes/rentpayments');

// app.use('/api/properties', propertiesRouter);
// app.use('/api/tenants', tenantsRouter);
// app.use('/api/contracts', contractsRouter);
// app.use('/api/rentpayments', rentpaymentsRouter);

// const PORT = process.env.PORT || 5001;
// app.listen(PORT, () => {
//   console.log(`Server running on port ${PORT}`);
// });

// server.js - Express app entrypoint
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import pool from "./db.js";
import propertiesRouter from "./routes/properties.js";
import tenantsRouter from "./routes/tenants.js";
import tablesRouter from "./routes/tables.js";
import functionsRouter from "./routes/functions.js";
import proceduresRouter from "./routes/procedures.js";

dotenv.config();
const app = express();

app.use(cors());
app.use(express.json());

// ✅ Health check
app.get("/", (req, res) => {
  res.send("RealEstate API is running...");
});

// ✅ Verify DB connection
app.get("/api/dbcheck", async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT NOW() AS currentTime");
    res.json({ success: true, db_time: rows[0].current_time });
  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, message: "Database connection failed" });
  }
});

// ✅ Routes
app.use("/api/properties", propertiesRouter);
app.use("/api/tenants", tenantsRouter);
app.use("/api/tables", tablesRouter);
app.use("/api/functions", functionsRouter);
app.use("/api/procedures", proceduresRouter);

// ✅ Start server
const PORT = process.env.PORT || 5001;
const server = app.listen(PORT, () => {
  console.log(`✅ Server running on http://localhost:${PORT}`);
});

// 🛑 Handle "address already in use" gracefully
server.on("error", (err) => {
  if (err.code === "EADDRINUSE") {
    console.error(`❌ Port ${PORT} already in use. Try another port.`);
    process.exit(1);
  } else {
    throw err;
  }
});
