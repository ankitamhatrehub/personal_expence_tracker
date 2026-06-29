import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_expence_tracker/core/constants/var.dart';

import '../../models/user_model.dart';
import '../../models/transaction_model.dart';

class DataRepository {
  DataRepository._privateConstructor() {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );
  }

  static final DataRepository instance = DataRepository._privateConstructor();

  final List<TransactionModel> transactions = [];
  UserModel? currentUser;
  late Dio dio;

  final mainUrl = "http://192.168.0.101:3000/";
  final baseUrl = "http://192.168.0.101:3000/user/";
  static const String _userIdKey = 'user_id';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString(_userIdKey) ?? "";
  }

  Future<void> saveUserId(String id) async {
    userId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
  }

  Future<void> clearUserId() async {
    userId = "";
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
  }

  // void initDummyData() {
  //   currentUser = UserModel(
  //     id: 'u1',
  //     name: 'Ankita Mhatre',
  //     email: 'ankita@gmail.com',
  //     mobile: '9876543210',
  //   );

  //   transactions.clear();
  //   transactions.addAll([
  //     TransactionModel(
  //       id: 't1',
  //       title: 'Salary',
  //       amount: 25000,
  //       category: 'Salary',
  //       type: TransactionType.income,
  //       date: DateTime.now().subtract(const Duration(days: 3)),
  //       notes: 'Monthly salary',
  //     ),
  //     TransactionModel(
  //       id: 't2',
  //       title: 'Food',
  //       amount: 500,
  //       category: 'Food',
  //       type: TransactionType.expense,
  //       date: DateTime.now().subtract(const Duration(days: 2)),
  //       notes: 'Lunch',
  //     ),
  //     TransactionModel(
  //       id: 't3',
  //       title: 'Shopping',
  //       amount: 1200,
  //       category: 'Shopping',
  //       type: TransactionType.expense,
  //       date: DateTime.now().subtract(const Duration(days: 10)),
  //       notes: 'Clothes',
  //     ),
  //     TransactionModel(
  //       id: 't4',
  //       title: 'Travel',
  //       amount: 800,
  //       category: 'Travel',
  //       type: TransactionType.expense,
  //       date: DateTime.now().subtract(const Duration(days: 6)),
  //       notes: 'Taxi',
  //     ),
  //     TransactionModel(
  //       id: 't5',
  //       title: 'Bills',
  //       amount: 1500,
  //       category: 'Bills',
  //       type: TransactionType.expense,
  //       date: DateTime.now().subtract(const Duration(days: 12)),
  //       notes: 'Electricity bill',
  //     ),
  //   ]);
  // }

  void addUser(UserModel user) {
    // const apiUrl ="http://192.168.0.101"

    currentUser = user;
  }

  Future<UserModel?> Login({
    required String email,
    required String password,
  }) async {
    try {
      print("[Login] Starting login attempt");
      final requestBody = {"email": email, "password": password};
      print("[Login] Request body => $requestBody");

      final response = await dio.post("${baseUrl}login", data: requestBody);
      print('[Login] Status code: ${response.statusCode}');
      print('[Login] Response data: ${response.data}');

      final responseData = response.data;
      final loginUser = responseData['data']?['user'];

      if (loginUser != null) {
        final id = loginUser['_id']?.toString() ?? "";
        print('[Login] User ID: $id');
        if (id.isNotEmpty) {
          await saveUserId(id);
        }
        currentUser = UserModel.fromJson(loginUser as Map<String, dynamic>);
        print('[Login] Login successful for user: ${currentUser?.name}');
        return currentUser;
      } else {
        print('[Login] Login failed: Invalid credentials (user null)');
        currentUser = null;
        return null;
      }
    } on DioException catch (e) {
      print("[Login] DioException occurred");
      print("[Login] Error type: ${e.type}");
      print("[Login] Status code: ${e.response?.statusCode}");
      print("[Login] Error message: ${e.message}");
      print("[Login] Response body: ${e.response?.data}");
      currentUser = null;
    } catch (e, stackTrace) {
      print('[Login] Unexpected error: $e');
      print('[Login] Stack trace: $stackTrace');
      currentUser = null;
    }

    return null;
  }

  Future<UserModel?> signup({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String mobile,
  }) async {
    final url = "${baseUrl}signup";
    final payload = {
      "name": name,
      "email": email,
      "password": password,
      "confirmPassword": confirmPassword,
      "mobile": mobile,
    };

    try {
      print('Signup URL: $url');
      print('Signup payload: $payload');

      final response = await dio.post(url, data: payload);
      print('Signup status: ${response.statusCode}');
      print('Signup response data: ${response.data}');

      if (response.statusCode == 201) {
        final userData = response.data["data"]["newUser"];
        print("User Signup Successfully ...");
        return UserModel.fromJson(userData);
      }

      print('Signup failed: ${response.statusCode}');
      print('Response body: ${response.data}');
    } on DioException catch (e) {
      print('DioException during signup: ${e.message}');
      if (e.response != null) {
        print('Dio error response status: ${e.response?.statusCode}');
        print('Dio error response data: ${e.response?.data}');
      }
    } catch (e, stackTrace) {
      print('Unexpected error during signup: $e');
      print(stackTrace);
    }

    return null;
  }

  Future<TransactionModel?> addTransaction({
    required String title,
    required int amount,
    required String category,
    required String type,
    required String note,
  }) async {
    try {
      final requestBody = {
        "title": title,
        "amount": amount,
        "category": category,
        "type": type,
        "note": note,
        "userId": userId,
      };
      final url = "${mainUrl}transaction/createTransaction";
      print("url is => $url");
      print("request body is => $requestBody");
      final response = await dio.post(url, data: requestBody);
      if (response.statusCode == 200) {
        return TransactionModel.fromJson(response.data["data"]);
      }
      print("response data is => ${response.data}");
    } catch (e) {
      print("error is => ${e}");
    }
    return null;
  }

  Future<TransactionModel?> editTransaction(
    String transactionId,
    String title,
    int amount,
    String category,
    String type,
    String note,
  ) async {
    try {
      final editRequestBody = {
        "transactionId": transactionId,
        "title": title,
        "amount": amount,
        "category": category,
        "type": type,
        "note": note,
      };
      final response = await dio.put(
        "${mainUrl}transaction/editTransaction",
        data: editRequestBody,
      );
      if (response.statusCode == 200) {
        return TransactionModel.fromJson(response.data["data"]);
      }
      print('Edit failed: ${response.statusCode} ${response.data}');
      return null;
    } catch (e) {
      print("error is $e");
      return null;
    }
  }

  Future<bool> deleteTransaction(String transactionId) async {
    try {
      final response = await dio.delete(
        "${mainUrl}transaction/deleteTransaction",
        data: {"transactionId": transactionId},
      );
      if (response.statusCode == 200) {
        return true;
      }
      print('Delete failed: ${response.statusCode} ${response.data}');
      return false;
    } catch (e) {
      print("error is $e");
      return false;
    }
  }

  Future<void> getTransactions() async {
    try {
      final url = "${mainUrl}transaction/getTransactions";
      print("url is $url and userid is ${{"userId": userId}}");
      final response = await dio.get(url, data: jsonEncode({"userId": userId}));
      print("response  is $response");
      final rawData = response.data['data'];
      if (rawData is List) {
        transactions
          ..clear()
          ..addAll(
            rawData
                .map(
                  (item) =>
                      TransactionModel.fromJson(item as Map<String, dynamic>),
                )
                .toList(),
          );
      } else {
        print("Unexpected transaction response type: ${rawData.runtimeType}");
      }
    } on DioException catch (e) {
      print('DioException during transactions: ${e.message}');
      if (e.response != null) {
        print('Dio error response status: ${e.response?.statusCode}');
        print('Dio error response data: ${e.response?.data}');
      }
    } catch (e) {
      print("error  is $e");
    }
  }
}
