import 'package:flutter/material.dart';

import '../core/layout/responsive.dart';
// theme-aware colors

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onPressed;
  final String ctaLabel;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onPressed,
    this.ctaLabel = 'Comenzar',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.xl),

              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.18),

                shape: BoxShape.circle,
              ),

              child: Icon(
                icon,
                size: 60,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            SizedBox(height: AppSpacing.xl),

            Text(
              title,

              textAlign: TextAlign.center,

              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: AppSpacing.sm),

            Text(
              subtitle,

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 15,

                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),

                height: 1.5,
              ),
            ),

            if (onPressed != null) ...[
              SizedBox(height: AppSpacing.xl),

              ElevatedButton(
                onPressed: onPressed,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,

                  foregroundColor: Theme.of(context).colorScheme.onPrimary,

                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                child: Text(ctaLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
