import { HttpError } from "../../middleware/error.middleware";

interface Coordinates {
  lat: number;
  lng: number;
}

export interface RecommendationInput {
  origin: Coordinates;
  destination: Coordinates;
}

function readCoordinates(value: unknown, label: string): Coordinates {
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    throw new HttpError(400, `${label} must be an object with lat and lng`);
  }
  const obj = value as Record<string, unknown>;
  const lat = obj.lat;
  const lng = obj.lng;
  if (
    typeof lat !== "number" ||
    !Number.isFinite(lat) ||
    lat < -90 ||
    lat > 90
  ) {
    throw new HttpError(400, `${label}.lat must be a number between -90 and 90`);
  }
  if (
    typeof lng !== "number" ||
    !Number.isFinite(lng) ||
    lng < -180 ||
    lng > 180
  ) {
    throw new HttpError(
      400,
      `${label}.lng must be a number between -180 and 180`
    );
  }
  return { lat, lng };
}

export function parseRecommendationInput(body: unknown): RecommendationInput {
  if (typeof body !== "object" || body === null || Array.isArray(body)) {
    throw new HttpError(400, "Request body must be a JSON object");
  }
  const fields = body as Record<string, unknown>;
  return {
    origin: readCoordinates(fields.origin, "origin"),
    destination: readCoordinates(fields.destination, "destination"),
  };
}
