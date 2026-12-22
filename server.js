require("dotenv").config();
const crypto = require("node:crypto");
const os = require("node:os");
const path = require("node:path");
const express = require("express");
const mysql = require("mysql2/promise");
const { Client } = require("pg");
const mongoose = require("mongoose");

const app = express();
const port = process.env.PORT || 3000;
const publicDirectory = path.join(__dirname, "public");

app.disable("x-powered-by");

function requireApiKey(req, res, next) {
  const expectedKey = process.env.API_KEY;
  if (!expectedKey) {
    return res.status(503).json({
      error: "Service Unavailable",
      message: "API key authentication is not configured on this server.",
    });
  }

  const providedKey = req.get("x-api-key");
  if (!providedKey) {
    return res.status(401).json({
      error: "Unauthorized",
      message: "Missing required x-api-key header.",
    });
  }

  const providedBuf = Buffer.from(providedKey, "utf8");
  const expectedBuf = Buffer.from(expectedKey, "utf8");
  const isValid =
    providedBuf.length === expectedBuf.length &&
    crypto.timingSafeEqual(providedBuf, expectedBuf);

  if (!isValid) {
    return res.status(403).json({
      error: "Forbidden",
      message: "Invalid API key.",
    });
  }

  return next();
}

app.get("/api/system", (_request, response) => {
  response.json({
    hostname: os.hostname(),
    platform: os.platform(),
    uptime: os.uptime(),
    nodeVersion: process.version,
    timestamp: new Date().toISOString(),
  });
});

app.get("/api/profile", requireApiKey, (_req, res) => {
  res.json({
    name: "Khant (Khan2905-UX)",
    role: "Cloud & DevOps Engineer",
    location: "Malaysia",
    environment: process.env.NODE_ENV || "development",
    links: {
      github: "https://github.com/Khan2905-UX",
      repository: "https://github.com/Khan2905-UX/oci-devops-portfolio",
      dockerHub: "https://hub.docker.com/r/nazher92/oci-devops-portfolio",
    },
    skills: [
      "Terraform (IaC)",
      "Oracle Cloud Infrastructure (OCI)",
      "Docker & Docker Compose",
      "GitHub Actions CI/CD",
      "Cloudflare DNS",
      "Linux & Bastion ProxyJump Security",
      "MySQL / PostgreSQL / MongoDB Backup & DR",
    ],
    featuredProject: {
      name: "InfraWatch 3-Tier OCI Cloud Platform",
      resourcesManaged: 31,
      architecture: "Public LB + Bastion -> Private App -> Private Data (NSG Chained)",
      drVerified: true,
    },
    timestamp: new Date().toISOString(),
  });
});

app.get("/health", async (_req, res) => {
  const services = { mysql: "DOWN", postgresql: "DOWN", mongodb: "DOWN" };

  try {
    const conn = await mysql.createConnection({
      host: process.env.MYSQL_HOST || "127.0.0.1",
      port: Number(process.env.MYSQL_PORT || 3306),
      user: process.env.MYSQL_USER,
      password: process.env.MYSQL_PASSWORD,
      database: process.env.MYSQL_DATABASE,
      connectTimeout: 2000,
      allowPublicKeyRetrieval: true,
    });
    await conn.query("SELECT 1");
    await conn.end();
    services.mysql = "UP";
  } catch (_) {}

  try {
    const client = new Client({
      host: process.env.POSTGRES_HOST || "127.0.0.1",
      port: Number(process.env.POSTGRES_PORT || 5432),
      user: process.env.POSTGRES_USER,
      password: process.env.POSTGRES_PASSWORD,
      database: process.env.POSTGRES_DB,
      connectionTimeoutMillis: 2000,
    });
    await client.connect();
    await client.query("SELECT 1");
    await client.end();
    services.postgresql = "UP";
  } catch (_) {}

  try {
    const conn = await mongoose
      .createConnection(process.env.MONGODB_URI, { serverSelectionTimeoutMS: 2000 })
      .asPromise();
    await conn.close();
    services.mongodb = "UP";
  } catch (_) {}

  const allUp = Object.values(services).every((s) => s === "UP");
  res.status(allUp ? 200 : 503).json({
    status: allUp ? "UP" : "DEGRADED",
    services,
  });
});

app.use(express.static(publicDirectory));

app.listen(port, () => {
  console.log(`Cloud status dashboard is listening on port ${port}`);
});
