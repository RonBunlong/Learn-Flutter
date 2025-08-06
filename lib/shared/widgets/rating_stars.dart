import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double starSize;
  final Color color;

  const RatingStars({
    super.key,
    required this.rating,
    this.starSize = 16.0,
    this.color = Colors.amber,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        IconData icon;
        if (index >= rating) {
          icon = Icons.star_border;
        } else if (index > rating - 1 && index < rating) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star;
        }
        return Icon(icon, color: color, size: starSize);
      }),
    );
  }
}