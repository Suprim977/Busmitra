import { BusStopModel, type BusStopDocument } from "../transport/busStop.model";
import { RouteModel, type RouteDocument } from "../transport/route.model";
import type { RecommendationInput } from "./recommendation.validation";

const NEARBY_RADIUS_M = 500;
const TRANSFER_PENALTY_SEC = 300;
const MAX_RESULTS = 5;

interface LatLng {
  lat: number;
  lng: number;
}

interface Step {
  routeCode: string;
  boardStop: string;
  alightStop: string;
  travelTimeSec: number;
}

export interface RecommendationOption {
  type: "direct" | "transfer";
  totalTravelTimeSec: number;
  walkingDistanceM: number;
  transfers: number;
  steps: Step[];
}

function haversineM(a: LatLng, b: LatLng): number {
  const toRad = (d: number) => (d * Math.PI) / 180;
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * 6371000 * Math.asin(Math.sqrt(h));
}

function stopLatLng(stop: BusStopDocument): LatLng {
  return { lat: stop.location.coordinates[1], lng: stop.location.coordinates[0] };
}

function travelTimeBetween(
  route: RouteDocument,
  boardIdx: number,
  alightIdx: number
): number {
  let time = 0;
  for (let i = boardIdx + 1; i <= alightIdx; i++) {
    time += route.stops[i].travelTimeFromPrevSec;
  }
  return time;
}

export async function recommend(
  input: RecommendationInput
): Promise<RecommendationOption[]> {
  const [allStops, allRoutes] = await Promise.all([
    BusStopModel.find().lean(),
    RouteModel.find().lean(),
  ]);

  const stopMap = new Map(
    allStops.map((s) => [s._id.toString(), s])
  );

  // Find boarding stops near origin and alighting stops near destination.
  const boardingStops = new Map<string, number>(); // stopId -> walkM from origin
  const alightingStops = new Map<string, number>(); // stopId -> walkM to destination
  for (const stop of allStops) {
    const loc = { lat: stop.location.coordinates[1], lng: stop.location.coordinates[0] };
    const dOrigin = haversineM(input.origin, loc);
    if (dOrigin <= NEARBY_RADIUS_M) {
      boardingStops.set(stop._id.toString(), dOrigin);
    }
    const dDest = haversineM(input.destination, loc);
    if (dDest <= NEARBY_RADIUS_M) {
      alightingStops.set(stop._id.toString(), dDest);
    }
  }

  const options: RecommendationOption[] = [];

  // Build an index: stopId -> list of { route, index in route.stops }
  const stopRouteIndex = new Map<string, { route: RouteDocument; idx: number }[]>();
  for (const route of allRoutes as unknown as RouteDocument[]) {
    for (let i = 0; i < route.stops.length; i++) {
      const sid = route.stops[i].stopId.toString();
      let list = stopRouteIndex.get(sid);
      if (!list) {
        list = [];
        stopRouteIndex.set(sid, list);
      }
      list.push({ route, idx: i });
    }
  }

  // Direct options.
  for (const route of allRoutes as unknown as RouteDocument[]) {
    for (let bi = 0; bi < route.stops.length; bi++) {
      const boardSid = route.stops[bi].stopId.toString();
      const walkBoard = boardingStops.get(boardSid);
      if (walkBoard === undefined) continue;

      for (let ai = bi + 1; ai < route.stops.length; ai++) {
        const alightSid = route.stops[ai].stopId.toString();
        const walkAlight = alightingStops.get(alightSid);
        if (walkAlight === undefined) continue;

        const rideSec = travelTimeBetween(route, bi, ai);
        const walkM = walkBoard + walkAlight;
        const boardStop = stopMap.get(boardSid);
        const alightStop = stopMap.get(alightSid);
        options.push({
          type: "direct",
          totalTravelTimeSec: rideSec,
          walkingDistanceM: Math.round(walkM),
          transfers: 0,
          steps: [
            {
              routeCode: route.code,
              boardStop: boardStop?.name ?? boardSid,
              alightStop: alightStop?.name ?? alightSid,
              travelTimeSec: rideSec,
            },
          ],
        });
      }
    }
  }

  // One-transfer options.
  for (const routeA of allRoutes as unknown as RouteDocument[]) {
    for (let bi = 0; bi < routeA.stops.length; bi++) {
      const boardSid = routeA.stops[bi].stopId.toString();
      const walkBoard = boardingStops.get(boardSid);
      if (walkBoard === undefined) continue;

      for (let ti = bi + 1; ti < routeA.stops.length; ti++) {
        const transferSid = routeA.stops[ti].stopId.toString();
        const transferEntries = stopRouteIndex.get(transferSid) ?? [];

        for (const { route: routeB, idx: tbIdx } of transferEntries) {
          if (routeB.code === routeA.code) continue;

          for (let ai = tbIdx + 1; ai < routeB.stops.length; ai++) {
            const alightSid = routeB.stops[ai].stopId.toString();
            const walkAlight = alightingStops.get(alightSid);
            if (walkAlight === undefined) continue;

            const leg1Sec = travelTimeBetween(routeA, bi, ti);
            const leg2Sec = travelTimeBetween(routeB, tbIdx, ai);
            const totalSec = leg1Sec + TRANSFER_PENALTY_SEC + leg2Sec;
            const walkM = walkBoard + walkAlight;
            const boardStop = stopMap.get(boardSid);
            const transferStop = stopMap.get(transferSid);
            const alightStop = stopMap.get(alightSid);

            options.push({
              type: "transfer",
              totalTravelTimeSec: totalSec,
              walkingDistanceM: Math.round(walkM),
              transfers: 1,
              steps: [
                {
                  routeCode: routeA.code,
                  boardStop: boardStop?.name ?? boardSid,
                  alightStop: transferStop?.name ?? transferSid,
                  travelTimeSec: leg1Sec,
                },
                {
                  routeCode: routeB.code,
                  boardStop: transferStop?.name ?? transferSid,
                  alightStop: alightStop?.name ?? alightSid,
                  travelTimeSec: leg2Sec,
                },
              ],
            });
          }
        }
      }
    }
  }

  // Rank: total time, then walking distance, then transfers.
  options.sort((a, b) => {
    if (a.totalTravelTimeSec !== b.totalTravelTimeSec)
      return a.totalTravelTimeSec - b.totalTravelTimeSec;
    if (a.walkingDistanceM !== b.walkingDistanceM)
      return a.walkingDistanceM - b.walkingDistanceM;
    return a.transfers - b.transfers;
  });

  return options.slice(0, MAX_RESULTS);
}
