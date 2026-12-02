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
