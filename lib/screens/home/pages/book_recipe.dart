import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:madurasa/models/food.dart';
import 'package:madurasa/services/history_service.dart';
import 'package:madurasa/themes/themes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookRecipe extends StatefulWidget {
  static const String nameRoute = '/book-recipe';

  final FoodList food;

  const BookRecipe({Key? key, required this.food}) : super(key: key);

  @override
  _BookRecipeState createState() => _BookRecipeState();
}

class _BookRecipeState extends State<BookRecipe> {
  int _currentPage = 0;
  late PageController _pageController;
  List<Map<String, dynamic>> _pages = [];
  String? _userId;
  bool _isBookmarked = false;
  bool _isLoading = true;
  int _totalSteps = 0;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    print('🔍 BookRecipe Init:');
    print('   Food ID: ${widget.food.id}');
    print('   Food Title: ${widget.food.title}');
    print('   Total Steps: ${widget.food.totalValidSteps}');
    print('   Steps available: ${widget.food.steps.isNotEmpty}');

    _loadUserData();
    Future.delayed(Duration.zero, () {
      _initializePages();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _initializePages() {
    try {
      print('📄 Initializing pages...');

      // Reset data
      _pages = [];

      // Dapatkan semua step yang valid
      final stepList = widget.food.getStepList();
      _totalSteps = stepList.length;

      print('✅ Total steps found: $_totalSteps');

      // Bangun halaman-halaman
      _pages = [
        {
          'title': 'Cover',
          'content': _buildCoverPage(),
          'isCover': true,
          'isStep': false,
        },
        {
          'title': 'Deskripsi',
          'content': _buildDescriptionPage(),
          'isStep': false,
        },
        {'title': 'Sejarah', 'content': _buildOriginPage(), 'isStep': false},
        {
          'title': 'Bahan-bahan',
          'content': _buildIngredientsPage(),
          'isStep': false,
        },
      ];

      // Tambahkan langkah-langkah memasak jika ada
      if (stepList.isNotEmpty) {
        for (var step in stepList) {
          _pages.add({
            'title': 'Langkah ${step['stepNumber']}',
            'content': _buildStepPage(
              step['stepNumber'] as int,
              step['text'] as String,
              step['imageUrl'] as String?,
            ),
            'stepNumber': step['stepNumber'],
            'isStep': true,
          });
        }
      } else {
        // Jika tidak ada langkah, tambahkan placeholder
        _pages.add({
          'title': 'Petunjuk',
          'content': _buildNoStepsPage(),
          'isStep': true,
        });
        _totalSteps = 1;
      }

      _totalPages = _pages.length;

      print('✅ Total pages built: $_totalPages');

      if (mounted) {
        setState(() {});
      }
    } catch (e, stackTrace) {
      print('❌ Error initializing pages: $e');
      print('Stack trace: $stackTrace');

      // Fallback UI
      _pages = [
        {
          'title': 'Error',
          'content': Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 20),
                  Text(
                    'Error memuat resep',
                    style: semiBoldText16.copyWith(color: greyColor),
                  ),
                ],
              ),
            ),
          ),
        },
      ];

      if (mounted) {
        setState(() {
          _totalSteps = 0;
          _totalPages = _pages.length;
        });
      }
    }
  }

  // GANTI fungsi _loadUserData() dengan ini:

  Future<void> _loadUserData() async {
    try {
      print('👤 Loading user data...');
      final prefs = await SharedPreferences.getInstance();

      // Coba beberapa kemungkinan key
      String? userDataString;

      // 1. Coba key 'userData' (dari auth_service.dart)
      userDataString = prefs.getString('userData');
      print(
        '📦 Try key "userData": ${userDataString != null ? "Found" : "Not found"}',
      );

      // 2. Coba key 'user_data' (jika ada)
      if (userDataString == null) {
        userDataString = prefs.getString('user_data');
        print(
          '📦 Try key "user_data": ${userDataString != null ? "Found" : "Not found"}',
        );
      }

      // 3. Coba key 'user' (jika ada)
      if (userDataString == null) {
        userDataString = prefs.getString('user');
        print(
          '📦 Try key "user": ${userDataString != null ? "Found" : "Not found"}',
        );
      }

      if (userDataString != null && userDataString.isNotEmpty) {
        print('✅ Raw user data found: ${userDataString.length} chars');
        final user = jsonDecode(userDataString);

        // Debug: print semua key yang ada
        print('🔑 User data keys: ${user.keys.toList()}');
        print('📋 User data values:');
        user.forEach((key, value) {
          print('   $key: $value');
        });

        // Cari user_id dari berbagai kemungkinan key
        String? userId;

        // Priority 1: 'id' (int atau string)
        if (user['id'] != null) {
          userId = user['id'].toString();
          print('✅ Found user_id from "id": $userId');
        }
        // Priority 2: 'user_id'
        else if (user['user_id'] != null) {
          userId = user['user_id'].toString();
          print('✅ Found user_id from "user_id": $userId');
        }
        // Priority 3: 'userId'
        else if (user['userId'] != null) {
          userId = user['userId'].toString();
          print('✅ Found user_id from "userId": $userId');
        }
        // Priority 4: 'uid'
        else if (user['uid'] != null) {
          userId = user['uid'].toString();
          print('✅ Found user_id from "uid": $userId');
        }

        if (userId != null &&
            userId.isNotEmpty &&
            userId != "0" &&
            userId != "null") {
          setState(() {
            _userId = userId;
          });
          print('✅ User ID successfully loaded: $_userId');
          await _checkBookmarkStatus();
        } else {
          print('⚠️ User ID is invalid or not found');
          print('   Available keys: ${user.keys.toList()}');
        }
      } else {
        print('❌ No user data found in SharedPreferences');
        print('   Available keys in SharedPreferences:');
        final keys = prefs.getKeys();
        keys.forEach((key) {
          print('   - $key');
        });
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _checkBookmarkStatus() async {
    if (_userId == null || _userId!.isEmpty || _userId == "0") {
      print('⚠️ Cannot check bookmark: Invalid User ID');
      return;
    }

    try {
      print('📌 Checking bookmark status...');
      final bookmarks = await HistoryService.getBookmarks(_userId!);
      setState(() {
        _isBookmarked = bookmarks.any((food) => food.id == widget.food.id);
      });
      print('✅ Bookmark status: $_isBookmarked');
    } catch (e) {
      print('❌ Error checking bookmark status: $e');
    }
  }

  Future<void> _toggleBookmark() async {
    if (_userId == null || _userId!.isEmpty || _userId == "0") {
      print('⚠️ Cannot toggle bookmark: Invalid User ID');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Silakan login terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final result = await HistoryService.toggleBookmark(
        userId: _userId!,
        foodId: widget.food.id,
        isBookmarked: _isBookmarked,
      );

      if (result['status'] == 'success') {
        setState(() {
          _isBookmarked = !_isBookmarked;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isBookmarked
                  ? 'Ditambahkan ke Bookmark'
                  : 'Dihapus dari Bookmark',
              style: mediumText12.copyWith(color: whiteColor),
            ),
            backgroundColor: greenColor,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ Error toggling bookmark: $e');
    }
  }

  Future<void> _updateReadingProgress() async {
    // Validasi user_id
    if (_userId == null || _userId!.isEmpty || _userId == "0") {
      print('⚠️ [SKIP] Cannot update progress: User ID is invalid');
      print('   Current User ID: $_userId');
      return;
    }

    // Validasi food_id
    if (widget.food.id.isEmpty || widget.food.id == "0") {
      print('⚠️ [SKIP] Cannot update progress: Food ID is invalid');
      return;
    }

    try {
      // Hitung progress (mulai dari halaman pertama)
      double readingProgress = (_currentPage + 1) / _totalPages;
      int currentStep = (readingProgress * _totalSteps).round();

      // Pastikan currentStep valid
      if (currentStep < 1) currentStep = 1;
      if (currentStep > _totalSteps) currentStep = _totalSteps;
      if (_totalSteps == 0) currentStep = 1;

      print('=' * 50);
      print('🔄 UPDATE READING PROGRESS:');
      print('   👤 User ID: $_userId');
      print('   🍲 Food ID: ${widget.food.id}');
      print('   📖 Food Title: ${widget.food.title}');
      print('   📄 Current Page: ${_currentPage + 1} of $_totalPages');
      print(
        '   📈 Reading Progress: ${(readingProgress * 100).toStringAsFixed(1)}%',
      );
      print('   🚶 Current Step: $currentStep');
      print('   🎯 Total Steps: $_totalSteps');
      print('=' * 50);

      // Kirim ke API
      final result = await HistoryService.updateProgress(
        userId: _userId!,
        foodId: widget.food.id,
        currentStep: currentStep,
        totalSteps: _totalSteps > 0 ? _totalSteps : 1,
      );

      print('📡 API Response:');
      print('   Status: ${result['status']}');
      print('   Message: ${result['message']}');

      if (result['status'] == 'success') {
        print('✅ SUCCESS: History saved to database!');
        if (result.containsKey('id')) {
          print('   History ID: ${result['id']}');
          print('   Percentage: ${result['percentage'] ?? 'N/A'}%');
        }
      } else {
        print('❌ FAILED: ${result['message']}');
      }
    } catch (e, stackTrace) {
      print('❌ ERROR in _updateReadingProgress:');
      print('   Error: $e');
      print('   Stack: $stackTrace');
    }
  }

  Widget _buildCoverPage() {
    return Container(
      color: whiteColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                widget.food.imageUrl,
                width: double.infinity,
                fit: BoxFit.contain,
                height: 250,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 250,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: greenColor,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 250,
                    color: greyColor.withOpacity(0.1),
                    child: Center(
                      child: Icon(
                        Icons.restaurant_menu,
                        size: 60,
                        color: greyColor.withOpacity(0.3),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              widget.food.title,
              style: boldText18.copyWith(color: blackColor),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Resep Khas Madura',
            style: regularText12.copyWith(color: greyColor),
          ),
          SizedBox(height: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: greenColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: greenColor.withOpacity(0.3)),
            ),
            child: Text(
              _totalSteps > 0
                  ? '$_totalSteps Langkah Memasak'
                  : 'Resep Tanpa Langkah',
              style: mediumText12.copyWith(color: greenColor),
            ),
          ),
          SizedBox(height: 20),
          _buildProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildDescriptionPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Deskripsi', style: semiBoldText16.copyWith(color: blackColor)),
          SizedBox(height: 10),
          Text(
            widget.food.description.isNotEmpty
                ? widget.food.description
                : 'Tidak ada deskripsi tersedia',
            style: regularText14.copyWith(color: blackColor, height: 1.5),
          ),
          SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gambar Resep:',
                style: semiBoldText14.copyWith(color: blackColor),
              ),
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    widget.food.imageUrl,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    height: 220,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 220,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: greenColor,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 220,
                        color: greyColor.withOpacity(0.1),
                        child: Center(
                          child: Icon(
                            Icons.restaurant_menu,
                            size: 40,
                            color: greyColor.withOpacity(0.3),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOriginPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sejarah dan Asal-Usul',
            style: semiBoldText16.copyWith(color: blackColor),
          ),
          SizedBox(height: 10),
          Text(
            widget.food.origin.isNotEmpty
                ? widget.food.origin
                : 'Tidak ada informasi sejarah tersedia',
            style: regularText14.copyWith(color: blackColor, height: 1.5),
          ),
          SizedBox(height: 20),
          if (widget.food.source != null && widget.food.source!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gambar Asal-Usul:',
                  style: semiBoldText14.copyWith(color: blackColor),
                ),
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      'https://bungiqbal.radius.my.id/assets/images/foods/${widget.food.source}',
                      width: double.infinity,
                      fit: BoxFit.contain,
                      height: 220,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 220,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: greenColor,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 220,
                          color: greyColor.withOpacity(0.1),
                          child: Center(
                            child: Icon(
                              Icons.restaurant_menu,
                              size: 40,
                              color: greyColor.withOpacity(0.3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gambar Resep:',
                  style: semiBoldText14.copyWith(color: blackColor),
                ),
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      widget.food.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      height: 220,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 220,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: greenColor,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 220,
                          color: greyColor.withOpacity(0.1),
                          child: Center(
                            child: Icon(
                              Icons.restaurant_menu,
                              size: 40,
                              color: greyColor.withOpacity(0.3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildIngredientsPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bahan-bahan',
            style: semiBoldText16.copyWith(color: blackColor),
          ),
          SizedBox(height: 10),
          Text(
            (widget.food.ingredient ?? '').isNotEmpty
                ? widget.food.ingredient!
                : 'Tidak ada daftar bahan tersedia',
            style: regularText14.copyWith(color: blackColor, height: 1.5),
          ),
          SizedBox(height: 20),
          if (widget.food.material != null && widget.food.material!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gambar Bahan-bahan:',
                  style: semiBoldText14.copyWith(color: blackColor),
                ),
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      'https://bungiqbal.radius.my.id/assets/images/foods/${widget.food.material}',
                      width: double.infinity,
                      fit: BoxFit.contain,
                      height: 220,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 220,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: greenColor,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 220,
                          color: greyColor.withOpacity(0.1),
                          child: Center(
                            child: Icon(
                              Icons.restaurant_menu,
                              size: 40,
                              color: greyColor.withOpacity(0.3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStepPage(int stepNumber, String stepText, String? imageUrl) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: greenColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    stepNumber.toString(),
                    style: semiBoldText18.copyWith(color: whiteColor),
                  ),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LANGKAH $stepNumber',
                      style: semiBoldText14.copyWith(color: greenColor),
                    ),
                    Text(
                      'Dari $_totalSteps Langkah',
                      style: regularText12.copyWith(color: greyColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorInfo,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              stepText,
              style: regularText14.copyWith(color: blackColor, height: 1.6),
            ),
          ),
          SizedBox(height: 20),
          if (imageUrl != null && imageUrl.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Petunjuk Visual:',
                  style: semiBoldText14.copyWith(color: blackColor),
                ),
                SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      'https://bungiqbal.radius.my.id/assets/images/foods/$imageUrl',
                      width: double.infinity,
                      fit: BoxFit.contain,
                      height: 220,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 220,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: greenColor,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 220,
                          color: greyColor.withOpacity(0.1),
                          child: Center(
                            child: Icon(
                              Icons.photo_camera,
                              size: 40,
                              color: greyColor.withOpacity(0.3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: colorInfo,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_camera, size: 40, color: greyColor),
                    SizedBox(height: 10),
                    Text(
                      'Tidak ada gambar panduan',
                      style: regularText12.copyWith(color: greyColor),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoStepsPage() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt, size: 60, color: greyColor),
            SizedBox(height: 20),
            Text(
              'Instruksi Memasak',
              style: semiBoldText16.copyWith(color: blackColor),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              'Ikuti resep standar atau lihat petunjuk umum untuk jenis makanan ini.',
              style: regularText14.copyWith(color: greyColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final progress = _totalPages > 1 ? (_currentPage + 1) / _totalPages : 0.0;

    return Column(
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: colorInfo,
          valueColor: AlwaysStoppedAnimation<Color>(greenColor),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        SizedBox(height: 8),
        Text(
          '${(progress * 100).toInt()}% selesai',
          style: mediumText12.copyWith(color: greyColor),
        ),
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        return Container(
          width: 8,
          height: 8,
          margin: EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index
                ? greenColor
                : greyColor.withOpacity(0.3),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(child: CircularProgressIndicator(color: greenColor)),
      );
    }

    // Debug info
    print('📱 Build BookRecipe:');
    print('   User ID: $_userId');
    print('   Total Pages: $_totalPages');
    print('   Current Page: $_currentPage');

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left_rounded, color: blackColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Buku Resep',
          style: semiBoldText16.copyWith(color: blackColor),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _isBookmarked ? greenColor : greyColor,
            ),
            onPressed: _toggleBookmark,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _pages.isNotEmpty
                ? PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                      // Update progress setiap kali halaman berubah
                      _updateReadingProgress();
                    },
                    itemBuilder: (context, index) {
                      return Container(
                        margin: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: whiteColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _pages[index]['content'],
                      );
                    },
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: Colors.red),
                        SizedBox(height: 20),
                        Text(
                          'Gagal memuat halaman resep',
                          style: semiBoldText16.copyWith(color: greyColor),
                        ),
                      ],
                    ),
                  ),
          ),
          if (_pages.isNotEmpty)
            Container(
              padding: EdgeInsets.all(16),
              color: whiteColor,
              child: Column(
                children: [
                  _buildProgressIndicator(),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: _currentPage > 0
                            ? () {
                                _pageController.previousPage(
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: greenColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back, size: 16, color: whiteColor),
                            SizedBox(width: 8),
                            Text(
                              'Sebelumnya',
                              style: mediumText12.copyWith(color: whiteColor),
                            ),
                          ],
                        ),
                      ),
                      _buildPageIndicator(),
                      ElevatedButton(
                        onPressed: _currentPage < _pages.length - 1
                            ? () {
                                _pageController.nextPage(
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: greenColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Selanjutnya',
                              style: mediumText12.copyWith(color: whiteColor),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: whiteColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Halaman ${_currentPage + 1} dari $_totalPages',
                    style: regularText10.copyWith(color: greyColor),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
