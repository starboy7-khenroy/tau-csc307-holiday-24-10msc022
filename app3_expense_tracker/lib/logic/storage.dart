import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction.dart';

const _key = 'transactions';

Future<List<Transaction>> loadTransactions() async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString(_key);
  if (text == null) return [];
  return [
    for (final item in jsonDecode(text) as List)
      Transaction.fromJson(item as Map<String, dynamic>),
  ];
}

Future<bool> saveTransactions(List<Transaction> list) async {
  final prefs = await SharedPreferences.getInstance();
  final text = jsonEncode([for (final item in list) item.toJson()]);
  return prefs.setString(_key, text);
}
