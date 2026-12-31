import { Types } from "mongoose";
import { HttpError } from "../../middleware/error.middleware";
import { BusModel } from "../transport/bus.model";
import { TripModel } from "./trip.model";

function toId(value: string): Types.ObjectId {
  return new Types.ObjectId(value);
}

export async function getAssignedBus(driverId: string) {
  const bus = await BusModel.findOne({ assignedDriverId: toId(driverId) })
    .populate("defaultRouteId")
    .lean();
  if (!bus) {
    throw new HttpError(404, "No bus is assigned to you");
  }

  const activeTrip = await TripModel.findOne({
    driverId: toId(driverId),
    status: "active",
  }).lean();

  return {
    bus: {
      id: bus._id,
      busNumber: bus.busNumber,
      status: bus.status,
      capacity: bus.capacity ?? null,
      defaultRouteId: bus.defaultRouteId ?? null,
    },
    activeTrip: activeTrip
      ? {
          id: activeTrip._id,
          busId: activeTrip.busId,
          routeId: activeTrip.routeId,
          status: activeTrip.status,
          startedAt: activeTrip.startedAt,
        }
      : null,
  };
}

export async function startTrip(driverId: string) {
  const bus = await BusModel.findOne({ assignedDriverId: toId(driverId) }).lean();
  if (!bus) {
    throw new HttpError(404, "No bus is assigned to you");
  }
  if (!bus.defaultRouteId) {
    throw new HttpError(400, "Your bus has no default route assigned");
  }

  const existing = await TripModel.findOne({
    driverId: toId(driverId),
    status: "active",
  });
  if (existing) {
    throw new HttpError(409, "You already have an active trip");
  }

  const trip = await TripModel.create({
    busId: bus._id,
    routeId: bus.defaultRouteId,
    driverId: toId(driverId),
    status: "active",
    startedAt: new Date(),
  });

  return {
    id: trip._id,
    busId: trip.busId,
    routeId: trip.routeId,
    status: trip.status,
    startedAt: trip.startedAt,
  };
}

export async function endTrip(driverId: string) {
  const trip = await TripModel.findOneAndUpdate(
    { driverId: toId(driverId), status: "active" },
    { status: "completed", endedAt: new Date() },
    { returnDocument: "after" }
  );
  if (!trip) {
    throw new HttpError(404, "You have no active trip to end");
  }
  return {
    id: trip._id,
    busId: trip.busId,
    routeId: trip.routeId,
    status: trip.status,
    startedAt: trip.startedAt,
    endedAt: trip.endedAt,
  };
}
