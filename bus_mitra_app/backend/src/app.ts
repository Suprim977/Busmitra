import express from "express";
import helmet from "helmet";
import cors from "cors";
import { env } from "./config/environment";
import { errorHandler, notFound } from "./middleware/error.middleware";
import authRoutes from "./modules/auth/auth.routes";
import adminRoutes from "./modules/transport/admin.routes";
import transportRoutes from "./modules/transport/transport.routes";
import recommendationRoutes from "./modules/recommendations/recommendation.routes";
import tripRoutes from "./modules/trips/trip.routes";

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

app.use("/api/v1/auth", authRoutes);
app.use("/api/v1/admin", adminRoutes);
app.use("/api/v1", transportRoutes);
app.use("/api/v1", recommendationRoutes);
app.use("/api/v1", tripRoutes);

app.use(notFound);
app.use(errorHandler);

export default app;
