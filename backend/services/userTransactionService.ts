import TransactionSchema from "../model/transactionSchema.ts";

export const userTransactionService = async (
  title: string,
  amount: number,
  category: string,
  type: string,
  note: string,
  userId: string,
) => {
  const addTransaction = await TransactionSchema.create({
    title,
    amount,
    category,
    type,
    note,
    userId,
  });
  return addTransaction;
};
export const getAllTransactionsService = async (userId: string) => {
  const transactions = TransactionSchema.find({ userId }).sort({
    createdAt: -1,
  });
  return transactions;
};

export const editTransactionService = async (
  transactionId: string,
  title: string,
  amount: number,
  category: string,
  type: string,
  note: string,
) => {
  const updateData: any = {};
  if (title) updateData.title = title;
  if (amount) updateData.amount = amount;
  if (category) updateData.category = category;
  if (type) updateData.type = type;
  if (note) updateData.note = note;
  const transaction = TransactionSchema.findByIdAndUpdate(
    transactionId,
    updateData,
    { new: true },
  );

  return transaction;
};
export const deletetransactionService = async (transactionId: string) => {
  const deleteTransaction = await TransactionSchema.findByIdAndDelete({
    transactionId,
  });
  return deleteTransaction;
};
