import { Router } from "express";
import {
  createTransactionController,
  getTransactionController,
  editTransactionController,
  deleteTransactionController,
} from "../controllers/transactionController.ts";

const router = Router();
router.post("/createTransaction", createTransactionController);
router.get("/getTransactions", getTransactionController);
router.put("/editTransaction", editTransactionController);
router.delete("/deleteTransaction", deleteTransactionController);
export default router
