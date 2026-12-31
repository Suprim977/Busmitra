import type { HydratedDocument } from "mongoose";
import { HttpError } from "../../middleware/error.middleware";
import { UserModel } from "../auth/user.model";
import { BusModel, type Bus, type BusDocument } from "./bus.model";
import {
  BusStopModel,
  type BusStop,
  type BusStopDocument,
} from "./busStop.model";
import { RouteModel, type Route, type RouteDocument } from "./route.model";

// ---- What the API returns ----

function toPublicStop(stop: BusStopDocument) {
  const [lng, lat] = stop.location.coordinates;
  return {
    id: stop.id as string,
    name: stop.name,
    lat,
    lng,
    verificationStatus: stop.verificationStatus,
    osmId: stop.osmId ?? null,
  };
}

/** Adds each stop's name and position, using one query for all routes. */
async function toPublicRoutes(routes: RouteDocument[]) {
  const stopIds = routes.flatMap((route) => route.stops.map((s) => s.stopId));
  const stops = await BusStopModel.find({ _id: { $in: stopIds } });
  const stopsById = new Map(stops.map((s) => [s.id as string, toPublicStop(s)]));

  return routes.map((route) => ({
    id: route.id as string,
    code: route.code,
    name: route.name,
    direction: route.direction,
    verificationStatus: route.verificationStatus,
    stops: route.stops.flatMap((routeStop) => {
      const stop = stopsById.get(routeStop.stopId.toString());
      if (!stop) return [];
      return {
        sequence: routeStop.sequence,
        distanceFromStartM: routeStop.distanceFromStartM,
        travelTimeFromPrevSec: routeStop.travelTimeFromPrevSec,
        stop,
      };
    }),
  }));
}

/** Leaves out the assigned driver, because GET /buses is public. */
function toPublicBus(bus: BusDocument) {
  return {
    id: bus.id as string,
    busNumber: bus.busNumber,
    status: bus.status,
    capacity: bus.capacity ?? null,
    defaultRouteId: bus.defaultRouteId?.toString() ?? null,
  };
}

function toAdminBus(bus: BusDocument) {
  return {
    ...toPublicBus(bus),
    assignedDriverId: bus.assignedDriverId?.toString() ?? null,
  };
}

// ---- Public reads ----

export async function listStops() {
  return (await BusStopModel.find().sort("name")).map(toPublicStop);
}

/** Closest first. */
export async function findNearbyStops(near: {
  lat: number;
  lng: number;
  radius: number;
}) {
  const stops = await BusStopModel.find({
    location: {
      $near: {
        $geometry: { type: "Point", coordinates: [near.lng, near.lat] },
        $maxDistance: near.radius,
      },
    },
  });
  return stops.map(toPublicStop);
}

export async function listRoutes() {
  return toPublicRoutes(await RouteModel.find().sort("code"));
}

export async function getRoute(id: string) {
  const route = found(await RouteModel.findById(id), "Route");
  return (await toPublicRoutes([route]))[0];
}

export async function listBuses() {
  return (await BusModel.find().sort("busNumber")).map(toPublicBus);
}

// ---- Admin writes ----

function found<T>(document: T, label: string): NonNullable<T> {
  if (!document) {
    throw new HttpError(404, `${label} not found`);
  }
  return document;
}

/** Saves, turning a broken unique rule into a readable 409. */
async function saveUnique<T>(
  document: HydratedDocument<T>,
  message: string
): Promise<void> {
  try {
    await document.save();
  } catch (error) {
    if (error instanceof Error && "code" in error && error.code === 11000) {
      throw new HttpError(409, message);
    }
    throw error;
  }
}

async function checkStopsExist(route: Route): Promise<void> {
  const ids = [...new Set(route.stops.map((stop) => stop.stopId.toString()))];
  const count = await BusStopModel.countDocuments({ _id: { $in: ids } });
  if (count !== ids.length) {
    throw new HttpError(400, "stops contains a stopId that does not exist");
  }
}

async function checkBusReferences(bus: Bus): Promise<void> {
  const { defaultRouteId, assignedDriverId } = bus;
  if (defaultRouteId && !(await RouteModel.exists({ _id: defaultRouteId }))) {
    throw new HttpError(400, "defaultRouteId does not match a route");
  }
  if (
    assignedDriverId &&
    !(await UserModel.exists({ _id: assignedDriverId, role: "driver" }))
  ) {
    throw new HttpError(400, "assignedDriverId does not match a driver");
  }
}

// Updates replace the whole record: optional fields left out are cleared.

export async function createStop(input: BusStop) {
  return toPublicStop(await BusStopModel.create(input));
}

export async function updateStop(id: string, input: BusStop) {
  const stop = found(await BusStopModel.findById(id), "Stop");
  await stop.set(input).save();
  return toPublicStop(stop);
}

async function saveRoute(route: RouteDocument, input: Route) {
  await checkStopsExist(input);
  await saveUnique(route.set(input), "Route code is already used");
  return (await toPublicRoutes([route]))[0];
}

export async function createRoute(input: Route) {
  return saveRoute(new RouteModel(), input);
}

export async function updateRoute(id: string, input: Route) {
  return saveRoute(found(await RouteModel.findById(id), "Route"), input);
}

async function saveBus(bus: BusDocument, input: Bus) {
  await checkBusReferences(input);
  await saveUnique(bus.set(input), "Bus number is already used");
  return toAdminBus(bus);
}

export async function createBus(input: Bus) {
  return saveBus(new BusModel(), input);
}

export async function updateBus(id: string, input: Bus) {
  return saveBus(found(await BusModel.findById(id), "Bus"), input);
}
