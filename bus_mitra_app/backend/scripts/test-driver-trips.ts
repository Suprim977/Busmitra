// Test driver trip endpoints against the running server.
// Run from the backend folder: npx tsx scripts/test-driver-trips.ts
// Requires the server to be running and the database seeded.
import "dotenv/config";

const BASE = "http://localhost:5000/api/v1";

async function json(url: string, opts: RequestInit = {}) {
  const res = await fetch(url, {
    headers: { "Content-Type": "application/json", ...opts.headers as Record<string,string> },
    ...opts,
  });
  const body = await res.json() as Record<string, unknown>;
  return { status: res.status, body };
}

async function run() {
  const password = process.env.SEED_DRIVER_PASSWORD;
  if (!password) throw new Error("SEED_DRIVER_PASSWORD not set");

  console.log("=== Login as driver ===");
  const login = await json(`${BASE}/auth/login`, {
    method: "POST",
    body: JSON.stringify({ email: "driver1@busmitra.test", password }),
  });
  console.log("Status:", login.status);
  const token = (login.body.data as Record<string,unknown>)?.token as string;
  if (!token) { console.error("No token!", login.body); return; }
  const auth = { Authorization: `Bearer ${token}` };

  console.log("\n=== GET /driver/assigned-bus ===");
  const bus = await json(`${BASE}/driver/assigned-bus`, { headers: auth });
  console.log("Status:", bus.status);
  console.log(JSON.stringify(bus.body, null, 2));

  console.log("\n=== POST /driver/trips/start ===");
  const start = await json(`${BASE}/driver/trips/start`, { method: "POST", headers: auth, body: "{}" });
  console.log("Status:", start.status);
  console.log(JSON.stringify(start.body, null, 2));

  console.log("\n=== POST /driver/trips/start (again, expect 409) ===");
  const dup = await json(`${BASE}/driver/trips/start`, { method: "POST", headers: auth, body: "{}" });
  console.log("Status:", dup.status, "(expected 409)");
  console.log(JSON.stringify(dup.body, null, 2));

  console.log("\n=== POST /driver/trips/end ===");
  const end = await json(`${BASE}/driver/trips/end`, { method: "POST", headers: auth, body: "{}" });
  console.log("Status:", end.status);
  console.log(JSON.stringify(end.body, null, 2));

  console.log("\n=== Passenger tries /driver/trips/start (expect 403) ===");
  await json(`${BASE}/auth/register`, {
    method: "POST",
    body: JSON.stringify({ fullName: "Test Passenger", email: "test1@example.com", password: "password123" }),
  });
  const pLogin = await json(`${BASE}/auth/login`, {
    method: "POST",
    body: JSON.stringify({ email: "test1@example.com", password: "password123" }),
  });
  const pToken = (pLogin.body.data as Record<string,unknown>)?.token as string;
  if (pToken) {
    const pStart = await json(`${BASE}/driver/trips/start`, {
      method: "POST",
      headers: { Authorization: `Bearer ${pToken}` },
      body: "{}",
    });
    console.log("Status:", pStart.status, "(expected 403)");
    console.log(JSON.stringify(pStart.body, null, 2));
  } else {
    console.log("Could not log in passenger:", pLogin.body);
  }

  console.log("\n=== All tests complete ===");
}

run().catch((e: Error) => console.error(e.message));
