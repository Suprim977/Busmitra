import { Router } from "express";
import { requireAuth } from "../../middleware/auth.middleware";
import { requireRole } from "../../middleware/role.middleware";
import * as tripController from "./trip.controller";

const router = Router();

router.use(requireAuth, requireRole("driver"));

router.get("/driver/assigned-bus", tripController.getAssignedBus);
router.post("/driver/trips/start", tripController.startTrip);
router.post("/driver/trips/end", tripController.endTrip);

export default router;
