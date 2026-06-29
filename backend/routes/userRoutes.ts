import {
  signupPostController,
  loginUserController,
} from "../controllers/userController.ts";

import { Router } from "express";

const router = Router();
router.post("/signup", signupPostController);
router.post("/login", loginUserController);
export default router;
