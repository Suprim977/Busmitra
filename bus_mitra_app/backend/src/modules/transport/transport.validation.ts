import { isObjectIdOrHexString, Types } from "mongoose";
import { HttpError } from "../../middleware/error.middleware";
import { BUS_STATUSES, type Bus } from "./bus.model";
import { VERIFICATION_STATUSES, type BusStop } from "./busStop.model";
import { DIRECTIONS, type Route, type RouteStop } from "./route.model";

const DEFAULT_RADIUS_M = 300;
const MAX_RADIUS_M = 5000;

type Fields = Record<string, unknown>;
interface Range {
  min: number;
  max?: number;
  integer?: boolean;
}

const LATITUDE: Range = { min: -90, max: 90 };
const LONGITUDE: Range = { min: -180, max: 180 };

function readObject(value: unknown, label: string): Fields {
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    throw new HttpError(400, `${label} must be a JSON object`);
  }
  return value as Fields;
}

function readText(fields: Fields, key: string): string {
  const value = fields[key];
  if (typeof value !== "string" || !value.trim()) {
    throw new HttpError(400, `${key} is required and must be text`);
  }
  return value.trim();
}

function readNumber(fields: Fields, key: string, range: Range): number {
  const { min, max = Infinity, integer = false } = range;
  const value = fields[key];
  if (
    typeof value !== "number" ||
    !Number.isFinite(value) ||
    value < min ||
    value > max ||
    (integer && !Number.isInteger(value))
  ) {
    const kind = integer ? "a whole number" : "a number";
    const limits =
      max === Infinity ? `of at least ${min}` : `between ${min} and ${max}`;
    throw new HttpError(400, `${key} must be ${kind} ${limits}`);
  }
  return value;
}

function readChoice<T extends string>(
  fields: Fields,
  key: string,
  choices: readonly T[]
): T {
  const choice = choices.find((item) => item === fields[key]);
  if (!choice) {
    throw new HttpError(400, `${key} must be one of: ${choices.join(", ")}`);
  }
  return choice;
}

function readId(fields: Fields, key: string): Types.ObjectId {
  return new Types.ObjectId(parseId(fields[key], key));
}

/** Returns undefined if the field was left out, otherwise reads it. */
function optional<T>(fields: Fields, key: string, read: () => T): T | undefined {
  return fields[key] == null ? undefined : read();
}

export function parseId(value: unknown, label = "id"): string {
  if (typeof value !== "string" || !isObjectIdOrHexString(value)) {
    throw new HttpError(400, `${label} is not a valid id`);
  }
  return value;
}

export function parseNearbyQuery(query: Fields) {
  // Query values arrive as text. Anything that is not a number stays invalid.
  const toNumber = (value: unknown) =>
    typeof value === "string" && value.trim() ? Number(value) : value;
  const fields: Fields = {
    lat: toNumber(query.lat),
    lng: toNumber(query.lng),
    radius: toNumber(query.radius ?? String(DEFAULT_RADIUS_M)),
  };
  return {
    lat: readNumber(fields, "lat", LATITUDE),
    lng: readNumber(fields, "lng", LONGITUDE),
    radius: readNumber(fields, "radius", { min: 1, max: MAX_RADIUS_M }),
  };
}

export function parseStop(body: unknown): BusStop {
  const fields = readObject(body, "Request body");
  const lat = readNumber(fields, "lat", LATITUDE);
  const lng = readNumber(fields, "lng", LONGITUDE);
  return {
    name: readText(fields, "name"),
    location: { type: "Point", coordinates: [lng, lat] },
    verificationStatus:
      optional(fields, "verificationStatus", () =>
        readChoice(fields, "verificationStatus", VERIFICATION_STATUSES)
      ) ?? "unverified",
    osmId: optional(fields, "osmId", () => readText(fields, "osmId")),
  };
}

function parseRouteStops(value: unknown): RouteStop[] {
  if (!Array.isArray(value) || value.length < 2) {
    throw new HttpError(400, "stops must list at least 2 stops");
  }
  const stops = value.map((item) => {
    const fields = readObject(item, "Each stop");
    return {
      stopId: readId(fields, "stopId"),
      sequence: readNumber(fields, "sequence", { min: 1, integer: true }),
      distanceFromStartM: readNumber(fields, "distanceFromStartM", { min: 0 }),
      travelTimeFromPrevSec: readNumber(fields, "travelTimeFromPrevSec", {
        min: 0,
      }),
    };
  });
  stops.sort((a, b) => a.sequence - b.sequence);

  stops.forEach((stop, index) => {
    if (stop.sequence !== index + 1) {
      throw new HttpError(400, "Stop sequences must be 1, 2, 3 with no gaps");
    }
    if (
      index > 0 &&
      stop.distanceFromStartM < stops[index - 1].distanceFromStartM
    ) {
      throw new HttpError(400, "distanceFromStartM must not decrease");
    }
  });
  return stops;
}

export function parseRoute(body: unknown): Route {
  const fields = readObject(body, "Request body");
  return {
    code: readText(fields, "code"),
    name: readText(fields, "name"),
    direction: readChoice(fields, "direction", DIRECTIONS),
    verificationStatus:
      optional(fields, "verificationStatus", () =>
        readChoice(fields, "verificationStatus", VERIFICATION_STATUSES)
      ) ?? "unverified",
    stops: parseRouteStops(fields.stops),
  };
}

export function parseBus(body: unknown): Bus {
  const fields = readObject(body, "Request body");
  return {
    busNumber: readText(fields, "busNumber"),
    status:
      optional(fields, "status", () =>
        readChoice(fields, "status", BUS_STATUSES)
      ) ?? "inService",
    capacity: optional(fields, "capacity", () =>
      readNumber(fields, "capacity", { min: 1, integer: true })
    ),
    defaultRouteId: optional(fields, "defaultRouteId", () =>
      readId(fields, "defaultRouteId")
    ),
    assignedDriverId: optional(fields, "assignedDriverId", () =>
      readId(fields, "assignedDriverId")
    ),
  };
}
