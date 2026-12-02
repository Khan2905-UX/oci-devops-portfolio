const refreshIntervalMs = 10_000;
const refreshStatus = document.querySelector("#refresh-status");
const headerTime = document.querySelector("#header-time");
const lastUpdated = document.querySelector("#last-updated");
const serverStatus = document.querySelector("#server-status");
const serverFootnote = document.querySelector("#server-footnote");

function formatUptime(totalSeconds) {
  const seconds = Math.floor(totalSeconds);
  const days = Math.floor(seconds / 86_400);
  const hours = Math.floor((seconds % 86_400) / 3_600);
  const minutes = Math.floor((seconds % 3_600) / 60);
  const remainingSeconds = seconds % 60;

  if (days > 0) {
    return `${days}d ${hours}h ${minutes}m`;
  }
  if (hours > 0) {
    return `${hours}h ${minutes}m`;
  }
  if (minutes > 0) {
    return `${minutes}m ${remainingSeconds}s`;
  }
  return `${remainingSeconds}s`;
}

function formatTime(date) {
  return new Intl.DateTimeFormat(undefined, {
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    timeZone: "UTC",
    timeZoneName: "short",
  }).format(date);
}

function setOfflineState() {
  document.body.classList.add("is-offline");
  serverStatus.textContent = "Unavailable";
  serverFootnote.textContent = "Unable to reach the system API";
  refreshStatus.textContent = "Connection lost · retrying";
}

async function loadSystemStatus() {
  try {
    const response = await fetch("/api/system", {
      headers: { Accept: "application/json" },
      cache: "no-store",
    });
    if (!response.ok) {
      throw new Error(`System API returned HTTP ${response.status}`);
    }

    const system = await response.json();
    if (
      typeof system.hostname !== "string" ||
      typeof system.platform !== "string" ||
      typeof system.nodeVersion !== "string" ||
      typeof system.uptime !== "number" ||
      typeof system.timestamp !== "string"
    ) {
      throw new Error("System API returned an invalid response");
    }

    document.body.classList.remove("is-offline");
    serverStatus.textContent = "Operational";
    serverFootnote.textContent = "System API responding normally";
    document.querySelector("#hostname").textContent = system.hostname;
    document.querySelector("#uptime").textContent = formatUptime(system.uptime);
    document.querySelector("#node-version").textContent = system.nodeVersion;
    document.querySelector("#platform").textContent = `Node.js · ${system.platform}`;

    const updateDate = new Date(system.timestamp);
    if (Number.isNaN(updateDate.getTime())) {
      throw new Error("System API returned an invalid timestamp");
    }
    lastUpdated.dateTime = updateDate.toISOString();
    lastUpdated.textContent = formatTime(updateDate);
    headerTime.textContent = formatTime(new Date());
    refreshStatus.textContent = "Auto-refreshing every 10 seconds";
  } catch (error) {
    console.error("Unable to load system status:", error);
    setOfflineState();
  }
}

loadSystemStatus();
window.setInterval(loadSystemStatus, refreshIntervalMs);
