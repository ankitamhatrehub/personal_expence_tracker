import dotenv from "dotenv";
dotenv.config();
import { connectedDB } from "./configs/db.ts";
import express from "express";
import userRoute from "./routes/userRoutes.ts";
import userTransaction from "./routes/userTransactionRoutes.ts";
const app = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use("/user", userRoute);
app.use("/transaction", userTransaction);

(async () => {
  await connectedDB();
  app.listen(process.env.PORT || 3000, () => {
    console.log(`server is running on port ${process.env.PORT || 3000}`);
  });
})();
