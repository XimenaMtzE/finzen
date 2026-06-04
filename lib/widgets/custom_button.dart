import 'package:flutter/material.dart';

// theme-aware colors

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,

        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.secondary.withValues(alpha: 0.14),

                borderRadius: BorderRadius.circular(20),
              ),

              child: Icon(icon, color: Theme.of(context).colorScheme.primary),
            ),

            const SizedBox(height: 10),

            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
