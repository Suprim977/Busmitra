import type { Request, Response, NextFunction } from "express";
import { parseRecommendationInput } from "./recommendation.validation";
import { recommend } from "./recommendation.service";

export async function getRecommendations(
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const input = parseRecommendationInput(req.body);
    const options = await recommend(input);
    const message =
      options.length === 0
        ? "No routes found near your origin and destination. Try a wider search."
        : undefined;
    res.json({
      success: true,
      data: { options, ...(message ? { message } : {}) },
      error: null,
    });
  } catch (err) {
    next(err);
  }
}
