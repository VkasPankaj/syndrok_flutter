// lib/features/settings/presentation/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/core/theme/theme_controller.dart';
import '../settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      },
      child: Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(
          title: Text(
            "Settings",
            style: context.titleLg.copyWith(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: context.text,
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
          children: [
            SizedBox(height: context.spaceSm),

            // ─── PROFILE SECTION ────────────────────
            const _SectionHeader(title: 'PROFILE'),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.person_outline,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'Edit personal info',
              subtitle: 'Name, email, and profile picture',
              onTap: () {
                context.push('/profile');
              },
            ),

            SizedBox(height: context.spaceLg),

            // ─── PREFERENCES SECTION ────────────────
            const _SectionHeader(title: 'PREFERENCES'),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.palette_outlined,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'Theme',
              subtitle: _getThemeLabel(themeMode),
              onTap: () {
                ref.read(themeModeProvider.notifier).cycle();
              },
            ),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.notifications_outlined,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'Notifications',
              subtitle: 'Daily reminders & alerts',
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeColor: context.primary,
              ),
            ),

            SizedBox(height: context.spaceLg),

            // ─── SUPPORT SECTION ────────────────────
            const _SectionHeader(title: 'SUPPORT'),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.chat_bubble_outline,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'App Feedback',
              onTap: () => context.push('/settings/feedback'),
            ),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.help_outline,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'Help Center',
              trailing: Icon(
                Icons.open_in_new,
                size: 20,
                color: context.muted,
              ),
              onTap: () {},
            ),

            SizedBox(height: context.spaceLg),

            // ─── LEGAL & PRIVACY SECTION ────────────
            const _SectionHeader(title: 'LEGAL & PRIVACY'),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.description_outlined,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'Terms of Service',
              subtitle: 'View our terms and conditions',
              onTap: () => context.push('/settings/terms'),
            ),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.privacy_tip_outlined,
              iconBgColor: context.primary.withOpacity(0.15),
              iconColor: context.primary,
              title: 'Privacy Policy',
              subtitle: 'How we handle your data',
              onTap: () => context.push('/settings/privacy'),
            ),
            SizedBox(height: context.spaceSm),
            _SettingsTile(
              icon: Icons.delete_outline,
              iconBgColor: context.danger.withOpacity(0.1),
              iconColor: context.danger,
              title: 'Delete All My Data',
              subtitle: 'Permanently remove your account',
              titleColor: context.danger,
              showChevron: false,
              onTap: () => _showDeleteConfirmation(context, ref),
            ),

            SizedBox(height: context.spaceLg),

            // ─── LOGOUT BUTTON ──────────────────────
            Padding(
              padding: EdgeInsets.symmetric(vertical: context.spaceLg),
              child: OutlinedButton(
                onPressed: () => _showLogoutConfirmation(context, ref),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: context.spaceMd + 2),
                  side: BorderSide(color: context.text.withOpacity(0.2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radiusMd),
                  ),
                ),
                child: Text(
                  'Logout',
                  style: context.bodyLg.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.text,
                  ),
                ),
              ),
            ),

            SizedBox(height: context.spaceXl),
          ],
        ),
      ),
    );
  }

  static String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Sage / Mist / Dark';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogContext.radiusLg),
        ),
        title: Text('Logout?', style: dialogContext.titleMd),
        content: Text(
          'Are you sure you want to logout?',
          style: dialogContext.body.copyWith(color: dialogContext.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: dialogContext.body.copyWith(
                color: dialogContext.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await ref.read(settingsControllerProvider).logout();
            },
            child: Text(
              'Logout',
              style: dialogContext.bodyLg.copyWith(color: dialogContext.primary),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogContext.radiusLg),
        ),
        title: Text('Delete ALL data?', style: dialogContext.titleMd),
        content: Text(
          'This will permanently delete your chats, profile & account! This action cannot be undone.',
          style: dialogContext.body.copyWith(color: dialogContext.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Cancel',
              style: dialogContext.body.copyWith(
                color: dialogContext.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Delete',
              style: dialogContext.bodyLg.copyWith(color: dialogContext.danger),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref.read(deleteMyDataProvider).deleteMyData();
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('All data deleted', style: context.body),
          backgroundColor: context.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.radiusMd),
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete data', style: context.body),
          backgroundColor: context.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.radiusMd),
          ),
        ),
      );
    }
  }
}

// ────────────────────────────────────────────────
// Section Header Widget
// ────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: context.spaceSm,
        top: context.spaceSm,
      ),
      child: Text(
        title,
        style: context.caption.copyWith(
          color: context.muted,
          fontSize: 11,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────
// Settings Tile Widget
// ────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.trailing,
    this.showChevron = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surface,
      borderRadius: BorderRadius.circular(context.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radiusMd),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.spaceMd,
            vertical: context.spaceMd + 2,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
              ),
              SizedBox(width: context.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.bodyLg.copyWith(
                        fontWeight: FontWeight.w600,
                        color: titleColor ?? context.text,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: context.bodySm.copyWith(
                          color: context.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (showChevron)
                Icon(
                  Icons.chevron_right,
                  color: context.muted,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}