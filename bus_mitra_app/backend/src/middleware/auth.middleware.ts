import type { NextFunction, Request, Response } from "express";
import jwt from "jsonwebtoken";
import { env } from "../config/environment";
import type { UserRole } from "../modules/auth/user.model";
import { HttpError } from "./error.middleware";

export interface AuthPayload {
  userId: string;
  role: UserRole;
}

declare global {
  namespace Express {
    interface Request {
      user?: AuthPayload;
    }
  }
}

export function requireAuth(
  req: Request,
  _res: Response,
  next: NextFunction
): void {
  const [scheme, token] = (req.headers.authorization ?? "").split(" ");
  if (scheme.toLowerCase() !== "bearer" || !token) {
    throw new HttpError(401, "Authentication token is missing");
  }

  try {
    const { userId, role } = jwt.verify(token, env.JWT_SECRET, {
      algorithms: ["HS256"],
    }) as AuthPayload;
    req.user = { userId, role };
  } catch {
    throw new HttpError(401, "Authentication token is invalid or expired");
  }
  next();
}
