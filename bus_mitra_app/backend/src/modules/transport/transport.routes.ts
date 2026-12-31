import { Router } from "express";
import * as controller from "./transport.controller";

/** Public, read-only transport data. */
const router = Router();

router.get("/stops", controller.listStops);
router.get("/stops/nearby", controller.nearbyStops);
router.get("/routes", controller.listRoutes);
router.get("/routes/:routeId", controller.getRoute);
router.get("/buses", controller.listBuses);

export default router;
