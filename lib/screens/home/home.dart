import 'package:flutter/material.dart';
import 'package:madurasa/models/food.dart';
import 'package:madurasa/screens/home/pages/details.dart';
import 'package:madurasa/services/auth_service.dart';
import 'package:madurasa/screens/home/components/history.dart';
import 'package:madurasa/themes/themes.dart';

class HomePage extends StatefulWidget {
  static const nameRoute = '/homePage';
  const HomePage({Key? key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // List Categories
  List<String> _categories = [
    'Semua Resep',
    'Sarapan',
    'Makan Siang',
    'Berkuah',
    'Pencuci Mulut',
    'Makan Malam',
  ];

  int _isSelected = 0;
  late Future<List<FoodList>> futureFoods;
  late Future<Map<String, dynamic>> _userDataFuture;
  final GlobalKey _profileMenuKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    futureFoods = fetchFoods();
    _userDataFuture = _getUserData();
  }

  Future<Map<String, dynamic>> _getUserData() async {
    final user = await AuthService.getUserData();
    if (user != null) {
      return {
        'name': user.name,
        'permit': user.permit,
        'email': user.email,
        'username': user.username,
        'status': user.status,
      };
    }
    return {};
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'SELAMAT PAGI';
    } else if (hour < 15) {
      return 'SELAMAT SIANG';
    } else if (hour < 18) {
      return 'SELAMAT SORE';
    } else {
      return 'SELAMAT MALAM';
    }
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'U';
  }

  Color _getBadgeColor(String permit) {
    switch (permit) {
      case 'admin':
        return Colors.red;
      case 'operator':
        return Colors.blue;
      case 'user':
        return greenColor;
      default:
        return greenColor;
    }
  }

  String _getBadgeText(String permit) {
    switch (permit) {
      case 'admin':
        return 'ADMIN';
      case 'operator':
        return 'OPERATOR';
      case 'user':
        return 'USER';
      default:
        return 'USER';
    }
  }

