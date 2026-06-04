import 'package:flutter/material.dart';
import '../screens/profile_screen.dart';
import '../core/utils/navigation_helper.dart';

class OnboardingWalkthrough extends StatefulWidget {
  const OnboardingWalkthrough({super.key});

  @override
  State<OnboardingWalkthrough> createState() => _OnboardingWalkthroughState();
}

class _OnboardingWalkthroughState extends State<OnboardingWalkthrough> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _isVisible = true;

  final List<Map<String, String>> _steps = [
    {
      'title': 'Alertas financieras',
      'body':
          'Recibe avisos cuando algo requiere tu atención: presupuestos, metas y cambios importantes en tus gastos.',
    },
    {
      'title': 'Proyección de metas',
      'body':
          'La app estima cuánto falta para completar tus metas usando tu ritmo de ahorro histórico.',
    },
    {
      'title': 'Notificaciones',
      'body':
          'Activa notificaciones para recibir alertas incluso cuando la app no esté abierta.',
    },
  ];

  void _complete() {
    if (!mounted) return;
    setState(() {
      _isVisible = false;
    });
  }

  void _skip() {
    if (!mounted) return;
    setState(() {
      _isVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nuevas funciones',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
                    TextButton(onPressed: _skip, child: const Text('Saltar')),
            ],
          ),
          SizedBox(
            height: 120,
            child: PageView.builder(
              controller: _controller,
              itemCount: _steps.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, idx) {
                final step = _steps[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step['title']!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step['body']!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(
                  _steps.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _index == i ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _index == i
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      NavigationHelper.push(
                        context,
                        const ProfileScreen(showAppBar: true),
                      );
                    },
                    child: const Text('Ir a Perfil'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _index == _steps.length - 1
                        ? _complete
                        : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    child: Text(
                      _index == _steps.length - 1 ? 'Entendido' : 'Siguiente',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
