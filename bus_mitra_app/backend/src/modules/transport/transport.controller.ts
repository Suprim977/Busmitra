import type { Request, Response } from "express";
import * as service from "./transport.service";
import {
  parseBus,
  parseId,
  parseNearbyQuery,
  parseRoute,
  parseStop,
} from "./transport.validation";

function send(res: Response, data: object, status = 200): void {
  res.status(status).json({ success: true, data, error: null });
}

// ---- Public ----

export async function listStops(_req: Request, res: Response) {
  send(res, { stops: await service.listStops() });
}

export async function nearbyStops(req: Request, res: Response) {
  const near = parseNearbyQuery(req.query);
  send(res, { stops: await service.findNearbyStops(near) });
}

export async function listRoutes(_req: Request, res: Response) {
  send(res, { routes: await service.listRoutes() });
}

export async function getRoute(req: Request, res: Response) {
  const id = parseId(req.params.routeId, "routeId");
  send(res, { route: await service.getRoute(id) });
}

export async function listBuses(_req: Request, res: Response) {
  send(res, { buses: await service.listBuses() });
}

// ---- Admin ----

export async function createStop(req: Request, res: Response) {
  send(res, { stop: await service.createStop(parseStop(req.body)) }, 201);
}

export async function updateStop(req: Request, res: Response) {
  const id = parseId(req.params.id);
  send(res, { stop: await service.updateStop(id, parseStop(req.body)) });
}

export async function createRoute(req: Request, res: Response) {
  send(res, { route: await service.createRoute(parseRoute(req.body)) }, 201);
}

export async function updateRoute(req: Request, res: Response) {
  const id = parseId(req.params.id);
  send(res, { route: await service.updateRoute(id, parseRoute(req.body)) });
}

export async function createBus(req: Request, res: Response) {
  send(res, { bus: await service.createBus(parseBus(req.body)) }, 201);
}

export async function updateBus(req: Request, res: Response) {
  const id = parseId(req.params.id);
  send(res, { bus: await service.updateBus(id, parseBus(req.body)) });
}
