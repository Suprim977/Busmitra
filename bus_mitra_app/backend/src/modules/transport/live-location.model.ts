import { Schema, model, type Types } from "mongoose";

/** The latest position of each bus. Used from Phase 8 (live tracking). */
export interface LiveLocation {
  busId: Types.ObjectId;
  lat: number;
  lng: number;
  recordedAt: Date;
  /** Metres. */
  accuracy?: number;
}

const liveLocationSchema = new Schema<LiveLocation>({
  busId: {
    type: Schema.Types.ObjectId,
    ref: "Bus",
    required: true,
    unique: true,
  },
  lat: { type: Number, required: true, min: -90, max: 90 },
  lng: { type: Number, required: true, min: -180, max: 180 },
  recordedAt: { type: Date, required: true },
  accuracy: { type: Number, min: 0 },
});

export const LiveLocationModel = model<LiveLocation>(
  "LiveLocation",
  liveLocationSchema
);
