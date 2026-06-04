import 'package:flutter/material.dart';

import '../core/services/auth_service.dart';

class FinzenDrawer extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onSelectGoals;

  const FinzenDrawer({
    super.key,
    required this.currentIndex,
    required this.onSelectIndex,
    required this.onSelectGoals,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.currentUser;
    final userName = user?.name ?? 'Usuario';
    final userEmail = user?.email ?? 'usuario@finzen.com';

    return Drawer(
      child: Container(
        color: theme.scaffoldBackgroundColor,
        child: Column(
          children: [
            DrawerHeader(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primary.withValues(
                      alpha: 0.18,
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/finzen_logo.png',
                        fit: BoxFit.contain,
                        width: 32,
                        height: 32,
                        semanticLabel: 'FinZen logo',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          userName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          userEmail,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.75),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerTile(
                    icon: Icons.home_rounded,
                    label: 'Inicio',
                    selected: currentIndex == 0,
                    onTap: () => onSelectIndex(0),
                  ),
                  _DrawerTile(
                    icon: Icons.receipt_long_rounded,
                    label: 'Movimientos',
                    selected: currentIndex == 1,
                    onTap: () => onSelectIndex(1),
                  ),
                  _DrawerTile(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Presupuestos',
                    selected: currentIndex == 2,
                    onTap: () => onSelectIndex(2),
                  ),
                  _DrawerTile(
                    icon: Icons.flag_rounded,
                    label: 'Metas',
                    selected: false,
                    onTap: onSelectGoals,
                  ),
                  _DrawerTile(
                    icon: Icons.bar_chart_rounded,
                    label: 'Estadísticas',
                    selected: currentIndex == 3,
                    onTap: () => onSelectIndex(3),
                  ),
                  _DrawerTile(
                    icon: Icons.person_rounded,
                    label: 'Perfil',
                    selected: currentIndex == 4,
                    onTap: () => onSelectIndex(4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        icon,
        color: selected
            ? theme.colorScheme.primary
            : theme.textTheme.bodyLarge?.color,
      ),
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected
              ? theme.colorScheme.primary
              : theme.textTheme.bodyLarge?.color,
        ),
      ),
      selected: selected,
      selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      horizontalTitleGap: 0,
      onTap: onTap,
    );
  }
}
