import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ledger_model.dart';
import '../models/member_model.dart';

class ApiService {
  // Pick ONE depending on where you run the app:
  // Android emulator : http://10.0.2.2:5000/api/ledger
  // Chrome / Windows : http://localhost:5000/api/ledger
  // Real phone       : http://<PC-WiFi-IP>:5000/api/ledger  (find it with ipconfig)
  static const String baseUrl =
      'https://chit-fund-backend-btao.onrender.com/api/ledger';
  static int pool = 100000;
  static String get _q => '?pool=$pool';

  Future<Ledger> getLedger(int month) async {
    final res = await http.get(Uri.parse('$baseUrl/$month$_q'));
    final body = jsonDecode(res.body);
    if (res.statusCode != 200)
      throw Exception(body['message'] ?? 'Failed to load');
    return Ledger.fromJson(body);
  }

  Future<List<Member>> getMembers() async {
    final res = await http.get(Uri.parse('$baseUrl/members/all$_q'));
    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['message'] ?? 'Failed to load');
    }
    return (jsonDecode(res.body) as List)
        .map((e) => Member.fromJson(e))
        .toList();
  }

  Future<void> recordPayment(
    int memberNo,
    int month,
    int amount,
    bool onlinePayment,
  ) async {
    final res = await http.post(
      Uri.parse('$baseUrl/pay$_q'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberNo': memberNo,
        'month': month,
        'amount': amount,
        'onlinePayment': onlinePayment,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['message'] ?? 'Failed to record');
    }
  }

  Future<void> saveMonth(int month, int bidAmount, int duePerShare) async {
    final res = await http.post(
      Uri.parse('$baseUrl/month$_q'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'month': month,
        'bidAmount': bidAmount,
        'duePerShare': duePerShare,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['message'] ?? 'Failed to save');
    }
  }

  Future<void> updatePayment(
    int memberNo,
    int month,
    int amount,
    bool onlinePayment,
  ) async {
    final res = await http.put(
      Uri.parse('$baseUrl/pay$_q'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'memberNo': memberNo,
        'month': month,
        'amount': amount,
        'onlinePayment': onlinePayment,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['message'] ?? 'Failed to update');
    }
  }
}
