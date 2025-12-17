import 'dart:convert';
import 'package:http/http.dart' as http;

class FoodList {
  final String id;
  String imageUrl;
  String title;
  String description;
  String origin;
  final String? created;
  final String posted;
  final String category;
  final String? admin;
  
  // Field tambahan untuk data lengkap
  final String? source;
  final String? ingredient;
  final String? material;
  
  // Field untuk step dinamis (1-50) - BISA NULL
  final Map<String, String?> steps; // step1, step2, ...
  final Map<String, String?> stepImages; // img1, img2, ...

  FoodList({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.origin,
    this.created,
    required this.posted,
    required this.category,
    this.admin,
    this.source,
    this.ingredient,
    this.material,
    required this.steps, // Tetap required tapi akan diisi dengan Map kosong jika tidak ada
    required this.stepImages,
  });

  factory FoodList.fromJson(Map<String, dynamic> json) {
    // Helper function untuk mendapatkan nama pengupload
    String getPostedValue() {
      if (json['posted'] != null && json['posted'].toString().trim().isNotEmpty) {
        String postedValue = json['posted'].toString();
        
        final postedMap = {
          'operator': 'Operator',
          'admin': 'Administrator',
          'user': 'Pengguna',
        };
        
        return postedMap[postedValue.toLowerCase()] ?? postedValue;
      }
      
      final adminId = json['admin']?.toString() ?? '0';
      if (adminId != "0") {
        final adminMap = {
          '0': 'Administrator',
          '34': 'Operator Madurasa',
          '1': 'Super Admin',
          '2': 'Chef Budi',
        };
        return adminMap[adminId] ?? 'User $adminId';
      }
      
      return 'Administrator';
    }

    // Helper function untuk mendapatkan kategori
    String getCategoryValue() {
      if (json['category'] != null && json['category'].toString().trim().isNotEmpty) {
        final categoryStr = json['category'].toString();
        
        if (categoryStr.contains(',')) {
          final ids = categoryStr.split(',').map((e) => e.trim()).toList();
          final categoryMap = {
            '1': 'Sarapan',
            '2': 'Makan Siang', 
            '3': 'Berkuah',
            '4': 'Pencuci Mulut',
            '5': 'Makan Malam',
            '6': 'Traditional',
          };
          
          final categories = ids
              .map((id) => categoryMap[id] ?? 'Kategori $id')
              .where((cat) => cat.isNotEmpty)
              .toList();
          
          return categories.isNotEmpty ? categories.join(', ') : 'Makanan';
        }
        
        final categoryMap = {
          '1': 'Sarapan',
          '2': 'Makan Siang', 
          '3': 'Berkuah',
          '4': 'Pencuci Mulut',
          '5': 'Makan Malam',
          '6': 'Traditional',
          'Main Course': 'Makan Siang',
          'Dessert': 'Pencuci Mulut',
          'Appetizer': 'Hidangan Pembuka',
          'Traditional': 'Traditional',
        };
        
        return categoryMap[categoryStr] ?? categoryStr;
      }
      
      final title = (json['title'] ?? '').toLowerCase();
      
      if (title.contains('soto') || title.contains('tengkleng')) return 'Berkuah';
      if (title.contains('rendang') || title.contains('pecel')) return 'Makan Siang';
      if (title.contains('mie ayam') || title.contains('mie')) return 'Makan Siang';
      if (title.contains('sate')) return 'Makan Malam';
      if (title.contains('papeda')) return 'Traditional';
      
      return 'Makanan';
    }

    // Ekstrak semua step dan gambar step dari JSON
    final Map<String, String?> steps = {};
    final Map<String, String?> stepImages = {};
    
    // Loop untuk step 1-50
    for (int i = 1; i <= 50; i++) {
      final stepKey = 'step$i';
      final imgKey = 'img$i';
      
      if (json.containsKey(stepKey)) {
        final stepValue = json[stepKey];
        if (stepValue != null && stepValue.toString().isNotEmpty && stepValue.toString().toLowerCase() != 'null') {
          steps[stepKey] = stepValue.toString();
        }
      }
      
      if (json.containsKey(imgKey)) {
        final imgValue = json[imgKey];
        if (imgValue != null && imgValue.toString().isNotEmpty && imgValue.toString().toLowerCase() != 'null') {
          stepImages[imgKey] = imgValue.toString();
        }
      }
    }

    // Buat URL gambar lengkap
    String imageUrl;
    if (json['imageUrl'] != null && json['imageUrl'].toString().startsWith('http')) {
      // Jika sudah ada imageUrl lengkap
      imageUrl = json['imageUrl'].toString();
    } else if (json['cover'] != null && json['cover'].toString().isNotEmpty) {
      // Jika hanya ada nama file cover
      imageUrl = "https://bungiqbal.radius.my.id/assets/images/foods/${json['cover']}";
    } else {
      // Fallback
      imageUrl = '';
    }

    return FoodList(
      id: json['id']?.toString() ?? '0',
      imageUrl: imageUrl,
      title: json['title']?.toString().trim() ?? 'Tanpa Judul',
      description: json['description']?.toString().trim() ?? '',
      origin: json['origin']?.toString().trim() ?? '',
      created: json['created']?.toString(),
      posted: getPostedValue(),
      category: getCategoryValue(),
      admin: json['admin']?.toString(),
      source: json['source']?.toString(),
      ingredient: json['ingredient']?.toString(),
      material: json['material']?.toString(),
      steps: steps,
      stepImages: stepImages,
    );
  }

