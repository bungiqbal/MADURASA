import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String baseUrl = 'https://bungiqbal.radius.my.id/api/mobile';
  static const String loginEndpoint = '$baseUrl/login.php';
  static const String registerEndpoint = '$baseUrl/register.php';
  static const String verifyEndpoint = '$baseUrl/verify.php';
  static const String forgotPasswordEndpoint = '$baseUrl/forgot_password.php';
  static const String resetPasswordEndpoint = '$baseUrl/reset_password.php';

  // Login
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse(loginEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'success') {
          final user = User.fromJson(data['user']);
          
          // Cek jika user belum verifikasi
          if (user.status != 'active') {
            return {
              'success': false, 
              'message': 'Akun belum diverifikasi. Silakan cek email Anda.'
            };
          }
          
          await _saveUserData(user);
          return {'success': true, 'user': user, 'message': data['message']};
        } else {
          return {'success': false, 'message': data['message']};
        }
      } else {
        return {'success': false, 'message': 'Terjadi kesalahan pada server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Register
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
    required String name,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(registerEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
          'name': name,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == 'success',
          'message': data['message'],
          'verification_link': data['verification_link'],
          'user_id': data['user_id'],
        };
      } else {
        return {'success': false, 'message': 'Terjadi kesalahan pada server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Verify Email
  static Future<Map<String, dynamic>> verifyEmail(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$verifyEndpoint?token=$token'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == 'success',
          'message': data['message'],
        };
      } else {
        return {'success': false, 'message': 'Terjadi kesalahan pada server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Forgot Password
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse(forgotPasswordEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == 'success',
          'message': data['message'],
          'reset_link': data['reset_link'],
        };
      } else {
        return {'success': false, 'message': 'Terjadi kesalahan pada server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Reset Password
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(resetPasswordEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'token': token,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': data['status'] == 'success',
          'message': data['message'],
        };
      } else {
        return {'success': false, 'message': 'Terjadi kesalahan pada server'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Session Management
  static Future<void> _saveUserData(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Simpan boolean login status
      await prefs.setBool('isLoggedIn', true);
      
      // Simpan data user lengkap sebagai JSON
      final userJson = user.toJson();
      await prefs.setString('userData', json.encode(userJson));
      
      // Simpan juga field-field individual untuk akses cepat
      await prefs.setString('permit', user.permit);
      await prefs.setString('username', user.username);
      await prefs.setString('name', user.name);
      await prefs.setString('email', user.email);
      
      // **SANGAT PENTING: Simpan user_id sebagai string**
      await prefs.setString('user_id', user.id.toString());
      await prefs.setString('id', user.id.toString());
      
      print('✅ User data saved to SharedPreferences:');
      print('   user_id: ${user.id}');
      print('   name: ${user.name}');
      print('   username: ${user.username}');
      print('   permit: ${user.permit}');
      
    } catch (e) {
      print('❌ Error saving user data to SharedPreferences: $e');
    }
  }

  // Debug: Print all SharedPreferences data
  static Future<void> debugSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    print('=' * 50);
    print('🔍 DEBUG SHAREDPREFERENCES:');
    print('All keys: ${prefs.getKeys()}');
    
    prefs.getKeys().forEach((key) {
      final value = prefs.get(key);
      print('$key: $value');
    });
    print('=' * 50);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  static Future<User?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('userData');
      
      if (userData != null && userData.isNotEmpty) {
        print('📱 Retrieved userData from SharedPreferences: ${userData.length} chars');
        final Map<String, dynamic> userMap = json.decode(userData);
        print('🔑 User map keys: ${userMap.keys.toList()}');
        
        if (userMap['id'] == null) {
          print('⚠️ WARNING: User map does not contain "id" field');
          print('   Available fields: ${userMap.keys.toList()}');
          
          // Coba ambil id dari field lain atau set default
          if (prefs.containsKey('user_id')) {
            userMap['id'] = int.tryParse(prefs.getString('user_id') ?? '0') ?? 0;
            print('✅ Using user_id from SharedPreferences: ${userMap['id']}');
          }
        }
        
        return User.fromJson(userMap);
      } else {
        print('❌ No userData found in SharedPreferences');
        return null;
      }
    } catch (e) {
      print('❌ Error getting user data: $e');
      return null;
    }
  }

  static Future<String> getUserPermit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('permit') ?? 'user';
  }

  static Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username') ?? '';
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('name') ?? '';
  }

  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email') ?? '';
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Permission Checks
  static Future<bool> checkAdminAccess() async {
    final permit = await getUserPermit();
    return permit == 'admin';
  }

  static Future<bool> checkOperatorAccess() async {
    final permit = await getUserPermit();
    return permit == 'operator' || permit == 'admin';
  }

  static Future<bool> checkUserAccess() async {
    final permit = await getUserPermit();
    return permit == 'user' || permit == 'operator' || permit == 'admin';
  }

  // Check if user needs verification
  static Future<bool> needsVerification() async {
    final user = await getUserData();
    return user != null && user.status != 'active';
  }

  // Helper function to get user ID as string
  static Future<String> getUserIdString() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Coba berbagai key yang mungkin
    if (prefs.containsKey('user_id')) {
      return prefs.getString('user_id')!;
    } else if (prefs.containsKey('id')) {
      return prefs.getString('id')!;
    } else {
      final user = await getUserData();
      return user?.id.toString() ?? '0';
    }
  }

  // Helper function to get user ID as integer
  static Future<int> getUserIdInt() async {
    final idString = await getUserIdString();
    return int.tryParse(idString) ?? 0;
  }
}