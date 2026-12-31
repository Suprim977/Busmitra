// Fills the database with the pilot corridor: Ratnapark to Koteshwor.
// Run from the backend folder: npx tsx scripts/seed.ts
//
// WARNING: this deletes everything in buses, busstops, routes and
// livelocations. Users are kept.
import bcrypt from "bcrypt";
import mongoose from "mongoose";
import { connectDatabase } from "../src/config/database";
import { UserModel } from "../src/modules/auth/user.model";
import { BusModel } from "../src/modules/transport/bus.model";
import { BusStopModel } from "../src/modules/transport/busStop.model";
import { LiveLocationModel } from "../src/modules/transport/live-location.model";
import { RouteModel, type Direction } from "../src/modules/transport/route.model";

const DRIVER_EMAIL = "driver1@busmitra.test";
const SALT_ROUNDS = 10;
const MIN_PASSWORD_LENGTH = 8;

/** Assumed average bus speed (15 km/h), used only for placeholder times. */
const AVERAGE_SPEED_MPS = 15 / 3.6;

// PLACEHOLDER COORDINATES. These are rough estimates, not surveyed positions,
// and the stop list itself is unconfirmed. Check every stop in the field before
// marking it "verified". In reality, each side of the road may also need its
// own stop; here both directions share one.
const STOPS = [
  { name: "Ratnapark", lat: 27.705, lng: 85.315 },
  { name: "Tundikhel", lat: 27.702, lng: 85.3155 },
  { name: "Shahid Gate", lat: 27.6988, lng: 85.3158 },
  { name: "Bhadrakali", lat: 27.6985, lng: 85.318 },
  { name: "Singha Durbar", lat: 27.697, lng: 85.3205 },
  { name: "Maitighar", lat: 27.6945, lng: 85.321 },
  { name: "Babarmahal", lat: 27.6922, lng: 85.3245 },
  { name: "Bijulibazar", lat: 27.6905, lng: 85.3285 },
  { name: "BICC", lat: 27.6893, lng: 85.3315 },
  { name: "New Baneshwor", lat: 27.6882, lng: 85.335 },
  { name: "Minbhawan", lat: 27.687, lng: 85.3385 },
  { name: "Shantinagar", lat: 27.6865, lng: 85.3425 },
  { name: "Tinkune", lat: 27.6858, lng: 85.348 },
  { name: "Mahadevsthan", lat: 27.682, lng: 85.349 },
  { name: "Koteshwor", lat: 27.678, lng: 85.349 },
];

type SeedStop = (typeof STOPS)[number] & { id: mongoose.Types.ObjectId };

/** Straight-line metres, so real road distances are somewhat longer. */
function distanceM(a: SeedStop, b: SeedStop): number {
  const toRadians = (degrees: number) => (degrees * Math.PI) / 180;
  const dLat = toRadians(b.lat - a.lat);
  const dLng = toRadians(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRadians(a.lat)) *
      Math.cos(toRadians(b.lat)) *
      Math.sin(dLng / 2) ** 2;
  return 2 * 6371000 * Math.asin(Math.sqrt(h));
}

function buildRoute(
  code: string,
  name: string,
  direction: Direction,
  stops: SeedStop[]
) {
  let distanceFromStart = 0;
  return {
    code,
    name,
    direction,
    verificationStatus: "unverified" as const,
    stops: stops.map((stop, index) => {
      const leg = index === 0 ? 0 : distanceM(stops[index - 1], stop);
      distanceFromStart += leg;
      return {
        stopId: stop.id,
        sequence: index + 1,
        distanceFromStartM: Math.round(distanceFromStart),
        travelTimeFromPrevSec: Math.round(leg / AVERAGE_SPEED_MPS),
      };
    }),
  };
}

async function seed(): Promise<void> {
  // Checked first, so a missing password never leaves the data half cleared.
  const password = process.env.SEED_DRIVER_PASSWORD;
  if (!password) {
    throw new Error("SEED_DRIVER_PASSWORD is missing. Set it in backend/.env.");
  }
  if (password.length < MIN_PASSWORD_LENGTH) {
    throw new Error(
      `SEED_DRIVER_PASSWORD must be at least ${MIN_PASSWORD_LENGTH} characters.`
    );
  }

  await connectDatabase();
  console.log(`Seeding database "${mongoose.connection.name}"`);

  // Wait for the unique and 2dsphere indexes.
  const models = [BusModel, BusStopModel, RouteModel, LiveLocationModel];
  await Promise.all(models.map((item) => item.init()));

  await BusModel.deleteMany();
  await BusStopModel.deleteMany();
  await RouteModel.deleteMany();
  await LiveLocationModel.deleteMany();

  const stops: SeedStop[] = STOPS.map((stop) => ({
    ...stop,
    id: new mongoose.Types.ObjectId(),
  }));
  await BusStopModel.insertMany(
    stops.map((stop) => ({
      _id: stop.id,
      name: stop.name,
      location: { type: "Point", coordinates: [stop.lng, stop.lat] },
      verificationStatus: "unverified",
    }))
  );

  const [outbound, inbound] = await RouteModel.insertMany([
    buildRoute("R1-OUT", "Ratnapark to Koteshwor", "outbound", stops),
    buildRoute("R1-IN", "Koteshwor to Ratnapark", "inbound", [
      ...stops,
    ].reverse()),
  ]);

  // Users are not cleared, so update the driver if it already exists.
  const driver = await UserModel.findOneAndUpdate(
    { email: DRIVER_EMAIL },
    {
      fullName: "Test Driver",
      passwordHash: await bcrypt.hash(password, SALT_ROUNDS),
      role: "driver",
      isActive: true,
    },
    { upsert: true, returnDocument: "after" }
  );

  await BusModel.insertMany([
    {
      busNumber: "TEST-BUS-1",
      capacity: 35,
      defaultRouteId: outbound._id,
      assignedDriverId: driver._id,
    },
    { busNumber: "TEST-BUS-2", capacity: 35, defaultRouteId: inbound._id },
  ]);

  console.log(`Added ${stops.length} stops, 2 routes, 2 buses`);
  console.log(`Driver login email: ${DRIVER_EMAIL}`);
}

seed()
  .catch((error: Error) => {
    console.error(`Seed failed: ${error.message}`);
    process.exitCode = 1;
  })
  .finally(() => mongoose.disconnect());
