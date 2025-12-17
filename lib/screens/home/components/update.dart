import 'package:flutter/material.dart';
import 'package:madurasa/models/food.dart';
import 'package:madurasa/screens/home/pages/details.dart';
import 'package:madurasa/themes/themes.dart';

class Update extends StatelessWidget {
  const Update({super.key, required this.info});

  final FoodList info;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              FoodDetail.nameRoute,
              arguments: {
                'imageUrl': info.imageUrl,
                'title': info.title,
                'description': info.description,
                'origin': info.origin,
              },
            );
          },
          child: Hero(
            tag: info.imageUrl,
            child: Container(
              height: 160,
              width: 110,
              margin: const EdgeInsets.only(top: 5, right: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: NetworkImage(info.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          margin: const EdgeInsets.only(left: 5, right: 15),
          child: Text(
            info.title,
            style: semiBoldText12.copyWith(color: blackColor),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 5, right: 15),
          child: Text(
            info.description,
            style: mediumText10.copyWith(color: greyColor),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
