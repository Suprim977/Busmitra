import express from "express";
import helmet from "helmet";
import cors from "cors";
import { env } from "./config/environment";

const app = express();

app.use(helmet());
app.use(cors({ origin: env.CORS_ORIGIN }));
app.use(express.json());

app.get("/api/v1/health", (_req, res) => {
  res.json({
    success: true,
    data: { status: "ok" },
    error: null,
  });
});

export default app;
