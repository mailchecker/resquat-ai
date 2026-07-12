import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final String label;
  final int value; // 1~5
  final ValueChanged<int> onChanged;
  final int maxStars;

  const StarRating({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.maxStars = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(label)),
        ...List.generate(maxStars, (i) {
          final filled = i < value;
          return IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              filled ? Icons.star : Icons.star_border,
              color: Colors.amber,
            ),
            onPressed: () => onChanged(i + 1),
          );
        }),
      ],
    );
  }
}
