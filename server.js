require('dotenv').config();
const mysql = require('mysql2/promise');
const { Client } = require('pg');
const mongoose = require('mongoose');
const express = require("express");
const os = require("node:os");
const path = require("node:path");

const app = express();
const port = process.env.PORT || 3000;
const publicDirectory = path.join(__dirname, "public");

app.disable("x-powered-by");

app.get("/api/system", (_request, response) => {
  response.json({
    hostname: os.hostname(),
    platform: os.platform(),
    uptime: os.uptime(),
    nodeVersion: process.version,
    timestamp: new Date().toISOString(),
  });
});

app.use(express.static(publicDirectory));

app.listen(port, () => {
  console.log(`Cloud status dashboard is listening on port ${port}`);
});
app.get('/health', async (req, res) => {
  const services = { mysql: 'DOWN', postgresql: 'DOWN', mongodb: 'DOWN' };

  try {
    const conn = await mysql.createConnection({
  host: process.env.MYSQL_HOST || '127.0.0.1',
  port: Number(process.env.MYSQL_PORT || 3306),
  user: process.env.MYSQL_USER,
  password: process.env.MYSQL_PASSWORD,
  database: process.env.MYSQL_DATABASE,
  connectTimeout: 2000,
  allowPublicKeyRetrieval: true,
});
    await conn.query('SELECT 1');
    await conn.end();
    services.mysql = 'UP';
  } catch (_) {}

  try {
    const client = new Client({
      host: process.env.POSTGRES_HOST || '127.0.0.1',
      port: Number(process.env.POSTGRES_PORT || 5432),
      user: process.env.POSTGRES_USER,
      password: process.env.POSTGRES_PASSWORD,
      database: process.env.POSTGRES_DB,
      connectionTimeoutMillis: 2000,
    });
    await client.connect();
    await client.query('SELECT 1');
    await client.end();
    services.postgresql = 'UP';
  } catch (_) {}

  try {
    const conn = await mongoose
      .createConnection(process.env.MONGODB_URI, { serverSelectionTimeoutMS: 2000 })
      .asPromise();
    await conn.close();
    services.mongodb = 'UP';
  } catch (_) {}

  const allUp = Object.values(services).every((s) => s === 'UP');
  res.status(allUp ? 200 : 503).json({
    status: allUp ? 'UP' : 'DEGRADED',
    services,
  });
});