  // Fungsi untuk menampilkan menu logout
  void _showLogoutMenu(BuildContext context, Offset offset) async {
    final RenderBox renderBox =
        _profileMenuKey.currentContext!.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    await showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy + renderBox.size.height,
        position.dx + renderBox.size.width,
        position.dy + renderBox.size.height + 100,
      ),
      items: [
        PopupMenuItem(
          height: 40,
          child: Row(
            children: [
              Icon(Icons.person, size: 20, color: greenColor),
              SizedBox(width: 10),
              Text('Profil', style: mediumText12.copyWith(color: blackColor)),
            ],
          ),
          onTap: () {
            Navigator.pushNamed(context, '/user');
          },
        ),
        PopupMenuItem(
          height: 40,
          child: Row(
            children: [
              Icon(Icons.settings, size: 20, color: greenColor),
              SizedBox(width: 10),
              Text(
                'Pengaturan',
                style: mediumText12.copyWith(color: blackColor),
              ),
            ],
          ),
          onTap: () {
            // Navigate to settings
          },
        ),
        PopupMenuItem(
          height: 40,
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.red),
              SizedBox(width: 10),
              Text('Keluar', style: mediumText12.copyWith(color: Colors.red)),
            ],
          ),
          onTap: () {
            _showLogoutConfirmation(context);
          },
        ),
      ],
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  // Fungsi konfirmasi logout
  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          'Konfirmasi Keluar',
          style: semiBoldText16.copyWith(color: blackColor),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.logout_rounded, size: 50, color: Colors.red),
            SizedBox(height: 15),
            Text(
              'Apakah Anda yakin ingin keluar dari aplikasi?',
              style: regularText12.copyWith(color: greyColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: greyColor,
                    side: BorderSide(color: greyColor.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    'Batal',
                    style: mediumText12.copyWith(color: greyColor),
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _performLogout(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    'Keluar',
                    style: mediumText12.copyWith(color: whiteColor),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Fungsi logout
  Future<void> _performLogout(BuildContext context) async {
    try {
      // Tampilkan pesan sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Anda telah berhasil keluar",
            style: mediumText12.copyWith(color: whiteColor),
          ),
          backgroundColor: greenColor,
          duration: const Duration(seconds: 2),
        ),
      );

      // Tunggu sebentar
      await Future.delayed(const Duration(milliseconds: 100));

      // Navigasi
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      // Tampilkan error langsung
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Gagal keluar: $e",
            style: mediumText12.copyWith(color: whiteColor),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget header() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _userDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            margin: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: whiteColor,
                  ),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: greenColor,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Memuat...',
                        style: regularText10.copyWith(color: greyColor),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '...',
                        style: semiBoldText12.copyWith(color: blackColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final userData = snapshot.data ?? {};
        final userName = userData['name'] ?? 'Pengguna';
        final userPermit = userData['permit'] ?? 'user';
        final userInitials = _getInitials(userName);

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
          child: Row(
            children: [
              // Profile Circle with Logout Menu
              GestureDetector(
                key: _profileMenuKey,
                onTap: () {
                  final RenderBox renderBox =
                      _profileMenuKey.currentContext!.findRenderObject()
                          as RenderBox;
                  final position = renderBox.localToGlobal(Offset.zero);
                  _showLogoutMenu(context, position);
                },
                onLongPress: () {
                  // Optional: Quick logout on long press
                  _showLogoutConfirmation(context);
                },
                child: Stack(
                  children: [
                    // Profile Circle
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: whiteColor,
                        border: Border.all(
                          color: _getBadgeColor(userPermit),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          userInitials,
                          style: semiBoldText16.copyWith(
                            color: _getBadgeColor(userPermit),
                          ),
                        ),
                      ),
                    ),
                    // Logout Indicator (Small dot)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: whiteColor, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baris pertama: Greeting
                    Text(
                      _getGreeting(),
                      style: regularText10.copyWith(color: greyColor),
                    ),

                    SizedBox(height: 2),

                    // Baris kedua: Nama dan Permit dalam satu baris
                    Row(
                      mainAxisSize: MainAxisSize
                          .min, // Agar row tidak mengambil full width
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Nama user
                        Flexible(
                          child: Text(
                            userName.length > 20
                                ? '${userName.substring(0, 20)}...'
                                : userName,
                            style: semiBoldText12.copyWith(color: blackColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        SizedBox(width: 4), // Spasi kecil antara nama dan badge
                        // Badge permit - ditempel rapat
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: _getBadgeColor(userPermit).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _getBadgeColor(
                                userPermit,
                              ).withOpacity(0.3),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            _getBadgeText(userPermit),
                            style: semiBoldText8.copyWith(
                              // Ukuran font lebih kecil
                              color: _getBadgeColor(userPermit),
                              fontSize: 8,
                              height:
                                  1.0, // Atur line height agar lebih compact
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Notification Icon
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      // Navigate to notifications
                    },
                    icon: Icon(
                      Icons.notifications_none,
                      color: blackColor,
                      size: 25,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget search() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Cari Resep Favorit Anda',
          hintStyle: extralightText12.copyWith(color: blackColor),
          fillColor: whiteColor,
          filled: true,
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
          isCollapsed: true,
          contentPadding: EdgeInsets.all(15),
          prefixIcon: Icon(Icons.search_rounded, color: greyColor),
          suffixIcon: InkWell(
            onTap: () {
              // Filter or advanced search
            },
            child: Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: greenColor,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Icon(
                Icons.filter_list_rounded,
                color: whiteColor,
                size: 20,
              ),
            ),
          ),
        ),
      )
    );
  }

  Widget history() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          History(
            image: 'assets/images/foods/soto-lamongan.png',
            title: 'Soto Lamongan',
            percent: '0.85',
            compleated: '85%',
          ),
          SizedBox(width: 10),
          History(
            image: 'assets/images/foods/bakso-malang.png',
            title: 'Bakso Malang',
            percent: '0.4',
            compleated: '40%',
          ),
          SizedBox(width: 10),
          History(
            image: 'assets/images/foods/nasi-tumpeng.png',
            title: 'Nasi Tumpeng',
            percent: '0.6',
            compleated: '60%',
          ),
        ],
      ),
    );
  }

  Widget categories(int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _isSelected = index;
        });
      },
      child: Container(
        margin: EdgeInsets.only(top: 0, right: 10),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _isSelected == index ? greenColor : trasparentColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isSelected == index
                ? greenColor
                : greyColor.withOpacity(0.3),
          ),
        ),
        child: Text(
          _categories[index],
          style: semiBoldText12.copyWith(
            color: _isSelected == index ? whiteColor : greyColor,
          ),
        ),
      )
    );
  }

  Widget listcategories() {
    return SingleChildScrollView(
      padding: EdgeInsets.only(left: 20),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories
            .asMap()
            .entries
            .map((MapEntry map) => categories(map.key))
            .toList(),
      ),
    );
  }

  Widget update() {
    return FutureBuilder<List<FoodList>>(
      future: futureFoods,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Center(
              child: CircularProgressIndicator(
                color: greenColor,
                strokeWidth: 3,
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 50, color: Colors.red),
                  SizedBox(height: 15),
                  Text(
                    'Terjadi kesalahan: ${snapshot.error}',
                    style: regularText12.copyWith(color: greyColor),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        futureFoods = fetchFoods();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: greenColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Coba Lagi',
                      style: mediumText12.copyWith(color: whiteColor),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 50, color: greyColor),
                  SizedBox(height: 15),
                  Text(
                    'Belum ada resep tersedia',
                    style: mediumText14.copyWith(color: greyColor),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Resep akan muncul di sini',
                    style: regularText12.copyWith(color: greyColor),
                  ),
                ],
              ),
            ),
          );
        }

        final foodLists = snapshot.data!;

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 0.8,
          ),
          itemCount: foodLists.length,
          itemBuilder: (context, index) {
            final food = foodLists[index];
            return _buildFoodCard(food, context);
          },
        );
      },
    );
  }

  Widget _buildFoodCard(FoodList food, BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          // Kirim data LENGKAP termasuk steps dan stepImages ke FoodDetail
          Navigator.pushNamed(
            context,
            FoodDetail.nameRoute,
            arguments: food.toJson(), // Kirim semua data termasuk steps
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Food Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
              child: Hero(
                tag: food.imageUrl,
                child: Image.network(
                  food.imageUrl,
                  height: 115, // Sesuaikan tinggi
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 160,
                      color: greyColor.withOpacity(0.1),
                      child: Icon(
                        Icons.restaurant_menu,
                        color: greyColor.withOpacity(0.3),
                        size: 40,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 160,
                      color: greyColor.withOpacity(0.1),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: greenColor,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Food Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    food.title,
                    style: semiBoldText14.copyWith(color: blackColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 6),

                  // Description - Maksimal 1 baris, 20 karakter
                  Text(
                    _truncateText(food.description),
                    style: regularText10.copyWith(color: greyColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 10),

                  // Info tentang jumlah step jika ada
                  if (food.totalValidSteps > 0)
                    Row(
                      children: [
                        Icon(Icons.list_alt, size: 12, color: greenColor),
                        SizedBox(width: 4),
                        Text(
                          '${food.totalValidSteps} langkah',
                          style: regularText8.copyWith(color: greenColor),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _truncateText(String text, {int maxLength = 20}) {
    if (text.length <= maxLength) {
      return text;
    }
    return '${text.substring(0, maxLength)}...';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: RefreshIndicator(
        color: greenColor,
        onRefresh: () async {
          setState(() {
            futureFoods = fetchFoods();
            _userDataFuture = _getUserData();
          });
        },
        child: ListView(
          children: [
            // Header Section
            Container(
              padding: EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: whiteColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [header()],
              ),
            ),
            SizedBox(height: 20),

            // Search Section
            search(),
            SizedBox(height: 15),

            // History Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Riwayat Memasak',
                    style: semiBoldText14.copyWith(color: blackColor),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to full history
                    },
                    child: Text(
                      'Lihat Semua',
                      style: mediumText12.copyWith(color: greenColor),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 3),
            history(),

            // Categories Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kategori',
                    style: semiBoldText14.copyWith(color: blackColor),
                  ),
                  IconButton(
                    onPressed: () {
                      // Show all categories
                    },
                    icon: Icon(Icons.more_horiz, color: greenColor, size: 24),
                  ),
                ],
              ),
            ),
            listcategories(),

            // Recipes Section
            Padding(
              padding: const EdgeInsets.only(left: 25, top: 10),
              child: Text(
                'Resep Terbaru',
                style: semiBoldText14.copyWith(color: blackColor),
              ),
            ),
            update(),

            SizedBox(height: 30),

            // Footer Info
            Container(
              padding: EdgeInsets.all(20),
              color: greenColor.withOpacity(0.05),
              child: Column(
                children: [
                  Text(
                    'Madu Rasa - Resep Masakan Madura',
                    style: semiBoldText12.copyWith(color: greenColor),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Temukan resep autentik khas Madura',
                    style: regularText10.copyWith(color: greyColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}