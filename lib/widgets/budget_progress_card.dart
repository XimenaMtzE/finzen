import 'package:flutter/material.dart';

class BudgetProgressCard extends StatelessWidget {
  final String name;
  final double progress; // 0..1

  const BudgetProgressCard({
    super.key,
    required this.name,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}
