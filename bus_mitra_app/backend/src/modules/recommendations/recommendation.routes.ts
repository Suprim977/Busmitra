import { Router } from "express";
import { getRecommendations } from "./recommendation.controller";

const router = Router();

router.post("/routes/recommend", getRecommendations);

export default router;
