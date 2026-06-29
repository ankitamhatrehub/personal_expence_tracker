import type { Request, Response } from "express";
import bcrypt from "bcrypt";
import AuthSchema from "../model/authSchema.ts";
import {
  signupPostService,
  loginUserService,
} from "../services/userService.ts";

export const signupPostController = async (req: Request, res: Response) => {
  try {
    const { name, email, password, confirmPassword, mobile } = req.body;
    console.log("Email:", email);
    console.log("Type:", typeof email);
    if (!name || !email || !mobile || !password) {
      return res.status(400).json({
        message: "Please fill the every single  data..",
      });
    }
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({
        message: "Please fille the proper email..",
        success: false,
      });
    }
    // check if password is match or not
    if (password !== confirmPassword) {
      return res.status(400).json({
        message: "Password do not match",
        success: false,
      });
    }

    const result = await signupPostService(name, email, password, mobile);
    return res.status(201).json({
      message: "User Signup Successfully...",
      success: true,
      data: result,
    });
  } catch (error) {
    console.error("Signup Error:", error);
    return res.status(500).json({
      message: error instanceof Error ? error.message : "Server error",
      success: false,
    });
  }
};

export const loginUserController = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      console.log("Please fill the complete form");
      return res.status(400).json({
        message: "Please fill the complete form",
        success: false,
      });
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      console.log("Please fill the proper email");
      return res.status(400).json({
        message: "Please fill the proper email",
        success: false,
      });
    }
    const user = await AuthSchema.findOne({ email });
    const pass = await bcrypt.compare(password, user!.password);
    if (!pass) {
      console.log("Password is not matched");
      return res.status(400).json({
        message: "Password is not matched",
        success: false,
      });
    }

    const result = await loginUserService(email, password);
    return res.status(200).json({
      message: "Login Successfully...",
      success: true,
      data: result,
    });
  } catch (error) {
    console.error("Login Error:", error);
    return res.status(401).json({
      message: error instanceof Error ? error.message : "Login failed",
      success: false,
    });
  }
};
