import type { NextFunction, Request, Response } from "express";

/** An error whose message is safe to show to the client. */
export class HttpError extends Error {
  constructor(
    public readonly status: number,
    message: string
  ) {
    super(message);
  }
}

export function notFound(_req: Request, res: Response): void {
  res.status(404).json({ success: false, data: null, error: "Route not found" });
}

// Express recognises error handlers by their four parameters.
export function errorHandler(
  err: unknown,
  _req: Request,
  res: Response,
  next: NextFunction
): void {
  if (res.headersSent) {
    next(err);
    return;
  }

  let status = 500;
  let message = "Internal server error";

  if (err instanceof HttpError) {
    status = err.status;
    message = err.message;
  } else if (
    err instanceof Error &&
    "type" in err &&
    err.type === "entity.parse.failed"
  ) {
    status = 400;
    message = "Request body is not valid JSON";
  } else {
    console.error(err);
  }

  res.status(status).json({ success: false, data: null, error: message });
}
