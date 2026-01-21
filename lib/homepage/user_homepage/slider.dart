import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class HomeSlider extends StatelessWidget {
  const HomeSlider({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> sliderTexts = [
      "Donate Blood, Save Lives",
      "Be a Hero Today",
      "Join the LifeBlood Community",
    ];

    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        autoPlay: true,
        aspectRatio: 16 / 9,
        viewportFraction: 0.8,

        autoPlayInterval: Duration(seconds: 3),
        enlargeCenterPage: true,
      ),
      items: sliderTexts.map((text) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
