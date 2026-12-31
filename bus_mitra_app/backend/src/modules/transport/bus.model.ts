import { Schema, model, type HydratedDocument, type Types } from "mongoose";

export const BUS_STATUSES = ["inService", "outOfService"] as const;
export type BusStatus = (typeof BUS_STATUSES)[number];

export interface Bus {
  busNumber: string;
  status: BusStatus;
  capacity?: number;
  defaultRouteId?: Types.ObjectId;
  assignedDriverId?: Types.ObjectId;
}

export type BusDocument = HydratedDocument<Bus>;

const busSchema = new Schema<Bus>(
  {
    busNumber: { type: String, required: true, unique: true, trim: true },
    status: { type: String, enum: BUS_STATUSES, default: "inService" },
    capacity: { type: Number, min: 1 },
    defaultRouteId: { type: Schema.Types.ObjectId, ref: "Route" },
    assignedDriverId: { type: Schema.Types.ObjectId, ref: "User" },
  },
  { timestamps: true }
);

export const BusModel = model<Bus>("Bus", busSchema);
