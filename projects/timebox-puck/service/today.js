// Timebox Puck — V1 service stub.
//
// Serves a HARDCODED schedule for GET /today -- no Google Calendar
// OAuth, no LLM call. That's intentionally V3 work (see the Timebox
// Cube build spec). This stub exists so the firmware has something
// real to poll against right now.
//
// The schedule is generated relative to the CURRENT time (not fixed
// clock times) so that whenever you boot the puck, there's always a
// "current" block to see -- a fixed 09:00-10:30 block is useless for
// testing at 3pm.
//
// Run: node today.js
// No npm install needed -- built-in `http` module only.

const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = 3000;

const config = JSON.parse(
  fs.readFileSync(path.join(__dirname, "config.json"), "utf8")
);
const cat = config.categories;

function hhmm(date) {
  const h = String(date.getHours()).padStart(2, "0");
  const m = String(date.getMinutes()).padStart(2, "0");
  return `${h}:${m}`;
}

// Builds today's block list starting 20 minutes before "now" (rounded
// down to the nearest 5 minutes), so there's always a current block
// regardless of when you start the server.
function buildTodaySchedule() {
  const now = new Date();
  const start = new Date(now);
  start.setMinutes(Math.floor(start.getMinutes() / 5) * 5 - 20, 0, 0);

  const plan = [
    { key: "deep_work", minutes: 45 },
    { key: "calls", minutes: 30 },
    { key: "admin", minutes: 20 },
    { key: "clarabel", minutes: 60 },
    { key: "health", minutes: 30 },
    { key: "deep_work", minutes: 45 },
  ];

  const blocks = [];
  let cursor = new Date(start);
  for (const step of plan) {
    const blockStart = new Date(cursor);
    const blockEnd = new Date(cursor.getTime() + step.minutes * 60 * 1000);
    blocks.push({
      start: hhmm(blockStart),
      end: hhmm(blockEnd),
      label: cat[step.key].label,
      color: cat[step.key].color,
    });
    cursor = blockEnd;
  }
  return blocks;
}

const server = http.createServer((req, res) => {
  if (req.method === "GET" && req.url === "/today") {
    const blocks = buildTodaySchedule();
    const body = JSON.stringify(blocks);
    res.writeHead(200, {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
    });
    res.end(body);
    console.log(`[today] served ${blocks.length} blocks at ${new Date().toISOString()}`);
    return;
  }

  res.writeHead(404, { "Content-Type": "text/plain" });
  res.end("not found -- try GET /today");
});

server.listen(PORT, () => {
  console.log(`Timebox Puck service (V1 stub) listening on :${PORT}`);
  console.log(`GET http://localhost:${PORT}/today`);
  console.log("Sample response:", JSON.stringify(buildTodaySchedule(), null, 2));
});
