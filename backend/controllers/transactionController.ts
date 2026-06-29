import type { Request, Response } from "express";
import {
  userTransactionService,
  getAllTransactionsService,
  editTransactionService,
  deletetransactionService,
} from "../services/userTransactionService.ts";
// import transactionSchema from "../model/transactionSchema.ts";

export const createTransactionController = async (
  req: Request,
  res: Response,
) => {
  try {
    const { title, amount, category, type, note, userId } = req.body;

    if (!title || !amount || !category || !type || !note || !userId) {
      return res.status(400).json({
        message: "Please fill all details",
        success: false,
      });
    }

    if (isNaN(amount) || amount <= 0) {
      return res.status(400).json({
        message: "Amount must be a valid positive number",
        success: false,
      });
    }

    const result = await userTransactionService(
      title,
      Number(amount),
      category,
      type,
      note,
      userId,
    );

    return res.status(201).json({
      message: "Transaction added successfully",
      success: true,
      data: result,
    });
  } catch (error) {
    console.error("Transaction Error:", error);
    return res.status(500).json({
      message: error instanceof Error ? error.message : "Server error",
      success: false,
    });
  }
};

export const getTransactionController = async (req: Request, res: Response) => {
  try {
    const { userId } = req.body;
    const getTransactions = await getAllTransactionsService(userId);
    if (!getTransactions || getTransactions.length === 0) {
      return res.status(200).json({
        message: "No Transactions found for this user...",
        success: true,
        data: [],
      });
    }
    return res.status(200).json({
      message: "Transaction data get successfully",
      success: true,
      data: getTransactions,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Transaction data Server error..",
      success: false,
      data: error,
    });
  }
};
export const editTransactionController = async (
  req: Request,
  res: Response,
) => {
  try {
    const { transactionId, title, amount, category, type, note } = req.body;

    if (!title || !amount || !category || !type || !note) {
      return await res.status(201).json({
        message: "Atleast update the one field ..",
        success: false,
      });
    }
    const editTransactions = editTransactionService(
      transactionId,
      title,
      Number(amount),
      category,
      type,
      note,
    );
    return await res.status(200).json({
      message: "Transaction Updated Successfully..",
      success: true,
      data: editTransactions,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Transaction data Server error..",
      success: false,
      data: error,
    });
  }
};
export const deleteTransactionController = async (
  req: Request,
  res: Response,
) => {
  try {
    const { transactionId } = req.body;
    const deleteService = deletetransactionService(transactionId);
    return res.status(200).json({
      message: "Transaction deleted successfully..",
      success: true,
      data: deleteService,
    });
  } catch (error) {
    return res.status(500).json({
      message: "Transaction data Server error..",
      success: false,
      data: error,
    });
  }
};
