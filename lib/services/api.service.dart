import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> headers({bool auth = true}) async {
    final token = await getToken();
    final map = <String, String>{'Accept': 'application/json', 'Content-Type': 'application/json'};
    if (auth && token != null) map['Authorization'] = 'Bearer $token';
    return map;
  }

  static Future<Map<String, dynamic>> login(String govId, String password) async {
    final response = await http.post(Uri.parse('$baseUrl/login'), headers: {'Accept': 'application/json', 'Content-Type': 'application/json'}, body: jsonEncode({'gov_id': govId, 'password': password}));
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200 && data['access_token'] != null) await saveToken(data['access_token'] as String);
    return data;
  }

  static Future<Map<String, dynamic>> register({required String name, required String govId, required String password, required String confirmPassword, String? email, String? phone}) async {
    final response = await http.post(Uri.parse('$baseUrl/register'), headers: {
      'Accept': 'application/json', 'Content-Type': 'application/json'
    }, body: jsonEncode({
      'name': name,
      'email': email ?? '',
      'gov_id': govId,
      'phone_number': phone ?? '',
      'password': password,
      'password_confirmation': confirmPassword,
    }));
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 201 && data['access_token'] != null) await saveToken(data['access_token'] as String);
    return data;
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final response = await http.get(Uri.parse('$baseUrl/user'), headers: await headers());
    if (response.statusCode == 200) return jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<List<dynamic>?> getUsers() async {
    final uri = Uri.parse('$baseUrl/users');
    final response = await http.get(uri, headers: await headers());
    if (kDebugMode) {
      print('ApiService.getUsers: GET $uri -> ${response.statusCode}');
    }
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body is List) return List<dynamic>.from(body);
      if (body is Map && body.containsKey('data') && body['data'] is List) {
        return List<dynamic>.from(body['data']);
      }
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<List<dynamic>?> getLoginLogs({int? userId, int page = 1}) async {
    final uri = Uri.parse('$baseUrl/login-logs${userId != null ? '?user_id=$userId' : '?page=$page'}');
    final response = await http.get(uri, headers: await headers());
    if (kDebugMode) print('ApiService.getLoginLogs: GET $uri -> ${response.statusCode}');
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body is List) return List<dynamic>.from(body);
      if (body is Map && body.containsKey('data') && body['data'] is List) return List<dynamic>.from(body['data']);
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<Map<String, dynamic>?> getDashboard() async {
    final response = await http.get(Uri.parse('$baseUrl/dashboard'), headers: await headers());
    if (response.statusCode == 200) return jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<List<dynamic>?> getEvacuationAreas() async {
    final response = await http.get(Uri.parse('$baseUrl/evacuation-areas'), headers: await headers());
    if (response.statusCode == 200) return jsonDecode(response.body) as List<dynamic>;
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> createEvacuationArea(Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl/evacuation-areas');
    final response = await http.post(uri, headers: await headers(), body: jsonEncode(body));
    if (kDebugMode) {
      print('ApiService.createEvacuationArea: POST $uri');
      print('Request body: ${jsonEncode(body)}');
      print('Status ${response.statusCode}: ${response.body}');
    }
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> updateEvacuationArea(int id, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl/evacuation-areas/$id');
    final response = await http.put(uri, headers: await headers(), body: jsonEncode(body));
    if (kDebugMode) {
      print('ApiService.updateEvacuationArea: PUT $uri');
      print('Request body: ${jsonEncode(body)}');
      print('Status ${response.statusCode}: ${response.body}');
    }
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    }
    if (response.statusCode == 401) await logout();
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) return body;
      if (body is Map) return Map<String, dynamic>.from(body);
    } catch (e) {
      if (kDebugMode) print('ApiService.updateEvacuationArea: failed to parse error body: $e');
    }
    return null;
  }

  static Future<List<dynamic>?> getFacilities() async {
    final response = await http.get(Uri.parse('$baseUrl/facilities'), headers: await headers());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body is Map && body.containsKey('data') && body['data'] is List) {
        return List<dynamic>.from(body['data']);
      }
      if (body is List) return List<dynamic>.from(body);
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> getFacility(int id) async {
    final uri = Uri.parse('$baseUrl/facilities/$id');
    final response = await http.get(uri, headers: await headers());
    if (kDebugMode) {
      print('ApiService.getFacility: GET $uri');
      print('Status ${response.statusCode}: ${response.body}');
    }
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body is List && body.isNotEmpty) {
        final first = body.first;
        if (first is Map) return Map<String, dynamic>.from(first);
      }
      if (body is Map && body.containsKey('data') && body['data'] is Map) {
        return Map<String, dynamic>.from(body['data']);
      }
      if (body is Map && body.isNotEmpty) return Map<String, dynamic>.from(body);
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> createFacility(Map<String, dynamic> body) async {
  final uri = Uri.parse('$baseUrl/facilities');
  final response = await http.post(uri, headers: await headers(), body: jsonEncode(body));
  if (response.statusCode == 201 || response.statusCode == 200) {
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
  if (response.statusCode == 401) await logout();
  return null;
}


static Future<Map<String, dynamic>?> updateFacility(int id, Map<String, dynamic> body) async {
  final uri = Uri.parse('$baseUrl/facilities/$id');
  final response = await http.put(uri, headers: await headers(), body: jsonEncode(body));
  if (kDebugMode) {
    print('ApiService.updateFacility: PUT $uri');
    print('Request body: ${jsonEncode(body)}');
    print('Response status: ${response.statusCode}');
    print('Raw response: ${response.body}');
  }
  if (response.statusCode == 200) {
    final responseBody = jsonDecode(response.body);
    if (responseBody is Map) {
      if (responseBody.containsKey('data')) {
        final data = responseBody['data'];
        if (data is Map && data.isNotEmpty) {
          return {'message': responseBody['message'] ?? 'Facility updated', 'data': Map<String, dynamic>.from(data)};
        }
        final fresh = await getFacility(id);
        if (fresh != null) return {'message': responseBody['message'] ?? 'Facility updated', 'data': fresh};
      }
      if (responseBody.isNotEmpty) return Map<String, dynamic>.from(responseBody);
    }
    return null;
  }
  if (response.statusCode == 401) await logout();
  try {
    final body = jsonDecode(response.body);
    if (body is Map<String, dynamic>) return body;
    if (body is Map) return Map<String, dynamic>.from(body);
  } catch (e) {
    if (kDebugMode) print('ApiService.updateFacility: failed to parse error body: $e');
  }
  return null;
}


  static Future<bool> deleteFacility(int id) async {
  final uri = Uri.parse('$baseUrl/facilities/$id');
  final response = await http.delete(uri, headers: await headers());
  if (response.statusCode == 200 || response.statusCode == 204) return true;
  if (response.statusCode == 401) await logout();
  return false;
}

  static Future<List<dynamic>?> getFamilies() async {
    final response = await http.get(Uri.parse('$baseUrl/families'), headers: await headers());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body is Map && body.containsKey('data') && body['data'] is List) {
        return List<dynamic>.from(body['data']);
      }
      if (body is List) return List<dynamic>.from(body);
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> getFamiliesPage({int page = 1, int perPage = 15}) async {
    final uri = Uri.parse('$baseUrl/families?page=$page&per_page=$perPage');
    final response = await http.get(uri, headers: await headers());
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (kDebugMode) {
        print('ApiService.getFamiliesPage: GET $uri');
        print('Raw response: ${response.body}');
        try {
          if (body is Map) {
            final keys = body.keys.toList();
            print('Parsed response keys: $keys');
          } else if (body is List) {
            print('Parsed response is a List with length ${body.length}');
          } else {
            print('Parsed response is unknown type');
          }
        } catch (e) {
          print('Failed to parse keys: $e');
        }
      }
      if (body is Map) {
        if (body.containsKey('data')) {
          return Map<String, dynamic>.from(body);
        }
        if (body.containsKey('data') == false && body.containsKey('current_page')) {
          return Map<String, dynamic>.from(body);
        }
      }
      if (body is List) {
        return {'data': List<dynamic>.from(body), 'meta': {'current_page': 1, 'last_page': 1, 'total': body.length, 'per_page': perPage}};
      }
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }



  static Future<Map<String, dynamic>?> createFamily(Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl/families');
    final headersMap = await headers();
    final response = await http.post(uri, headers: headersMap, body: jsonEncode(body));
    if (kDebugMode) {
      print('ApiService.createFamily: POST $uri');
      print('Request headers: $headersMap');
      print('Request body: ${jsonEncode(body)}');
      print('Status ${response.statusCode}: ${response.body}');
    }
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> createFamilyInArea(int evacuationAreaId, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl/evacuation-areas/$evacuationAreaId/go');
    final headersMap = await headers(auth: false);
    final response = await http.post(uri, headers: headersMap, body: jsonEncode(body));
    if (kDebugMode) {
      print('ApiService.createFamilyInArea: POST $uri');
      print('Request headers: $headersMap');
      print('Request body: ${jsonEncode(body)}');
      print('Status ${response.statusCode}: ${response.body}');
    }
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<Map<String, dynamic>?> updateFamily(int id, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl/families/$id');
    final response = await http.put(uri, headers: await headers(), body: jsonEncode(body));
    if (kDebugMode) {
      print('ApiService.updateFamily: PUT $uri');
      print('Request body: ${jsonEncode(body)}');
      print('Status ${response.statusCode}: ${response.body}');
    }
    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (e) {
        if (kDebugMode) print('ApiService.updateFamily: failed to parse JSON body; will attempt to GET fresh family: $e');
        final fresh = await getFamily(id);
        if (fresh != null) return fresh;
      }
    }
    if (response.statusCode == 401) await logout();
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) return body;
      if (body is Map) return Map<String, dynamic>.from(body);
    } catch (e) {
      if (kDebugMode) print('ApiService.updateFamily: failed to parse error body: $e');
    }
    final fresh = await getFamily(id);
    return fresh;
  }

  static Future<Map<String, dynamic>?> getFamily(int id) async {
    final uri = Uri.parse('$baseUrl/families/$id');
    final response = await http.get(uri, headers: await headers());
    if (kDebugMode) {
      print('ApiService.getFamily: GET $uri -> ${response.statusCode}');
      print('Raw response: ${response.body}');
    }
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body is Map && body.isNotEmpty) return Map<String, dynamic>.from(body);
      return null;
    }
    if (response.statusCode == 401) await logout();
    return null;
  }

  static Future<bool> deleteFamily(int id) async {
    final uri = Uri.parse('$baseUrl/families/$id');
    final response = await http.delete(uri, headers: await headers());
    if (response.statusCode == 200 || response.statusCode == 204) return true;
    if (response.statusCode == 401) await logout();
    return false;
  }

  static Future<bool> deleteEvacuationArea(int id) async {
    final uri = Uri.parse('$baseUrl/evacuation-areas/$id');
    final response = await http.delete(uri, headers: await headers());
    if (kDebugMode) print('ApiService.deleteEvacuationArea: DELETE $uri => ${response.statusCode}');
    if (response.statusCode == 200 || response.statusCode == 204) return true;
    if (response.statusCode == 401) await logout();
    return false;
  }

