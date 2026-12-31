import { Router } from "express";
import { requireAuth } from "../../middleware/auth.middleware";
import { requireRole } from "../../middleware/role.middleware";
import * as controller from "./transport.controller";

/** Transport data changes. Every route here is for admins only. */
const router = Router();

router.use(requireAuth, requireRole("admin"));

router.post("/stops", controller.createStop);
router.put("/stops/:id", controller.updateStop);
router.post("/routes", controller.createRoute);
router.put("/routes/:id", controller.updateRoute);
router.post("/buses", controller.createBus);
router.put("/buses/:id", controller.updateBus);

export default router;
