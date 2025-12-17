import 'package:flutter/material.dart';
import 'package:madurasa/themes/themes.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class History extends StatelessWidget {
  const History({
    super.key,
    required this.image,
    required this.title,
    required this.compleated,
    required this.percent,
  });

  final String image;
  final String title;
  final String compleated;
  final String percent; // nilai dari file lain (String)

  @override
  Widget build(BuildContext context) {
    // Convert String ke double untuk CircularPercentIndicator
    final double percentvalue = double.tryParse(percent) ?? 0.0;
    return Container(
      height: 170,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: whiteColor, //warna border
        border: Border.all(color: borderColor), //warna border
        borderRadius: BorderRadius.all(
          Radius.circular(10),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(5),
              child: Image.asset(
                image,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title, //String
                style: semiBoldText12.copyWith(color: blackColor),
              ),
              CircularPercentIndicator(
                reverse: true,
                radius: 30,
                lineWidth: 9,
                animation: true,
                percent: percentvalue, //String
                circularStrokeCap: CircularStrokeCap.round,
                progressColor: greenColor,
              ),
              Text(
                compleated, //String
                style: mediumText12.copyWith(color: greyColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
