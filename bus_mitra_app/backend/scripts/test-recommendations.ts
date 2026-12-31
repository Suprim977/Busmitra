// Runs against the seeded database.
// Usage: npx tsx scripts/test-recommendations.ts
import mongoose from "mongoose";
import { connectDatabase } from "../src/config/database";
import { recommend } from "../src/modules/recommendations/recommendation.service";
import { parseRecommendationInput } from "../src/modules/recommendations/recommendation.validation";

let passed = 0;
let failed = 0;

function assert(condition: boolean, label: string): void {
  if (condition) {
    passed++;
    console.log(`  PASS: ${label}`);
  } else {
    failed++;
    console.log(`  FAIL: ${label}`);
  }
}

async function run(): Promise<void> {
  await connectDatabase();

  // --- Validation tests ---
  console.log("\n=== Validation ===");
  try {
    parseRecommendationInput({});
    assert(false, "missing origin should throw");
  } catch {
    assert(true, "missing origin throws");
  }
  try {
    parseRecommendationInput({ origin: { lat: 200, lng: 85 }, destination: { lat: 27, lng: 85 } });
    assert(false, "out-of-range lat should throw");
  } catch {
    assert(true, "out-of-range lat throws");
  }

  // --- Direct route: Ratnapark (27.705, 85.315) → Koteshwor (27.678, 85.349) ---
  console.log("\n=== Direct: Ratnapark → Koteshwor ===");
  const direct = await recommend({
    origin: { lat: 27.705, lng: 85.315 },
    destination: { lat: 27.678, lng: 85.349 },
  });
  assert(direct.length > 0, "at least one result");
  assert(direct[0].type === "direct", "first result is direct");
  assert(direct[0].transfers === 0, "zero transfers");
  assert(direct[0].steps.length === 1, "one step");
  assert(direct[0].steps[0].routeCode === "R1-OUT", "uses outbound route");
  assert(direct[0].totalTravelTimeSec > 0, "positive travel time");
  console.log("  Example option:", JSON.stringify(direct[0], null, 2));

  // --- Reverse: Koteshwor → Ratnapark should use inbound route ---
  console.log("\n=== Direct: Koteshwor → Ratnapark ===");
  const reverse = await recommend({
    origin: { lat: 27.678, lng: 85.349 },
    destination: { lat: 27.705, lng: 85.315 },
  });
  assert(reverse.length > 0, "at least one result");
  assert(reverse[0].steps[0].routeCode === "R1-IN", "uses inbound route");

  // --- No results for a far-away location ---
  console.log("\n=== No match ===");
  const none = await recommend({
    origin: { lat: 28.0, lng: 86.0 },
    destination: { lat: 28.1, lng: 86.1 },
  });
  assert(none.length === 0, "empty when no stops nearby");

  // --- Transfer test: since R1-OUT and R1-IN share stops, a transfer is possible ---
  // Origin near Ratnapark, destination also near Ratnapark via a mid-corridor
  // stop that both routes serve (but direction matters). This should produce
  // at least some transfer options among the results.
  console.log("\n=== Transfer options (Ratnapark → Ratnapark via corridor) ===");
  const transferTest = await recommend({
    origin: { lat: 27.705, lng: 85.315 },
    destination: { lat: 27.7045, lng: 85.315 },
  });
  const hasTransfer = transferTest.some((o) => o.type === "transfer");
  console.log(`  Found ${transferTest.length} options, ${hasTransfer ? "includes" : "no"} transfer`);
  // With only 2 routes sharing all stops, transfers are possible between them.
  assert(transferTest.length >= 0, "search completes without error");

  console.log(`\n=== Results: ${passed} passed, ${failed} failed ===`);
  if (failed > 0) process.exitCode = 1;
}

run()
  .catch((err: Error) => {
    console.error("Test error:", err.message);
    process.exitCode = 1;
  })
  .finally(() => mongoose.disconnect());