static Future<List<dynamic>?> getDisasterPredictions() async {
  final uri = Uri.parse('$baseUrl/disaster-predictions');
  final response = await http.get(uri, headers: await headers());
  if (kDebugMode) print('ApiService.getDisasterPredictions: GET $uri -> ${response.statusCode}');
  if (response.statusCode == 200) {
    final body = jsonDecode(response.body);
    if (body is List) return List<dynamic>.from(body);
    return null;
  }
  if (response.statusCode == 401) await logout();
  return null;
}

static Future<Map<String, dynamic>?> getDisasterPrediction(int id) async {
  final uri = Uri.parse('$baseUrl/disaster-predictions/$id');
  final response = await http.get(uri, headers: await headers());
  if (kDebugMode) print('ApiService.getDisasterPrediction: GET $uri -> ${response.statusCode}');
  if (response.statusCode == 200) {
    final body = jsonDecode(response.body);
    if (body is Map) return Map<String, dynamic>.from(body);
    return null;
  }
  if (response.statusCode == 401) await logout();
  return null;
}

static Future<Map<String, dynamic>?> createDisasterPrediction(Map<String, dynamic> body) async {
  final uri = Uri.parse('$baseUrl/disaster-predictions');
  final response = await http.post(uri, headers: await headers(), body: jsonEncode(body));
  if (kDebugMode) {
    print('ApiService.createDisasterPrediction: POST $uri');
    print('Request body: ${jsonEncode(body)}');
    print('Status ${response.statusCode}: ${response.body}');
  }
  if (response.statusCode == 201 || response.statusCode == 200) {
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
  if (response.statusCode == 401) await logout();
  return null;
}

static Future<Map<String, dynamic>?> updateDisasterPrediction(int id, Map<String, dynamic> body) async {
  final uri = Uri.parse('$baseUrl/disaster-predictions/$id');
  final response = await http.put(uri, headers: await headers(), body: jsonEncode(body));
  if (kDebugMode) {
    print('ApiService.updateDisasterPrediction: PUT $uri');
    print('Request body: ${jsonEncode(body)}');
    print('Status ${response.statusCode}: ${response.body}');
  }
  if (response.statusCode == 200) {
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
  if (response.statusCode == 401) await logout();
  return null;
}

static Future<bool> deleteDisasterPrediction(int id) async {
  final uri = Uri.parse('$baseUrl/disaster-predictions/$id');
  final response = await http.delete(uri, headers: await headers());
  if (kDebugMode) print('ApiService.deleteDisasterPrediction: DELETE $uri -> ${response.statusCode}');
  if (response.statusCode == 200 || response.statusCode == 204) return true;
  if (response.statusCode == 401) await logout();
  return false;
}

}

     



       

