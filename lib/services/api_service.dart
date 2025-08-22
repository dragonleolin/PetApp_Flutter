
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:pet_app_flutter/models/NewPet.dart';
import '../models/pet.dart';
import '../utils/session_manager.dart';

class ApiService {
  static const String pexelsApiKey = "IWHsGtsspXtWRmoJEnVBjJlZ2hsNVLpKLqvR9BVZYkuWq52C8wn5mKi0";

  static String get baseUrl => Platform.isAndroid
      ? "http://10.0.2.2:8080/api"
      : "http://localhost:8080/api";

  static Map<String, String> _headers(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  /// Login -> returns token; backend should respond { "token": "..." }
  static Future<String> login(String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'account': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final token = data['data']['token'] as String?;
      if (token == null) {
        throw Exception("登入成功，但 token 缺失");
      }
      await SessionManager.setToken(token);
      return token;
    }
    throw Exception("Login failed: ${res.statusCode} ${res.body}");
  }

  /// Get pets (backend infers owner from JWT)
  static Future<List<Pet>> fetchPets() async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception("No token. Please login first.");
    final res = await http.get(
      Uri.parse("$baseUrl/pets/owner"),
      headers: _headers(token),
    );
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body) as List<dynamic>;
      return body.map((e) => Pet.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception("Fetch pets failed: ${res.statusCode} ${res.body}");
  }

  /// Create pet (no ownerEmail needed)
  static Future<Pet> createPet({
    required String name,
    String species = "",
    String breed = "",
    String birthDate = "",
    String avatarUrl = "",
    String gender = "Unknown",
  }) async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception("No token. Please login first.");
    final res = await http.post(
      Uri.parse("$baseUrl/pets"),
      headers: _headers(token),
      body: jsonEncode({
        "name": name,
        "species": species,
        "breed": breed,
        "birthDate": birthDate,
        "avatarUrl": avatarUrl,
        "gender": gender,
      }),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return Pet.fromJson(jsonDecode(res.body));
    }
    throw Exception("Create pet failed: ${res.statusCode} ${res.body}");
  }

  /// Update pet by id
  static Future<Pet> updatePet({
    required int id,
    required String name,
    String species = "",
    String breed = "",
    String birthDate = "",
    String avatarUrl = "",
    String gender = "Unknown",
  }) async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception("No token. Please login first.");
    final res = await http.put(
      Uri.parse("$baseUrl/pets/$id"),
      headers: _headers(token),
      body: jsonEncode({
        "name": name,
        "species": species,
        "birthDate": birthDate,
        "breed": breed,
        "avatarUrl": avatarUrl,
        "gender": gender,
      }),
    );
    if (res.statusCode == 200) {
      return Pet.fromJson(jsonDecode(res.body));
    }
    throw Exception("Update pet failed: ${res.statusCode} ${res.body}");
  }

  /// Delete pet by id
  static Future<void> deletePet(int id) async {
    final token = await SessionManager.getToken();
    if (token == null) throw Exception("No token. Please login first.");
    final res = await http.delete(
      Uri.parse("$baseUrl/pets/$id"),
      headers: _headers(token),
    );
    if (res.statusCode == 200 || res.statusCode == 204) return;
    throw Exception("Delete pet failed: ${res.statusCode} ${res.body}");
  }

  /// 取得 breed 對應的 Pexels 圖片 URL
  static Future<String?> fetchPexelsImage(String breed) async {
    final url = Uri.parse(
        'https://api.pexels.com/v1/search?query=${Uri.encodeComponent(breed)}&per_page=1');
    final res = await http.get(url, headers: {
      'Authorization': pexelsApiKey,
    });
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if ((data['photos'] as List).isNotEmpty) {
        return data['photos'][0]['src']['medium'];
      }
    }
    return null;
  }


  static Future<void> addPet(NewPet newPet) async {
    final token = await SessionManager.getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/pets'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(newPet.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('新增寵物失敗: ${res.body}');
    }
  }

}