  Map<String, dynamic> toJson() {
    // Buat Map dasar dengan SEMUA field yang diperlukan
    final Map<String, dynamic> data = {
      'id': id,
      'title': title,
      'description': description,
      'origin': origin,
      'category': category,
      'imageUrl': imageUrl, // URL LENGKAP untuk details.dart dan book_recipe.dart
      'cover': imageUrl.replaceFirst('https://bungiqbal.radius.my.id/assets/images/foods/', ''),
      'source': source,
      'ingredient': ingredient,
      'material': material,
      'posted': posted,
      'admin': admin,
      'created': created,
    };
    
    // Tambahkan steps jika ada
    steps.forEach((key, value) {
      if (value != null) {
        data[key] = value;
      }
    });
    
    // Tambahkan stepImages jika ada
    stepImages.forEach((key, value) {
      if (value != null) {
        data[key] = value;
      }
    });
    
    return data;
  }
  
  // Helper method untuk mendapatkan total step yang valid
  int get totalValidSteps {
    return steps.length;
  }
  
  // Helper method untuk mendapatkan step dengan nomor tertentu
  String? getStep(int stepNumber) {
    return steps['step$stepNumber'];
  }
  
  // Helper method untuk mendapatkan gambar step dengan nomor tertentu
  String? getStepImage(int stepNumber) {
    return stepImages['img$stepNumber'];
  }
  
  // Helper method untuk mendapatkan semua step yang valid dengan nomornya
  List<Map<String, dynamic>> getStepList() {
    final List<Map<String, dynamic>> stepList = [];
    
    // Dapatkan semua step keys dan urutkan secara numerik
    final stepKeys = steps.keys.toList()
      ..sort((a, b) {
        final aNum = int.tryParse(a.replaceAll('step', '')) ?? 0;
        final bNum = int.tryParse(b.replaceAll('step', '')) ?? 0;
        return aNum.compareTo(bNum);
      });
    
    for (final stepKey in stepKeys) {
      final stepNumber = int.tryParse(stepKey.replaceAll('step', '')) ?? 0;
      if (stepNumber > 0 && steps[stepKey] != null) {
        stepList.add({
          'stepNumber': stepNumber,
          'text': steps[stepKey]!,
          'imageUrl': stepImages['img$stepNumber'],
        });
      }
    }
    
    return stepList;
  }
  
  // Helper untuk mengecek apakah memiliki step
  bool get hasSteps {
    return steps.isNotEmpty;
  }
}

Future<List<FoodList>> fetchFoods() async {
  try {
    final response = await http.get(
      Uri.parse('https://bungiqbal.radius.my.id/api/mobile/food.php'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      List<dynamic> foodsJson;
      
      if (data is Map<String, dynamic> && data.containsKey('foods')) {
        foodsJson = data['foods'];
      } else if (data is List) {
        foodsJson = data;
      } else {
        throw Exception('Format data tidak dikenali');
      }
      
      // Parse semua food
      List<FoodList> foods = [];
      for (int i = 0; i < foodsJson.length; i++) {
        try {
          final food = FoodList.fromJson(foodsJson[i]);
          foods.add(food);
        // ignore: unused_catch_stack
        } catch (e, stackTrace) {
          print('ERROR: Failed to parse food at index $i: $e');
        }
      }

      // Sort by created date (newest first)
      foods.sort((a, b) {
        DateTime dateA = DateTime.tryParse(a.created ?? '') ?? DateTime(1970);
        DateTime dateB = DateTime.tryParse(b.created ?? '') ?? DateTime(1970);
        return dateB.compareTo(dateA);
      });

      return foods;
    } else {
      throw Exception('Gagal memuat data makanan: ${response.statusCode}');
    }
  // ignore: unused_catch_stack
  } catch (e, stackTrace) {
    print('ERROR in fetchFoods: $e');
    rethrow;
  }
}

// Fungsi untuk mengambil single food by ID (jika diperlukan)
Future<FoodList?> fetchFoodById(String foodId) async {
  try {
    final response = await http.get(
      Uri.parse('https://bungiqbal.radius.my.id/api/mobile/food.php?id=$foodId'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      if (data is Map<String, dynamic>) {
        return FoodList.fromJson(data);
      } else if (data is List && data.isNotEmpty) {
        return FoodList.fromJson(data[0]);
      } else {
        return null;
      }
    } else {
      return null;
    }
  // ignore: unused_catch_stack
  } catch (e, stackTrace) {
    print('ERROR in fetchFoodById: $e');
    return null;
  }
}