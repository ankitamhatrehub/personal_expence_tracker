import mongoose from "mongoose";

export const connectedDB = async () => {
  try {
    await mongoose.connect(process.env.MONGODB_URL!);
    console.log("Mongodb connected successfully");
  } catch (error) {
    console.log(error);
    process.exit();
  }
};
