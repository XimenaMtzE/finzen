import 'package:flutter/material.dart';

import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/onboarding_page.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      'icon': Icons.account_balance_wallet,
      'title': 'Controla tus finanzas',
      'description': 'Registra ingresos y gastos fácilmente.',
    },
    {
      'icon': Icons.bar_chart,
      'title': 'Analiza tus hábitos',
      'description': 'Visualiza estadísticas y tendencias.',
    },
    {
      'icon': Icons.flag,
      'title': 'Cumple tus metas',
      'description': 'Mantente enfocado en tus objetivos.',
    },
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finishOnboarding() async {
    if (!mounted) return;

    final nextScreen = AuthService.isLoggedIn
        ? const MainScreen()
        : const LoginScreen();

    NavigationHelper.pushReplacement(context, nextScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: finishOnboarding,
                    child: const Text('Omitir'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: controller,
                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },
                children: pages.map((page) {
                  return OnboardingPage(
                    icon: page['icon'] as IconData,
                    title: page['title'] as String,
                    description: page['description'] as String,
                  );
                }).toList(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.all(AppSpacing.xs),
                  height: 10,
                  width: currentPage == index ? 30 : 10,
                  decoration: BoxDecoration(
                    color: currentPage == index
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }),
            ),
            SizedBox(height: AppSpacing.xl),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (currentPage < pages.length - 1) {
                      controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                      return;
                    }

                    finishOnboarding();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    currentPage < pages.length - 1 ? 'Siguiente' : 'Comenzar',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
