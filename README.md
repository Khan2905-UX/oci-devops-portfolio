# Cloud Infrastructure Status Dashboard

A lightweight Node.js and Express dashboard that displays live host information and illustrative service status cards.

## Requirements

- Node.js 18.11 or newer
- npm

## Run locally

```sh
npm install
npm run dev
```

For a production-style start, use `npm start`. The app listens on `process.env.PORT` when set and otherwise uses port `3000`.

Open [http://localhost:3000](http://localhost:3000) to view the dashboard. The server provides `GET /api/system` with the host name, platform, operating-system uptime in seconds, Node.js version, and current server timestamp.

The Web Server, MySQL, PostgreSQL, and MongoDB cards are placeholders; their displayed statuses do not perform live service health checks.
