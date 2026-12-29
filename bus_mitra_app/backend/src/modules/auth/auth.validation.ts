import type { RequestHandler } from "express";
import { HttpError } from "../../middleware/error.middleware";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const MIN_PASSWORD_LENGTH = 8;

function normalizeEmail(value: unknown): string {
  const email = typeof value === "string" ? value.trim().toLowerCase() : "";
  if (!EMAIL_PATTERN.test(email)) {
    throw new HttpError(400, "A valid email is required");
  }
  return email;
}

export const validateRegister: RequestHandler = (req, _res, next) => {
  const { fullName, email, password, phone } = req.body ?? {};

  if (typeof fullName !== "string" || !fullName.trim()) {
    throw new HttpError(400, "Full name is required");
  }
  const normalizedEmail = normalizeEmail(email);
  if (typeof password !== "string" || password.length < MIN_PASSWORD_LENGTH) {
    throw new HttpError(
      400,
      `Password must be at least ${MIN_PASSWORD_LENGTH} characters`
    );
  }
  if (phone != null && typeof phone !== "string") {
    throw new HttpError(400, "Phone must be text");
  }

  // Keep only known fields, so a client cannot send its own role.
  req.body = {
    fullName: fullName.trim(),
    email: normalizedEmail,
    password,
    phone: phone ?? undefined,
  };
  next();
};

export const validateLogin: RequestHandler = (req, _res, next) => {
  const { email, password } = req.body ?? {};

  const normalizedEmail = normalizeEmail(email);
  if (typeof password !== "string" || !password) {
    throw new HttpError(400, "Password is required");
  }

  req.body = { email: normalizedEmail, password };
  next();
};
