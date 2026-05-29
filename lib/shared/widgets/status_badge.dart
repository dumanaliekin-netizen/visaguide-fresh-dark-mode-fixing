import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class StatusBadge extends ConsumerWidget {
  final DocumentStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.full)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 12, color: _foregroundColor),
          const SizedBox(width: AppSpacing.xs),
          Text(
            tr.t(_translationKey),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _foregroundColor,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Color get _backgroundColor => switch (status) {
    DocumentStatus.pending => const Color(0xFFFFF8E1),
    DocumentStatus.uploaded => const Color(0xFFE3F2FD),
    DocumentStatus.pendingVerification => const Color(0xFFF3E5F5),
    DocumentStatus.verified => const Color(0xFFE8F5E9),
    DocumentStatus.rejected => const Color(0xFFFFEBEE),
  };

  Color get _foregroundColor => switch (status) {
    DocumentStatus.pending => AppColors.warning,
    DocumentStatus.uploaded => AppColors.primary,
    DocumentStatus.pendingVerification => AppColors.primary,
    DocumentStatus.verified => AppColors.success,
    DocumentStatus.rejected => AppColors.error,
  };

  IconData get _icon => switch (status) {
    DocumentStatus.pending => Icons.schedule,
    DocumentStatus.uploaded => Icons.cloud_done_outlined,
    DocumentStatus.pendingVerification => Icons.hourglass_top_outlined,
    DocumentStatus.verified => Icons.check_circle_outline,
    DocumentStatus.rejected => Icons.cancel_outlined,
  };

  String get _translationKey => switch (status) {
    DocumentStatus.pending => 'document_status_pending',
    DocumentStatus.uploaded => 'document_status_uploaded',
    DocumentStatus.pendingVerification => 'document_status_pending_verification',
    DocumentStatus.verified => 'document_status_verified',
    DocumentStatus.rejected => 'document_status_rejected',
  };
}
