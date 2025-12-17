import 'package:flutter/material.dart';
import 'package:madurasa/themes/themes.dart';
import 'package:madurasa/models/food.dart'; // IMPORT FoodList
import 'package:madurasa/screens/home/pages/book_recipe.dart'; // IMPORT BookRecipe

class FoodDetail extends StatefulWidget {
  static const nameRoute = '/FoodDetail';
  const FoodDetail({super.key});

  @override
  State<FoodDetail> createState() => _FoodDetailState();
}

class _FoodDetailState extends State<FoodDetail> {
  @override
  Widget build(BuildContext context) {

    final Map<dynamic, dynamic> rawData = ModalRoute.of(context)?.settings.arguments as Map<dynamic, dynamic>;
    // Convert Map<dynamic, dynamic> to Map<String, dynamic>
    final Map<String, dynamic> data = rawData.map((key, value) => 
      MapEntry(key.toString(), value)
    );

    // Debug log untuk melihat data yang diterima
    print('=== DEBUG FoodDetail Data ===');
    print('ID: ${data['id']}');
    print('Title: ${data['title']}');
    print('Image URL: ${data['imageUrl']}');
    print('Has steps? ${_hasSteps(data)}');

    Widget header() {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        margin: EdgeInsets.only(
          top: 25,
          bottom: 15,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(
                Icons.chevron_left_rounded,
                size: 30,
              ),
            ),
            Text(
              'Foods Detail',
              style: semiBoldText16.copyWith(color: blackColor),
            ),
            Icon(
              Icons.share_outlined,
            ),
          ],
        ),
      );
    }

    Widget image() {
      final imageUrl = data['imageUrl']?.toString() ?? '';
      final tag = imageUrl.isNotEmpty ? imageUrl : 'food-${data['id']}';
      
      return Hero(
        tag: tag,
        child: Container(
          height: 267,
          width: 175,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            image: DecorationImage(
              fit: BoxFit.cover,
              image: NetworkImage(imageUrl.isNotEmpty ? imageUrl : 'https://via.placeholder.com/175x267?text=No+Image'),
              onError: (exception, stackTrace) {
                debugPrint("Gagal memuat gambar: $imageUrl");
              },
            ),
          ),
        ),
      );
    }

    Widget ratingInfo() {
      return Container(
        height: 60,
        margin: EdgeInsets.only(top: 25),
        padding: EdgeInsets.symmetric(
          vertical: 11,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: colorInfo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Text(
                    'Rating',
                    style: mediumText10.copyWith(color: greyColor),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '4.8',
                    style: semiBoldText14.copyWith(color: blackColor),
                  ),
                ],
              ),
              VerticalDivider(
                color: greyColor,
                thickness: 1,
              ),
              Column(
                children: [
                  Text(
                    'Pages',
                    style: mediumText10.copyWith(color: greyColor),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '15 Page',
                    style: semiBoldText14.copyWith(color: blackColor),
                  ),
                ],
              ),
              VerticalDivider(
                color: greyColor,
                thickness: 1,
              ),
              Column(
                children: [
                  Text(
                    'Language',
                    style: mediumText10.copyWith(color: greyColor),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'ID',
                    style: semiBoldText14.copyWith(color: blackColor),
                  ),
                ],
              ),
            ],
          ),
        )
      );
    }

    Widget saveButton() {
      return Positioned(
        top: 382,
        right: 30,
        child: Container(
          height: 50,
          width: 50,
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: greenColor,
            shape: BoxShape.circle
          ),
          child: Image.asset('assets/icons/save.png'),
        ),
      );
    }

    Widget readButton() {
      return Container(
        height: 50,
        width: double.infinity,
        margin: EdgeInsets.only(top: 30),
        child: TextButton(
          onPressed: () {
            // Extract cover filename from imageUrl
            // ignore: unused_local_variable
            String cover = '';
            if (data['imageUrl'] != null && data['imageUrl'] is String) {
              final url = data['imageUrl'] as String;
              if (url.contains('/assets/images/foods/')) {
                cover = url.split('/assets/images/foods/').last;
              } else {
                cover = url.split('/').last;
              }
            }

            // Create FoodList object from data with steps and stepImages
            final food = FoodList(
              id: data['id']?.toString() ?? '0',
              imageUrl: data['imageUrl']?.toString() ?? '',
              title: data['title']?.toString().trim() ?? 'Tanpa Judul',
              description: data['description']?.toString().trim() ?? '',
              origin: data['origin']?.toString().trim() ?? '',
              created: data['created']?.toString(),
              posted: data['posted']?.toString() ?? 'Admin',
              category: data['category']?.toString() ?? 'Umum',
              admin: data['admin']?.toString(),
              source: data['source']?.toString(),
              ingredient: data['ingredient']?.toString(),
              material: data['material']?.toString(),
              steps: _extractStepsFromData(data), // Extract steps from data
              stepImages: _extractStepImagesFromData(data), // Extract step images from data
            );
            
            // Debug: Print step information
            print('=== DEBUG BookRecipe Navigation ===');
            print('Food ID: ${food.id}');
            print('Total Steps: ${food.totalValidSteps}');
            print('Has Steps: ${food.hasSteps}');
            
            // Navigate to Book Recipe
            Navigator.pushNamed(
              context,
              BookRecipe.nameRoute,
              arguments: food,
            );
          },
          style: TextButton.styleFrom(
            backgroundColor: greenColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Text(
            'Baca Sekarang',
            style: semiBoldText20.copyWith(color: whiteColor),
          ),
        ),
      );
    }

    Widget description() {
      final title = data['title']?.toString().trim() ?? 'Tanpa Judul';
      final description = data['description']?.toString().trim() ?? 'Tidak ada deskripsi';
      final origin = data['origin']?.toString().trim() ?? 'Tidak ada informasi sejarah';
      final category = data['category']?.toString() ?? 'Umum';
      final posted = data['posted']?.toString() ?? 'Admin';

      return Container(
        margin: EdgeInsets.only(top: 50),
        padding: EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(30),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Category
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: semiBoldText18.copyWith(color: blackColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8),
                      
                      // Category Badge
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: greenColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: greenColor.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          category,
                          style: semiBoldText12.copyWith(color: greenColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 10),
              
            Text(
              'Deskripsi',
              style: semiBoldText16.copyWith(color: blackColor),
            ),

            // Description
            Text(
              description,
              style: mediumText14.copyWith(color: greyColor),
            ),
            
            SizedBox(height: 20),
            
            // Origin Section
            Text(
              'Sejarah',
              style: semiBoldText16.copyWith(color: blackColor),
            ),
            SizedBox(height: 8),
            Text(
              origin,
              style: mediumText14.copyWith(color: greyColor, height: 1.5),
            ),

            SizedBox(height: 25),

            // Posted By Info
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 16,
                  color: greenColor,
                ),
                SizedBox(width: 8),
                Text(
                  'Posted by: ',
                  style: mediumText12.copyWith(color: greyColor),
                ),
                Text(
                  posted,
                  style: semiBoldText12.copyWith(color: blackColor),
                ),
              ],
            ),
            
            SizedBox(height: 10),
            
            // Steps Info
            Row(
              children: [
                Icon(
                  Icons.list_alt,
                  size: 16,
                  color: greenColor,
                ),
                SizedBox(width: 8),
                Text(
                  'Langkah Memasak: ',
                  style: mediumText12.copyWith(color: greyColor),
                ),
                Text(
                  _hasSteps(data) ? '${_countSteps(data)} langkah' : 'Belum tersedia',
                  style: semiBoldText12.copyWith(color: _hasSteps(data) ? greenColor : Colors.orange),
                ),
              ],
            ),
            
            SizedBox(height: 15),
            
            // Rating Info
            ratingInfo(),
            
            SizedBox(height: 25),
            
            // Read Now Button
            readButton(),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: ListView(
        children: [
          Stack(
            children: [
              Column(
                children: [
                  header(),
                  SizedBox(height: 20),
                  image(),
                  description(),
                ],
              ),
              saveButton(),
            ],
          ),
        ],
      ),
    );
  }

  // Helper method to extract steps from data (1-50)
  Map<String, String?> _extractStepsFromData(Map<String, dynamic> data) {
    final Map<String, String?> steps = {};
    
    // Check for steps 1-50
    for (int i = 1; i <= 50; i++) {
      final stepKey = 'step$i';
      if (data.containsKey(stepKey)) {
        final stepValue = data[stepKey]?.toString();
        if (stepValue != null && stepValue.isNotEmpty && stepValue.toLowerCase() != 'null') {
          steps[stepKey] = stepValue;
          print('Found $stepKey: $stepValue');
        }
      }
    }
    
    print('Total steps extracted: ${steps.length}');
    return steps;
  }

  // Helper method to extract step images from data (1-50)
  Map<String, String?> _extractStepImagesFromData(Map<String, dynamic> data) {
    final Map<String, String?> stepImages = {};
    
    // Check for step images 1-50
    for (int i = 1; i <= 50; i++) {
      final imgKey = 'img$i';
      if (data.containsKey(imgKey)) {
        final imgValue = data[imgKey]?.toString();
        if (imgValue != null && imgValue.isNotEmpty && imgValue.toLowerCase() != 'null') {
          stepImages[imgKey] = imgValue;
          print('Found $imgKey: $imgValue');
        }
      }
    }
    
    print('Total step images extracted: ${stepImages.length}');
    return stepImages;
  }
  
  // Helper method to check if data has steps
  bool _hasSteps(Map<String, dynamic> data) {
    for (int i = 1; i <= 50; i++) {
      if (data.containsKey('step$i')) {
        final stepValue = data['step$i']?.toString();
        if (stepValue != null && stepValue.isNotEmpty && stepValue.toLowerCase() != 'null') {
          return true;
        }
      }
    }
    return false;
  }
  
  // Helper method to count steps
  int _countSteps(Map<String, dynamic> data) {
    int count = 0;
    for (int i = 1; i <= 50; i++) {
      if (data.containsKey('step$i')) {
        final stepValue = data['step$i']?.toString();
        if (stepValue != null && stepValue.isNotEmpty && stepValue.toLowerCase() != 'null') {
          count++;
        }
      }
    }
    return count;
  }
}