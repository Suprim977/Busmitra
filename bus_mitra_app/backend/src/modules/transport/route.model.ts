import { Schema, model, type HydratedDocument, type Types } from "mongoose";
import {
  VERIFICATION_STATUSES,
  type VerificationStatus,
} from "./busStop.model";

export const DIRECTIONS = ["outbound", "inbound"] as const;
export type Direction = (typeof DIRECTIONS)[number];

export interface RouteStop {
  stopId: Types.ObjectId;
  sequence: number;
  distanceFromStartM: number;
  travelTimeFromPrevSec: number;
}

/** One direction of travel. The way back is a separate route. */
export interface Route {
  code: string;
  name: string;
  direction: Direction;
  verificationStatus: VerificationStatus;
  stops: RouteStop[];
}

export type RouteDocument = HydratedDocument<Route>;

const routeStopSchema = new Schema<RouteStop>(
  {
    stopId: { type: Schema.Types.ObjectId, ref: "BusStop", required: true },
    sequence: { type: Number, required: true, min: 1 },
    distanceFromStartM: { type: Number, required: true, min: 0 },
    travelTimeFromPrevSec: { type: Number, required: true, min: 0 },
  },
  { _id: false }
);

const routeSchema = new Schema<Route>(
  {
    code: { type: String, required: true, unique: true, trim: true },
    name: { type: String, required: true, trim: true },
    direction: { type: String, enum: DIRECTIONS, required: true },
    verificationStatus: {
      type: String,
      enum: VERIFICATION_STATUSES,
      default: "unverified",
    },
    stops: { type: [routeStopSchema], required: true },
  },
  { timestamps: true }
);

export const RouteModel = model<Route>("Route", routeSchema);
