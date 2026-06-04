import 'package:flutter/material.dart';

import '../core/layout/responsive.dart';
// theme-aware colors

import 'login_screen.dart';
import 'register_screen.dart';
import '../core/utils/navigation_helper.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(),

              Icon(
                Icons.account_balance_wallet_rounded,
                size: 120,
                color: Theme.of(context).colorScheme.primary,
              ),

              SizedBox(height: AppSpacing.xl),

              const Text(
                'Organiza tus finanzas de manera simple',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: AppSpacing.md),

              Text(
                'Controla gastos, crea metas y mejora tus hábitos financieros.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    NavigationHelper.push(context, const RegisterScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Crear cuenta',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),

              SizedBox(height: AppSpacing.md),

              TextButton(
                onPressed: () {
                  NavigationHelper.push(context, const LoginScreen());
                },
                child: const Text(
                  'Iniciar sesión',
                  style: TextStyle(fontSize: 16),
                ),
              ),

              SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
