import type { Request, Response, NextFunction } from "express";
import * as tripService from "./trip.service";

export async function getAssignedBus(
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const data = await tripService.getAssignedBus(req.user!.userId);
    res.json({ success: true, data, error: null });
  } catch (err) {
    next(err);
  }
}

export async function startTrip(
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const trip = await tripService.startTrip(req.user!.userId);
    res.status(201).json({ success: true, data: { trip }, error: null });
  } catch (err) {
    next(err);
  }
}

export async function endTrip(
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const trip = await tripService.endTrip(req.user!.userId);
    res.json({ success: true, data: { trip }, error: null });
  } catch (err) {
    next(err);
  }
}
