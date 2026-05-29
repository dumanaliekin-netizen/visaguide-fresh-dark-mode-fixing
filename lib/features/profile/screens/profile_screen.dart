import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/features/auth/providers/auth_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/providers/notification_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';
import 'package:visaguide/shared/widgets/language_picker.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr.t('profile_title')),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileAvatarCard(user: user),
            const SizedBox(height: AppSpacing.md),
            _SectionHeader(label: tr.t('appearance')),
            const SizedBox(height: AppSpacing.sm),
            _LanguageCard(tr: tr),
            const SizedBox(height: AppSpacing.md),
            _SectionHeader(label: tr.t('notifications')),
            const SizedBox(height: AppSpacing.sm),
            _NotificationsCard(tr: tr),
            const SizedBox(height: AppSpacing.md),
            _SectionHeader(label: tr.t('about')),
            const SizedBox(height: AppSpacing.sm),
            _AboutCard(tr: tr),
            const SizedBox(height: AppSpacing.lg),
            _SignOutButton(
              onPressed: () => _confirmSignOut(context, ref, tr),
              label: tr.t('sign_out'),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionHeader(label: tr.t('danger_zone')),
            const SizedBox(height: AppSpacing.sm),
            _DangerZoneCard(tr: tr),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

void _confirmSignOut(
  BuildContext context,
  WidgetRef ref,
  Map<String, String> tr,
) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr.t('sign_out')),
      content: Text(tr.t('sign_out_confirm')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr.t('cancel')),
        ),
        TextButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            await ref.read(authControllerProvider.notifier).signOut();
            if (context.mounted) context.go('/welcome');
          },
          child: Text(
            tr.t('sign_out'),
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
}

class _ProfileAvatarCard extends StatelessWidget {
  const _ProfileAvatarCard({required this.user});

  final firebase_auth.User? user;

  @override
  Widget build(BuildContext context) {
    final displayName = user?.displayName;
    final email = user?.email ?? '';
    final initial = displayName != null && displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : email.isNotEmpty
            ? email[0].toUpperCase()
            : '?';

    return Card(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.md,
        ),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (displayName != null && displayName.isNotEmpty) ...[
                Text(
                  displayName,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              Text(
                email,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.tr});

  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.language_rounded,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                tr.t('language'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const LanguagePickerWidget(),
          ],
        ),
      ),
    );
  }
}

class _NotificationsCard extends ConsumerWidget {
  const _NotificationsCard({required this.tr});

  final Map<String, String> tr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(notificationsEnabledProvider);
    final expiry = ref.watch(passportExpiryProvider);

    return Card(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(
              Icons.notifications_outlined,
              color: AppColors.primary,
            ),
            title: Text(
              tr.t('enable_notifications'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              tr.t('enable_notifications_desc'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            value: enabled,
            activeThumbColor: AppColors.primary,
            onChanged: (value) async {
              if (value) {
                final granted = await NotificationService.requestPermissions();
                if (!granted && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(tr.t('notifications_permission_denied')),
                    ),
                  );
                  return;
                }
              }
              await ref
                  .read(notificationsEnabledProvider.notifier)
                  .setEnabled(value);
            },
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: const Icon(
              Icons.book_outlined,
              color: AppColors.primary,
            ),
            title: Text(
              tr.t('passport_expiry_date'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              expiry != null
                  ? '${tr.t('passport_expiry_set')} ${expiry.day}/${expiry.month}/${expiry.year}'
                  : tr.t('passport_expiry_none'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (expiry != null)
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.textHint,
                    ),
                    tooltip: tr.t('clear_passport_date'),
                    onPressed: () async {
                      await ref
                          .read(passportExpiryProvider.notifier)
                          .setDate(null);
                    },
                  ),
                const Icon(Icons.chevron_right, color: AppColors.textHint),
              ],
            ),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: expiry ??
                    DateTime.now().add(const Duration(days: 365)),
                firstDate: DateTime.now(),
                lastDate:
                    DateTime.now().add(const Duration(days: 365 * 15)),
              );
              if (picked != null) {
                await ref
                    .read(passportExpiryProvider.notifier)
                    .setDate(picked);
                if (ref.read(notificationsEnabledProvider)) {
                  await NotificationService.schedulePassportReminders(picked);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.tr});

  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.primary,
            ),
            title: Text(tr.t('app_version')),
            trailing: const Text(
              '1.0.0',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: const Icon(
              Icons.privacy_tip_outlined,
              color: AppColors.primary,
            ),
            title: Text(tr.t('privacy_policy')),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.textHint,
            ),
            onTap: () => context.push('/privacy-policy'),
          ),
        ],
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({
    required this.onPressed,
    required this.label,
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          minimumSize: const Size(double.infinity, 52),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.logout_rounded),
        label: Text(label),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Danger Zone card — Delete All Data / Delete Account
// ---------------------------------------------------------------------------

class _DangerZoneCard extends ConsumerStatefulWidget {
  const _DangerZoneCard({required this.tr});
  final Map<String, String> tr;

  @override
  ConsumerState<_DangerZoneCard> createState() => _DangerZoneCardState();
}

class _DangerZoneCardState extends ConsumerState<_DangerZoneCard> {
  bool _deletingData = false;
  bool _deletingAccount = false;

  Map<String, String> get tr => widget.tr;

  Future<void> _handleDeleteAllData() async {
    final confirmed = await _showConfirmDialog(
      title: tr.t('delete_all_data'),
      message: tr.t('delete_all_data_confirm'),
    );
    if (!confirmed || !mounted) return;

    setState(() => _deletingData = true);
    try {
      await ref.read(authControllerProvider.notifier).deleteAllData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr.t('data_deleted'))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _deletingData = false);
    }
  }

  Future<void> _handleDeleteAccount() async {
    final confirmed = await _showConfirmDialog(
      title: tr.t('delete_account'),
      message: tr.t('delete_account_confirm'),
    );
    if (!confirmed || !mounted) return;

    setState(() => _deletingAccount = true);
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      if (mounted) context.go('/welcome');
    } catch (e) {
      if (mounted) {
        final message = e.toString().contains('requires-recent-login')
            ? tr.t('requires_recent_login')
            : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              tr.t('delete'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.cardShadow,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.delete_sweep_outlined,
              color: Colors.orange,
            ),
            title: Text(
              tr.t('delete_all_data'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                color: Colors.orange,
              ),
            ),
            subtitle: Text(
              tr.t('delete_all_data_subtitle'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            trailing: _deletingData
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.orange,
                    ),
                  )
                : const Icon(Icons.chevron_right, color: AppColors.textHint),
            onTap: (_deletingData || _deletingAccount)
                ? null
                : _handleDeleteAllData,
          ),
          const Divider(height: 1, indent: 56),
          ListTile(
            leading: const Icon(
              Icons.no_accounts_outlined,
              color: AppColors.error,
            ),
            title: Text(
              tr.t('delete_account'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                color: AppColors.error,
              ),
            ),
            subtitle: Text(
              tr.t('delete_account_subtitle'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            trailing: _deletingAccount
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.error,
                    ),
                  )
                : const Icon(Icons.chevron_right, color: AppColors.textHint),
            onTap: (_deletingData || _deletingAccount)
                ? null
                : _handleDeleteAccount,
          ),
        ],
      ),
    );
  }
}
