import type { Request, Response } from "express";
import * as authService from "./auth.service";

// Express 5 forwards rejected promises to the error handler.

export async function register(req: Request, res: Response): Promise<void> {
  const user = await authService.register(req.body);
  res.status(201).json({ success: true, data: { user }, error: null });
}

export async function login(req: Request, res: Response): Promise<void> {
  const { email, password } = req.body;
  const result = await authService.login(email, password);
  res.json({ success: true, data: result, error: null });
}

export async function me(req: Request, res: Response): Promise<void> {
  // requireAuth runs before this handler, so req.user is set.
  const user = await authService.getUserById(req.user!.userId);
  res.json({ success: true, data: { user }, error: null });
}
