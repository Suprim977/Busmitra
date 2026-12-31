import { Schema, model, type HydratedDocument, type Types } from "mongoose";

export const TRIP_STATUSES = ["active", "completed"] as const;
export type TripStatus = (typeof TRIP_STATUSES)[number];

export interface Trip {
  busId: Types.ObjectId;
  routeId: Types.ObjectId;
  driverId: Types.ObjectId;
  status: TripStatus;
  startedAt: Date;
  endedAt?: Date;
}

export type TripDocument = HydratedDocument<Trip>;

const tripSchema = new Schema<Trip>(
  {
    busId: { type: Schema.Types.ObjectId, ref: "Bus", required: true },
    routeId: { type: Schema.Types.ObjectId, ref: "Route", required: true },
    driverId: { type: Schema.Types.ObjectId, ref: "User", required: true },
    status: { type: String, enum: TRIP_STATUSES, required: true },
    startedAt: { type: Date, required: true },
    endedAt: { type: Date },
  },
  { timestamps: true }
);

tripSchema.index({ driverId: 1, status: 1 });

export const TripModel = model<Trip>("Trip", tripSchema);
