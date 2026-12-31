import type { RequestHandler } from "express";
import type { UserRole } from "../modules/auth/user.model";
import { HttpError } from "./error.middleware";

/** Use after requireAuth, which sets req.user. */
export function requireRole(...roles: UserRole[]): RequestHandler {
  return (req, _res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      throw new HttpError(403, "You do not have permission to do this");
    }
    next();
  };
}
