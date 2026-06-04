import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/layout/responsive.dart';
import '../core/services/auth_service.dart';
import '../core/services/settings_service.dart';
import '../core/services/export_service.dart';
import '../core/services/pdf_export_service.dart';
import '../core/utils/navigation_helper.dart';
import '../models/transaction_model.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool showAppBar;

  const ProfileScreen({super.key, this.showAppBar = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isDarkMode = false;
  bool notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    isDarkMode = SettingsService.themeNotifier.value == ThemeMode.dark;
    notificationsEnabled = SettingsService.notificationsEnabledNotifier.value;
  }

  Future<void> saveSettings() async {
    await SettingsService.saveSettings(
      isDarkMode: isDarkMode,
      notificationsEnabled: notificationsEnabled,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Configuración guardada')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ValueListenableBuilder(
      valueListenable: AuthService.currentUserNotifier,
      builder: (context, user, _) {
        if (user == null) {
          return Center(
            child: Text(
              'No hay sesión activa.',
              style: theme.textTheme.bodyLarge,
            ),
          );
        }

        final initials = user.name.isNotEmpty
            ? user.name.trim()[0].toUpperCase()
            : 'U';

        final content = SingleChildScrollView(
          child: AppPageContainer(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account card with professional layout
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: theme.colorScheme.primary,
                      child: Text(
                        initials,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodyMedium?.color?.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Moneda: ${user.currency}',
                                style: theme.textTheme.labelLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Desde ${DateFormat('dd/MM/yyyy').format(user.createdAt)}',
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Settings section header
              Text(
                'Ajustes de la app',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Ajustes generales',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      value: isDarkMode,
                      activeThumbColor: theme.colorScheme.primary,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Modo oscuro'),
                      subtitle: const Text('Cambiar apariencia de la app'),
                      onChanged: (value) {
                        setState(() {
                          isDarkMode = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      value: notificationsEnabled,
                      activeThumbColor: theme.colorScheme.primary,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Notificaciones'),
                      subtitle: const Text('Recibir alertas importantes'),
                      onChanged: (value) {
                        setState(() {
                          notificationsEnabled = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: saveSettings,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text('Guardar cambios'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Acciones de cuenta',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.edit,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Editar perfil'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        NavigationHelper.push(context, const EditProfileScreen());
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.lock_outline,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Cambiar contraseña'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        NavigationHelper.push(context, const ChangePasswordScreen());
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.swap_horiz,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Cambiar cuenta'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await AuthService.logout();
                        if (!mounted) return;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          NavigationHelper.pushAndRemoveUntil(context, const LoginScreen());
                        });
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.logout,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Cerrar sesión'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await AuthService.logout();
                        if (!mounted) return;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          NavigationHelper.pushAndRemoveUntil(context, const LoginScreen());
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Exportar datos',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      leading: Icon(
                        Icons.download_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Exportar CSV'),
                      subtitle: const Text('Descargar y compartir archivo CSV'),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: theme.textTheme.bodyLarge?.color?.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      onTap: () async {
                        final box = Hive.box<TransactionModel>('transactions');
                        final currentUserId = AuthService.currentUser?.id;

                        final transactions = box.values
                            .where(
                              (transaction) =>
                                  transaction.userId == currentUserId,
                            )
                            .toList();

                        await ExportService.exportTransactionsToCsv(
                          transactions,
                        );
                      },
                    ),
                    const Divider(indent: 8, endIndent: 8),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      leading: Icon(
                        Icons.picture_as_pdf,
                        color: Colors.red.shade600,
                      ),
                      title: const Text('Exportar PDF'),
                      subtitle: const Text('Descargar y compartir reporte PDF'),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: theme.textTheme.bodyLarge?.color?.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      onTap: () async {
                        final box = Hive.box<TransactionModel>('transactions');
                        final currentUserId = AuthService.currentUser?.id;

                        final transactions = box.values
                            .where(
                              (transaction) =>
                                  transaction.userId == currentUserId,
                            )
                            .toList();

                        await PdfExportService.exportTransactionsToPdf(
                          transactions,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

        if (widget.showAppBar) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Perfil'),
            ),
            body: content,
          );
        }

        return content;
      },
    );
  }
}
