import AuthSchema from "../model/authSchema.ts";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
export const signupPostService = async (
  name: string,
  email: string,
  password: string,
  mobileNumber: string,
) => {
  const existingUser = await AuthSchema.findOne({ email });

  if (existingUser) {
    throw new Error("User already exists");
  }
  const pass = await bcrypt.hash(password, 10);
  const newUser = await AuthSchema.create({
    name,
    email,
    password: pass,
    mobileNumber,
  });
  const token = jwt.sign({ userId: newUser._id }, process.env.JWT_SECRET!, {
    expiresIn: "15d",
  });
  return {
    newUser,
    token,
  };
};

export const loginUserService = async (email: string, password: string) => {
  const isEmailExist = await AuthSchema.findOne({ email });
  if (!isEmailExist) {
    throw new Error("User not found");
  }
  const pass = await bcrypt.compare(password, isEmailExist.password);
  if (!pass) {
    throw new Error("Password is not match");
  }

  const token = jwt.sign(
    {
      userId: isEmailExist._id,
    },
    process.env.JWT_SECRET!,
    {
      expiresIn: "15d",
    },
  );
  return {
    user: {
      _id: isEmailExist._id,
      name: isEmailExist.name,
      email: isEmailExist.email,
      mobile: isEmailExist.mobileNumber,
    },
    token,
  };
};
