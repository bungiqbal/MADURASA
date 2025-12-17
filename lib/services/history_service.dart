import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:madurasa/models/food.dart';
import 'package:madurasa/models/history.dart';

class HistoryService {
  static const String baseUrl = 'https://bungiqbal.radius.my.id/api/mobile';

  // Update reading progress
  static Future<Map<String, dynamic>> updateProgress({
    required String userId,
    required String foodId,
    required int currentStep,
    required int totalSteps,
  }) async {
    print('🔄 HistoryService: Update progress called');
    print('   User ID: $userId');
    print('   Food ID: $foodId');
    print('   Current Step: $currentStep');
    print('   Total Steps: $totalSteps');

    // Validasi input
    if (userId.isEmpty || userId == "0") {
      print('❌ Error: Invalid User ID: $userId');
      return {'status': 'error', 'message': 'User ID tidak valid'};
    }

    if (foodId.isEmpty || foodId == "0") {
      print('❌ Error: Invalid Food ID: $foodId');
      return {'status': 'error', 'message': 'Food ID tidak valid'};
    }

    try {
      // Parse ke integer
      int parsedUserId = int.tryParse(userId) ?? 0;
      int parsedFoodId = int.tryParse(foodId) ?? 0;

      if (parsedUserId == 0 || parsedFoodId == 0) {
        print(
          '❌ ERROR: Parsing failed - User: $parsedUserId, Food: $parsedFoodId',
        );
        return {'status': 'error', 'message': 'Gagal parsing ID'};
      }

      // Prepare request body
      final requestBody = {
        'user_id': parsedUserId,
        'food_id': parsedFoodId,
        'current_step': currentStep,
        'total_steps': totalSteps,
      };

      print('📦 Request Body: ${jsonEncode(requestBody)}');
      print('🌐 API URL: $baseUrl/history.php');

      // Send POST request
      final response = await http
          .post(
            Uri.parse('$baseUrl/history.php'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(Duration(seconds: 10));

      print('📡 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          print('✅ API Response Parsed Successfully');
          print('   Status: ${data['status']}');
          print('   Message: ${data['message']}');
          return data;
        } catch (e) {
          print('❌ JSON Parse Error: $e');
          return {'status': 'error', 'message': 'Gagal memparsing respons: $e'};
        }
      } else {
        print('❌ HTTP Error ${response.statusCode}: ${response.reasonPhrase}');
        return {
          'status': 'error',
          'message':
              'HTTP Error ${response.statusCode}: ${response.reasonPhrase}',
        };
      }
    } catch (e) {
      print('❌ Network/Timeout Error: $e');
      return {'status': 'error', 'message': 'Koneksi gagal: $e'};
    }
  }

  // Get user reading history
  static Future<List<ReadingHistory>> getUserHistory(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/history.php?user_id=$userId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          List<dynamic> historyData = [];
          if (data.containsKey('data') && data['data'] is List) {
            historyData = data['data'];
          } else if (data.containsKey('history') && data['history'] is List) {
            historyData = data['history'];
          }
          return historyData
              .map((json) => ReadingHistory.fromJson(json))
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching history: $e');
      return [];
    }
  }

  // Toggle bookmark
  static Future<Map<String, dynamic>> toggleBookmark({
    required String userId,
    required String foodId,
    required bool isBookmarked,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bookmark.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': int.parse(userId),
          'food_id': int.parse(foodId),
          'action': isBookmarked ? 'remove' : 'add',
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'status': 'error',
          'message': 'HTTP error ${response.statusCode}',
        };
      }
    } catch (e) {
      return {'status': 'error', 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Get bookmarks
  static Future<List<FoodList>> getBookmarks(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bookmark.php?user_id=$userId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          List<dynamic> bookmarkData = [];
          if (data.containsKey('data') && data['data'] is List) {
            bookmarkData = data['data'];
          } else if (data.containsKey('bookmarks') &&
              data['bookmarks'] is List) {
            bookmarkData = data['bookmarks'];
          }
          return bookmarkData.map((json) => FoodList.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching bookmarks: $e');
      return [];
    }
  }

  // Check if specific food is bookmarked
  static Future<bool> isBookmarked(String userId, String foodId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bookmark.php?user_id=$userId&food_id=$foodId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return data['data']['is_bookmarked'] ?? false;
        }
      }
      return false;
    } catch (e) {
      print('Error checking bookmark: $e');
      return false;
    }
  }
}
