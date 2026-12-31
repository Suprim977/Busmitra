import { Router } from "express";
import { requireAuth } from "../../middleware/auth.middleware";
import * as authController from "./auth.controller";
import { validateLogin, validateRegister } from "./auth.validation";

const router = Router();

router.post("/register", validateRegister, authController.register);
router.post("/login", validateLogin, authController.login);
router.get("/me", requireAuth, authController.me);

export default router;
