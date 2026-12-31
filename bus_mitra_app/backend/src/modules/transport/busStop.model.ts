import { Schema, model, type HydratedDocument } from "mongoose";

export const VERIFICATION_STATUSES = ["verified", "unverified"] as const;
export type VerificationStatus = (typeof VERIFICATION_STATUSES)[number];

export interface BusStop {
  name: string;
  /** GeoJSON order is [longitude, latitude]. */
  location: { type: "Point"; coordinates: [number, number] };
  verificationStatus: VerificationStatus;
  osmId?: string;
}

export type BusStopDocument = HydratedDocument<BusStop>;

const busStopSchema = new Schema<BusStop>(
  {
    name: { type: String, required: true, trim: true },
    location: {
      type: { type: String, enum: ["Point"], required: true },
      coordinates: { type: [Number], required: true },
    },
    verificationStatus: {
      type: String,
      enum: VERIFICATION_STATUSES,
      default: "unverified",
    },
    osmId: { type: String, trim: true },
  },
  { timestamps: true }
);

// Needed by the $near query in /stops/nearby.
busStopSchema.index({ location: "2dsphere" });

export const BusStopModel = model<BusStop>("BusStop", busStopSchema);
